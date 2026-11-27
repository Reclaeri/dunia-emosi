extends Node
## Menyimpan progres level, bintang, dan pengaturan suara ke user://.

const SAVE_PATH := "user://emotion_match_progress.cfg"
const ACTIVITIES := 5
const LEVELS := 5

## 25 slot (5 aktivitas x 5 level). 1 = level selesai (dan 1 bintang didapat).
var level_stars: Array = []
var total_stars := 0
var settings := {
	"master_on": true,
	"music_on": true,
	"music_volume": 0.7,
	"sound_on": true,
	"sound_volume": 1.0,
	"voice_on": true,
	"voice_volume": 1.0,
}


func _ready() -> void:
	_reset_progress()
	load_progress()


func _reset_progress() -> void:
	level_stars = []
	for i in range(ACTIVITIES * LEVELS):
		level_stars.append(0)
	total_stars = 0


## Mengulang permainan dari awal: semua level dan bintang kembali ke 0.
## Pengaturan suara (musik, efek, dubbing) tetap dipertahankan.
func reset_progress() -> void:
	_reset_progress()
	save_progress()


## Mengulang satu aktivitas saja; progres aktivitas lain dan pengaturan suara tidak berubah.
func reset_activity(activity: int) -> void:
	if activity < 0 or activity >= ACTIVITIES:
		return
	for level in range(LEVELS):
		level_stars[_slot(activity, level)] = 0
	total_stars = 0
	for value in level_stars:
		total_stars += int(value)
	save_progress()


func _slot(activity: int, level: int) -> int:
	return activity * LEVELS + level


func is_level_done(activity: int, level: int) -> bool:
	if activity < 0 or activity >= ACTIVITIES or level < 0 or level >= LEVELS:
		return false
	return int(level_stars[_slot(activity, level)]) > 0


func done_count(activity: int) -> int:
	var count := 0
	for level in range(LEVELS):
		if is_level_done(activity, level):
			count += 1
	return count


## Semua dunia selalu terbuka: anak yang macet di satu dunia tetap bisa mencoba dunia lain.
## Urutan level di dalam satu dunia tetap berurutan (lihat is_level_unlocked).
func is_activity_unlocked(activity: int) -> bool:
	return activity >= 0 and activity < ACTIVITIES


func is_level_unlocked(activity: int, level: int) -> bool:
	if not is_activity_unlocked(activity):
		return false
	return level <= 0 or is_level_done(activity, level - 1)


## Mengembalikan true bila level baru pertama kali diselesaikan (bintang bertambah).
func complete_level(activity: int, level: int) -> bool:
	if activity < 0 or activity >= ACTIVITIES or level < 0 or level >= LEVELS:
		return false
	var first_time := not is_level_done(activity, level)
	if first_time:
		level_stars[_slot(activity, level)] = 1
		total_stars += 1
	save_progress()
	return first_time


func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	save_progress()


func save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "level_stars", level_stars)
	for key in settings.keys():
		config.set_value("settings", key, settings[key])
	config.save(SAVE_PATH)


func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var stored: Variant = config.get_value("progress", "level_stars", [])
	# Progres lama (mis. 15 slot dari 3 aktivitas) tetap dipakai; slot aktivitas baru diisi 0.
	if stored is Array and (stored as Array).size() > 0 and (stored as Array).size() <= ACTIVITIES * LEVELS and (stored as Array).size() % LEVELS == 0:
		level_stars = []
		total_stars = 0
		for value in stored:
			var v := 1 if int(value) > 0 else 0
			level_stars.append(v)
			total_stars += v
		while level_stars.size() < ACTIVITIES * LEVELS:
			level_stars.append(0)
	settings["master_on"] = bool(config.get_value("settings", "master_on", true))
	settings["music_on"] = bool(config.get_value("settings", "music_on", true))
	settings["music_volume"] = clampf(float(config.get_value("settings", "music_volume", 0.7)), 0.0, 1.0)
	settings["sound_on"] = bool(config.get_value("settings", "sound_on", true))
	settings["sound_volume"] = clampf(float(config.get_value("settings", "sound_volume", 1.0)), 0.0, 1.0)
	settings["voice_on"] = bool(config.get_value("settings", "voice_on", true))
	settings["voice_volume"] = clampf(float(config.get_value("settings", "voice_volume", 1.0)), 0.0, 1.0)
