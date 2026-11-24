extends Control
## Halaman keberhasilan setelah seluruh aktivitas selesai.

const UI = preload("res://scripts/ui_kit.gd")

var _restarting := false


func _ready() -> void:
	UI.background(self, UI.BG_END)
	var stage := UI.stage(self)
	var card := UI.panel(Vector2(520, 110), Vector2(720, 560), Color(1, 0.96, 0.9, 0.82), 60, UI.C_YELLOW, 5)
	stage.add_child(card)
	var ch := TextureRect.new()
	ch.texture = UI.char_tex(0)
	ch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch.position = Vector2(70, 90)
	ch.size = Vector2(420, 620)
	stage.add_child(ch)
	UI.float_loop(ch, 12.0, 1.4)
	var star_pos := [Vector2(40, 130), Vector2(430, 110), Vector2(20, 470), Vector2(440, 520), Vector2(250, 40)]
	var star_size := [70.0, 56.0, 64.0, 80.0, 48.0]
	for i in range(star_pos.size()):
		var s := UI.deco(stage, UI.D_STAR if i % 2 == 0 else UI.D_STAR_S, star_pos[i], Vector2(star_size[i], star_size[i]), randf_range(-20.0, 20.0))
		UI.float_loop(s, 10.0, 1.2 + 0.2 * i)
	# pita "Hebat!"
	var tail_l := UI.panel(Vector2(560, 170), Vector2(90, 90), Color("#3E9A32"), 14, Color("#2B7524"), 3, false)
	tail_l.rotation_degrees = -8.0
	stage.add_child(tail_l)
	var tail_r := UI.panel(Vector2(1100, 170), Vector2(90, 90), Color("#3E9A32"), 14, Color("#2B7524"), 3, false)
	tail_r.rotation_degrees = 8.0
	stage.add_child(tail_r)
	var ribbon := UI.pill("Hebat!", Vector2(590, 140), Vector2(560, 130), Color("#55B947"), 88, Color.WHITE)
	ribbon.pivot_offset = ribbon.size * 0.5
	ribbon.rotation_degrees = -3.0
	UI.outline(ribbon.get_meta("label") as Label, Color("#2B7524"), 12)
	stage.add_child(ribbon)
	var right := UI.label("Kamu benar!", 58, UI.C_TEXT)
	right.position = Vector2(580, 300)
	right.size = Vector2(580, 80)
	stage.add_child(right)
	var msg := UI.label("Kamu sudah menyelesaikan semua aktivitas dan mengenal lima emosi!", 30, UI.C_TEXT)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.position = Vector2(590, 385)
	msg.size = Vector2(560, 90)
	stage.add_child(msg)
	# baris "bintang + jumlah" ditengahkan agar ikon tidak menimpa tulisan
	var total_row := HBoxContainer.new()
	total_row.alignment = BoxContainer.ALIGNMENT_CENTER
	total_row.add_theme_constant_override("separation", 14)
	total_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	total_row.position = Vector2(590, 474)
	total_row.size = Vector2(560, 60)
	stage.add_child(total_row)
	var total_star := TextureRect.new()
	total_star.texture = UI.decor(UI.D_STAR_S)
	total_star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	total_star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	total_star.custom_minimum_size = Vector2(48, 48)
	total_star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	total_row.add_child(total_star)
	var total := UI.label("Bintang: %d" % SaveManager.total_stars, 34, UI.C_TEXT)
	total.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	total_row.add_child(total)
	var again := UI.button("Main Lagi", UI.C_GREEN, Vector2(260, 80), UI.icon(UI.I_REFRESH), 34, Color.WHITE)
	again.position = Vector2(560, 550)
	again.pressed.connect(func() -> void:
		_go_play_again())
	stage.add_child(again)
	var home := UI.button("Menu Utama", UI.C_BLUE, Vector2(300, 80), UI.icon(UI.I_HOME), 34, Color.WHITE)
	home.position = Vector2(860, 550)
	home.pressed.connect(func() -> void:
		GameManager.go("main_menu"))
	stage.add_child(home)
	UI.confetti(stage, 70)
	AudioManager.play_voice("vo_all_complete")


func _go_play_again() -> void:
	if _restarting:
		return
	_restarting = true
	# progres (level & bintang) direset dari awal; pengaturan suara tetap
	SaveManager.reset_progress()
	await AudioManager.play_voice_and_wait("vo_play_again")
	GameManager.go("independent_learning")
