extends Control
## Halaman 2 - Mengenal Emosi: lima kartu emosi. Karakter di tiap kartu bergerak sesuai
## emosinya (melompat, terisak, menghentak, gemetar, terkejut). Kartu terbang masuk dan melayang pelan.

const UI = preload("res://scripts/ui_kit.gd")

var stage: Control
var _opening := false


func _ready() -> void:
	UI.background(self, UI.BG_LEARN)
	stage = UI.stage(self)
	AudioManager.play_voice_once("vo_learning_menu")   # sapaan hanya sekali per sesi
	_build_ambient()
	_build_header()
	var sub := UI.label("Pilih emosi yang ingin kamu pelajari!", 32, UI.C_TEXT)
	sub.position = Vector2(240, 104)
	sub.size = Vector2(800, 50)
	stage.add_child(sub)
	UI.pop_in(sub, 0.3)
	for i in range(5):
		_add_card(i)
	_build_hint()
	# kupu-kupu terbang di atas semuanya
	UI.butterfly(stage, UI.D_BUTTERFLY_P, 54.0, 640.0, 30.0, 20.0, 2.0, true)


# ------------------------------------------------------------------ latar & header
func _build_ambient() -> void:
	# hati dan bintang kecil naik pelan di sela-sela kartu
	UI.rise_particles(stage, [UI.D_HEART_S, UI.D_STAR_S, UI.D_SPARK, UI.D_HEART_BLUE], 8, Rect2(0, 100, 1280, 700), Vector2(24, 40), Vector2(9.0, 15.0))
	# kilau berkedip di baris atas
	UI.twinkle_field(stage, [UI.D_SPARKLE, UI.D_SPARK], 6, Rect2(40, 96, 1200, 70), Vector2(22, 36))


func _build_header() -> void:
	UI.header(stage, "Mengenal Emosi", _go_menu, UI.I_HOME, UI.C_PURPLE, true)
	# pill judul adalah anak terakhir yang ditambahkan header: jatuh dari atas lalu bernapas
	var title_pill := stage.get_child(stage.get_child_count() - 1) as Control
	if title_pill != null:
		UI.fly_in(title_pill, Vector2(0, -130), 0.0, 0.7)
		UI.breathe(title_pill, 0.02, 2.6, 0.9)
	UI.star_counter(stage, Vector2(1100, 26))
	var s1 := UI.deco(stage, UI.D_STAR, Vector2(1010, 28), Vector2(52, 48), 12.0)
	UI.twinkle(s1, 1.6, 0.2)
	var s2 := UI.deco(stage, UI.D_STAR_S, Vector2(280, 40), Vector2(40, 36), -10.0)
	UI.twinkle(s2, 1.4, 0.8)


func _go_menu() -> void:
	GameManager.go("main_menu")


## Petunjuk di bawah kartu, naik-turun pelan.
func _build_hint() -> void:
	var hint := UI.pill("Ketuk kartu untuk belajar!", Vector2(390, 622), Vector2(500, 60), UI.C_CREAM, 30)
	stage.add_child(hint)
	UI.fly_in(hint, Vector2(0, 120), 1.0, 0.6)
	UI.float_loop_delayed(hint, 6.0, 1.6, 1.8)


# ------------------------------------------------------------------ kartu emosi
func _add_card(i: int) -> void:
	var e: Dictionary = UI.EMOTIONS[i]
	var color: Color = e["color"]
	var light: Color = e["light"]
	var card := Button.new()
	var card_size := Vector2(220, 420)
	card.size = card_size
	card.custom_minimum_size = card_size
	card.pivot_offset = card_size * 0.5
	card.position = Vector2(54 + i * 238, 175)
	card.focus_mode = Control.FOCUS_NONE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.add_theme_stylebox_override("normal", UI.box(light, 34, color, 5, 9))
	card.add_theme_stylebox_override("hover", UI.box(light.lightened(0.35), 34, color.darkened(0.15), 6, 9))
	card.add_theme_stylebox_override("pressed", UI.box(light.darkened(0.05), 34, color.darkened(0.15), 5, 3))
	card.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	# lingkaran warna di belakang karakter
	var disc := UI.panel(Vector2(18, 14), Vector2(184, 184), color.lightened(0.3), 92, Color.WHITE, 5, false)
	card.add_child(disc)
	UI.breathe(disc, 0.05, 2.2 + 0.2 * float(i), 0.1 * float(i))

	# karakter dari kepala sampai pinggang, bergerak sesuai emosinya
	var face := TextureRect.new()
	face.texture = UI.char_crop(i)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.position = Vector2(10, 10)
	face.size = Vector2(200, 270)
	card.add_child(face)

	# nama emosi menutupi potongan bawah karakter
	var name_pill := UI.pill(String(e["name"]), Vector2(12, 262), Vector2(196, 66), color, 34, Color.WHITE)
	UI.outline(name_pill.get_meta("label") as Label, color.darkened(0.45), 6)
	card.add_child(name_pill)

	# tombol suara kecil: mendengar nama emosi tanpa membuka kartu
	UI.emotion_speaker(card, i, Vector2(82, 342), 58.0)

	card.resized.connect(func() -> void:
		card.pivot_offset = card.size * 0.5)
	card.mouse_entered.connect(func() -> void:
		UI.scale_to(card, 1.05, 0.12)
		UI.wiggle(card, 2.5))
	card.mouse_exited.connect(func() -> void:
		UI.scale_to(card, 1.0, 0.12))
	card.button_down.connect(func() -> void:
		UI.scale_to(card, 0.94, 0.07))
	card.button_up.connect(func() -> void:
		UI.scale_to(card, 1.05 if card.is_hovered() else 1.0, 0.14))
	var idx := i
	card.pressed.connect(func() -> void:
		_open_card(card, idx))
	stage.add_child(card)

	# kartu naik dari bawah bergantian, lalu melayang pelan
	var fly := UI.fly_in(card, Vector2(0, 520), 0.15 + 0.1 * float(i), 0.7)
	fly.finished.connect(func() -> void:
		UI.float_loop_delayed(card, 6.0, 2.6 + 0.25 * float(i), 0.12 * float(i)))
	# karakter mulai bergerak setelah kartu mendarat, tidak serempak
	var idle_start := create_tween()
	idle_start.tween_interval(0.9 + 0.15 * float(i))
	idle_start.tween_callback(func() -> void:
		UI.emotion_idle(face, i))


func _open_card(card: Button, idx: int) -> void:
	if _opening:
		return
	_opening = true
	AudioManager.play_sfx("click")
	UI.star_burst(stage, card.position + card.size * 0.5, 12)
	UI.scale_to(card, 1.12, 0.12)
	await get_tree().create_timer(0.35).timeout
	if is_inside_tree():
		GameManager.open_emotion(idx)
