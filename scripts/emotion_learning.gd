extends Control
## Halaman 2 - Mengenal Emosi: lima kartu emosi horizontal.

const UI = preload("res://scripts/ui_kit.gd")

var stage: Control


func _ready() -> void:
	UI.background(self, UI.BG_LEARN)
	stage = UI.stage(self)
	AudioManager.play_voice("vo_learning_menu")
	UI.header(stage, "Mengenal Emosi", _go_menu, UI.I_HOME, UI.C_PURPLE, true)
	UI.star_counter(stage, Vector2(1100, 26))
	UI.deco(stage, UI.D_STAR, Vector2(1010, 28), Vector2(52, 48), 12.0)
	UI.deco(stage, UI.D_STAR_S, Vector2(280, 40), Vector2(40, 36), -10.0)
	var sub := UI.label("Pilih emosi yang ingin kamu pelajari!", 32, UI.C_TEXT)
	sub.position = Vector2(240, 104)
	sub.size = Vector2(800, 50)
	stage.add_child(sub)
	for i in range(5):
		_add_card(i)
	var mimic := UI.button("Tirukan Ekspresi", UI.C_GREEN, Vector2(400, 80), null, 36, Color.WHITE)
	mimic.position = Vector2(440, 620)
	mimic.pressed.connect(func() -> void:
		GameManager.go("mimic_activity"))
	stage.add_child(mimic)
	UI.pop_in(mimic, 0.4)


func _go_menu() -> void:
	GameManager.go("main_menu")


func _add_card(i: int) -> void:
	var e: Dictionary = UI.EMOTIONS[i]
	var color: Color = e["color"]
	var card := Button.new()
	var card_size := Vector2(220, 420)
	card.size = card_size
	card.custom_minimum_size = card_size
	card.pivot_offset = card_size * 0.5
	card.position = Vector2(54 + i * 238, 175)
	card.focus_mode = Control.FOCUS_NONE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var light: Color = e["light"]
	card.add_theme_stylebox_override("normal", UI.box(light, 34, color, 5, 9))
	card.add_theme_stylebox_override("hover", UI.box(light.lightened(0.35), 34, color.darkened(0.15), 6, 9))
	card.add_theme_stylebox_override("pressed", UI.box(light.darkened(0.05), 34, color.darkened(0.15), 5, 3))
	card.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var face := TextureRect.new()
	face.texture = UI.char_tex(i)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.position = Vector2(10, 12)
	face.size = Vector2(200, 300)
	card.add_child(face)
	var name_pill := UI.pill(String(e["name"]), Vector2(14, 330), Vector2(192, 68), color, 34)
	card.add_child(name_pill)
	var idx := i
	card.resized.connect(func() -> void:
		card.pivot_offset = card.size * 0.5)
	card.mouse_entered.connect(func() -> void:
		UI.scale_to(card, 1.05, 0.12))
	card.mouse_exited.connect(func() -> void:
		UI.scale_to(card, 1.0, 0.12))
	card.button_down.connect(func() -> void:
		UI.scale_to(card, 0.94, 0.07))
	card.button_up.connect(func() -> void:
		UI.scale_to(card, 1.05 if card.is_hovered() else 1.0, 0.14))
	card.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameManager.open_emotion(idx))
	stage.add_child(card)
	UI.pop_in(card, 0.07 * i)
