extends Control
## Halaman Belajar Mandiri - "Peta Bintang": lima dunia ajaib berbentuk bola cahaya yang
## melayang di sepanjang jalan bintang. Semua dunia selalu terbuka. Satu tombol "Main" besar
## memulai level berikutnya yang belum selesai; menekan bola membuka dunia pilihan anak;
## lima permata kecil di bawahnya adalah level 1-5.

const UI = preload("res://scripts/ui_kit.gd")
const LockIcon = preload("res://scripts/lock_icon.gd")
const StoryData = preload("res://scripts/apa_yang_harus_aku_lakukan/story_data.gd")

const TITLES := ["Tebak Emosi", "Cocokkan Emosi", "Kenali Situasi", "Apa yang Harus Aku Lakukan?", "Urutkan Ceritanya"]
const COLORS := [Color("#FFC94A"), Color("#69A9F5"), Color("#B58BEA"), Color("#FF9991"), Color("#91D65B")]
const SEQ_THUMB := "res://assets/apa_yang_harus_aku_lakukan/thumbnails/thumb_seq.png"

# Potongan kecil dari "paket dekorasi.png" untuk suasana fantasi.
const D_BUTTERFLY := [Rect2(30, 540, 165, 105), Rect2(220, 540, 155, 105), Rect2(400, 540, 180, 105), Rect2(605, 545, 140, 100)]
const D_SHOOTING := Rect2(765, 325, 250, 115)

const COLS := 5
const CENTERS := [Vector2(140, 300), Vector2(390, 440), Vector2(640, 300), Vector2(890, 440), Vector2(1140, 300)]
const GROUP_SIZE := Vector2(250, 316)
const ORB := 176.0
const ORB_CENTER := Vector2(125, 113)
const GEM := 36.0
const GEM_STEP := 44.0

const CIRCLE_SHADER := "shader_type canvas_item;\nvoid fragment() {\n\tfloat d = length(UV - vec2(0.5));\n\tCOLOR = texture(TEXTURE, UV);\n\tCOLOR.a *= 1.0 - smoothstep(0.485, 0.5, d);\n}\n"

var stage: Control
var reset_layer: Control
var focus_activity := -1   # aktivitas yang disarankan dimainkan berikutnya
var circle_material: ShaderMaterial


func _ready() -> void:
	UI.background(self, UI.BG_MAIN)
	_build_tint()
	stage = UI.stage(self)
	circle_material = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = CIRCLE_SHADER
	circle_material.shader = sh
	AudioManager.play_voice_once("vo_start_game")   # sapaan hanya sekali per sesi, tidak diulang tiap halaman dibuka
	_build_sky()
	UI.header(stage, "Belajar Mandiri", _go_menu)
	UI.star_counter(stage, Vector2(1100, 26))
	stage.add_child(UI.pill("Tekan Main, lalu kumpulkan semua bintangnya!", Vector2(250, 104), Vector2(780, 50), UI.C_CREAM, 26))
	focus_activity = _next_activity()
	_build_trail()
	for a in range(COLS):
		_build_world(a)
	_build_play_button()
	_build_reset_button()


func _go_menu() -> void:
	GameManager.go("main_menu")


# ------------------------------------------------------------------ suasana fantasi

## Lapisan warna senja agar ruangan terasa seperti negeri ajaib.
func _build_tint() -> void:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(0.36, 0.25, 0.7, 0.5), Color(0.55, 0.4, 0.85, 0.12), Color(1.0, 0.6, 0.8, 0.22)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	var tint := TextureRect.new()
	tint.texture = gt
	tint.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tint.stretch_mode = TextureRect.STRETCH_SCALE
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(tint)


func _build_sky() -> void:
	# Awan melayang pelan
	var clouds := [[UI.D_CLOUD1, Vector2(210, 120), 150.0, 70.0, 0.0], [UI.D_CLOUD3, Vector2(230, 130), 640.0, 95.0, 0.4], [UI.D_CLOUD2, Vector2(180, 108), 960.0, 80.0, 0.75]]
	for c in clouds:
		var cloud := UI.deco(stage, c[0], Vector2(1320, 96.0 + float(c[4]) * 60.0), c[1])
		cloud.modulate.a = 0.85
		_drift(cloud, 1320.0, -300.0, float(c[3]), float(c[4]))
	# Bintang dan kilau berkelap-kelip
	var sparks := [
		[UI.D_SPARK, Vector2(60, 190), 34.0], [UI.D_STAR_S, Vector2(330, 205), 26.0], [UI.D_SPARK, Vector2(520, 180), 30.0],
		[UI.D_STAR_PINK, Vector2(760, 200), 28.0], [UI.D_SPARK, Vector2(980, 185), 34.0], [UI.D_STAR_BLUE, Vector2(1210, 215), 30.0],
		[UI.D_STAR_S, Vector2(80, 520), 28.0], [UI.D_SPARK, Vector2(265, 610), 30.0], [UI.D_STAR_PINK, Vector2(515, 660), 26.0],
		[UI.D_SPARK, Vector2(770, 640), 32.0], [UI.D_STAR_BLUE, Vector2(1010, 655), 28.0], [UI.D_STAR_S, Vector2(1195, 560), 30.0],
		[UI.D_SPARK, Vector2(640, 585), 24.0], [UI.D_STAR_PINK, Vector2(395, 335), 22.0], [UI.D_SPARK, Vector2(890, 335), 22.0],
	]
	for i in range(sparks.size()):
		var sp: Array = sparks[i]
		var px: float = sp[2]
		var star := UI.deco(stage, sp[0], sp[1], Vector2(px, px))
		var tw := star.create_tween().set_loops()
		tw.tween_interval(0.25 * float(i % 6))
		tw.tween_property(star, "modulate:a", 0.25, 0.9).set_trans(Tween.TRANS_SINE)
		tw.tween_property(star, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	# Dua kupu-kupu terbang berputar
	_flutter(D_BUTTERFLY[0], Vector2(80, 420), Vector2(210, 380), 4.0)
	_flutter(D_BUTTERFLY[2], Vector2(1170, 640), Vector2(1020, 585), 5.0)
	# Bintang jatuh sesekali
	var shoot := UI.deco(stage, D_SHOOTING, Vector2(1320, 110), Vector2(170, 78))
	shoot.modulate.a = 0.0
	var st := shoot.create_tween().set_loops()
	st.tween_interval(6.0)
	st.tween_callback(func() -> void:
		shoot.position = Vector2(1320, 120)
		shoot.modulate.a = 1.0)
	st.tween_property(shoot, "position", Vector2(-240, 360), 1.9).set_trans(Tween.TRANS_SINE)
	st.tween_property(shoot, "modulate:a", 0.0, 0.2)


func _drift(node: Control, from_x: float, to_x: float, duration: float, phase: float) -> void:
	var tw := node.create_tween().set_loops()
	tw.tween_property(node, "position:x", to_x, duration).from(from_x)
	tw.pause()
	tw.custom_step(duration * phase)
	tw.play()


func _flutter(rect: Rect2, a: Vector2, b: Vector2, period: float) -> void:
	var fly := UI.deco(stage, rect, a, Vector2(64, 42))
	var tw := fly.create_tween().set_loops()
	tw.tween_property(fly, "position", b, period).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(fly, "position", a, period).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var flap := fly.create_tween().set_loops()
	flap.tween_property(fly, "scale", Vector2(0.75, 1.0), 0.16)
	flap.tween_property(fly, "scale", Vector2(1.0, 1.0), 0.16)


## Jalan bintang berkelok yang menghubungkan kelima dunia.
func _build_trail() -> void:
	for i in range(COLS - 1):
		var p0: Vector2 = CENTERS[i] + Vector2(0, 20)
		var p2: Vector2 = CENTERS[i + 1] + Vector2(0, 20)
		var ctrl := (p0 + p2) * 0.5 + Vector2(0, -80.0 if i % 2 == 0 else 80.0)
		for k in range(1, 6):
			var t := 0.22 + 0.56 * float(k - 1) / 4.0
			var pt := p0.lerp(ctrl, t).lerp(ctrl.lerp(p2, t), t)
			var big := k % 2 == 1
			var px := 30.0 if big else 20.0
			var dot := UI.deco(stage, UI.D_SPARK if big else UI.D_STAR_S, pt - Vector2(px, px) * 0.5, Vector2(px, px))
			dot.modulate.a = 0.9
			var tw := dot.create_tween().set_loops()
			tw.tween_interval(0.15 * float(k + i))
			tw.tween_property(dot, "scale", Vector2(1.25, 1.25), 0.7).set_trans(Tween.TRANS_SINE)
			tw.tween_property(dot, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)


# ------------------------------------------------------------------ dunia (aktivitas)

func _thumb_texture(a: int) -> Texture2D:
	if a == 0:
		return UI.head_crop(3)
	if a == 1:
		return UI.head_crop(2)
	if a == 2:
		return UI.tex(UI.EMOTIONS[0]["before"])
	if a == 3:
		return UI.tex(StoryData.thumbnail(0))
	return UI.tex(SEQ_THUMB)


## Aktivitas pertama yang terbuka tetapi belum selesai semua levelnya (-1 bila semua selesai).
func _next_activity() -> int:
	for a in range(COLS):
		if SaveManager.is_activity_unlocked(a) and SaveManager.done_count(a) < SaveManager.LEVELS:
			return a
	return -1


func _first_open_level(a: int) -> int:
	for l in range(SaveManager.LEVELS):
		if not SaveManager.is_level_done(a, l):
			return l
	return 0


func _build_world(a: int) -> void:
	var unlocked: bool = SaveManager.is_activity_unlocked(a)
	var done: int = SaveManager.done_count(a)
	var color: Color = COLORS[a]
	var is_focus := a == focus_activity
	var center: Vector2 = CENTERS[a]

	var group := Control.new()
	group.name = "World%d" % (a + 1)
	group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	group.position = center - ORB_CENTER
	group.size = GROUP_SIZE
	stage.add_child(group)

	# Cahaya lembut di belakang bola
	var halo_size := ORB + 32.0
	var halo := UI.panel(ORB_CENTER - Vector2(halo_size, halo_size) * 0.5, Vector2(halo_size, halo_size), Color(color.lightened(0.4), 0.4), int(halo_size * 0.5), Color(color, 0.7), 4, false)
	halo.pivot_offset = Vector2(halo_size, halo_size) * 0.5
	group.add_child(halo)
	var pulse := halo.create_tween().set_loops()
	pulse.tween_interval(0.2 * float(a))
	pulse.tween_property(halo, "scale", Vector2(1.09, 1.09) if is_focus else Vector2(1.04, 1.04), 1.3).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(halo, "scale", Vector2.ONE, 1.3).set_trans(Tween.TRANS_SINE)

	# Bola utama (tombol bulat) berisi gambar aktivitas
	var orb := Button.new()
	orb.name = "Orb"
	orb.position = ORB_CENTER - Vector2(ORB, ORB) * 0.5
	orb.size = Vector2(ORB, ORB)
	orb.custom_minimum_size = Vector2(ORB, ORB)
	orb.pivot_offset = Vector2(ORB, ORB) * 0.5
	orb.focus_mode = Control.FOCUS_NONE
	orb.disabled = not unlocked
	orb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var radius := int(ORB * 0.5)
	orb.add_theme_stylebox_override("normal", UI.box(UI.C_CREAM, radius, color, 8))
	orb.add_theme_stylebox_override("hover", UI.box(UI.C_CREAM.lightened(0.5), radius, color.lightened(0.15), 9))
	orb.add_theme_stylebox_override("pressed", UI.box(UI.C_CREAM.darkened(0.05), radius, color, 8))
	orb.add_theme_stylebox_override("disabled", UI.box(UI.C_CREAM, radius, color, 8))
	orb.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	UI._wire_button(orb)
	var activity := a
	orb.pressed.connect(func() -> void:
		GameManager.start_level(activity, _first_open_level(activity)))
	group.add_child(orb)
	var pic := UI.picture(_thumb_texture(a), Vector2(ORB - 20.0, ORB - 20.0), true)
	pic.position = Vector2(10, 10)
	pic.material = circle_material
	orb.add_child(pic)

	# Nomor dunia
	group.add_child(UI.pill(str(a + 1), Vector2(26, 14), Vector2(46, 46), color, 28))
	if done >= SaveManager.LEVELS:
		var star := UI.deco(group, UI.D_STAR, Vector2(GROUP_SIZE.x - 92.0, 6), Vector2(56, 52))
		star.name = "AllDoneStar"
	elif is_focus:
		group.add_child(UI.pill("Ayo main!", Vector2(50, -26), Vector2(150, 36), UI.C_GREEN, 22, Color.WHITE))

	# Papan nama
	var name_panel := UI.panel(Vector2(9, 210), Vector2(232, 60), UI.C_CREAM, 26, color, 4)
	group.add_child(name_panel)
	var title := UI.label(String(TITLES[a]), 21, UI.C_TEXT)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.position = Vector2(8, 2)
	title.size = Vector2(216, 56)
	name_panel.add_child(title)

	# Lima permata level
	for l in range(SaveManager.LEVELS):
		_add_gem(group, a, l, color)

	UI.pop_in(group, 0.09 * a)
	UI.float_loop(group, 9.0 if is_focus else 5.0, 3.0 + 0.35 * float(a))


func _add_gem(group: Control, a: int, l: int, color: Color) -> void:
	var done: bool = SaveManager.is_level_done(a, l)
	var open: bool = SaveManager.is_level_unlocked(a, l)
	var base := Color("#C9C2D0")
	if done:
		base = UI.C_GREEN
	elif open:
		base = color
	var b := UI.button("" if not open else str(l + 1), base, Vector2(GEM, GEM), null, 22, UI.C_TEXT, false, true)
	b.position = Vector2(19.0 + l * GEM_STEP, 280)
	b.disabled = not open
	if not open:
		var lock := LockIcon.new()
		lock.size = Vector2(24, 24)
		lock.position = Vector2(6, 6)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lock)
	if done:
		var star := UI.deco(b, UI.D_STAR_S, Vector2(22, -12), Vector2(22, 20))
		star.name = "DoneStar"
	var activity := a
	var level := l
	b.pressed.connect(func() -> void:
		GameManager.start_level(activity, level))
	group.add_child(b)


# ------------------------------------------------------------------ tombol Main

## Satu tombol besar: langsung ke level berikutnya yang belum selesai.
func _build_play_button() -> void:
	var b := UI.button("Main", UI.C_GREEN, Vector2(250, 88), UI.icon(UI.I_PLAY), 46, Color.WHITE)
	b.name = "ButtonPlay"
	b.position = Vector2(515, 624)
	b.pressed.connect(_on_play)
	stage.add_child(b)
	UI.pop_in(b, 0.5)
	UI.float_loop_delayed(b, 5.0, 1.2, 0.8)


func _on_play() -> void:
	if focus_activity < 0:
		# Semua dunia sudah selesai: ulangi dari dunia pertama.
		GameManager.start_level(0, 0)
		return
	GameManager.start_level(focus_activity, _first_open_level(focus_activity))


# ------------------------------------------------------------------ Reset progres
## Reset dipakai orang tua, bukan anak: tombolnya kecil dan memudar, dan konfirmasinya harus
## DITAHAN selama HOLD_SECONDS, jadi sentuhan sekilas tidak bisa menghapus progres.

const HOLD_SECONDS := 2.0
var hold_tween: Tween


func _build_reset_button() -> void:
	var b := UI.button("Reset", Color("#C9B6D9"), Vector2(130, 44), null, 20, Color.WHITE)
	b.name = "ButtonReset"
	b.position = Vector2(1120, 104)
	b.modulate.a = 0.7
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
	var card := UI.panel(Vector2(340, 170), Vector2(600, 380), UI.C_CREAM, 44, UI.C_PINK, 6)
	s.add_child(card)
	var title := UI.label("Ulangi dari awal?", 48, UI.C_TEXT)
	title.position = Vector2(0, 30)
	title.size = Vector2(600, 70)
	card.add_child(title)
	var sub := UI.label("Untuk orang tua: semua level dan bintang akan kembali ke 0. Tahan tombol merah selama 2 detik untuk mengulang.", 24, UI.C_TEXT)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.position = Vector2(40, 104)
	sub.size = Vector2(520, 110)
	card.add_child(sub)
	var stay := UI.button("Tidak", UI.C_GREEN, Vector2(240, 84), null, 38, Color.WHITE)
	stay.position = Vector2(50, 262)
	stay.pressed.connect(_close_reset_dialog)
	card.add_child(stay)
	# tombol tahan-untuk-reset dengan isi yang terisi pelan-pelan
	var ok := UI.button("Tahan: Reset", Color("#F25C54"), Vector2(240, 84), null, 30, Color.WHITE)
	ok.position = Vector2(310, 262)
	var fill := ColorRect.new()
	fill.color = Color(1, 1, 1, 0.38)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.position = Vector2(0, 0)
	fill.size = Vector2(0, 84)
	ok.add_child(fill)
	ok.button_down.connect(func() -> void:
		_start_hold(fill))
	ok.button_up.connect(func() -> void:
		_cancel_hold(fill))
	card.add_child(ok)
	UI.pop_in(card, 0.0)


func _start_hold(fill: ColorRect) -> void:
	_cancel_hold(fill)
	hold_tween = create_tween()
	hold_tween.tween_property(fill, "size:x", 240.0, HOLD_SECONDS)
	hold_tween.tween_callback(_confirm_reset)


func _cancel_hold(fill: ColorRect) -> void:
	if hold_tween != null and hold_tween.is_valid():
		hold_tween.kill()
	if is_instance_valid(fill):
		fill.size.x = 0.0


func _close_reset_dialog() -> void:
	if hold_tween != null and hold_tween.is_valid():
		hold_tween.kill()
	if reset_layer != null:
		reset_layer.queue_free()
		reset_layer = null


func _confirm_reset() -> void:
	SaveManager.reset_progress()
	GameManager.reshuffle()
	_close_reset_dialog()
	GameManager.go("independent_learning")
