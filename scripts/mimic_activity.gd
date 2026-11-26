extends Control
## Aktivitas bonus - Tirukan Ekspresi.
## Karakter menampilkan satu ekspresi, game bertanya "Bisakah kamu membuat wajah seperti ini?".
## Dengan kamera: bar hijau = timer 5 detik. Bar bertambah selama wajah terdeteksi dan berkurang
## bila wajah tidak terdeteksi; saat penuh game langsung lanjut ke ekspresi berikutnya.
## Tanpa kamera (mati / tidak diizinkan): anak menekan tombol Selesai / Lanjut.
## Tidak ada jawaban salah, tidak ada bintang, dan tidak memengaruhi progres level.

const UI = preload("res://scripts/ui_kit.gd")
const WebCamera = preload("res://scripts/web_camera.gd")

const CAM_RECT := Rect2(680, 180, 560, 370)    # pratinjau kamera (koordinat panggung), besar
const HOLD_NEEDED := 5.0                        # detik wajah harus terus terdeteksi = bar hijau penuh
const AUTO_MIN := 1.6                           # jeda minimal sebelum pindah ke ekspresi berikutnya
const AUTO_MAX := 5.0                           # batas tunggu bila suara apresiasi lama
const POLL := 0.1                               # jeda baca skor kamera (detik)

const VOICE_NAMES := UI.EMOTION_NAME_VOICES
const TIPS := [
	"Angkat kedua sudut bibirmu dan tersenyum lebar!",
	"Turunkan sudut bibirmu dan buat wajah murung.",
	"Kerutkan dahimu dan rapatkan bibirmu.",
	"Buka matamu lebar-lebar dan buat wajah cemas.",
	"Buka mata dan mulutmu lebar-lebar, seperti \"Wah!\"",
]

var stage: Control
var content: Control
var progress_label: Label
var feedback_label: Label
var explain_label: Label
var action_button: Button
var index := 0
var finished_current := false
var busy := false
# kamera (opsional, hanya di build Web)
var cam_layer: Control
var cam_button: Button
var meter_track: Panel
var meter_fill: Panel
var tip_label: Label
var frame: Panel
var face: TextureRect
var title_label: Label
var speaker: Button
var auto_timer := -1.0   # >= 0: menghitung maju menuju ekspresi berikutnya
var cam_on := false
var face_seen := false
var face_now := false     # wajah terdeteksi pada pembacaan kamera terakhir
var cam_ready := false    # kamera sudah siap dan memberi data
var hold := 0.0
var poll_timer := 0.0


func _ready() -> void:
	UI.background(self, UI.BG_LEARN)
	stage = UI.stage(self)
	UI.header(stage, "Tirukan Ekspresi", _go_home, UI.I_HOME, UI.C_PURPLE)
	var pill := UI.pill("1 / 5", Vector2(1100, 26), Vector2(150, 60), UI.C_BLUE.lightened(0.4), 32)
	stage.add_child(pill)
	progress_label = pill.get_meta("label") as Label
	stage.add_child(UI.pill("Bisakah kamu membuat wajah seperti ini?", Vector2(50, 104), Vector2(1180, 64), UI.C_CREAM, 30))
	_build_bar()
	_build_camera_ui()
	_show_emotion(0)


func _exit_tree() -> void:
	if cam_on:
		WebCamera.stop()


func _go_home() -> void:
	GameManager.go("main_menu")


func _build_bar() -> void:
	var bar := UI.panel(Vector2(40, 610), Vector2(1200, 98), UI.C_CREAM, 44, UI.C_YELLOW, 4)
	stage.add_child(bar)
	feedback_label = UI.label("", 34, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	feedback_label.position = Vector2(40, 8)
	feedback_label.size = Vector2(880, 50)
	bar.add_child(feedback_label)
	explain_label = UI.label("", 24, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	explain_label.position = Vector2(40, 54)
	explain_label.size = Vector2(880, 36)
	bar.add_child(explain_label)
	action_button = UI.button("Selesai", UI.C_GREEN, Vector2(230, 74), null, 32, Color.WHITE)
	action_button.position = Vector2(950, 12)
	action_button.pressed.connect(_on_action)
	bar.add_child(action_button)


## Menampilkan satu emosi. Isi layar dibangun ulang tanpa berpindah scene.
func _show_emotion(i: int) -> void:
	index = i
	finished_current = false
	busy = false
	hold = 0.0
	face_seen = false
	auto_timer = -1.0
	if content != null:
		content.queue_free()
	content = Control.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.add_child(content)
	var e: Dictionary = UI.EMOTIONS[i]
	progress_label.text = "%d / %d" % [i + 1, UI.EMOTIONS.size()]
	_set_action("Selesai", UI.C_GREEN)
	feedback_label.text = "Dekatkan wajahmu ke kamera ya!" if cam_on else "Ayo tirukan! Kalau sudah, tekan Selesai."
	feedback_label.add_theme_color_override("font_color", UI.C_TEXT)
	explain_label.text = ""
	# bingkai karakter
	frame = UI.panel(Vector2(70, 185), Vector2(540, 405), e["light"], 70, Color.WHITE, 6)
	frame.clip_contents = true
	content.add_child(frame)
	face = TextureRect.new()
	face.texture = UI.char_crop(i)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.position = Vector2(60, 8)
	face.size = Vector2(420, 470)
	frame.add_child(face)
	UI.deco(content, UI.D_STAR_S, Vector2(30, 190), Vector2(50, 46), -12.0)
	UI.deco(content, UI.D_SPARK, Vector2(600, 200), Vector2(40, 52), 8.0)
	# nama emosi + petunjuk
	title_label = UI.label(String(e["name"]).to_upper(), 96, e["dark"])
	UI.outline(title_label, Color.WHITE, 14)
	content.add_child(title_label)
	tip_label = UI.label(String(TIPS[i]), 32, UI.C_TEXT)
	tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(tip_label)
	# tombol speaker: dengar lagi nama dan pertanyaannya
	speaker = UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_BLUE, 88.0)
	speaker.pressed.connect(_play_intro)
	content.add_child(speaker)
	_apply_cam_layout()
	_refresh_action()
	_update_meter()
	UI.float_loop(face, 8.0, 2.0)
	UI.pop_in(frame)
	_play_intro()


func _play_intro() -> void:
	var voices: Array[String] = [VOICE_NAMES[index], "vo_mimic_prompt"]
	AudioManager.play_voice_sequence(voices, 0.25)


## Tombol Selesai/Lanjut hanya dipakai bila kamera mati atau tidak diizinkan.
func _refresh_action() -> void:
	if action_button != null:
		action_button.visible = not cam_on
	# Tanpa tombol, teks boleh lebih lebar; dengan tombol, teks dibatasi agar tidak menabrak.
	var w := 1120.0 if cam_on else 880.0
	if feedback_label != null:
		feedback_label.size.x = w
		feedback_label.clip_text = true
	if explain_label != null:
		explain_label.size.x = w
		explain_label.clip_text = true


func _set_action(caption: String, color: Color) -> void:
	var lb := action_button.get_meta("label") as Label
	lb.text = caption
	UI.set_button_color(action_button, color)


func _on_action() -> void:
	if busy:
		return
	if not finished_current:
		_on_finished()
	else:
		_on_continue()


## Anak menekan Selesai: beri apresiasi (tidak ada penilaian benar/salah).
func _on_finished(auto: bool = false) -> void:
	finished_current = true
	var last := index >= UI.EMOTIONS.size() - 1
	var e: Dictionary = UI.EMOTIONS[index]
	feedback_label.text = "Hebat! Kamu berhasil menirukan!" if auto else "Bagus sekali! Kamu pandai menirukan!"
	feedback_label.add_theme_color_override("font_color", Color("#4C9A2A"))
	explain_label.text = "Kamu sudah bisa membuat wajah %s!" % String(e["name"]).to_lower()
	AudioManager.play_sfx("correct")
	var voices: Array[String] = ["vo_mimic_done" if last else "vo_mimic_praise"]
	AudioManager.play_voice_sequence(voices, 0.2)
	UI.star_burst(stage, Vector2(340, 390), 14)
	if last:
		UI.confetti(stage, 50)
	_set_action("Selesai" if last else ("Hebat!" if auto else "Lanjut"), UI.C_GREEN)
	UI.pop_in(action_button)
	if auto:
		# Timer 5 detik penuh: langsung lanjut ke ekspresi berikutnya setelah apresiasi.
		busy = true
		auto_timer = 0.0


func _on_continue() -> void:
	busy = true
	if index >= UI.EMOTIONS.size() - 1:
		GameManager.go("emotion_learning")
	else:
		_show_emotion(index + 1)


# ---------------------------------------------------------------- kamera (opsional, Web)

func _build_camera_ui() -> void:
	cam_layer = Control.new()
	cam_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cam_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.add_child(cam_layer)
	if not WebCamera.available():
		return   # editor / desktop: tidak ada tombol kamera
	cam_button = UI.button("Kamera: Mati", UI.C_BLUE, Vector2(210, 72), null, 26, Color.WHITE)
	cam_button.position = Vector2(660, 486)
	cam_button.pressed.connect(_toggle_camera)
	cam_layer.add_child(cam_button)
	meter_track = UI.panel(Vector2(CAM_RECT.position.x, CAM_RECT.end.y + 8.0), Vector2(CAM_RECT.size.x, 34), Color.WHITE, 17, UI.C_YELLOW, 3, false)
	meter_track.visible = false
	cam_layer.add_child(meter_track)
	meter_fill = UI.panel(Vector2(3, 3), Vector2(CAM_RECT.size.x - 6, 28), UI.C_GREEN, 14, Color(0, 0, 0, 0), 0, false)
	meter_track.add_child(meter_fill)


func _set_cam_button(on: bool) -> void:
	if cam_button == null:
		return
	var lb := cam_button.get_meta("label") as Label
	lb.text = "Kamera: Menyala" if on else "Kamera: Mati"
	UI.set_button_color(cam_button, UI.C_GREEN if on else UI.C_BLUE)


func _apply_cam_layout() -> void:
	if meter_track != null:
		meter_track.visible = cam_on
	if not is_instance_valid(frame):
		return
	if cam_on:
		# Kamera besar di kanan; karakter, nama, dan petunjuk dirapatkan di kiri.
		frame.position = Vector2(40, 185)
		frame.size = Vector2(330, 300)
		face.position.x = 15.0
		face.size = Vector2(300, 336)
		title_label.position = Vector2(30, 492)
		title_label.size = Vector2(350, 70)
		title_label.add_theme_font_size_override("font_size", 52)
		title_label.add_theme_constant_override("outline_size", 8)
		tip_label.position = Vector2(390, 190)
		tip_label.size = Vector2(270, 200)
		tip_label.add_theme_font_size_override("font_size", 28)
		speaker.position = Vector2(400, 396)
		if cam_button != null:
			cam_button.position = Vector2(390, 500)
	else:
		frame.position = Vector2(70, 185)
		frame.size = Vector2(540, 405)
		face.position.x = 60.0
		face.size = Vector2(420, 470)
		title_label.position = Vector2(650, 190)
		title_label.size = Vector2(580, 120)
		title_label.add_theme_font_size_override("font_size", 96)
		title_label.add_theme_constant_override("outline_size", 14)
		tip_label.position = Vector2(660, 320)
		tip_label.size = Vector2(560, 140)
		tip_label.add_theme_font_size_override("font_size", 32)
		speaker.position = Vector2(896, 478)
		if cam_button != null:
			cam_button.position = Vector2(660, 486)


func _update_meter() -> void:
	if meter_fill == null:
		return
	# Bar = timer: penuh tepat saat wajah sudah terdeteksi HOLD_NEEDED detik.
	var ratio := clampf(hold / HOLD_NEEDED, 0.0, 1.0)
	var w := (CAM_RECT.size.x - 6.0) * ratio
	meter_fill.visible = w >= 28.0
	meter_fill.size.x = maxf(w, 28.0)


func _toggle_camera() -> void:
	if cam_on:
		_stop_camera()
		return
	cam_on = true
	face_seen = false
	face_now = false
	cam_ready = false
	hold = 0.0
	poll_timer = 0.0
	WebCamera.start()
	WebCamera.place(CAM_RECT)
	_set_cam_button(true)
	_apply_cam_layout()
	_refresh_action()
	_update_meter()
	explain_label.text = "Kamera hanya dipakai di sini. Tidak ada foto/video disimpan."


func _stop_camera() -> void:
	cam_on = false
	WebCamera.stop()
	_set_cam_button(false)
	_apply_cam_layout()
	cam_ready = false
	face_now = false
	hold = 0.0
	_refresh_action()
	_update_meter()
	if not finished_current:
		feedback_label.text = "Ayo tirukan! Kalau sudah, tekan Selesai."
		explain_label.text = ""


func _camera_failed(message: String) -> void:
	_stop_camera()
	if not finished_current:
		feedback_label.text = message


func _process(delta: float) -> void:
	if auto_timer >= 0.0:
		auto_timer += delta
		if (auto_timer >= AUTO_MIN and not AudioManager.is_voice_playing()) or auto_timer >= AUTO_MAX:
			auto_timer = -1.0
			_on_continue()
		return
	if not cam_on:
		return
	poll_timer -= delta
	if poll_timer <= 0.0:
		poll_timer = POLL
		_poll_camera()
	if not cam_ready or finished_current:
		return
	# Timer: bertambah selama wajah terdeteksi, berkurang bila tidak.
	if face_now:
		hold = minf(hold + delta, HOLD_NEEDED)
	else:
		hold = maxf(hold - delta, 0.0)
	_update_meter()
	if hold >= HOLD_NEEDED:
		_on_finished(true)


func _poll_camera() -> void:
	var data := WebCamera.read()
	cam_ready = false
	face_now = false
	match String(data.get("state", "off")):
		"loading":
			if not finished_current:
				feedback_label.text = "Menyiapkan kamera... tunggu sebentar ya!"
			return
		"denied":
			_camera_failed("Kamera belum diizinkan. Kita main tanpa kamera ya!")
			return
		"error":
			_camera_failed("Kamera tidak bisa dipakai. Kita main tanpa kamera!")
			return
		"ready":
			cam_ready = true
		_:
			return
	if finished_current:
		return
	face_now = bool(data.get("face", false))
	if face_now and not face_seen:
		face_seen = true
		feedback_label.text = "Wajahmu terlihat! Tahan sampai bar hijau penuh ya!"
	elif not face_now and (face_seen or feedback_label.text.begins_with("Menyiapkan")):
		face_seen = false
		feedback_label.text = "Wajahmu belum terlihat. Dekatkan ke kamera ya!"
