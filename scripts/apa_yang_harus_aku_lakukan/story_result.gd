extends Control
## Halaman apresiasi setelah kelima cerita "Apa yang Harus Aku Lakukan?" selesai.

const UI = preload("res://scripts/ui_kit.gd")
const Data = preload("res://scripts/apa_yang_harus_aku_lakukan/story_data.gd")

const THUMB_SIZE := Vector2(180, 100)

var stage: Control
var _busy := false


func _ready() -> void:
	UI.background(self, UI.BG_END)
	stage = UI.stage(self)
	var card := UI.panel(Vector2(90, 56), Vector2(1100, 610), Color(1, 0.96, 0.9, 0.9), 60, UI.C_YELLOW, 5)
	stage.add_child(card)
	_build_ribbon()
	_build_message()
	_build_story_row()
	_build_total()
	_build_buttons()
	UI.confetti(stage, 60)
	AudioManager.play_voice("vo_all_complete")


func _build_ribbon() -> void:
	var ribbon := UI.pill("Hebat!", Vector2(360, 76), Vector2(560, 104), Color("#55B947"), 72, Color.WHITE)
	ribbon.pivot_offset = ribbon.size * 0.5
	ribbon.rotation_degrees = -2.0
	UI.outline(ribbon.get_meta("label") as Label, Color("#2B7524"), 10)
	stage.add_child(ribbon)
	UI.pop_in(ribbon, 0.05)


func _build_message() -> void:
	var msg := UI.label(Data.ALL_DONE_TEXT, 32, UI.C_TEXT)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.position = Vector2(150, 192)
	msg.size = Vector2(980, 92)
	stage.add_child(msg)


## Lima cerita yang sudah diselesaikan, masing-masing dengan thumbnail, nama, dan bintang.
func _build_story_row() -> void:
	var gap := 20.0
	var total_w := Data.COUNT * THUMB_SIZE.x + (Data.COUNT - 1) * gap
	var x0 := (1280.0 - total_w) * 0.5
	for i in range(Data.COUNT):
		var color: Color = Data.color(i)
		var x := x0 + i * (THUMB_SIZE.x + gap)
		var frame := Panel.new()
		frame.position = Vector2(x, 298)
		frame.size = THUMB_SIZE
		frame.clip_contents = true
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_theme_stylebox_override("panel", UI.box(color.lightened(0.5), 22, color, 4))
		stage.add_child(frame)
		frame.add_child(UI.picture(UI.tex(Data.thumbnail(i)), THUMB_SIZE, true))
		var done: bool = SaveManager.is_level_done(Data.ACTIVITY, i)
		var star := UI.deco(stage, UI.D_STAR_S, Vector2(x + THUMB_SIZE.x - 36.0, 286), Vector2(44, 42))
		if not done:
			star.modulate = Color(0.55, 0.55, 0.6, 0.75)
		var name_label := UI.label(Data.title(i), 20, UI.C_TEXT)
		name_label.position = Vector2(x - 10.0, 404)
		name_label.size = Vector2(THUMB_SIZE.x + 20.0, 32)
		stage.add_child(name_label)
		UI.pop_in(frame, 0.08 * i)


func _build_total() -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.position = Vector2(290, 452)
	row.size = Vector2(700, 60)
	stage.add_child(row)
	var star := TextureRect.new()
	star.texture = UI.decor(UI.D_STAR_S)
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	star.custom_minimum_size = Vector2(48, 48)
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(star)
	var stars_now: int = SaveManager.done_count(Data.ACTIVITY)
	var total := UI.label("Bintang: %d dari %d" % [stars_now, Data.COUNT], 34, UI.C_TEXT)
	total.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(total)


func _build_buttons() -> void:
	# Bila semua aktivitas Belajar Mandiri sudah selesai, ada tombol ke halaman penutup permainan.
	var show_ending: bool = SaveManager.all_completed()
	var defs: Array = [
		{"text": "Main Lagi", "color": UI.C_GREEN, "icon": UI.I_REFRESH, "call": _play_again},
		{"text": "Daftar Cerita", "color": UI.C_BLUE, "icon": UI.I_BACK, "call": _go_selection},
		{"text": "Belajar Mandiri", "color": UI.C_PURPLE, "icon": UI.I_HOME, "call": _go_learning},
	]
	if show_ending:
		defs.append({"text": "Selesai Semua!", "color": UI.C_YELLOW, "icon": UI.I_NEXT, "call": _go_ending})
	var n := defs.size()
	var gap := 14.0
	var avail := 1000.0
	var w := (avail - gap * (n - 1)) / n
	var x0 := (1280.0 - avail) * 0.5
	for i in range(n):
		var d: Dictionary = defs[i]
		var icon_tex: Texture2D = UI.icon(d["icon"]) if n <= 3 else null
		var font_size := 30 if n <= 3 else 25
		var b := UI.button(String(d["text"]), d["color"], Vector2(w, 80), icon_tex, font_size, Color.WHITE)
		b.position = Vector2(x0 + i * (w + gap), 548)
		b.pressed.connect(d["call"])
		stage.add_child(b)
		UI.pop_in(b, 0.5 + 0.08 * i)


func _go_selection() -> void:
	GameManager.go("story_selection")


func _go_learning() -> void:
	GameManager.go("independent_learning")


func _go_ending() -> void:
	GameManager.go("ending")


## Mengulang hanya aktivitas ini; progres aktivitas lain tidak berubah.
func _play_again() -> void:
	if _busy:
		return
	_busy = true
	SaveManager.reset_activity(Data.ACTIVITY)
	await AudioManager.play_voice_and_wait("vo_play_again")
	GameManager.start_level(Data.ACTIVITY, 0)
