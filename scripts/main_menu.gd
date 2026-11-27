extends Control
## Halaman 1 - Main Menu.
## Animasi: awan melayang, balon naik, kilau berkedip, kupu-kupu terbang, logo jatuh memantul,
## tombol terbang masuk lalu melayang pelan, dan karakter yang berganti emosi
## (otomatis tiap beberapa detik, atau sentuh karakternya).

const UI = preload("res://scripts/ui_kit.gd")

const CHAR_POS := Vector2(60, 84)
const CHAR_SIZE := Vector2(420, 630)
const CYCLE_SECONDS := 3.6
const VOICE_NAMES := UI.EMOTION_NAME_VOICES
const SAYINGS := ["Aku Senang!", "Aku Sedih...", "Aku Marah!", "Aku Takut!", "Aku Terkejut!"]

var stage: Control
var audio_button: Button
var exit_layer: Control
var _quitting := false

# karakter yang berganti emosi
var char_holder: Control
var char_rect: TextureRect
var bubble: Panel
var bubble_label: Label
var bubble_tail: Polygon2D
var fx_layer: Control
var idle_tween: Tween
var hop_tween: Tween
var cycle_timer: Timer
var emo := 0
var _switching := false


func _ready() -> void:
	UI.background(self, UI.BG_MAIN)
	stage = UI.stage(self)
	AudioManager.play_welcome_once()
	_build_ambient()
	_build_character()
	_build_logo()
	_build_tiles()
	_build_audio_button()
	_build_exit_button()
	_build_butterflies()


# ------------------------------------------------------------------ suasana (latar bergerak)
func _build_ambient() -> void:
	UI.drifting_clouds(stage, 3, 8.0, 150.0)
	# balon yang naik pelan dari bawah
	UI.rise_particles(stage, UI.D_BALLOONS, 4, Rect2(500, 60, 760, 720), Vector2(54, 74), Vector2(16.0, 24.0))
	# kilau berkedip di langit
	UI.twinkle_field(stage, [UI.D_SPARKLE, UI.D_SPARK, UI.D_STAR_S], 9, Rect2(500, 8, 760, 270), Vector2(22, 40))


func _build_butterflies() -> void:
	UI.butterfly(stage, UI.D_BUTTERFLY_O, 64.0, 250.0, 60.0, 16.0, 1.0, true)
	UI.butterfly(stage, UI.D_BUTTERFLY_B, 56.0, 470.0, 50.0, 22.0, 6.0, false)
	UI.butterfly(stage, UI.D_BUTTERFLY_P, 60.0, 130.0, 40.0, 26.0, 11.0, true)


# ------------------------------------------------------------------ logo
func _build_logo() -> void:
	var holder := Control.new()
	holder.position = Vector2(520, 2)
	holder.size = Vector2(480, 252)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(holder)
	var logo := TextureRect.new()
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture = UI.tex("res://assets/ui/logo_investakidz.png")
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.size = holder.size
	holder.add_child(logo)
	# jatuh dari atas lalu memantul, kemudian bernapas dan bergoyang pelan
	var drop := UI.fly_in(holder, Vector2(0, -330), 0.15, 1.0, Tween.TRANS_BOUNCE)
	drop.finished.connect(func() -> void:
		UI.breathe(logo, 0.035, 2.4)
		UI.sway(logo, 1.4, 3.4)
		UI.star_burst(stage, Vector2(760, 130), 10))
	# kilau di sekeliling logo
	var glints := [Vector2(505, 30), Vector2(955, 50), Vector2(530, 190), Vector2(960, 205), Vector2(735, 4)]
	for k in range(glints.size()):
		var g := UI.deco(stage, UI.D_SPARKLE, glints[k], Vector2(40, 40))
		UI.twinkle(g, 1.5, 1.0 + 0.3 * float(k))
	# tagline meluncur dari kanan lalu bergoyang
	var tagline := UI.pill("Ayo Belajar Mengenal Emosi!", Vector2(540, 252), Vector2(440, 46), UI.C_CREAM, 24)
	tagline.pivot_offset = tagline.size * 0.5
	tagline.rotation_degrees = -2.0
	stage.add_child(tagline)
	var slide := UI.fly_in(tagline, Vector2(600, 0), 0.9, 0.6)
	slide.finished.connect(func() -> void:
		UI.sway(tagline, 1.6, 2.8, -0.5))


# ------------------------------------------------------------------ karakter
func _build_character() -> void:
	char_holder = Control.new()
	char_holder.position = CHAR_POS
	char_holder.size = CHAR_SIZE
	char_holder.pivot_offset = Vector2(CHAR_SIZE.x * 0.5, CHAR_SIZE.y)
	char_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(char_holder)

	char_rect = TextureRect.new()
	char_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	char_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	char_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	char_rect.size = CHAR_SIZE
	char_holder.add_child(char_rect)

	# area sentuh tak terlihat di atas karakter
	var hit := Button.new()
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		hit.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	hit.focus_mode = Control.FOCUS_NONE
	hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hit.position = Vector2(50, 20)
	hit.size = Vector2(320, 590)
	hit.pressed.connect(_on_character_tapped)
	hit.mouse_entered.connect(func() -> void:
		UI.wiggle(char_holder, 2.0))
	char_holder.add_child(hit)

	# gelembung ucapan di atas kepala
	bubble = UI.pill("", Vector2(118, 12), Vector2(300, 58), UI.C_YELLOW, 30, Color.WHITE)
	bubble.pivot_offset = Vector2(150, 58)
	bubble_label = bubble.get_meta("label") as Label
	stage.add_child(bubble)
	bubble_tail = Polygon2D.new()
	bubble_tail.polygon = PackedVector2Array([Vector2(126, 52), Vector2(174, 52), Vector2(150, 84)])
	bubble.add_child(bubble_tail)

	_apply_emotion(0, true)
	_start_idle()
	# masuk dari kiri
	UI.fly_in(char_holder, Vector2(-520, 0), 0.1, 0.8)

	cycle_timer = Timer.new()
	cycle_timer.wait_time = CYCLE_SECONDS
	cycle_timer.one_shot = false
	cycle_timer.autostart = true
	cycle_timer.timeout.connect(func() -> void:
		_switch_to((emo + 1) % UI.EMOTIONS.size()))
	add_child(cycle_timer)


## Mengganti tampilan karakter, warna cahaya, gelembung ucapan, dan efek partikel ke emosi i.
func _apply_emotion(i: int, greeting: bool = false) -> void:
	emo = i
	var e: Dictionary = UI.EMOTIONS[i]
	var color: Color = e["color"]
	char_rect.texture = UI.char_tex(i)
	bubble.add_theme_stylebox_override("panel", UI.box(color, 29, color.darkened(0.22), 3))
	UI.outline(bubble_label, color.darkened(0.45), 6)
	bubble_tail.color = color
	bubble_label.text = "Hai! Sentuh aku!" if greeting else String(SAYINGS[i])
	bubble.scale = Vector2(0.7, 0.7)
	var pop := bubble.create_tween()
	pop.tween_property(bubble, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if fx_layer != null and is_instance_valid(fx_layer):
		fx_layer.queue_free()
	fx_layer = UI.emotion_fx(char_holder, i, Rect2(10, 50, 400, 540))
	char_holder.move_child(fx_layer, 0)   # di belakang karakter


func _start_idle() -> void:
	idle_tween = UI.emotion_idle(char_rect, emo)


## Berganti emosi dengan efek "membalik" singkat.
func _switch_to(i: int) -> void:
	if _switching:
		return
	_switching = true
	if idle_tween != null:
		idle_tween.kill()
	char_rect.rotation = 0.0
	char_rect.position.y = 0.0
	var tw := create_tween()
	tw.tween_property(char_rect, "scale", Vector2(0.05, 1.0), 0.12)
	tw.tween_callback(func() -> void:
		_apply_emotion(i))
	tw.tween_property(char_rect, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void:
		_switching = false
		_start_idle())


func _on_character_tapped() -> void:
	AudioManager.play_sfx("click")
	cycle_timer.start()   # mulai ulang hitungan ganti otomatis
	if hop_tween != null and hop_tween.is_valid():
		hop_tween.kill()
	char_holder.position.y = CHAR_POS.y
	hop_tween = create_tween()
	hop_tween.tween_property(char_holder, "position:y", CHAR_POS.y - 28.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hop_tween.tween_property(char_holder, "position:y", CHAR_POS.y, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	UI.star_burst(stage, CHAR_POS + Vector2(210, 220), 8)
	if _switching:
		return
	var nxt := (emo + 1) % UI.EMOTIONS.size()
	_switch_to(nxt)
	AudioManager.play_voice(String(VOICE_NAMES[nxt]))


# ------------------------------------------------------------------ tombol menu
func _build_tiles() -> void:
	# Empat tombol bergambar PNG: terbang masuk dari arah berbeda, lalu melayang pelan.
	var defs := [
		{"image": "res://assets/ui/buttons/btn_mengenal_emosi.png", "target": "emotion_learning", "pos": Vector2(530, 286), "size": Vector2(380, 220), "from": Vector2(0, 520)},
		{"image": "res://assets/ui/buttons/btn_belajar_mandiri.png", "target": "independent_learning", "pos": Vector2(920, 303), "size": Vector2(310, 180), "from": Vector2(700, 0)},
		{"image": "res://assets/ui/buttons/btn_pengaturan.png", "target": "settings", "pos": Vector2(895, 493), "size": Vector2(310, 180), "from": Vector2(600, 400)},
		{"image": "res://assets/ui/buttons/Tirukan Ekspresi Glossy Game Badge.png", "target": "mimic_activity", "pos": Vector2(570, 486), "size": Vector2(320, 213), "from": Vector2(-400, 500)},
	]
	for i in range(defs.size()):
		var d: Dictionary = defs[i]
		var b := UI.image_button(UI.tex(String(d["image"])), d["size"])
		b.position = d["pos"]
		var target: String = d["target"]
		b.pressed.connect(func() -> void:
			_on_tile_pressed(b, target))
		b.mouse_entered.connect(func() -> void:
			UI.wiggle(b, 3.0))
		stage.add_child(b)
		var fly := UI.fly_in(b, d["from"], 0.55 + 0.14 * float(i), 0.75)
		fly.finished.connect(func() -> void:
			UI.float_loop_delayed(b, 6.0, 2.4 + 0.35 * float(i), 0.15 * float(i)))


func _on_tile_pressed(b: Control, target: String) -> void:
	UI.star_burst(stage, b.position + b.size * 0.5, 10)
	GameManager.go(target)


func _build_audio_button() -> void:
	audio_button = UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_BLUE, 76.0)
	audio_button.position = Vector2(1174, 18)
	audio_button.pressed.connect(func() -> void:
		AudioManager.set_master_enabled(not AudioManager.is_master_enabled())
		_refresh_audio_icon())
	stage.add_child(audio_button)
	UI.pop_in(audio_button, 0.35)
	_refresh_audio_icon()


func _refresh_audio_icon() -> void:
	var ic := audio_button.get_meta("icon_rect") as TextureRect
	if AudioManager.is_master_enabled():
		ic.texture = UI.icon(UI.I_SPEAKER)
		UI.set_button_color(audio_button, UI.C_BLUE)
	else:
		ic.texture = UI.icon(UI.I_CLOSE)
		UI.set_button_color(audio_button, Color("#B9B3C2"))


# ------------------------------------------------------------------ Keluar (Exit)
func _build_exit_button() -> void:
	var b := UI.round_button(UI.icon(UI.I_CLOSE), Color("#F25C54"), 76.0)
	b.position = Vector2(24, 18)
	b.pressed.connect(_open_exit_dialog)
	stage.add_child(b)
	UI.pop_in(b, 0.3)


## Tombol Esc (desktop) dan tombol Kembali (Android) membuka / menutup dialog keluar.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle_exit_dialog()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_toggle_exit_dialog()


func _toggle_exit_dialog() -> void:
	if _quitting:
		return
	if exit_layer == null:
		_open_exit_dialog()
	else:
		_close_exit_dialog()


## Lapisan gelap yang menutup seluruh layar dan menahan klik ke menu di bawahnya.
## Mengembalikan area 1280x720 di tengahnya untuk diisi kartu.
func _make_overlay() -> Control:
	exit_layer = Control.new()
	exit_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	exit_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(exit_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.15, 0.08, 0.25, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	exit_layer.add_child(dim)
	return UI.stage(exit_layer)


func _open_exit_dialog() -> void:
	if exit_layer != null or _quitting:
		return
	var s := _make_overlay()
	var card := UI.panel(Vector2(340, 200), Vector2(600, 340), UI.C_CREAM, 44, Color("#F25C54"), 6)
	s.add_child(card)

	var face := UI.picture(UI.head_crop(1), Vector2(120, 120), true)
	face.position = Vector2(240, -62)
	card.add_child(face)

	var title := UI.label("Mau keluar?", 52, UI.C_TEXT)
	title.position = Vector2(0, 66)
	title.size = Vector2(600, 70)
	card.add_child(title)

	var sub := UI.label("Kemajuan belajarmu sudah tersimpan.", 28, UI.C_TEXT)
	sub.position = Vector2(20, 140)
	sub.size = Vector2(560, 50)
	card.add_child(sub)

	var stay := UI.button("Tidak", UI.C_GREEN, Vector2(240, 84), null, 38, Color.WHITE)
	stay.position = Vector2(50, 222)
	stay.pressed.connect(_close_exit_dialog)
	card.add_child(stay)

	var leave := UI.button("Ya, Keluar", Color("#F25C54"), Vector2(240, 84), null, 38, Color.WHITE)
	leave.position = Vector2(310, 222)
	leave.pressed.connect(_confirm_exit)
	card.add_child(leave)

	UI.pop_in(card, 0.0)


func _close_exit_dialog() -> void:
	if exit_layer != null:
		exit_layer.queue_free()
		exit_layer = null


func _confirm_exit() -> void:
	if _quitting:
		return
	_quitting = true
	SaveManager.save_progress()
	_close_exit_dialog()
	if OS.has_feature("web"):
		# Browser tidak mengizinkan game menutup tab yang bukan dibuka oleh skrip, dan memundurkan
		# history bisa membawa anak ke halaman acak. Jadi cukup pamit lalu tampilkan layar
		# "Sampai jumpa" yang bisa ditutup kembali menjadi menu.
		_show_goodbye()
		await AudioManager.play_voice_and_wait("vo_goodbye")
	else:
		await AudioManager.play_voice_and_wait("vo_goodbye")
		get_tree().quit()


## Layar pamit untuk Web: pesan ramah + tombol untuk bermain lagi. Tidak menyentuh tab/history browser.
func _show_goodbye() -> void:
	var s := _make_overlay()
	var card := UI.panel(Vector2(340, 190), Vector2(600, 340), UI.C_CREAM, 44, UI.C_PURPLE, 6)
	s.add_child(card)
	var face := UI.picture(UI.head_crop(0), Vector2(120, 120), true)
	face.position = Vector2(240, -62)
	card.add_child(face)
	var title := UI.label("Sampai jumpa lagi ya!", 46, UI.C_TEXT)
	title.position = Vector2(0, 66)
	title.size = Vector2(600, 70)
	card.add_child(title)
	var sub := UI.label("Kemajuan belajarmu sudah tersimpan. Kamu boleh menutup halaman ini.", 26, UI.C_TEXT)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.position = Vector2(40, 140)
	sub.size = Vector2(520, 80)
	card.add_child(sub)
	var again := UI.button("Main Lagi", UI.C_GREEN, Vector2(300, 84), null, 38, Color.WHITE)
	again.position = Vector2(150, 232)
	again.pressed.connect(func() -> void:
		_close_exit_dialog()
		_quitting = false)
	card.add_child(again)
	UI.pop_in(card, 0.0)
