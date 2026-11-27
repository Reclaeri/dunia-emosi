extends Control
## Halaman 3 - Detail pembelajaran satu emosi, dengan navigasi sebelumnya / selanjutnya.
## Karakter bergerak sesuai emosinya + efek partikel, judul muncul huruf demi huruf,
## ada contoh situasi (sebelum -> sesudah), dan karakter bisa disentuh untuk mendengar namanya.

const UI = preload("res://scripts/ui_kit.gd")

var stage: Control
var index := 0
var face_holder: Control
var hop_tween: Tween

const VOICE_NAMES := ["vo_happy_name", "vo_sad_name", "vo_angry_name", "vo_scared_name", "vo_surprised_name"]
const VOICE_DESCS := ["vo_happy_desc", "vo_sad_desc", "vo_angry_desc", "vo_scared_desc", "vo_surprised_desc"]


func _ready() -> void:
	index = clampi(GameManager.selected_emotion, 0, 4)
	var e: Dictionary = UI.EMOTIONS[index]
	var color: Color = e["color"]
	UI.background(self, UI.BG_LEARN)
	stage = UI.stage(self)
	UI.header(stage, "Ayo Mengenal Emosi!", _go_list, UI.I_BACK, UI.C_BLUE)
	_build_character(e)
	UI.twinkle_field(stage, [UI.D_SPARKLE, UI.D_SPARK, UI.D_STAR_S], 6, Rect2(570, 96, 680, 140), Vector2(22, 38))
	_build_title(e)
	_build_description(e)
	_build_example(e)
	_build_dots()
	_build_nav(color)
	var voice_keys: Array[String] = [VOICE_NAMES[index], VOICE_DESCS[index]]
	AudioManager.play_voice_sequence(voice_keys, 0.3)


func _go_list() -> void:
	GameManager.go("emotion_learning")


# ------------------------------------------------------------------ karakter (kiri)
func _build_character(e: Dictionary) -> void:
	var color: Color = e["color"]
	# awan warna emosi yang berdenyut pelan di belakang karakter
	var blob := UI.panel(Vector2(30, 120), Vector2(500, 560), e["light"], 200, color.lightened(0.2), 6, false)
	stage.add_child(blob)
	UI.pop_in(blob)
	UI.breathe(blob, 0.03, 2.8, 0.6)
	# partikel sesuai emosi (di belakang karakter)
	UI.emotion_fx(stage, index, Rect2(40, 140, 480, 520))

	face_holder = Control.new()
	face_holder.position = Vector2(50, 118)
	face_holder.size = Vector2(460, 590)
	face_holder.pivot_offset = Vector2(230, 590)
	face_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(face_holder)
	var face := TextureRect.new()
	face.texture = UI.char_tex(index)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size = face_holder.size
	face_holder.add_child(face)
	var fly := UI.fly_in(face_holder, Vector2(-420, 0), 0.0, 0.7)
	fly.finished.connect(func() -> void:
		UI.emotion_idle(face, index))

	# sentuh karakter: melompat dan mengucapkan namanya
	var hit := Button.new()
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		hit.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	hit.focus_mode = Control.FOCUS_NONE
	hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hit.position = Vector2(80, 130)
	hit.size = Vector2(400, 560)
	hit.pressed.connect(_on_face_tapped)
	stage.add_child(hit)


func _on_face_tapped() -> void:
	AudioManager.play_sfx("click")
	AudioManager.play_voice(String(VOICE_NAMES[index]))
	if hop_tween != null and hop_tween.is_valid():
		hop_tween.kill()
	face_holder.position.y = 118.0
	hop_tween = create_tween()
	hop_tween.tween_property(face_holder, "position:y", 118.0 - 30.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hop_tween.tween_property(face_holder, "position:y", 118.0, 0.28).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	UI.star_burst(stage, Vector2(280, 330), 10)


# ------------------------------------------------------------------ judul huruf demi huruf
func _build_title(e: Dictionary) -> void:
	var word := String(e["name"]).to_upper()
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", -2)
	row.position = Vector2(580, 100)
	row.size = Vector2(660, 130)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(row)
	for k in range(word.length()):
		var l := UI.label(word[k], 100, e["dark"])
		UI.outline(l, Color.WHITE, 14)
		row.add_child(l)
		l.modulate.a = 0.0
		l.scale = Vector2(0.3, 0.3)
		l.resized.connect(func() -> void:
			l.pivot_offset = l.size * 0.5)
		var delay := 0.25 + 0.07 * float(k)
		var tw := l.create_tween()
		tw.tween_property(l, "modulate:a", 1.0, 0.15).set_delay(delay)
		tw.parallel().tween_property(l, "scale", Vector2.ONE, 0.45).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		# setelah muncul, huruf bergoyang bergelombang
		tw.tween_callback(func() -> void:
			_wave(l, k))


func _wave(l: Label, k: int) -> void:
	if not is_instance_valid(l):
		return
	var start := l.create_tween()
	start.tween_interval(0.08 * float(k))
	start.tween_callback(func() -> void:
		if not is_instance_valid(l):
			return
		var lt := l.create_tween().set_loops()
		lt.tween_property(l, "rotation_degrees", 4.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		lt.tween_property(l, "rotation_degrees", -4.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT))


# ------------------------------------------------------------------ penjelasan
func _build_description(e: Dictionary) -> void:
	var color: Color = e["color"]
	var card := UI.panel(Vector2(610, 240), Vector2(620, 180), Color(1, 1, 1, 0.96), 36, color, 6)
	stage.add_child(card)
	var desc := UI.label(String(e["desc"]), 30, UI.C_TEXT)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.position = Vector2(46, 14)
	desc.size = Vector2(556, 152)
	card.add_child(desc)
	UI.fly_in(card, Vector2(320, 0), 0.5, 0.6)
	# tombol suara menempel di sisi kiri kartu: mendengar nama + penjelasan
	var voice := UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_BLUE, 76.0)
	voice.position = Vector2(560, 292)
	var voice_keys: Array[String] = [VOICE_NAMES[index], VOICE_DESCS[index]]
	voice.pressed.connect(func() -> void:
		AudioManager.play_voice_sequence(voice_keys, 0.2))
	stage.add_child(voice)
	UI.pop_in(voice, 0.9)
	UI.float_loop_delayed(voice, 5.0, 1.4, 1.5)


## Contoh situasi: gambar "sebelum" -> "sesudah" dan satu kalimat penjelasan.
func _build_example(e: Dictionary) -> void:
	var color: Color = e["color"]
	var row := UI.panel(Vector2(610, 432), Vector2(620, 150), e["light"], 30, color, 5, false)
	stage.add_child(row)
	_polaroid(row, Vector2(14, 10), String(e["before"]), "Sebelum", -3.0, color)
	_polaroid(row, Vector2(240, 10), String(e["after"]), "Sesudah", 3.0, color)
	# panah di antara dua gambar, bergerak maju-mundur
	var arrow := UI.picture(UI.icon(UI.I_NEXT), Vector2(44, 44), false)
	arrow.position = Vector2(190, 52)
	row.add_child(arrow)
	var at := arrow.create_tween().set_loops()
	at.tween_property(arrow, "position:x", 196.0, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	at.tween_property(arrow, "position:x", 188.0, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var explain := UI.label(String(e["explain"]), 22, UI.C_TEXT)
	explain.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explain.position = Vector2(424, 8)
	explain.size = Vector2(184, 134)
	row.add_child(explain)
	UI.fly_in(row, Vector2(0, 220), 0.75, 0.6)


func _polaroid(parent: Control, pos: Vector2, image_path: String, caption: String, tilt: float, color: Color) -> void:
	var frame := UI.panel(pos, Vector2(170, 130), Color.WHITE, 14, color.lightened(0.1), 3, false)
	frame.pivot_offset = frame.size * 0.5
	frame.rotation_degrees = tilt
	parent.add_child(frame)
	var pic := UI.picture(UI.tex(image_path), Vector2(154, 87), true)
	pic.position = Vector2(8, 8)
	frame.add_child(pic)
	var cap := UI.label(caption, 22, UI.C_TEXT)
	cap.position = Vector2(0, 98)
	cap.size = Vector2(170, 28)
	frame.add_child(cap)


# ------------------------------------------------------------------ titik halaman & navigasi
func _build_dots() -> void:
	for i in range(5):
		var c: Color = UI.EMOTIONS[i]["color"]
		var d := 22.0 if i == index else 14.0
		var dot := UI.panel(Vector2(790 + i * 34 - d * 0.5 + 17, 600 - d * 0.5), Vector2(d, d), c if i == index else c.lightened(0.35), int(d * 0.5), c.darkened(0.2), 2, false)
		stage.add_child(dot)
		if i == index:
			UI.breathe(dot, 0.25, 1.0)


func _build_nav(color: Color) -> void:
	if index > 0:
		var prev := UI.button("Sebelumnya", UI.C_BLUE, Vector2(270, 74), UI.icon(UI.I_BACK), 28)
		prev.position = Vector2(590, 622)
		prev.pressed.connect(func() -> void:
			GameManager.open_emotion(index - 1))
		stage.add_child(prev)
	var last := index == 4
	var next_caption := "Selesai" if last else "Selanjutnya"
	var next_icon := UI.icon(UI.I_PLAY if last else UI.I_NEXT)
	var next := UI.button(next_caption, UI.C_GREEN, Vector2(270, 74), next_icon, 28)
	next.position = Vector2(930, 622)
	next.pressed.connect(func() -> void:
		if last:
			GameManager.go("emotion_learning")
		else:
			GameManager.open_emotion(index + 1))
	stage.add_child(next)
	UI.float_loop(next, 5.0, 1.2)
