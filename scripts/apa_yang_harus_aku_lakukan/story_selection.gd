extends Control
## Halaman pemilihan cerita "Apa yang Harus Aku Lakukan?": lima kartu cerita = lima level.
## Penguncian level memakai SaveManager (aktivitas ke-4), sama seperti aktivitas lainnya.

const UI = preload("res://scripts/ui_kit.gd")
const LockIcon = preload("res://scripts/lock_icon.gd")
const Data = preload("res://scripts/apa_yang_harus_aku_lakukan/story_data.gd")

const CARD_SIZE := Vector2(368, 252)
const CARD_GAP := Vector2(24, 14)
const GRID_TOP := 166.0
const THUMB_SIZE := Vector2(344, 180)

var stage: Control


func _ready() -> void:
	UI.background(self, UI.BG_LEARN)
	stage = UI.stage(self)
	_build_header()
	var sub := UI.pill("Yuk, bantu teman-teman memilih tindakan yang baik!", Vector2(250, 104), Vector2(780, 50), UI.C_CREAM, 26)
	stage.add_child(sub)
	for i in range(Data.COUNT):
		_build_card(i)


func _build_header() -> void:
	var home := UI.round_button(UI.icon(UI.I_BACK), UI.C_PURPLE, 78.0)
	home.position = Vector2(28, 20)
	home.pressed.connect(_go_back)
	stage.add_child(home)
	stage.add_child(UI.pill("Apa yang Harus Aku Lakukan?", Vector2(124, 22), Vector2(640, 70), UI.C_YELLOW, 34))
	UI.star_counter(stage, Vector2(1100, 26))


func _go_back() -> void:
	GameManager.go("independent_learning")


func _card_position(i: int) -> Vector2:
	# Baris atas 3 kartu, baris bawah 2 kartu (di tengah).
	if i < 3:
		return Vector2(64.0 + i * (CARD_SIZE.x + CARD_GAP.x), GRID_TOP)
	var row_w := 2.0 * CARD_SIZE.x + CARD_GAP.x
	var x0 := (1280.0 - row_w) * 0.5
	return Vector2(x0 + (i - 3) * (CARD_SIZE.x + CARD_GAP.x), GRID_TOP + CARD_SIZE.y + CARD_GAP.y)


func _build_card(i: int) -> void:
	var color: Color = Data.color(i)
	var done: bool = SaveManager.is_level_done(Data.ACTIVITY, i)
	var open: bool = SaveManager.is_level_unlocked(Data.ACTIVITY, i)

	var card := Button.new()
	card.name = "StoryCard%d" % (i + 1)
	card.position = _card_position(i)
	card.size = CARD_SIZE
	card.custom_minimum_size = CARD_SIZE
	card.pivot_offset = CARD_SIZE * 0.5
	card.focus_mode = Control.FOCUS_NONE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.disabled = not open
	card.add_theme_stylebox_override("normal", UI.box(UI.C_CREAM, 36, color, 5))
	card.add_theme_stylebox_override("hover", UI.box(UI.C_CREAM.lightened(0.5), 36, color.lightened(0.1), 6))
	card.add_theme_stylebox_override("pressed", UI.box(UI.C_CREAM.darkened(0.05), 36, color, 5))
	card.add_theme_stylebox_override("disabled", UI.box(UI.C_CREAM, 36, color, 5))
	card.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	UI._wire_button(card)
	var level := i
	card.pressed.connect(func() -> void:
		GameManager.start_level(Data.ACTIVITY, level))
	stage.add_child(card)

	# Ilustrasi thumbnail
	var thumb := Panel.new()
	thumb.position = Vector2(12, 12)
	thumb.size = THUMB_SIZE
	thumb.clip_contents = true
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	thumb.add_theme_stylebox_override("panel", UI.box(color.lightened(0.5), 26, color, 3, -1, false))
	card.add_child(thumb)
	var pic := UI.picture(UI.tex(Data.thumbnail(i)), THUMB_SIZE, true)
	thumb.add_child(pic)

	# Nomor level
	var badge := UI.pill(str(i + 1), Vector2(20, 20), Vector2(52, 52), color, 32)
	card.add_child(badge)

	# Bintang: emas bila cerita sudah selesai, abu-abu bila belum
	var star := UI.deco(card, UI.D_STAR, Vector2(CARD_SIZE.x - 78.0, 16), Vector2(60, 56))
	star.name = "Star"
	if not done:
		star.modulate = Color(0.55, 0.55, 0.6, 0.75)

	# Nama cerita
	var name_label := UI.label(Data.title(i), 30, UI.C_TEXT)
	name_label.position = Vector2(12, 196)
	name_label.size = Vector2(CARD_SIZE.x - 24.0, 46)
	card.add_child(name_label)

	if not open:
		var veil := UI.panel(Vector2(0, 0), CARD_SIZE, Color(0.93, 0.9, 0.95, 0.74), 36, Color(0, 0, 0, 0), 0, false)
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(veil)
		var lock := LockIcon.new()
		lock.size = Vector2(84, 84)
		lock.position = Vector2((CARD_SIZE.x - 84.0) * 0.5, 40)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veil.add_child(lock)
		var msg := UI.label("Selesaikan cerita %d dulu ya!" % i, 24, UI.C_TEXT)
		msg.position = Vector2(12, 134)
		msg.size = Vector2(CARD_SIZE.x - 24.0, 40)
		veil.add_child(msg)

	UI.pop_in(card, 0.07 * i)
