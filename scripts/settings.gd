extends Control
## Halaman Pengaturan: toggle + slider untuk Musik dan Suara (SFX + voice-over).

const UI = preload("res://scripts/ui_kit.gd")
const VT = preload("res://scripts/voice_text.gd")
const ROW_W := 672.0
const ROW_H := 128.0

var stage: Control
var char_rect: TextureRect
var idle_tween: Tween
var bubble: Panel
var bubble_label: Label
var mood := -1
var arriving := true
var flags := {"music": true, "sfx": true, "voice": true}
var _hello_cooldown := false


func _ready() -> void:
	UI.background(self, UI.BG_LEARN)
	stage = UI.stage(self)
	UI.ambient_indoor(stage)
	UI.header(stage, "Pengaturan", _go_menu)
	UI.animate_header(stage)
	flags["music"] = bool(SaveManager.settings["music_on"])
	flags["sfx"] = bool(SaveManager.settings["sound_on"])
	flags["voice"] = bool(SaveManager.settings["voice_on"])
	var card := UI.panel(Vector2(60, 115), Vector2(720, 500), UI.C_CREAM, 50, UI.C_BLUE, 5)
	stage.add_child(card)
	UI.fly_in(card, Vector2(-600, 0), 0.15, 0.7)
	_add_row(card, 40, 0, "music", "Musik", UI.icon(UI.I_MUSIC), bool(SaveManager.settings["music_on"]), float(SaveManager.settings["music_volume"]),
		AudioManager.set_bgm_enabled, AudioManager.set_bgm_volume)
	_add_row(card, 186, 1, "sfx", "Efek Suara", UI.icon(UI.I_SPEAKER), bool(SaveManager.settings["sound_on"]), float(SaveManager.settings["sound_volume"]),
		AudioManager.set_sfx_enabled, AudioManager.set_sfx_volume)
	_add_row(card, 332, 2, "voice", "Dubbing", UI.icon(UI.I_SPEAKER), bool(SaveManager.settings["voice_on"]), float(SaveManager.settings["voice_volume"]),
		AudioManager.set_voice_enabled, AudioManager.set_voice_volume)
	var back := UI.button("Kembali", UI.C_PURPLE, Vector2(300, 78), UI.icon(UI.I_BACK), 36, Color.WHITE)
	back.position = Vector2(270, 630)
	back.pressed.connect(_go_menu)
	stage.add_child(back)
	UI.pop_in(back, 0.9)
	UI.float_loop_delayed(back, 4.0, 1.4, 1.6)
	_build_character()
	AudioManager.voice_started.connect(_on_voice_started)
	_refresh_mood()


func _exit_tree() -> void:
	if AudioManager.voice_started.is_connected(_on_voice_started):
		AudioManager.voice_started.disconnect(_on_voice_started)


## Karakter di kanan ikut bereaksi: senang melompat bila ada suara, sedih bila semuanya dimatikan.
func _build_character() -> void:
	char_rect = TextureRect.new()
	char_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	char_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	char_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	char_rect.position = Vector2(850, 100)
	char_rect.size = Vector2(380, 590)
	stage.add_child(char_rect)
	var arrive := UI.fly_in(char_rect, Vector2(500, 0), 0.3, 0.8)
	arrive.finished.connect(func() -> void:
		arriving = false
		if idle_tween != null:
			idle_tween.kill()
		idle_tween = UI.emotion_idle(char_rect, mood))
	var note := UI.deco(stage, UI.D_STAR, Vector2(820, 90), Vector2(70, 64), -10.0)
	UI.float_loop(note, 8.0, 1.6)
	var note2 := UI.deco(stage, UI.D_HEART_BLUE, Vector2(1170, 130), Vector2(64, 54), 12.0)
	UI.float_loop(note2, 8.0, 1.9)
	bubble = UI.pill("", Vector2(830, 14), Vector2(410, 64), UI.C_CREAM, 24)
	bubble_label = bubble.get_meta("label") as Label
	bubble.pivot_offset = bubble.size * 0.5
	stage.add_child(bubble)


func _refresh_mood() -> void:
	var on_count := 0
	for k in flags:
		if bool(flags[k]):
			on_count += 1
	var emotion := 1 if on_count == 0 else 0
	if emotion != mood:
		mood = emotion
		char_rect.texture = UI.char_tex(emotion)
		if not arriving:
			if idle_tween != null:
				idle_tween.kill()
			char_rect.position.y = 100.0
			idle_tween = UI.emotion_idle(char_rect, emotion)
			UI.pulse_once(char_rect, 1.04)
	if on_count == 0:
		_say("Sepi sekali... Nyalakan suaranya ya!")
	elif on_count == 3:
		_say("Wah, seru! Semua suara menyala!")
	else:
		_say("Atur suaranya sesukamu ya!")


func _say(text: String) -> void:
	bubble_label.text = text
	UI.pulse_once(bubble, 1.06)


## Saat contoh suara diputar, gelembung menampilkan teks rekaman yang sama.
func _on_voice_started(key: String) -> void:
	var t := VT.of(key)
	if t != "":
		_say(t)


func _go_menu() -> void:
	GameManager.go("main_menu")


## Satu baris pengaturan, urutan kiri ke kanan: ikon | judul | slider volume | tombol ON/OFF.
## Tombol ON/OFF selalu di ujung kanan sehingga ketiga baris sejajar rapi.
func _add_row(card: Control, y: float, order: int, flag_key: String, title: String, icon_tex: Texture2D, enabled: bool, volume: float, on_toggle: Callable, on_volume: Callable) -> void:
	var band := UI.panel(Vector2(24, y), Vector2(ROW_W, ROW_H), Color("#FFEBD0"), 36, Color("#F0D3A8"), 3, false)
	card.add_child(band)
	UI.pop_in(band, 0.45 + 0.14 * float(order))
	var ic := TextureRect.new()
	ic.texture = icon_tex
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.position = Vector2(20, (ROW_H - 72.0) * 0.5)
	ic.size = Vector2(72, 72)
	ic.pivot_offset = ic.size * 0.5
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
		on_toggle.call(state["on"])
		ic.modulate = Color.WHITE if state["on"] else Color(0.6, 0.6, 0.65, 0.8)
		UI.wiggle(ic, 8.0)
		flags[flag_key] = bool(state["on"])
		_refresh_mood()
		if flag_key == "voice" and bool(state["on"]):
			_play_sample())
	slider.value_changed.connect(func(v: float) -> void:
		on_volume.call(v))
	slider.drag_ended.connect(func(_changed: bool) -> void:
		AudioManager.play_sfx("click")
		if flag_key == "voice":
			_play_sample())
	ic.modulate = Color.WHITE if enabled else Color(0.6, 0.6, 0.65, 0.8)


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


## Contoh suara dubbing supaya anak bisa mendengar volumenya. Teks gelembung mengikuti rekamannya.
func _play_sample() -> void:
	if _hello_cooldown:
		return
	_hello_cooldown = true
	AudioManager.play_voice("vo_welcome")
	var t := create_tween()
	t.tween_interval(1.5)
	t.tween_callback(func() -> void:
		_hello_cooldown = false)
