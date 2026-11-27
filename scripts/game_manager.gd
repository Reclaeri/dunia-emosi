extends Node
## Navigasi antar-scene dan status permainan yang sedang berjalan.

signal scene_requested(scene_key: String)

const SCENES := {
	"main_menu": "res://scenes/main_menu.tscn",
	"emotion_learning": "res://scenes/emotion_learning.tscn",
	"emotion_detail": "res://scenes/emotion_detail.tscn",
	"independent_learning": "res://scenes/independent_learning.tscn",
	"expression_activity": "res://scenes/expression_activity.tscn",
	"matching_activity": "res://scenes/matching_activity.tscn",
	"situation_activity": "res://scenes/situation_activity.tscn",
	"mimic_activity": "res://scenes/mimic_activity.tscn",
	"settings": "res://scenes/settings.tscn",
	"ending": "res://scenes/ending.tscn",
	# Aktivitas 4 - Apa yang Harus Aku Lakukan?
	"story_gameplay": "res://scenes/apa_yang_harus_aku_lakukan/story_gameplay.tscn",
	# Aktivitas 5 - Urutkan Ceritanya
	"sequence_gameplay": "res://scenes/urutkan_cerita/sequence_gameplay.tscn",
}
const ACTIVITY_SCENES := ["expression_activity", "matching_activity", "situation_activity", "story_gameplay", "sequence_gameplay"]

var current_screen := "main_menu"
var selected_emotion := 0
var current_activity := 0
var current_level := 0

## Urutan emosi yang jadi jawaban benar tiap level, diacak sekali per sesi (per aktivitas),
## supaya jawaban tidak bisa ditebak dari pola. Aktivitas 0 = Tebak Emosi, 2 = Kenali Situasi.
var _emotion_orders := {}
## Posisi tombol jawaban benar pada level sebelumnya, agar tidak berulang di tempat yang sama.
var last_correct_slot := -1


func go(scene_key: String) -> void:
	if not SCENES.has(scene_key):
		push_warning("Scene tidak dikenal: %s" % scene_key)
		return
	current_screen = scene_key
	scene_requested.emit(scene_key)


func open_emotion(index: int) -> void:
	selected_emotion = clampi(index, 0, 4)
	go("emotion_detail")


func start_level(activity: int, level: int) -> void:
	if not SaveManager.is_level_unlocked(activity, level):
		return
	current_activity = activity
	current_level = level
	go(ACTIVITY_SCENES[activity])


## Emosi yang menjadi jawaban benar pada level ini (0 Senang ... 4 Terkejut).
func emotion_for_level(activity: int, level: int) -> int:
	if not _emotion_orders.has(activity):
		var order: Array[int] = [0, 1, 2, 3, 4]
		order.shuffle()
		_emotion_orders[activity] = order
	var o: Array = _emotion_orders[activity]
	return int(o[clampi(level, 0, o.size() - 1)])


## Dipanggil saat satu menu diulang: hanya urutan emosi menu itu yang diacak ulang.
func reshuffle_activity(activity: int) -> void:
	_emotion_orders.erase(activity)
	last_correct_slot = -1


## Dipanggil saat progres di-reset atau permainan diulang dari awal.
func reshuffle() -> void:
	_emotion_orders.clear()
	last_correct_slot = -1
