extends Control
## Halaman 4 - Belajar Mandiri: empat aktivitas, masing-masing lima level.
## Aktivitas ke-4 "Apa yang Harus Aku Lakukan?" membuka halaman pemilihan cerita.

const UI = preload("res://scripts/ui_kit.gd")
const LockIcon = preload("res://scripts/lock_icon.gd")
const StoryData = preload("res://scripts/apa_yang_harus_aku_lakukan/story_data.gd")

const TITLES := ["Tebak Emosi", "Cocokkan Emosi", "Kenali Situasi", "Apa yang Harus Aku Lakukan?"]
const DESCS := [
	"Lihat wajahnya, tebak perasaannya!",
	"Tarik garis ke emosi yang cocok!",
	"Lihat ceritanya, apa perasaannya?",
	"Bantu teman memilih tindakan yang baik!",
]
const COLORS := [Color("#FFC94A"), Color("#69A9F5"), Color("#B58BEA"), Color("#FF9991")]
const STORY_ACTIVITY := 3

const COLS := 4
const COL_W := 292.0
const COL_GAP := 20.0
const BTN := 44.0
const BTN_GAP := 54.0

var stage: Control
var reset_layer: Control


func _ready() -> void:
	UI.background(self, UI.BG_MAIN)
	stage = UI.stage(self)
	AudioManager.play_voice("vo_start_game")
	UI.header(stage, "Belajar Mandiri", _go_menu)
	UI.star_counter(stage, Vector2(1100, 26))
	var sub := UI.pill("Selesaikan level satu per satu dan kumpulkan bintang!", Vector2(250, 104), Vector2(780, 50), UI.C_CREAM, 26)
	stage.add_child(sub)
	for a in range(COLS):
		_build_column(a)
	_build_reset_button()


func _go_menu() -> void:
	GameManager.go("main_menu")


func _thumbnail(a: int, parent: Control) -> void:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if a == 0:
		t.texture = UI.head_crop(3)
	elif a == 1:
		t.texture = UI.head_crop(2)
	elif a == 2:
		t.texture = UI.tex(UI.EMOTIONS[0]["before"])
	else:
		t.texture = UI.tex(StoryData.thumbnail(0))
	t.position = Vector2(0, 0)
	t.size = parent.size
	parent.add_child(t)


func _build_column(a: int) -> void:
	var total_w := COLS * COL_W + (COLS - 1) * COL_GAP
	var x := (1280.0 - total_w) * 0.5 + a * (COL_W + COL_GAP)
	var unlocked: bool = SaveManager.is_activity_unlocked(a)
	var color: Color = COLORS[a]
	var col := UI.panel(Vector2(x, 172), Vector2(COL_W, 490), UI.C_CREAM, 40, color, 5)
	stage.add_child(col)
	var title := UI.label("%d. %s" % [a + 1, TITLES[a]], 26, UI.C_TEXT)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.position = Vector2(8, 10)
	title.size = Vector2(COL_W - 16.0, 64)
	col.add_child(title)
	var thumb := Panel.new()
	thumb.position = Vector2(16, 78)
	thumb.size = Vector2(COL_W - 32.0, 200)
	thumb.clip_contents = true
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	thumb.add_theme_stylebox_override("panel", UI.box(color.lightened(0.5), 28, color, 4, -1, false))
	col.add_child(thumb)
	_thumbnail(a, thumb)
	if a == STORY_ACTIVITY:
		_add_story_entry(col, thumb, unlocked)
	var desc := UI.label(DESCS[a], 20, UI.C_TEXT)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.position = Vector2(16, 288)
	desc.size = Vector2(COL_W - 32.0, 62)
	col.add_child(desc)
	for l in range(SaveManager.LEVELS):
		_add_level_button(col, a, l, color)
	var done: int = SaveManager.done_count(a)
	var unit := "cerita" if a == STORY_ACTIVITY else "level"
	var progress := UI.label("%d dari 5 %s selesai" % [done, unit], 22, UI.C_TEXT)
	progress.position = Vector2(8, 424)
	progress.size = Vector2(COL_W - 16.0, 40)
	col.add_child(progress)
	if not unlocked:
		var veil := UI.panel(Vector2(0, 0), Vector2(COL_W, 490), Color(0.93, 0.9, 0.95, 0.72), 40, Color(0, 0, 0, 0), 0, false)
		veil.mouse_filter = Control.MOUSE_FILTER_STOP
		col.add_child(veil)
		var lock := LockIcon.new()
		lock.size = Vector2(110, 110)
		lock.position = Vector2((COL_W - 110.0) * 0.5, 150)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veil.add_child(lock)
		var msg := UI.label("Selesaikan aktivitas %d dulu ya!" % a, 26, UI.C_TEXT)
		msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		msg.position = Vector2(20, 275)
		msg.size = Vector2(COL_W - 40.0, 80)
		veil.add_child(msg)
	UI.pop_in(col, 0.1 * a)


## Aktivitas ke-4: menekan gambar langsung memulai cerita pertama yang belum selesai.
func _add_story_entry(col: Control, thumb: Control, unlocked: bool) -> void:
	if not unlocked:
		return
	var tap := Button.new()
	tap.position = thumb.position
	tap.size = thumb.size
	tap.focus_mode = Control.FOCUS_NONE
	tap.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		tap.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	tap.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameManager.start_level(STORY_ACTIVITY, _first_open_level(STORY_ACTIVITY)))
	col.add_child(tap)


func _first_open_level(a: int) -> int:
	for l in range(SaveManager.LEVELS):
		if not SaveManager.is_level_done(a, l):
			return l
	return 0


func _add_level_button(col: Control, a: int, l: int, color: Color) -> void:
	var done: bool = SaveManager.is_level_done(a, l)
	var open: bool = SaveManager.is_level_unlocked(a, l)
	var base := Color("#C9C2D0")
	if done:
		base = UI.C_GREEN
	elif open:
		base = color
	var b := UI.button("" if not open else str(l + 1), base, Vector2(BTN, BTN), null, 26, UI.C_TEXT, false, true)
	b.position = Vector2(16 + l * BTN_GAP, 364)
	b.disabled = not open
	if not open:
		var lock := LockIcon.new()
		lock.size = Vector2(28, 28)
		lock.position = Vector2(8, 8)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lock)
	if done:
		var star := UI.deco(b, UI.D_STAR_S, Vector2(26, -12), Vector2(24, 22))
		star.name = "DoneStar"
	var activity := a
	var level := l
	b.pressed.connect(func() -> void:
		GameManager.start_level(activity, level))
	col.add_child(b)


# ------------------------------------------------------------------ Reset progres

func _build_reset_button() -> void:
	var b := UI.button("Reset", UI.C_PINK, Vector2(150, 50), UI.icon(UI.I_REFRESH), 24, Color.WHITE)
	b.name = "ButtonReset"
	b.position = Vector2(1100, 102)
	b.pressed.connect(_open_reset_dialog)
	stage.add_child(b)


func _open_reset_dialog() -> void:
	if reset_layer != null:
		return
	reset_layer = Control.new()
	reset_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	reset_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(reset_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.15, 0.08, 0.25, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	reset_layer.add_child(dim)
	var s := UI.stage(reset_layer)
	var card := UI.panel(Vector2(340, 190), Vector2(600, 340), UI.C_CREAM, 44, UI.C_PINK, 6)
	s.add_child(card)
	var title := UI.label("Ulangi dari awal?", 48, UI.C_TEXT)
	title.position = Vector2(0, 36)
	title.size = Vector2(600, 70)
	card.add_child(title)
	var sub := UI.label("Semua level dan bintang di Belajar Mandiri akan kembali ke 0.", 28, UI.C_TEXT)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.position = Vector2(40, 120)
	sub.size = Vector2(520, 90)
	card.add_child(sub)
	var stay := UI.button("Tidak", UI.C_GREEN, Vector2(240, 84), null, 38, Color.WHITE)
	stay.position = Vector2(50, 222)
	stay.pressed.connect(_close_reset_dialog)
	card.add_child(stay)
	var ok := UI.button("Ya, Reset", Color("#F25C54"), Vector2(240, 84), null, 38, Color.WHITE)
	ok.position = Vector2(310, 222)
	ok.pressed.connect(_confirm_reset)
	card.add_child(ok)
	UI.pop_in(card, 0.0)


func _close_reset_dialog() -> void:
	if reset_layer != null:
		reset_layer.queue_free()
		reset_layer = null


func _confirm_reset() -> void:
	SaveManager.reset_progress()
	_close_reset_dialog()
	GameManager.go("independent_learning")
