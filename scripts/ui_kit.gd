extends RefCounted
## Pustaka kecil untuk membangun UI bergaya kartun: tombol, panel, ikon, animasi.
## Pemakaian: const UI = preload("res://scripts/ui_kit.gd")

const BG_MAIN := "res://assets/background/main menu.png"
const BG_LEARN := "res://assets/background/pembelajaran.png"
const BG_END := "res://assets/background/ending.png"
const ICONS := "res://assets/ui/paket icon ui.png"
const DECOR := "res://assets/ui/paket dekorasi.png"

const C_YELLOW := Color("#FFC94A")
const C_BLUE := Color("#69A9F5")
const C_GREEN := Color("#91D65B")
const C_PINK := Color("#FF9991")
const C_PURPLE := Color("#B58BEA")
const C_CREAM := Color("#FFF5E8")
const C_TEXT := Color("#63371F")

# --- Koordinat ikon di "paket icon ui.png" (1536x1024) ---
const I_SPEAKER := Rect2(22, 225, 312, 238)
const I_MUSIC := Rect2(358, 214, 237, 246)
const I_GEAR := Rect2(643, 209, 276, 272)
const I_HOME := Rect2(945, 203, 275, 260)
const I_BACK := Rect2(1261, 217, 254, 247)
const I_PLAY := Rect2(46, 565, 228, 245)
const I_NEXT := Rect2(326, 566, 276, 241)
const I_CLOSE := Rect2(643, 562, 255, 251)
const I_REFRESH := Rect2(944, 553, 279, 267)

# --- Koordinat dekorasi di "paket dekorasi.png" (1536x1024) ---
const D_STAR := Rect2(30, 322, 125, 112)
const D_STAR_S := Rect2(177, 333, 89, 81)
const D_SPARK := Rect2(426, 333, 77, 95)
const D_STAR_BLUE := Rect2(529, 336, 88, 84)
const D_STAR_PINK := Rect2(648, 346, 76, 76)
const D_HEART := Rect2(32, 436, 134, 100)
const D_HEART_S := Rect2(187, 450, 100, 82)
const D_HEART_PURPLE := Rect2(309, 449, 113, 88)
const D_HEART_BLUE := Rect2(446, 451, 104, 86)
const D_HEART_Y := Rect2(571, 448, 110, 90)
const D_CLOUD1 := Rect2(12, 23, 247, 143)
const D_CLOUD2 := Rect2(282, 34, 194, 116)
const D_CLOUD3 := Rect2(499, 22, 261, 140)
const D_RAINBOW := Rect2(1165, 12, 360, 175)
const D_FLOWER := Rect2(17, 187, 137, 123)
const D_SPARKLE := Rect2(301, 335, 91, 92)
const D_SHOOTING := Rect2(766, 335, 244, 100)
const D_BUTTERFLY_O := Rect2(33, 541, 159, 113)
const D_BUTTERFLY_B := Rect2(224, 551, 139, 103)
const D_BUTTERFLY_P := Rect2(405, 549, 166, 103)
const D_BUTTERFLY_K := Rect2(611, 553, 124, 94)
## Balon: merah, biru, kuning, pink, hijau, ungu.
const D_BALLOONS := [
	Rect2(23, 664, 91, 130), Rect2(149, 659, 85, 133), Rect2(266, 662, 92, 138),
	Rect2(386, 661, 86, 137), Rect2(504, 662, 84, 140), Rect2(598, 664, 86, 136),
]

## Data lima emosi. Karakter Sad & Angry memakai versi "_clean" (checkerboard palsu dihapus).
const EMOTIONS := [
	{
		"id": "senang", "name": "Senang",
		"color": Color("#FFC94A"), "light": Color("#FFEFC2"), "dark": Color("#E09A00"),
		"char": "res://assets/character/Cheerfull.png",
		"desc": "Senang adalah perasaan bahagia ketika kita mendapatkan sesuatu yang menyenangkan.",
		"question": "Menurutmu, anak ini sedang merasa apa?",
		"explain": "Menerima hadiah membuat kita merasa senang!",
		"before": "res://assets/situasi emosi/senang/sebelum.png",
		"after": "res://assets/situasi emosi/senang/sesudah.png",
	},
	{
		"id": "sedih", "name": "Sedih",
		"color": Color("#69A9F5"), "light": Color("#D9EAFF"), "dark": Color("#3F78D4"),
		"char": "res://assets/character/Sad_clean.png",
		"desc": "Sedih adalah perasaan saat kita kehilangan sesuatu atau mengalami hal yang tidak menyenangkan.",
		"question": "Menurutmu, bagaimana perasaan anak ini?",
		"explain": "Kehilangan mainan kesayangan membuat kita merasa sedih.",
		"before": "res://assets/situasi emosi/sedih/sebelum.png",
		"after": "res://assets/situasi emosi/sedih/sesudah.png",
	},
	{
		"id": "marah", "name": "Marah",
		"color": Color("#FF9991"), "light": Color("#FFE0DC"), "dark": Color("#E0524A"),
		"char": "res://assets/character/Angry_clean.png",
		"desc": "Marah adalah perasaan ketika sesuatu membuat kita kesal.",
		"question": "Bagaimana perasaan anak ketika mainannya diambil?",
		"explain": "Mainan diambil teman membuat kita merasa marah.",
		"before": "res://assets/situasi emosi/marah/sebelum.png",
		"after": "res://assets/situasi emosi/marah/sesudah.png",
	},
	{
		"id": "takut", "name": "Takut",
		"color": Color("#B58BEA"), "light": Color("#EADDFB"), "dark": Color("#8A5BD0"),
		"char": "res://assets/character/Scared.png",
		"desc": "Takut adalah perasaan ketika kita merasa khawatir terhadap sesuatu.",
		"question": "Bagaimana perasaan anak ketika mendengar suara petir yang keras?",
		"explain": "Suara petir yang keras membuat kita merasa takut.",
		"before": "res://assets/situasi emosi/takut/sebelum.png",
		"after": "res://assets/situasi emosi/takut/sesudah.png",
	},
	{
		"id": "terkejut", "name": "Terkejut",
		"color": Color("#91D65B"), "light": Color("#E3F6CF"), "dark": Color("#5BAA2A"),
		"char": "res://assets/character/Surprised.png",
		"desc": "Terkejut adalah perasaan ketika terjadi sesuatu yang tidak kita duga.",
		"question": "Bagaimana perasaan anak ketika mendapat kejutan?",
		"explain": "Mendapat kejutan yang tidak diduga membuat kita terkejut.",
		"before": "res://assets/situasi emosi/terkejut/sebelum.png",
		"after": "res://assets/situasi emosi/terkejut/sesudah.png",
	},
]

static var _font: Font
static var _drop_tex: ImageTexture


# ---------------------------------------------------------------- tekstur

static func tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	push_warning("Tekstur tidak ditemukan: %s" % path)
	return null


static func atlas(path: String, rect: Rect2) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = tex(path)
	a.region = rect
	return a


static func icon(rect: Rect2) -> AtlasTexture:
	return atlas(ICONS, rect)


static func decor(rect: Rect2) -> AtlasTexture:
	return atlas(DECOR, rect)


static func char_tex(index: int) -> Texture2D:
	return tex(EMOTIONS[index]["char"])


## Potongan kepala sampai pinggang (untuk tampilan besar).
static func char_crop(index: int) -> AtlasTexture:
	return atlas(EMOTIONS[index]["char"], Rect2(0, 0, 1024, 1200))


## Potongan kepala saja (untuk thumbnail).
static func head_crop(index: int) -> AtlasTexture:
	return atlas(EMOTIONS[index]["char"], Rect2(110, 0, 820, 780))


static func circle_texture(diameter: int, fill: Color, border: Color) -> ImageTexture:
	var img := Image.create(diameter, diameter, false, Image.FORMAT_RGBA8)
	var c := (diameter - 1) * 0.5
	var r := diameter * 0.5 - 1.0
	for y in range(diameter):
		for x in range(diameter):
			var d := Vector2(x - c, y - c).length()
			if d <= r - 4.0:
				img.set_pixel(x, y, fill)
			elif d <= r:
				img.set_pixel(x, y, border)
			else:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------- font & label

static func font() -> Font:
	if _font == null:
		var sf := SystemFont.new()
		sf.font_names = PackedStringArray(["Fredoka", "Baloo 2", "Nunito", "Arial Rounded MT Bold", "Comic Sans MS", "Verdana"])
		sf.font_weight = 700
		var fallback: Array[Font] = [ThemeDB.fallback_font]
		sf.fallbacks = fallback
		var fv := FontVariation.new()
		fv.base_font = sf
		fv.variation_embolden = 0.35
		_font = fv
	return _font


static func label(text: String, size: int = 28, color: Color = C_TEXT, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func outline(l: Label, color: Color, width: int) -> void:
	l.add_theme_color_override("font_outline_color", color)
	l.add_theme_constant_override("outline_size", width)


# ---------------------------------------------------------------- stage / background

static func background(root: Control, path: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(t)
	return t


## Area kerja 1280x720 yang selalu berada di tengah layar.
static func stage(root: Control) -> Control:
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var s := Control.new()
	s.name = "Stage"
	s.anchor_left = 0.5
	s.anchor_right = 0.5
	s.anchor_top = 0.5
	s.anchor_bottom = 0.5
	s.offset_left = -640.0
	s.offset_right = 640.0
	s.offset_top = -360.0
	s.offset_bottom = 360.0
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var th := Theme.new()
	th.default_font = font()
	th.default_font_size = 28
	s.theme = th
	root.add_child(s)
	return s


# ---------------------------------------------------------------- panel & style

static func box(color: Color, radius: int = 24, border: Color = Color(0, 0, 0, 0), border_w: int = 0, bottom: int = -1, shadow: bool = true) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = color
	b.set_corner_radius_all(radius)
	if border_w > 0:
		b.border_color = border
		b.set_border_width_all(border_w)
		if bottom >= 0:
			b.border_width_bottom = bottom
	if shadow:
		b.shadow_color = Color(0.39, 0.22, 0.12, 0.22)
		b.shadow_size = 7
		b.shadow_offset = Vector2(0, 5)
	return b


static func panel(pos: Vector2, size: Vector2, color: Color = C_CREAM, radius: int = 32, border: Color = Color(0, 0, 0, 0), border_w: int = 0, shadow: bool = true) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", box(color, radius, border, border_w, -1, shadow))
	return p


static func pill(text: String, pos: Vector2, size: Vector2, color: Color = C_YELLOW, font_size: int = 32, text_color: Color = C_TEXT) -> Panel:
	var p := panel(pos, size, color, int(size.y * 0.5), color.darkened(0.22), 3)
	var l := label(text, font_size, text_color)
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p.add_child(l)
	p.set_meta("label", l)
	return p


static func deco(parent: Node, rect: Rect2, pos: Vector2, size: Vector2, rot: float = 0.0) -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture = decor(rect)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.custom_minimum_size = Vector2.ZERO
	t.position = pos
	t.size = size
	t.pivot_offset = size * 0.5
	t.rotation_degrees = rot
	parent.add_child(t)
	return t


# ---------------------------------------------------------------- tombol

static func set_button_color(b: Button, color: Color) -> void:
	var r: int = int(b.get_meta("radius", 28))
	b.add_theme_stylebox_override("normal", box(color, r, color.darkened(0.3), 4, 9))
	b.add_theme_stylebox_override("hover", box(color.lightened(0.14), r, color.darkened(0.2), 4, 9))
	b.add_theme_stylebox_override("pressed", box(color.darkened(0.08), r, color.darkened(0.3), 4, 3))
	if bool(b.get_meta("keep_disabled", false)):
		b.add_theme_stylebox_override("disabled", box(color, r, color.darkened(0.3), 4, 9))
	else:
		b.add_theme_stylebox_override("disabled", box(Color("#D9D2C8"), r, Color("#B5AEA4"), 4, 9))


static func scale_to(node: Control, target: float, duration: float) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	if node.has_meta("scale_tween"):
		var old: Variant = node.get_meta("scale_tween")
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(target, target), duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	node.set_meta("scale_tween", tw)


static func _wire_button(b: BaseButton) -> void:
	b.resized.connect(func() -> void:
		b.pivot_offset = b.size * 0.5)
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			scale_to(b, 1.05, 0.12))
	b.mouse_exited.connect(func() -> void:
		scale_to(b, 1.0, 0.12))
	b.button_down.connect(func() -> void:
		scale_to(b, 0.93, 0.07))
	b.button_up.connect(func() -> void:
		scale_to(b, 1.05 if b.is_hovered() else 1.0, 0.14))
	b.pressed.connect(func() -> void:
		AudioManager.play_sfx("click"))


## Tombol kartun besar dengan state normal / hover / pressed / disabled.
static func button(caption: String, color: Color, size: Vector2, icon_tex: Texture2D = null, font_size: int = 30, text_color: Color = C_TEXT, vertical: bool = false, keep_disabled: bool = false) -> Button:
	var b := Button.new()
	b.custom_minimum_size = size
	b.size = size
	b.pivot_offset = size * 0.5
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.set_meta("radius", mini(34, int(minf(size.x, size.y) * 0.42)))
	b.set_meta("keep_disabled", keep_disabled)
	set_button_color(b, color)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var row: BoxContainer
	if vertical:
		row = VBoxContainer.new()
	else:
		row = HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 4 if vertical else 14)
	b.add_child(row)
	if icon_tex != null:
		var ic := TextureRect.new()
		var d := size.y * (0.42 if vertical else 0.62)
		ic.custom_minimum_size = Vector2(d, d)
		ic.texture = icon_tex
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		row.add_child(ic)
		b.set_meta("icon_rect", ic)
	if caption != "":
		var lb := label(caption, font_size, text_color)
		if text_color.get_luminance() > 0.8:
			outline(lb, color.darkened(0.45), 6)
		row.add_child(lb)
		b.set_meta("label", lb)
	_wire_button(b)
	return b


## Tombol dari gambar PNG transparan, dengan efek hover / tekan / suara klik yang sama.
static func image_button(texture: Texture2D, size: Vector2) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = texture
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = size
	b.size = size
	b.pivot_offset = size * 0.5
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_wire_button(b)
	return b


## Gambar biasa yang tidak menangkap klik. covered = true memenuhi area (bagian lebih dipotong).
static func picture(texture: Texture2D, size: Vector2, covered: bool = true) -> TextureRect:
	var r := TextureRect.new()
	r.texture = texture
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if covered:
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	else:
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.position = Vector2.ZERO
	r.size = size
	return r


## Tombol bulat dengan satu ikon (Home, Back, Audio, ...).
const EMOTION_NAME_VOICES := ["vo_happy_name", "vo_sad_name", "vo_angry_name", "vo_scared_name", "vo_surprised_name"]


## Tombol speaker kecil: mengucapkan nama satu emosi (Senang, Sedih, ...) tanpa memilih jawaban.
static func emotion_speaker(parent: Control, emotion: int, pos: Vector2, diameter: float) -> Button:
	var sp := round_button(icon(I_SPEAKER), C_BLUE, diameter)
	sp.position = pos
	sp.pressed.connect(func() -> void:
		AudioManager.play_voice(EMOTION_NAME_VOICES[emotion]))
	parent.add_child(sp)
	return sp


static func round_button(icon_tex: Texture2D, color: Color, diameter: float = 76.0) -> Button:
	var b := Button.new()
	var s := Vector2(diameter, diameter)
	b.custom_minimum_size = s
	b.size = s
	b.pivot_offset = s * 0.5
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.set_meta("radius", int(diameter * 0.5))
	b.set_meta("keep_disabled", true)
	set_button_color(b, color)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var ic := TextureRect.new()
	ic.texture = icon_tex
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.position = Vector2(diameter * 0.19, diameter * 0.15)
	ic.size = Vector2(diameter * 0.62, diameter * 0.62)
	b.add_child(ic)
	b.set_meta("icon_rect", ic)
	_wire_button(b)
	return b


static func star_counter(parent: Node, pos: Vector2) -> Label:
	var p := panel(pos, Vector2(150, 60), C_CREAM, 30, C_YELLOW, 3)
	parent.add_child(p)
	var star := deco(p, D_STAR_S, Vector2(10, 8), Vector2(46, 44))
	star.name = "Star"
	var l := label(str(SaveManager.total_stars), 32, C_TEXT)
	l.position = Vector2(62, 0)
	l.size = Vector2(76, 60)
	p.add_child(l)
	return l


## Baris lima bintang: satu bintang menyala untuk setiap level yang sudah selesai pada aktivitas ini.
static func level_stars(parent: Node, activity: int, pos: Vector2) -> Array:
	var p := panel(pos, Vector2(340, 70), C_CREAM, 35, C_YELLOW, 3)
	parent.add_child(p)
	var icons: Array = []
	for k in range(5):
		icons.append(deco(p, D_STAR_S, Vector2(16 + k * 62, 10), Vector2(50, 50)))
	refresh_level_stars(icons, activity, -1)
	return icons


## Menyalakan bintang level yang selesai. pop_level >= 0: bintang level itu dianimasikan.
static func refresh_level_stars(icons: Array, activity: int, pop_level: int) -> void:
	for k in range(icons.size()):
		var s := icons[k] as TextureRect
		var done: bool = SaveManager.is_level_done(activity, k)
		s.modulate = Color.WHITE if done else Color(0.55, 0.55, 0.6, 0.7)
		if done and k == pop_level:
			s.scale = Vector2(1.7, 1.7)
			var tw := s.create_tween()
			tw.tween_property(s, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Header standar: tombol kembali/home di kiri atas + judul pill.
static func header(stage_node: Control, title: String, back: Callable, back_icon: Rect2 = I_HOME, back_color: Color = C_PURPLE, centered: bool = false) -> Button:
	var home := round_button(icon(back_icon), back_color, 78.0)
	home.position = Vector2(28, 20)
	home.pressed.connect(back)
	stage_node.add_child(home)
	var w := 440.0
	var x := 640.0 - w * 0.5 if centered else 124.0
	stage_node.add_child(pill(title, Vector2(x, 22), Vector2(w, 70), C_YELLOW, 36))
	return home


# ---------------------------------------------------------------- animasi

static func pop_in(node: Control, delay: float = 0.0) -> void:
	node.pivot_offset = node.size * 0.5
	node.scale = Vector2(0.6, 0.6)
	node.modulate.a = 0.0
	var tw := node.create_tween().set_parallel(true)
	tw.tween_property(node, "scale", Vector2.ONE, 0.38).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "modulate:a", 1.0, 0.2).set_delay(delay)


static func float_loop(node: Control, amplitude: float = 10.0, period: float = 1.8) -> void:
	var y := node.position.y
	var tw := node.create_tween().set_loops()
	tw.tween_property(node, "position:y", y - amplitude, period * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(node, "position:y", y, period * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


static func shake(node: Control) -> void:
	var x := node.position.x
	var tw := node.create_tween()
	tw.tween_property(node, "position:x", x - 12.0, 0.05)
	tw.tween_property(node, "position:x", x + 12.0, 0.08)
	tw.tween_property(node, "position:x", x - 8.0, 0.07)
	tw.tween_property(node, "position:x", x, 0.06)


static func star_burst(parent: Control, center: Vector2, count: int = 12) -> void:
	var kinds := [D_STAR, D_STAR_S, D_STAR_BLUE, D_STAR_PINK, D_SPARK]
	for i in range(count):
		var half := Vector2(26, 26)
		var t := deco(parent, kinds[randi() % kinds.size()], center - half, half * 2.0)
		var angle := TAU * float(i) / float(count) + randf() * 0.3
		var dist := randf_range(120.0, 270.0)
		var target := center - half + Vector2(cos(angle), sin(angle)) * dist
		var final_scale := randf_range(0.8, 1.4)
		t.scale = Vector2(0.2, 0.2)
		var tw := t.create_tween().set_parallel(true)
		tw.tween_property(t, "position", target, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(t, "scale", Vector2(final_scale, final_scale), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(t, "rotation", randf_range(-3.0, 3.0), 0.75)
		tw.tween_property(t, "modulate:a", 0.0, 0.3).set_delay(0.5)
		tw.chain().tween_callback(t.queue_free)


static func confetti(parent: Control, count: int = 70) -> void:
	var colors := [C_YELLOW, C_BLUE, C_GREEN, C_PINK, C_PURPLE]
	for i in range(count):
		var r := ColorRect.new()
		r.color = colors[randi() % colors.size()]
		r.size = Vector2(randf_range(10.0, 18.0), randf_range(14.0, 24.0))
		r.pivot_offset = r.size * 0.5
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.position = Vector2(randf_range(0.0, 1280.0), -40.0)
		r.rotation = randf() * TAU
		parent.add_child(r)
		var dur := randf_range(3.0, 5.5)
		var tw := r.create_tween().set_loops()
		tw.tween_interval(randf() * 2.5)
		tw.tween_property(r, "position:y", 760.0, dur).from(-40.0)
		var spin := r.create_tween().set_loops()
		spin.tween_property(r, "rotation", r.rotation + TAU * 2.0, dur)


# ================================================================ animasi lanjutan
# Dipakai Main Menu, Mengenal Emosi, dan Tirukan Ekspresi.

## Seperti float_loop, tapi mulai setelah jeda (agar beberapa objek tidak bergerak serempak).
static func float_loop_delayed(node: Control, amplitude: float = 10.0, period: float = 1.8, delay: float = 0.0) -> void:
	var t := node.create_tween()
	t.tween_interval(maxf(delay, 0.01))
	t.tween_callback(func() -> void:
		float_loop(node, amplitude, period))


## Terbang masuk dari offset tertentu ke posisi sekarang. Mengembalikan Tween-nya.
static func fly_in(node: Control, from_offset: Vector2, delay: float = 0.0, duration: float = 0.7, trans: Tween.TransitionType = Tween.TRANS_BACK) -> Tween:
	var target := node.position
	node.position = target + from_offset
	var tw := node.create_tween()
	tw.tween_property(node, "position", target, duration).set_delay(delay).set_trans(trans).set_ease(Tween.EASE_OUT)
	return tw


## Goyang cepat (dipakai saat disentuh / hover).
static func wiggle(node: Control, degrees: float = 5.0, base_deg: float = 0.0) -> void:
	if node.has_meta("wiggle_tween"):
		var old: Variant = node.get_meta("wiggle_tween")
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tw := node.create_tween()
	tw.tween_property(node, "rotation_degrees", base_deg - degrees, 0.07)
	tw.tween_property(node, "rotation_degrees", base_deg + degrees, 0.1)
	tw.tween_property(node, "rotation_degrees", base_deg - degrees * 0.5, 0.09)
	tw.tween_property(node, "rotation_degrees", base_deg, 0.09)
	node.set_meta("wiggle_tween", tw)


## Membesar-mengecil pelan seperti bernapas.
static func breathe(node: Control, amount: float = 0.04, period: float = 2.0, delay: float = 0.0) -> void:
	node.pivot_offset = node.size * 0.5
	var start := node.create_tween()
	start.tween_interval(maxf(delay, 0.01))
	start.tween_callback(func() -> void:
		var tw := node.create_tween().set_loops()
		tw.tween_property(node, "scale", Vector2(1.0 + amount, 1.0 + amount), period * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(node, "scale", Vector2.ONE, period * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT))


## Miring ke kiri-kanan pelan di sekitar sudut dasar.
static func sway(node: Control, degrees: float = 2.0, period: float = 3.0, base_deg: float = 0.0) -> void:
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween().set_loops()
	tw.tween_property(node, "rotation_degrees", base_deg + degrees, period * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(node, "rotation_degrees", base_deg - degrees, period * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Berkedip: muncul membesar sambil berputar, lalu mengecil dan hilang. Berulang.
static func twinkle(node: Control, period: float = 1.4, delay: float = 0.0) -> void:
	node.pivot_offset = node.size * 0.5
	node.scale = Vector2.ZERO
	var start := node.create_tween()
	start.tween_interval(maxf(delay, 0.01))
	start.tween_callback(func() -> void:
		var tw := node.create_tween().set_loops()
		tw.tween_property(node, "scale", Vector2.ONE, period * 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(node, "rotation", 0.7, period * 0.35).from(-0.7)
		tw.tween_interval(period * 0.2)
		tw.tween_property(node, "scale", Vector2.ZERO, period * 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.tween_interval(period * 0.3))


## Sebaran kilau yang berkedip bergantian di dalam sebuah area.
static func twinkle_field(parent: Control, specs: Array, count: int, area: Rect2, size_range: Vector2, tint: Color = Color.WHITE) -> Control:
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(layer)
	for i in range(count):
		var spec: Variant = specs[randi() % specs.size()]
		var w := randf_range(size_range.x, size_range.y)
		var p := _particle(layer, spec, w)
		p.position = Vector2(randf_range(area.position.x, maxf(area.position.x, area.end.x - w)), randf_range(area.position.y, maxf(area.position.y, area.end.y - p.size.y)))
		p.modulate = tint
		twinkle(p, randf_range(1.0, 1.9), randf() * 1.6)
	return layer


## Awan yang melayang pelan dari kiri ke kanan tanpa henti.
static func drifting_clouds(parent: Control, count: int = 3, y_min: float = 8.0, y_max: float = 150.0) -> void:
	var kinds := [D_CLOUD1, D_CLOUD2, D_CLOUD3]
	for i in range(count):
		var r: Rect2 = kinds[i % kinds.size()]
		var w := randf_range(150.0, 230.0)
		var h := w * r.size.y / r.size.x
		var y := lerpf(y_min, y_max, float(i) / maxf(1.0, float(count - 1)))
		var c := deco(parent, r, Vector2(randf_range(-100.0, 1300.0), y), Vector2(w, h))
		c.modulate.a = 0.92
		_cloud_run(c, w, randf_range(22.0, 40.0))


static func _cloud_run(c: Control, w: float, speed: float) -> void:
	if not is_instance_valid(c) or not c.is_inside_tree():
		return
	var tw := c.create_tween()
	tw.tween_property(c, "position:x", 1600.0, maxf(0.1, (1600.0 - c.position.x) / speed))
	tw.tween_callback(func() -> void:
		if is_instance_valid(c):
			c.position.x = -w - 320.0
			_cloud_run(c, w, speed))


## Satu partikel. spec berupa Rect2 (potongan paket dekorasi) atau Texture2D (mis. tetesan air).
static func _particle(parent: Control, spec: Variant, w: float) -> TextureRect:
	if spec is Rect2:
		var r: Rect2 = spec
		return deco(parent, r, Vector2.ZERO, Vector2(w, w * r.size.y / r.size.x))
	var t := TextureRect.new()
	t.texture = spec as Texture2D
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size = Vector2(w, w * 1.25)
	t.pivot_offset = t.size * 0.5
	parent.add_child(t)
	return t


## Partikel yang naik (atau jatuh bila falling = true) pelan sambil bergoyang, memudar di kedua ujung.
static func rise_particles(parent: Control, specs: Array, count: int, area: Rect2, size_range: Vector2, dur_range: Vector2, falling: bool = false, tint: Color = Color.WHITE) -> Control:
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(layer)
	for i in range(count):
		var spec: Variant = specs[randi() % specs.size()]
		var w := randf_range(size_range.x, size_range.y)
		var p := _particle(layer, spec, w)
		var h := p.size.y
		var x := randf_range(area.position.x, maxf(area.position.x, area.end.x - w))
		var y_start := area.end.y
		var y_end := area.position.y - h
		if falling:
			y_start = area.position.y - h
			y_end = area.end.y
		p.modulate = Color(tint.r, tint.g, tint.b, 0.0)
		_rise(p, x, y_start, y_end, randf_range(dur_range.x, dur_range.y), randf_range(6.0, 22.0), randf(), tint)
	return layer


static func _rise(p: Control, x: float, y0: float, y1: float, dur: float, sway_px: float, f0: float, tint: Color) -> void:
	if not is_instance_valid(p) or not p.is_inside_tree():
		return
	var tw := p.create_tween()
	var step := func(v: float) -> void:
		_rise_step(v, p, x, y0, y1, sway_px, f0, tint)
	tw.tween_method(step, 0.0, 1.0, maxf(0.1, dur * (1.0 - f0)))
	tw.tween_callback(func() -> void:
		_rise(p, x, y0, y1, dur, sway_px, 0.0, tint))


static func _rise_step(v: float, p: Control, x: float, y0: float, y1: float, sway_px: float, f0: float, tint: Color) -> void:
	if not is_instance_valid(p):
		return
	var q := lerpf(f0, 1.0, v)
	p.position = Vector2(x + sin(q * TAU * 2.0) * sway_px, lerpf(y0, y1, q))
	p.modulate = Color(tint.r, tint.g, tint.b, sin(q * PI) * 0.95)


## Kupu-kupu yang terbang melintasi layar dengan lintasan berkelok-kelok, berulang.
static func butterfly(parent: Control, rect: Rect2, w: float, y_base: float, amp: float, dur: float, delay: float, to_right: bool = true) -> TextureRect:
	var b := deco(parent, rect, Vector2(-300.0, y_base), Vector2(w, w * rect.size.y / rect.size.x))
	var flap := b.create_tween().set_loops()
	flap.tween_property(b, "scale:x", 0.55, 0.12).set_trans(Tween.TRANS_SINE)
	flap.tween_property(b, "scale:x", 1.0, 0.12).set_trans(Tween.TRANS_SINE)
	var start := b.create_tween()
	start.tween_interval(maxf(delay, 0.01))
	start.tween_callback(func() -> void:
		_fly(b, y_base, amp, dur, to_right))
	return b


static func _fly(b: Control, y_base: float, amp: float, dur: float, to_right: bool) -> void:
	if not is_instance_valid(b) or not b.is_inside_tree():
		return
	var tw := b.create_tween()
	var step := func(v: float) -> void:
		_fly_step(v, b, y_base, amp, to_right)
	tw.tween_method(step, 0.0, 1.0, dur)
	tw.tween_callback(func() -> void:
		_fly(b, y_base, amp, dur, to_right))


static func _fly_step(v: float, b: Control, y_base: float, amp: float, to_right: bool) -> void:
	if not is_instance_valid(b):
		return
	var x0 := -160.0
	var x1 := 1440.0
	var dir := 1.0
	if not to_right:
		x0 = 1440.0
		x1 = -160.0
		dir = -1.0
	b.position = Vector2(lerpf(x0, x1, v), y_base + sin(v * TAU * 2.5) * amp + sin(v * TAU * 8.0) * amp * 0.12)
	b.rotation = cos(v * TAU * 2.5) * 0.32 * dir


# ---------------------------------------------------------------- animasi khas tiap emosi

## Gerakan diam (idle) yang sesuai emosinya. 0 Senang melompat, 1 Sedih terisak, 2 Marah menghentak,
## 3 Takut gemetar, 4 Terkejut melonjak. Hanya mengubah rotation, scale, dan position:y,
## jadi aman dipakai bersama pengubahan layout. Mengembalikan Tween (kill() untuk berhenti).
static func emotion_idle(node: Control, emotion: int) -> Tween:
	node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y * 0.92)
	if not node.has_meta("pivot_hooked"):
		node.set_meta("pivot_hooked", true)
		node.resized.connect(func() -> void:
			node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y * 0.92))
	var y0 := node.position.y
	node.rotation = 0.0
	node.scale = Vector2.ONE
	var tw := node.create_tween().set_loops()
	match emotion:
		0:
			tw.tween_property(node, "position:y", y0 - 34.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(node, "scale", Vector2(0.97, 1.05), 0.3)
			tw.tween_property(node, "position:y", y0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.parallel().tween_property(node, "scale", Vector2.ONE, 0.28)
			tw.tween_property(node, "scale", Vector2(1.07, 0.93), 0.08)
			tw.tween_property(node, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_interval(0.1)
		1:
			tw.tween_property(node, "rotation_degrees", -2.2, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tw.tween_property(node, "scale", Vector2(1.02, 0.96), 0.13)
			tw.tween_property(node, "scale", Vector2.ONE, 0.13)
			tw.tween_property(node, "scale", Vector2(1.02, 0.96), 0.13)
			tw.tween_property(node, "scale", Vector2.ONE, 0.13)
			tw.tween_property(node, "rotation_degrees", 2.2, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		2:
			tw.tween_interval(0.5)
			tw.tween_property(node, "scale", Vector2(1.05, 1.05), 0.12)
			for k in range(6):
				tw.tween_property(node, "rotation_degrees", 3.0 if k % 2 == 0 else -3.0, 0.045)
			tw.tween_property(node, "rotation_degrees", 0.0, 0.05)
			tw.parallel().tween_property(node, "scale", Vector2.ONE, 0.2)
			tw.tween_interval(0.5)
		3:
			for k in range(12):
				tw.tween_property(node, "rotation_degrees", 1.8 if k % 2 == 0 else -1.8, 0.05)
			tw.tween_property(node, "rotation_degrees", 0.0, 0.05)
			tw.tween_interval(0.3)
		_:
			tw.tween_interval(0.7)
			tw.tween_property(node, "position:y", y0 - 30.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(node, "scale", Vector2(1.08, 1.08), 0.12)
			tw.tween_property(node, "position:y", y0, 0.24).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(node, "scale", Vector2.ONE, 0.24)
			tw.tween_interval(0.8)
	return tw


## Efek partikel di sekitar karakter: Senang hati & bintang naik, Sedih tetesan jatuh,
## Marah asap mengepul, Takut kilau ungu berkedip, Terkejut bintang dan tanda seru.
static func emotion_fx(parent: Control, emotion: int, area: Rect2) -> Control:
	match emotion:
		0:
			return rise_particles(parent, [D_HEART, D_HEART_S, D_STAR_S, D_SPARK, D_HEART_Y], 9, area, Vector2(28, 50), Vector2(3.4, 5.4))
		1:
			var top := Rect2(area.position.x, area.position.y, area.size.x, area.size.y * 0.8)
			return rise_particles(parent, [_drop_texture()], 12, top, Vector2(12, 20), Vector2(1.8, 3.0), true)
		2:
			var upper := Rect2(area.position.x, area.position.y, area.size.x, area.size.y * 0.6)
			return rise_particles(parent, [D_CLOUD2, D_CLOUD1], 5, upper, Vector2(48, 80), Vector2(2.4, 3.8), false, Color(1.0, 0.62, 0.55))
		3:
			return twinkle_field(parent, [D_SPARK, D_STAR_PINK, D_SPARKLE], 9, area, Vector2(20, 38), Color(0.78, 0.62, 1.0))
		_:
			var layer := twinkle_field(parent, [D_STAR, D_STAR_S, D_STAR_BLUE, D_SPARKLE], 8, area, Vector2(24, 46))
			_bang_labels(layer, area)
			return layer


static func _drop_texture() -> ImageTexture:
	if _drop_tex == null:
		_drop_tex = circle_texture(28, Color("#CFE8FF"), Color("#69A9F5"))
	return _drop_tex


static func _bang_labels(layer: Control, area: Rect2) -> void:
	for k in range(3):
		var l := label("!", 64, Color("#FF7A1A"))
		outline(l, Color.WHITE, 10)
		l.size = Vector2(44, 80)
		l.position = Vector2(area.position.x + area.size.x * (0.12 + 0.38 * float(k)), area.position.y + randf_range(0.0, area.size.y * 0.25))
		layer.add_child(l)
		twinkle(l, 1.3, 0.35 * float(k))


## Karakter bersorak: tiga lompatan kecil sambil miring bergantian.
static func cheer(node: Control) -> Tween:
	var y0 := node.position.y
	node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y * 0.92)
	node.rotation = 0.0
	node.scale = Vector2.ONE
	var tw := node.create_tween()
	for k in range(3):
		tw.tween_property(node, "position:y", y0 - 40.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(node, "scale", Vector2(0.95, 1.08), 0.22)
		tw.parallel().tween_property(node, "rotation_degrees", 5.0 if k % 2 == 0 else -5.0, 0.22)
		tw.tween_property(node, "position:y", y0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(node, "scale", Vector2(1.06, 0.94), 0.2)
		tw.tween_property(node, "scale", Vector2.ONE, 0.08)
	tw.tween_property(node, "rotation_degrees", 0.0, 0.1)
	return tw


## Lencana pujian ("Hebat!") yang muncul membesar, bertahan sebentar, lalu naik dan memudar.
static func praise_badge(parent: Control, text: String, center: Vector2, color: Color = C_GREEN) -> void:
	var sz := Vector2(300, 90)
	var p := pill(text, center - sz * 0.5, sz, color, 46, Color.WHITE)
	outline(p.get_meta("label") as Label, color.darkened(0.45), 8)
	p.pivot_offset = sz * 0.5
	p.scale = Vector2.ZERO
	parent.add_child(p)
	var tw := p.create_tween()
	tw.tween_property(p, "scale", Vector2(1.15, 1.15), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "scale", Vector2.ONE, 0.1)
	tw.tween_interval(0.9)
	tw.tween_property(p, "position:y", p.position.y - 40.0, 0.4)
	tw.parallel().tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)


# ================================================================ pembantu misi (Belajar Mandiri)

## Teks "diketik" huruf demi huruf selama seconds detik (samakan dengan lama suara).
static func type_text(l: Label, seconds: float) -> Tween:
	l.visible_ratio = 0.0
	var tw := l.create_tween()
	tw.tween_property(l, "visible_ratio", 1.0, maxf(seconds, 0.2))
	return tw


## Latar bergerak untuk layar luar ruangan (BG_MAIN): awan melayang, bintang dan hati naik pelan.
static func ambient_outdoor(parent: Control) -> void:
	drifting_clouds(parent, 3, 8.0, 140.0)
	rise_particles(parent, [D_STAR_S, D_HEART_S, D_SPARK], 5, Rect2(0, 150, 1280, 600), Vector2(22, 36), Vector2(9.0, 15.0))


## Latar bergerak untuk layar dalam ruangan (BG_LEARN): hati/bintang naik pelan dan kilau berkedip.
static func ambient_indoor(parent: Control) -> void:
	rise_particles(parent, [D_HEART_S, D_STAR_S, D_SPARK, D_HEART_BLUE], 7, Rect2(0, 130, 1280, 650), Vector2(22, 38), Vector2(9.0, 15.0))
	twinkle_field(parent, [D_SPARKLE, D_SPARK], 5, Rect2(40, 96, 1200, 70), Vector2(20, 34))


## Dipanggil sesudah header(): tombol kembali muncul membesar, judul jatuh dari atas lalu bernapas.
static func animate_header(stage_node: Control) -> void:
	var n := stage_node.get_child_count()
	if n < 2:
		return
	var title_pill := stage_node.get_child(n - 1) as Control
	var back_button := stage_node.get_child(n - 2) as Control
	if title_pill != null:
		fly_in(title_pill, Vector2(0, -130), 0.0, 0.7)
		breathe(title_pill, 0.02, 2.6, 0.9)
	if back_button != null:
		pop_in(back_button, 0.1)


## Membesar sebentar lalu kembali (penekanan).
static func pulse_once(node: Control, amount: float = 1.15) -> void:
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(amount, amount), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Confetti yang jatuh satu kali lalu hilang (untuk perayaan di tengah misi).
static func confetti_once(parent: Control, count: int = 40) -> void:
	var colors := [C_YELLOW, C_BLUE, C_GREEN, C_PINK, C_PURPLE]
	for i in range(count):
		var r := ColorRect.new()
		r.color = colors[randi() % colors.size()]
		r.size = Vector2(randf_range(10.0, 18.0), randf_range(14.0, 24.0))
		r.pivot_offset = r.size * 0.5
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.position = Vector2(randf_range(0.0, 1280.0), -40.0)
		r.rotation = randf() * TAU
		parent.add_child(r)
		var dur := randf_range(2.2, 3.8)
		var tw := r.create_tween()
		tw.tween_interval(randf() * 0.7)
		tw.tween_property(r, "position:y", 760.0, dur)
		tw.tween_callback(r.queue_free)
		var spin := r.create_tween()
		spin.tween_property(r, "rotation", r.rotation + TAU * 2.0, dur + 0.7)
