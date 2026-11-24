extends Control
## Halaman 3 - Detail pembelajaran satu emosi, dengan navigasi sebelumnya / selanjutnya.

const UI = preload("res://scripts/ui_kit.gd")

var stage: Control
var index := 0

const VOICE_NAMES := ["vo_happy_name", "vo_sad_name", "vo_angry_name", "vo_scared_name", "vo_surprised_name"]
const VOICE_DESCS := ["vo_happy_desc", "vo_sad_desc", "vo_angry_desc", "vo_scared_desc", "vo_surprised_desc"]


func _ready() -> void:
	index = clampi(GameManager.selected_emotion, 0, 4)
	var e: Dictionary = UI.EMOTIONS[index]
	var color: Color = e["color"]
	UI.background(self, UI.BG_LEARN)
	stage = UI.stage(self)
	UI.header(stage, "Ayo Mengenal Emosi!", _go_list, UI.I_BACK, UI.C_BLUE)
	# awan warna emosi di belakang karakter
	var blob := UI.panel(Vector2(30, 120), Vector2(500, 560), e["light"], 200, color.lightened(0.2), 6, false)
	stage.add_child(blob)
	var face := TextureRect.new()
	face.texture = UI.char_tex(index)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.position = Vector2(50, 118)
	face.size = Vector2(460, 590)
	stage.add_child(face)
	UI.float_loop(face, 10.0, 2.2)
	UI.deco(stage, UI.D_STAR_S, Vector2(1160, 110), Vector2(56, 52), 12.0)
	UI.deco(stage, UI.D_SPARK, Vector2(580, 120), Vector2(42, 54), -8.0)
	var title := UI.label(String(e["name"]).to_upper(), 104, e["dark"])
	title.position = Vector2(580, 105)
	title.size = Vector2(640, 130)
	UI.outline(title, Color.WHITE, 14)
	stage.add_child(title)
	var desc := UI.label(String(e["desc"]), 34, UI.C_TEXT)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.position = Vector2(610, 250)
	desc.size = Vector2(580, 200)
	stage.add_child(desc)
	var voice := UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_BLUE, 88.0)
	voice.position = Vector2(856, 470)
	var voice_keys: Array[String] = [VOICE_NAMES[index], VOICE_DESCS[index]]
	voice.pressed.connect(func() -> void:
		AudioManager.play_voice_sequence(voice_keys, 0.2))
	stage.add_child(voice)
	_build_dots()
	_build_nav(color)
	AudioManager.play_voice_sequence(voice_keys, 0.3)


func _go_list() -> void:
	GameManager.go("emotion_learning")


func _build_dots() -> void:
	for i in range(5):
		var c: Color = UI.EMOTIONS[i]["color"]
		var d := 22.0 if i == index else 14.0
		var dot := UI.panel(Vector2(790 + i * 34 - d * 0.5 + 17, 590 - d * 0.5), Vector2(d, d), c if i == index else c.lightened(0.35), int(d * 0.5), c.darkened(0.2), 2, false)
		stage.add_child(dot)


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
