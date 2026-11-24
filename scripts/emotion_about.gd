extends Control
## Halaman Tentang Emosi.

const UI = preload("res://scripts/ui_kit.gd")


func _ready() -> void:
	UI.background(self, UI.BG_LEARN)
	var stage := UI.stage(self)
	UI.header(stage, "Tentang Emosi", _go_menu)
	var ch := TextureRect.new()
	ch.texture = UI.char_tex(0)
	ch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch.position = Vector2(50, 110)
	ch.size = Vector2(420, 610)
	stage.add_child(ch)
	UI.float_loop(ch, 10.0, 2.0)
	var card := UI.panel(Vector2(490, 125), Vector2(740, 560), UI.C_CREAM, 50, UI.C_PURPLE, 5)
	stage.add_child(card)
	UI.deco(stage, UI.D_HEART, Vector2(1160, 98), Vector2(74, 60), 12.0)
	UI.deco(stage, UI.D_HEART_S, Vector2(470, 640), Vector2(52, 44), -12.0)
	UI.deco(stage, UI.D_STAR_S, Vector2(1180, 600), Vector2(60, 56), 8.0)
	UI.deco(stage, UI.D_STAR_BLUE, Vector2(440, 110), Vector2(48, 46), -10.0)
	var title := UI.label("Semua emosi itu normal, kok!", 44, UI.C_PURPLE.darkened(0.3))
	title.position = Vector2(30, 24)
	title.size = Vector2(680, 66)
	card.add_child(title)
	var text := "Senang, sedih, marah, takut, dan terkejut adalah bagian dari diri kita.\n\nSetiap orang boleh merasakan emosi yang berbeda.\n\nKita juga perlu belajar menghargai perasaan orang lain."
	var body := UI.label(text, 30, UI.C_TEXT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.position = Vector2(40, 100)
	body.size = Vector2(660, 330)
	card.add_child(body)
	var ok := UI.button("Mengerti", UI.C_PURPLE, Vector2(280, 78), null, 36, Color.WHITE)
	ok.position = Vector2(230, 452)
	ok.pressed.connect(_go_menu)
	card.add_child(ok)


func _go_menu() -> void:
	GameManager.go("main_menu")
