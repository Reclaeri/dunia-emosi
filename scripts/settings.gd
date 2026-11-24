extends Control
## Halaman Pengaturan: toggle + slider untuk Musik dan Suara (SFX + voice-over).

const UI = preload("res://scripts/ui_kit.gd")
const ROW_W := 672.0
const ROW_H := 128.0

var stage: Control


func _ready() -> void:
	UI.background(self, UI.BG_LEARN)
	stage = UI.stage(self)
	UI.header(stage, "Pengaturan", _go_menu)
	var card := UI.panel(Vector2(60, 115), Vector2(720, 500), UI.C_CREAM, 50, UI.C_BLUE, 5)
	stage.add_child(card)
	_add_row(card, 40, "Musik", UI.icon(UI.I_MUSIC), bool(SaveManager.settings["music_on"]), float(SaveManager.settings["music_volume"]),
		AudioManager.set_bgm_enabled, AudioManager.set_bgm_volume)
	_add_row(card, 186, "Efek Suara", UI.icon(UI.I_SPEAKER), bool(SaveManager.settings["sound_on"]), float(SaveManager.settings["sound_volume"]),
		AudioManager.set_sfx_enabled, AudioManager.set_sfx_volume)
	_add_row(card, 332, "Dubbing", UI.icon(UI.I_SPEAKER), bool(SaveManager.settings["voice_on"]), float(SaveManager.settings["voice_volume"]),
		AudioManager.set_voice_enabled, AudioManager.set_voice_volume)
	var back := UI.button("Kembali", UI.C_PURPLE, Vector2(300, 78), UI.icon(UI.I_BACK), 36, Color.WHITE)
	back.position = Vector2(270, 630)
	back.pressed.connect(_go_menu)
	stage.add_child(back)
	var ch := TextureRect.new()
	ch.texture = UI.char_tex(0)
	ch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch.position = Vector2(850, 100)
	ch.size = Vector2(380, 590)
	stage.add_child(ch)
	UI.float_loop(ch, 10.0, 2.0)
	var note := UI.deco(stage, UI.D_STAR, Vector2(820, 90), Vector2(70, 64), -10.0)
	UI.float_loop(note, 8.0, 1.6)
	var note2 := UI.deco(stage, UI.D_HEART_BLUE, Vector2(1170, 130), Vector2(64, 54), 12.0)
	UI.float_loop(note2, 8.0, 1.9)


func _go_menu() -> void:
	GameManager.go("main_menu")


## Satu baris pengaturan, urutan kiri ke kanan: ikon | judul | slider volume | tombol ON/OFF.
## Tombol ON/OFF selalu di ujung kanan sehingga ketiga baris sejajar rapi.
func _add_row(card: Control, y: float, title: String, icon_tex: Texture2D, enabled: bool, volume: float, on_toggle: Callable, on_volume: Callable) -> void:
	var band := UI.panel(Vector2(24, y), Vector2(ROW_W, ROW_H), Color("#FFEBD0"), 36, Color("#F0D3A8"), 3, false)
	card.add_child(band)
	var ic := TextureRect.new()
	ic.texture = icon_tex
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.position = Vector2(20, (ROW_H - 72.0) * 0.5)
	ic.size = Vector2(72, 72)
	band.add_child(ic)
	var title_size := 32 if title.length() > 8 else 38
	var name_label := UI.label(title, title_size, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	name_label.position = Vector2(104, 0)
	name_label.size = Vector2(176, ROW_H)
	band.add_child(name_label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = volume
	slider.position = Vector2(292, (ROW_H - 44.0) * 0.5)
	slider.size = Vector2(230, 44)
	slider.focus_mode = Control.FOCUS_NONE
	_style_slider(slider)
	band.add_child(slider)
	var toggle := UI.button("ON" if enabled else "OFF", UI.C_GREEN if enabled else Color("#BDB6C4"), Vector2(112, 60), null, 28, Color.WHITE, false, true)
	toggle.position = Vector2(ROW_W - 20.0 - 112.0, (ROW_H - 60.0) * 0.5 - 3.0)
	band.add_child(toggle)
	var state := {"on": enabled}
	toggle.pressed.connect(func() -> void:
		state["on"] = not bool(state["on"])
		var lb := toggle.get_meta("label") as Label
		lb.text = "ON" if state["on"] else "OFF"
		UI.set_button_color(toggle, UI.C_GREEN if state["on"] else Color("#BDB6C4"))
		on_toggle.call(state["on"]))
	slider.value_changed.connect(func(v: float) -> void:
		on_volume.call(v))
	slider.drag_ended.connect(func(_changed: bool) -> void:
		AudioManager.play_sfx("click"))


func _style_slider(slider: HSlider) -> void:
	var track := UI.box(Color("#E6DCCF"), 10, Color("#C9B9A5"), 2, -1, false)
	track.content_margin_top = 10.0
	track.content_margin_bottom = 10.0
	var fill := UI.box(UI.C_BLUE, 10, UI.C_BLUE.darkened(0.25), 2, -1, false)
	fill.content_margin_top = 10.0
	fill.content_margin_bottom = 10.0
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	var grabber := UI.circle_texture(44, Color.WHITE, UI.C_BLUE.darkened(0.2))
	slider.add_theme_icon_override("grabber", grabber)
	slider.add_theme_icon_override("grabber_highlight", grabber)
	slider.add_theme_icon_override("grabber_disabled", grabber)
