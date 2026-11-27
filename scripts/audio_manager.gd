extends Node
## Audio aman: bila file belum ada, pemutaran dilewati tanpa error.
## Ducking otomatis: BGM dan SFX mengecil selama voice-over berbunyi.
## Audio gameplay sengaja dibatasi pada lima file yang disediakan project.

## Dikirim setiap kali sebuah voice-over mulai diputar (key katalog atau path). Layar memakainya
## untuk menampilkan teks yang sama dengan suara (lihat voice_text.gd).
signal voice_started(voice_path: String)

const EXTENSIONS := ["ogg", "mp3", "wav"]

# --- Ducking: saat voice-over berbunyi, BGM dan SFX otomatis mengecil ---
const DUCK_BGM_DB := -14.0        # BGM turun sekitar 80% volumenya
const DUCK_SFX_DB := -8.0         # SFX turun sekitar 60% volumenya
const DUCK_FADE_IN := 0.15        # detik menuju volume kecil (cepat)
const DUCK_FADE_OUT := 0.6        # detik kembali normal (halus)
const DUCK_HOLD := 0.5            # tetap kecil sebentar di antara dua voice-over berurutan
const MUSIC := {
	"bgm": "res://audio/bgm/bgm_main_menu.mp3",
}
const SFX := {
	"click": "res://audio/sfx/sfx_button_click.mp3",
	"page_transition": "res://audio/sfx/sfx_page_transition.mp3",
	"correct": "res://audio/sfx/sfx_correct_answer.mp3",
	"wrong": "res://audio/sfx/sfx_wrong_answer.mp3",
}
const VOICE := {
	# Main menu
	"vo_welcome": "res://audio/voice/main_menu/vo_welcome",
	"vo_start_game": "res://audio/voice/main_menu/vo_start_game",
	"vo_learning_menu": "res://audio/voice/main_menu/vo_learning_menu",
	"vo_goodbye": "res://audio/voice/main_menu/vo_goodbye",
	# Mengenal emosi
	"vo_happy_name": "res://audio/voice/emotion_learning/vo_happy_name",
	"vo_happy_desc": "res://audio/voice/emotion_learning/vo_happy_desc",
	"vo_sad_name": "res://audio/voice/emotion_learning/vo_sad_name",
	"vo_sad_desc": "res://audio/voice/emotion_learning/vo_sad_desc",
	"vo_angry_name": "res://audio/voice/emotion_learning/vo_angry_name",
	"vo_angry_desc": "res://audio/voice/emotion_learning/vo_angry_desc",
	"vo_scared_name": "res://audio/voice/emotion_learning/vo_scared_name",
	"vo_scared_desc": "res://audio/voice/emotion_learning/vo_scared_desc",
	"vo_surprised_name": "res://audio/voice/emotion_learning/vo_surprised_name",
	"vo_surprised_desc": "res://audio/voice/emotion_learning/vo_surprised_desc",
	# Gameplay
	"vo_guess_expression": "res://audio/voice/gameplay/vo_guess_expression",
	"vo_match_emotion": "res://audio/voice/gameplay/vo_match_emotion",
	"vo_recognize_situation": "res://audio/voice/gameplay/vo_recognize_situation",
	"vo_question_emotion": "res://audio/voice/gameplay/vo_question_emotion",
	"vo_choose_answer": "res://audio/voice/gameplay/vo_choose_answer",
	"vo_try_again": "res://audio/voice/gameplay/vo_try_again",
	"vo_correct": "res://audio/voice/gameplay/vo_correct",
	"vo_continue": "res://audio/voice/gameplay/vo_continue",
	"vo_how_feel": "res://audio/voice/gameplay/vo_how_feel",
	"vo_drag_line": "res://audio/voice/gameplay/vo_drag_line",
	# Situasi
	"vo_situation_happy": "res://audio/voice/situation/vo_situation_happy",
	"vo_situation_sad": "res://audio/voice/situation/vo_situation_sad",
	"vo_situation_angry": "res://audio/voice/situation/vo_situation_angry",
	"vo_situation_scared": "res://audio/voice/situation/vo_situation_scared",
	"vo_situation_surprised": "res://audio/voice/situation/vo_situation_surprised",
	# Apresiasi dan ending
	"vo_star_reward": "res://audio/voice/ending/vo_star_reward",
	"vo_all_complete": "res://audio/voice/ending/vo_all_complete",
	"vo_play_again": "res://audio/voice/ending/vo_play_again",
	# Tirukan Ekspresi
	"vo_mimic_prompt": "res://audio/voice/mimic/vo_mimic_prompt",
	"vo_mimic_praise": "res://audio/voice/mimic/vo_mimic_praise",
	"vo_mimic_done": "res://audio/voice/mimic/vo_mimic_done",
	# Alias lama tetap didukung.
	"emotion_senang": "res://audio/voice/emotion_learning/vo_happy_name",
	"emotion_sedih": "res://audio/voice/emotion_learning/vo_sad_name",
	"emotion_marah": "res://audio/voice/emotion_learning/vo_angry_name",
	"emotion_takut": "res://audio/voice/emotion_learning/vo_scared_name",
	"emotion_terkejut": "res://audio/voice/emotion_learning/vo_surprised_name",
	"instruksi_tebak": "res://audio/voice/gameplay/vo_guess_expression",
	"instruksi_cocok": "res://audio/voice/gameplay/vo_match_emotion",
	"instruksi_situasi": "res://audio/voice/gameplay/vo_recognize_situation",
}

var music_player: AudioStreamPlayer
var voice_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var _sfx_next := 0
var _cache := {}
var _welcome_attempted := false
var _voice_generation := 0
var _last_sfx_key := ""
var _last_sfx_time := -1.0
var _duck_amount := 0.0           # 0 = volume normal, 1 = ducking penuh
var _duck_hold := 0.0
## True di browser: suara diputar lewat pemutar audio bawaan browser (window.emAudio),
## karena mesin audio Godot untuk web tidak mengeluarkan suara di beberapa perangkat.
var _web_audio := false


func _ready() -> void:
	_web_audio = OS.has_feature("web") and bool(JavaScriptBridge.eval("typeof window.emAudio !== 'undefined'", true))
	for bus_name in ["BGM", "SFX", "Voice"]:
		_ensure_bus(bus_name)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "BGM"
	add_child(music_player)
	voice_player = AudioStreamPlayer.new()
	voice_player.bus = "Voice"
	add_child(voice_player)
	for i in range(4):
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		sfx_players.append(player)
	# SaveManager adalah autoload lain; tunggu sampai semuanya siap.
	apply_settings.call_deferred()


## True bila voice-over sedang berbunyi dan memang terdengar (bus Voice tidak di-mute).
func _voice_audible() -> bool:
	if _web_audio:
		return _web_voice_busy() and bool(SaveManager.settings["voice_on"]) and bool(SaveManager.settings["master_on"])
	if voice_player == null or not voice_player.playing:
		return false
	var index := AudioServer.get_bus_index("Voice")
	return index >= 0 and not AudioServer.is_bus_mute(index)


func _process(delta: float) -> void:
	if _voice_audible():
		_duck_hold = DUCK_HOLD
	else:
		_duck_hold = maxf(_duck_hold - delta, 0.0)
	var target := 1.0 if _duck_hold > 0.0 else 0.0
	if is_equal_approx(_duck_amount, target):
		return
	var fade := DUCK_FADE_IN if target > _duck_amount else DUCK_FADE_OUT
	_duck_amount = move_toward(_duck_amount, target, delta / fade)
	apply_settings()


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")


func _find_stream(base_path: String) -> AudioStream:
	if _cache.has(base_path):
		return _cache[base_path]
	var found: AudioStream = null
	var candidates: Array[String] = []
	if base_path.get_extension() != "":
		candidates.append(base_path)
	else:
		for ext in EXTENSIONS:
			candidates.append("%s.%s" % [base_path, ext])
	for path in candidates:
		if ResourceLoader.exists(path):
			var res := load(path)
			if res is AudioStream:
				found = res
				break
	_cache[base_path] = found
	return found


func _set_bus(bus_name: String, enabled: bool, volume: float, duck_db: float = 0.0) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	var silent := (not enabled) or volume <= 0.001
	AudioServer.set_bus_mute(index, silent)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.001)) + duck_db)


func apply_settings() -> void:
	var s: Dictionary = SaveManager.settings
	var master := AudioServer.get_bus_index("Master")
	if master >= 0:
		AudioServer.set_bus_mute(master, not bool(s["master_on"]))
	_set_bus("BGM", bool(s["music_on"]), float(s["music_volume"]), DUCK_BGM_DB * _duck_amount)
	_set_bus("SFX", bool(s["sound_on"]), float(s["sound_volume"]), DUCK_SFX_DB * _duck_amount)
	_set_bus("Voice", bool(s["voice_on"]), float(s["voice_volume"]))
	_web_push_settings()


func is_master_enabled() -> bool:
	return bool(SaveManager.settings["master_on"])


func set_master_enabled(value: bool) -> void:
	SaveManager.set_setting("master_on", value)
	apply_settings()


func set_music_enabled(value: bool) -> void:
	SaveManager.set_setting("music_on", value)
	apply_settings()


func set_music_volume(value: float) -> void:
	SaveManager.set_setting("music_volume", clampf(value, 0.0, 1.0))
	apply_settings()


func set_sound_enabled(value: bool) -> void:
	SaveManager.set_setting("sound_on", value)
	apply_settings()


func set_sound_volume(value: float) -> void:
	SaveManager.set_setting("sound_volume", clampf(value, 0.0, 1.0))
	apply_settings()


## Nama BGM/SFX yang eksplisit; alias musik/suara tetap dipertahankan untuk kompatibilitas.
func set_bgm_enabled(value: bool) -> void:
	set_music_enabled(value)


func set_bgm_volume(value: float) -> void:
	set_music_volume(value)


func set_sfx_enabled(value: bool) -> void:
	set_sound_enabled(value)


func set_sfx_volume(value: float) -> void:
	set_sound_volume(value)


func set_voice_enabled(value: bool) -> void:
	SaveManager.set_setting("voice_on", value)
	apply_settings()


func set_voice_volume(value: float) -> void:
	SaveManager.set_setting("voice_volume", clampf(value, 0.0, 1.0))
	apply_settings()


func play_music(key: String = "bgm") -> void:
	play_bgm(key)


func play_bgm(key: String = "bgm") -> void:
	if not MUSIC.has(key):
		return
	var stream := _find_stream(MUSIC[key])
	if stream == null:
		return
	if _web_audio:
		_web_run("emAudio.bgm(%s)" % JSON.stringify(_web_url(MUSIC[key])))
		return
	# Router scene boleh meminta BGM berulang kali; jangan restart atau menumpuk.
	if music_player.stream == stream and music_player.playing:
		return
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	music_player.stream = stream
	music_player.play()


func play_sfx(key: String) -> void:
	if not SFX.has(key):
		return
	var stream := _find_stream(SFX[key])
	if stream == null:
		return
	# Satu event UI yang terkirim dua kali dalam frame yang sama hanya berbunyi sekali.
	var now := Time.get_ticks_msec() / 1000.0
	if key == _last_sfx_key and now - _last_sfx_time < 0.04:
		return
	_last_sfx_key = key
	_last_sfx_time = now
	if _web_audio:
		_web_run("emAudio.sfx(%s)" % JSON.stringify(_web_url(SFX[key])))
		return
	var player := sfx_players[_sfx_next]
	_sfx_next = (_sfx_next + 1) % sfx_players.size()
	player.stream = stream
	player.play()


func _voice_path(voice_path: String) -> String:
	if VOICE.has(voice_path):
		return VOICE[voice_path]
	return voice_path


## Memutar satu voice-over dari key katalog atau path res://.
func play_voice(voice_path: String) -> void:
	_trace_voice(voice_path)
	voice_started.emit(voice_path)
	var stream := _find_stream(_voice_path(voice_path))
	if stream == null:
		return
	_voice_generation += 1
	if _web_audio:
		_web_run("emAudio.voice(%s)" % JSON.stringify(_web_url(_voice_path(voice_path))))
		return
	voice_player.stop()
	_make_one_shot(stream)
	voice_player.stream = stream
	voice_player.play()


## Voice-over hanya diputar sekali; pastikan stream tidak diset berulang (loop).
func _make_one_shot(stream: AudioStream) -> void:
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = false
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	elif stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED


## DEBUG sementara: mencatat setiap voice-over yang diputar beserta pemanggilnya (panel Output / konsol browser).
func _trace_voice(voice_path: String) -> void:
	var caller := ""
	var stack := get_stack()
	if stack.size() >= 3:
		caller = "%s:%d %s" % [String(stack[2]["source"]).get_file(), int(stack[2]["line"]), String(stack[2]["function"])]
	print("[VOICE] %.2fs %s <- %s" % [Time.get_ticks_msec() / 1000.0, voice_path.get_file(), caller])


func stop_voice() -> void:
	_voice_generation += 1
	if _web_audio:
		_web_run("emAudio.stopVoice()")
	if voice_player != null:
		voice_player.stop()


## True bila file suara untuk key/path ini ada. Dipakai untuk memilih suara cadangan.
func has_voice(voice_path: String) -> bool:
	return _find_stream(_voice_path(voice_path)) != null


## Panjang rekaman dalam detik (0 bila file belum ada). Dipakai untuk menyamakan teks "mengetik"
## dengan lama suara.
func voice_length(voice_path: String) -> float:
	var stream := _find_stream(_voice_path(voice_path))
	if stream == null:
		return 0.0
	return stream.get_length()


func is_voice_playing() -> bool:
	if _web_audio:
		return _web_voice_busy()
	return voice_player != null and voice_player.playing


func replay_voice(voice_path: String) -> void:
	stop_voice()
	play_voice(voice_path)


## Memutar beberapa voice-over berurutan dengan jeda singkat.
func play_voice_sequence(voice_paths: Array[String], gap_seconds: float = 0.2) -> void:
	stop_voice()
	var sequence_generation := _voice_generation
	for i in range(voice_paths.size()):
		if sequence_generation != _voice_generation:
			return
		await _play_voice_and_wait_internal(voice_paths[i], sequence_generation)
		if sequence_generation != _voice_generation:
			return
		if i < voice_paths.size() - 1 and gap_seconds > 0.0:
			await get_tree().create_timer(gap_seconds).timeout
			if sequence_generation != _voice_generation:
				return


## Menunggu voice-over selesai sebelum alur melanjutkan ke halaman berikutnya.
func play_voice_and_wait(voice_path: String) -> void:
	stop_voice()
	var request_generation := _voice_generation
	await _play_voice_and_wait_internal(voice_path, request_generation)


func _play_voice_and_wait_internal(voice_path: String, request_generation: int) -> void:
	_trace_voice(voice_path)
	if request_generation != _voice_generation:
		return
	voice_started.emit(voice_path)
	var stream := _find_stream(_voice_path(voice_path))
	if stream == null:
		return
	if _web_audio:
		_web_run("emAudio.voice(%s)" % JSON.stringify(_web_url(_voice_path(voice_path))))
		while _web_voice_busy() and request_generation == _voice_generation:
			await get_tree().process_frame
		return
	voice_player.stop()
	_make_one_shot(stream)
	voice_player.stream = stream
	voice_player.play()
	await voice_player.finished


func play_welcome_once() -> void:
	if _welcome_attempted:
		return
	_welcome_attempted = true
	play_voice("vo_welcome")


# Nama lama dipertahankan agar kode lain tetap kompatibel.
func play_button_click() -> void:
	play_sfx("click")


func play_correct() -> void:
	play_sfx("correct")


func play_wrong() -> void:
	play_sfx("wrong")


func play_celebration() -> void:
	# Dipertahankan sebagai API lama; tidak ada SFX tambahan di katalog project.
	pass


func play_voice_over(path: String) -> void:
	play_voice(path)


# ------------------------------------------------------------------ Pemutar audio browser (web)
func _web_url(res_path: String) -> String:
	var p := res_path.replace("res://", "")
	if p.get_extension() == "":
		p += ".mp3"
	return p


func _web_run(code: String) -> Variant:
	return JavaScriptBridge.eval(code, true)


func _web_voice_busy() -> bool:
	return bool(_web_run("emAudio.busy()"))


func _web_push_settings() -> void:
	if not _web_audio:
		return
	var s: Dictionary = SaveManager.settings
	var config := {
		"master": bool(s["master_on"]),
		"bgmOn": bool(s["music_on"]),
		"bgmVol": float(s["music_volume"]),
		"sfxOn": bool(s["sound_on"]),
		"sfxVol": float(s["sound_volume"]),
		"voiceOn": bool(s["voice_on"]),
		"voiceVol": float(s["voice_volume"]),
		"duckBgm": db_to_linear(DUCK_BGM_DB * _duck_amount),
		"duckSfx": db_to_linear(DUCK_SFX_DB * _duck_amount),
	}
	_web_run("emAudio.config(%s)" % JSON.stringify(config))
