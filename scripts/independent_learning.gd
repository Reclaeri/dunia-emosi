extends Control
## Halaman 4 - Belajar Mandiri: tiga aktivitas, masing-masing lima level.

const UI = preload("res://scripts/ui_kit.gd")
const LockIcon = preload("res://scripts/lock_icon.gd")

const TITLES := ["Tebak Emosi", "Cocokkan Emosi", "Kenali Situasi"]
const DESCS := ["Lihat wajahnya, tebak perasaannya!", "Tarik garis ke emosi yang cocok!", "Lihat ceritanya, apa perasaannya?"]
const COLORS := [Color("#FFC94A"), Color("#69A9F5"), Color("#B58BEA")]

var stage: Control


func _ready() -> void:
	UI.background(self, UI.BG_MAIN)
	stage = UI.stage(self)
	AudioManager.play_voice("vo_start_game")
	UI.header(stage, "Belajar Mandiri", _go_menu)
	UI.star_counter(stage, Vector2(1100, 26))
	var sub := UI.pill("Selesaikan level satu per satu dan kumpulkan bintang!", Vector2(250, 104), Vector2(780, 50), UI.C_CREAM, 26)
	stage.add_child(sub)
	for a in range(3):
		_build_column(a)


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
	else:
		t.texture = UI.tex(UI.EMOTIONS[0]["before"])
	t.position = Vector2(0, 0)
	t.size = parent.size
	parent.add_child(t)


func _build_column(a: int) -> void:
	var x := 46.0 + a * 404.0
	var unlocked: bool = SaveManager.is_activity_unlocked(a)
	var color: Color = COLORS[a]
	var col := UI.panel(Vector2(x, 172), Vector2(380, 490), UI.C_CREAM, 40, color, 5)
	stage.add_child(col)
	var title := UI.label("%d. %s" % [a + 1, TITLES[a]], 34, UI.C_TEXT)
	title.position = Vector2(10, 12)
	title.size = Vector2(360, 52)
	col.add_child(title)
	var thumb := Panel.new()
	thumb.position = Vector2(20, 72)
	thumb.size = Vector2(340, 170)
	thumb.clip_contents = true
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	thumb.add_theme_stylebox_override("panel", UI.box(color.lightened(0.5), 28, color, 4, -1, false))
	col.add_child(thumb)
	_thumbnail(a, thumb)
	var desc := UI.label(DESCS[a], 22, UI.C_TEXT)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.position = Vector2(20, 252)
	desc.size = Vector2(340, 64)
	col.add_child(desc)
	for l in range(SaveManager.LEVELS):
		_add_level_button(col, a, l, color)
	var done: int = SaveManager.done_count(a)
	var progress := UI.label("%d dari 5 level selesai" % done, 24, UI.C_TEXT)
	progress.position = Vector2(20, 428)
	progress.size = Vector2(340, 40)
	col.add_child(progress)
	if not unlocked:
		var veil := UI.panel(Vector2(0, 0), Vector2(380, 490), Color(0.93, 0.9, 0.95, 0.72), 40, Color(0, 0, 0, 0), 0, false)
		veil.mouse_filter = Control.MOUSE_FILTER_STOP
		col.add_child(veil)
		var lock := LockIcon.new()
		lock.size = Vector2(110, 110)
		lock.position = Vector2(135, 150)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veil.add_child(lock)
		var msg := UI.label("Selesaikan aktivitas %d dulu ya!" % a, 26, UI.C_TEXT)
		msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		msg.position = Vector2(30, 275)
		msg.size = Vector2(320, 80)
		veil.add_child(msg)
	UI.pop_in(col, 0.1 * a)


func _add_level_button(col: Control, a: int, l: int, color: Color) -> void:
	var done: bool = SaveManager.is_level_done(a, l)
	var open: bool = SaveManager.is_level_unlocked(a, l)
	var base := Color("#C9C2D0")
	if done:
		base = UI.C_GREEN
	elif open:
		base = color
	var b := UI.button("" if not open else str(l + 1), base, Vector2(58, 58), null, 30, UI.C_TEXT, false, true)
	b.position = Vector2(20 + l * 70, 336)
	b.disabled = not open
	if not open:
		var lock := LockIcon.new()
		lock.size = Vector2(34, 34)
		lock.position = Vector2(12, 12)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lock)
	if done:
		var star := UI.deco(b, UI.D_STAR_S, Vector2(36, -12), Vector2(28, 26))
		star.name = "DoneStar"
	var activity := a
	var level := l
	b.pressed.connect(func() -> void:
		GameManager.start_level(activity, level))
	col.add_child(b)
