extends Control
## Halaman 1 - Main Menu.

const UI = preload("res://scripts/ui_kit.gd")

var stage: Control
var audio_button: Button
var exit_layer: Control
var _quitting := false


func _ready() -> void:
	UI.background(self, UI.BG_MAIN)
	stage = UI.stage(self)
	AudioManager.play_welcome_once()
	_build_logo()
	_build_character()
	_build_tiles()
	_build_audio_button()
	_build_exit_button()


func _build_logo() -> void:
	var logo := TextureRect.new()
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture = UI.tex("res://assets/ui/logo_investakidz.png")
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.position = Vector2(520, 2)
	logo.size = Vector2(480, 252)
	stage.add_child(logo)
	UI.float_loop(logo, 6.0, 2.4)
	var tagline := UI.pill("Ayo Belajar Mengenal Emosi!", Vector2(540, 252), Vector2(440, 46), UI.C_CREAM, 24)
	tagline.pivot_offset = tagline.size * 0.5
	tagline.rotation_degrees = -2.0
	stage.add_child(tagline)


func _build_character() -> void:
	var ch := TextureRect.new()
	ch.texture = UI.char_tex(0)
	ch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch.position = Vector2(60, 84)
	ch.size = Vector2(420, 630)
	stage.add_child(ch)
	UI.float_loop(ch, 12.0, 2.0)


func _build_tiles() -> void:
	# Tiga tombol memakai ilustrasi PNG (Mengenal Emosi dibuat lebih besar);
	# tombol Tirukan Ekspresi memakai gambar badge di posisi bekas Tentang Emosi.
	var defs := [
		{"image": "res://assets/ui/buttons/btn_mengenal_emosi.png", "target": "emotion_learning", "pos": Vector2(530, 286), "size": Vector2(380, 220)},
		{"image": "res://assets/ui/buttons/btn_belajar_mandiri.png", "target": "independent_learning", "pos": Vector2(920, 303), "size": Vector2(310, 180)},
		{"image": "res://assets/ui/buttons/btn_pengaturan.png", "target": "settings", "pos": Vector2(895, 493), "size": Vector2(310, 180)},
	]
	for i in range(defs.size()):
		var d: Dictionary = defs[i]
		var b := UI.image_button(UI.tex(String(d["image"])), d["size"])
		b.position = d["pos"]
		var target: String = d["target"]
		b.pressed.connect(func() -> void:
			GameManager.go(target))
		stage.add_child(b)
		UI.pop_in(b, 0.08 * i)
	_build_mimic_tile()


## Tombol "Tirukan Ekspresi": memakai gambar badge hijau berkilau.
func _build_mimic_tile() -> void:
	var b := UI.image_button(UI.tex("res://assets/ui/buttons/Tirukan Ekspresi Glossy Game Badge.png"), Vector2(320, 213))
	b.position = Vector2(570, 486)
	b.pressed.connect(func() -> void:
		GameManager.go("mimic_activity"))
	stage.add_child(b)
	UI.pop_in(b, 0.24)


func _build_audio_button() -> void:
	audio_button = UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_BLUE, 76.0)
	audio_button.position = Vector2(1174, 18)
	audio_button.pressed.connect(func() -> void:
		AudioManager.set_master_enabled(not AudioManager.is_master_enabled())
		_refresh_audio_icon())
	stage.add_child(audio_button)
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
	if OS.has_feature("web"):
		# Tampilkan salam perpisahan dulu, lalu minta browser menutup tab ini.
		# Chrome hanya mau menutup tab yang dibuka lewat skrip atau aplikasi yang
		# sudah di-install (PWA). Bila ditolak, tab dikembalikan ke halaman pertamanya
		# (mis. halaman baru Chrome / Edge); bila tab tak punya riwayat, kartu perpisahan tetap tampil.
		_show_goodbye()
		JavaScriptBridge.eval("setTimeout(function () { try { window.open('', '_self'); } catch (e) {} window.close(); }, 700); setTimeout(function () { if (history.length > 1) { history.go(-(history.length - 1)); } }, 1500);", true)
	else:
		get_tree().quit()


func _show_goodbye() -> void:
	_close_exit_dialog()
	var s := _make_overlay()
	var card := UI.panel(Vector2(290, 190), Vector2(700, 360), UI.C_CREAM, 44, UI.C_GREEN, 6)
	s.add_child(card)

	var face := UI.picture(UI.head_crop(0), Vector2(120, 120), true)
	face.position = Vector2(290, -62)
	card.add_child(face)

	var title := UI.label("Terima kasih sudah bermain!", 40, UI.C_TEXT)
	title.position = Vector2(0, 66)
	title.size = Vector2(700, 70)
	card.add_child(title)

	var sub := UI.label("Sampai jumpa lagi!\nKamu boleh menutup halaman ini.", 28, UI.C_TEXT)
	sub.position = Vector2(20, 146)
	sub.size = Vector2(660, 90)
	card.add_child(sub)

	var again := UI.button("Main Lagi", UI.C_GREEN, Vector2(260, 84), null, 38, Color.WHITE)
	again.position = Vector2(220, 250)
	again.pressed.connect(func() -> void:
		JavaScriptBridge.eval("location.reload();"))
	card.add_child(again)

	UI.pop_in(card, 0.0)
