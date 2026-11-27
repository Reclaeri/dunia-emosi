extends Control
## Dasar untuk tiga aktivitas: header, indikator level, bar umpan balik, bintang, tombol Lanjut.
## Sub-kelas mengisi _build_content() dan memanggil _on_correct() / _on_wrong().

const UI = preload("res://scripts/ui_kit.gd")
const VT = preload("res://scripts/voice_text.gd")
const FaceIcon = preload("res://scripts/face_icon.gd")

## Jumlah pilihan jawaban per level: mulai dari 2 lalu naik sampai 5.
const CHOICE_COUNTS := [2, 3, 4, 5, 5]
const ANSWER_TOP := 185.0
const ANSWER_BOTTOM := 592.0

const ACTIVITY_TITLES := ["Tebak Emosi", "Cocokkan Emosi", "Kenali Situasi"]
const GOOD_COLOR := Color("#4C9A2A")
const WRONG_COLOR := Color("#E0762A")

var stage: Control
var activity := 0
var level := 0
var solved := false
var answer_buttons: Array[Button] = []
var feedback_label: Label
var explain_label: Label
var next_button: Button
var star_icons: Array = []
var next_busy := false
var wrong_message := ""
var caption_icon: Control
var correct_emotion := 0


func _ready() -> void:
	activity = GameManager.current_activity
	level = GameManager.current_level
	wrong_message = VT.of("vo_try_again")
	UI.background(self, _background_path())
	stage = UI.stage(self)
	if _background_path() == UI.BG_MAIN:
		UI.ambient_outdoor(stage)
	else:
		UI.ambient_indoor(stage)
	_build_header()
	_build_content()
	_build_feedback_bar()
	# teks di bar bawah selalu mengikuti suara yang sedang diputar
	AudioManager.voice_started.connect(_on_voice_started)
	var intro_voices := _intro_voice_sequence()
	if not intro_voices.is_empty():
		AudioManager.play_voice_sequence(intro_voices, 0.2)


func _exit_tree() -> void:
	if AudioManager.voice_started.is_connected(_on_voice_started):
		AudioManager.voice_started.disconnect(_on_voice_started)


## Menampilkan teks yang sama dengan rekaman yang baru mulai diputar.
func _on_voice_started(key: String) -> void:
	var t := VT.of(key)
	if t == "" or feedback_label == null:
		return
	feedback_label.text = t
	feedback_label.add_theme_color_override("font_color", _caption_color(key))
	if caption_icon != null:
		UI.pulse_once(caption_icon, 1.25)


## Memutar ulang pertanyaan dari awal. Dipakai tombol speaker di kotak pertanyaan dan lencana di bar bawah.
func _replay_question() -> void:
	if solved:
		return
	var voices := _intro_voice_sequence()
	if not voices.is_empty():
		AudioManager.play_voice_sequence(voices, 0.2)


func _caption_color(key: String) -> Color:
	var k := key.get_file().get_basename()
	if k in ["vo_correct", "vo_star_reward", "vo_seq_correct"]:
		return GOOD_COLOR
	if k in ["vo_try_again", "vo_seq_wrong"]:
		return WRONG_COLOR
	return UI.C_TEXT


# --- hook untuk sub-kelas ---
func _background_path() -> String:
	return UI.BG_MAIN


func _build_content() -> void:
	pass


func _instruction_voice() -> String:
	return ""


func _intro_voice_sequence() -> Array[String]:
	var voices: Array[String] = []
	var instruction := _instruction_voice()
	if instruction != "":
		voices.append(instruction)
	var question := _question_voice()
	if question != "":
		voices.append(question)
		voices.append("vo_choose_answer")
	return voices


func _question_voice() -> String:
	return "vo_question_emotion"


func _wrong_voice() -> String:
	return "vo_try_again"


func _after_correct() -> void:
	pass


func _go_selection() -> void:
	GameManager.go("independent_learning")


func _build_header() -> void:
	UI.header(stage, String(ACTIVITY_TITLES[clampi(activity, 0, 2)]), _go_selection)
	UI.animate_header(stage)
	star_icons = UI.level_stars(stage, activity, Vector2(900, 22))
	UI.pop_in(star_icons[0].get_parent() as Control, 0.2)


func _question_pill(text: String) -> void:
	var font_size := 30 if text.length() <= 48 else 26
	var p := UI.pill(text, Vector2(50, 104), Vector2(1180, 64), UI.C_CREAM, font_size)
	stage.add_child(p)
	# speaker: ulangi pertanyaan (instruksi + pertanyaan)
	var speaker := UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_BLUE, 52.0)
	speaker.position = Vector2(10, 6)
	speaker.pressed.connect(_replay_question)
	p.add_child(speaker)
	UI.fly_in(p, Vector2(0, -60), 0.25, 0.55)


func _build_feedback_bar() -> void:
	var bar := UI.panel(Vector2(40, 610), Vector2(1200, 98), UI.C_CREAM, 44, UI.C_YELLOW, 4)
	stage.add_child(bar)
	UI.fly_in(bar, Vector2(0, 160), 0.4, 0.6)
	# lencana speaker: berdenyut setiap kali ada suara baru
	var badge := UI.panel(Vector2(22, 20), Vector2(58, 58), UI.C_YELLOW, 29, UI.C_YELLOW.darkened(0.25), 3, false)
	var badge_icon := UI.picture(UI.icon(UI.I_SPEAKER), Vector2(40, 40), false)
	badge_icon.position = Vector2(9, 9)
	badge.add_child(badge_icon)
	bar.add_child(badge)
	caption_icon = badge
	# lencana juga bisa ditekan untuk mengulang pertanyaan
	badge.mouse_filter = Control.MOUSE_FILTER_STOP
	badge.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	badge_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_replay_question())
	UI.breathe(badge, 0.06, 1.4, 0.8)
	feedback_label = UI.label(VT.of("vo_choose_answer"), 36, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	feedback_label.position = Vector2(98, 8)
	feedback_label.size = Vector2(830, 50)
	bar.add_child(feedback_label)
	explain_label = UI.label("", 24, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	explain_label.position = Vector2(98, 54)
	explain_label.size = Vector2(830, 36)
	bar.add_child(explain_label)
	var last_level := level >= SaveManager.LEVELS - 1
	var caption := "Selesai" if last_level else "Lanjut"
	next_button = UI.button(caption, UI.C_GREEN, Vector2(230, 74), UI.icon(UI.I_NEXT), 32, Color.WHITE)
	next_button.position = Vector2(950, 12)
	next_button.visible = false
	next_button.pressed.connect(_on_next)
	bar.add_child(next_button)


## Pilihan jawaban untuk level ini: jawaban benar + pengecoh acak, jumlahnya naik per level (2..5),
## urutannya diacak, dan posisi jawaban benar tidak sama dengan level sebelumnya.
func _choice_set() -> Array[int]:
	var n: int = CHOICE_COUNTS[clampi(level, 0, CHOICE_COUNTS.size() - 1)]
	var pool: Array[int] = []
	for i in range(UI.EMOTIONS.size()):
		if i != correct_emotion:
			pool.append(i)
	pool.shuffle()
	var out: Array[int] = [correct_emotion]
	for k in range(n - 1):
		out.append(pool[k])
	for _try in range(12):
		out.shuffle()
		if out.find(correct_emotion) != GameManager.last_correct_slot or out.size() < 2:
			break
	GameManager.last_correct_slot = out.find(correct_emotion)
	return out


## Menyusun tombol jawaban dari _choice_set() secara vertikal, memenuhi area jawaban.
func _build_answer_column(x: float, width: float, font_size: int = 36) -> void:
	var choices := _choice_set()
	var n := choices.size()
	var step := minf(112.0, (ANSWER_BOTTOM - ANSWER_TOP) / float(n))
	var height := step - 11.0
	var block := step * float(n) - 11.0
	var y0 := ANSWER_TOP + ((ANSWER_BOTTOM - ANSWER_TOP) - block) * 0.5
	for k in range(n):
		_answer_button(choices[k], Vector2(width, height), Vector2(x, y0 + step * float(k)), font_size)


## Membuat tombol jawaban emosi: wajah kecil + nama. Warna tetap terlihat walau tombol dikunci.
func _answer_button(emotion: int, size: Vector2, pos: Vector2, font_size: int = 36, icon_tex: Texture2D = null) -> Button:
	var e: Dictionary = UI.EMOTIONS[emotion]
	var b := UI.button(String(e["name"]), e["color"], size, icon_tex, font_size, UI.C_TEXT, false, true)
	b.position = pos
	var idx := emotion
	b.pressed.connect(func() -> void:
		_on_answer(idx, b))
	var d := minf(size.y - 14.0, 64.0)
	# ikon wajah di kiri supaya anak yang belum bisa membaca tetap mengenali pilihannya
	var face: Control = FaceIcon.make(emotion, d)
	face.position = Vector2(14.0, (size.y - d) * 0.5)
	b.add_child(face)
	# speaker: dengar nama emosi ini tanpa memilihnya sebagai jawaban
	var sp := minf(size.y - 16.0, 52.0)
	UI.emotion_speaker(b, emotion, Vector2(size.x - sp - 14.0, (size.y - sp) * 0.5), sp)
	stage.add_child(b)
	UI.fly_in(b, Vector2(260, 0), 0.3 + 0.08 * float(answer_buttons.size()), 0.5)
	answer_buttons.append(b)
	return b


func _on_answer(emotion: int, button: Button) -> void:
	if solved:
		return
	if emotion == correct_emotion:
		_on_correct(button)
	else:
		_on_wrong(button)


func _on_wrong(button: Button) -> void:
	feedback_label.text = wrong_message
	feedback_label.add_theme_color_override("font_color", WRONG_COLOR)
	AudioManager.play_sfx("wrong")
	var wrong_voice := _wrong_voice()
	if wrong_voice != "":
		AudioManager.play_voice(wrong_voice)
	UI.shake(button)


func _on_correct(button: Button) -> void:
	if solved:
		return
	solved = true
	for b in answer_buttons:
		b.disabled = true
		if b != button:
			b.modulate = Color(1, 1, 1, 0.5)
	var color: Color = UI.EMOTIONS[correct_emotion]["color"]
	button.add_theme_stylebox_override("disabled", UI.box(color, 34, Color.WHITE, 8, 8))
	UI.pulse_once(button, 1.08)
	_complete_level(button.position + button.size * 0.5)


## Bagian bersama saat level selesai: simpan bintang, suara apresiasi, tombol Lanjut.
## Dipakai oleh _on_correct() dan oleh aktivitas yang punya cara menang sendiri (Cocokkan Emosi).
func _complete_level(burst_center: Vector2, play_correct_sfx: bool = true) -> void:
	solved = true
	var earned_star := SaveManager.complete_level(activity, level)
	UI.refresh_level_stars(star_icons, activity, level)
	if play_correct_sfx:
		AudioManager.play_sfx("correct")
	# Satu pujian singkat saja. Bintang ditampilkan lewat animasi (vo_star_reward tidak diputar
	# supaya pujian per level tidak sampai belasan detik).
	AudioManager.play_voice("vo_correct")
	feedback_label.text = _success_text()
	feedback_label.add_theme_color_override("font_color", GOOD_COLOR)
	explain_label.text = _explain_text()
	UI.star_burst(stage, burst_center, 14)
	UI.confetti_once(stage, 36)
	UI.praise_badge(stage, "Hebat!", Vector2(640, 330))
	next_button.visible = true
	UI.pop_in(next_button)
	UI.float_loop(next_button, 6.0, 1.1)
	_after_correct()


func _success_text() -> String:
	return VT.of("vo_correct")


func _explain_text() -> String:
	return String(UI.EMOTIONS[correct_emotion]["explain"])


func _on_next() -> void:
	if next_busy:
		return
	next_busy = true
	next_button.disabled = true
	# Langsung pindah: anak tidak perlu menunggu suara "Ayo, kita lanjut!" sampai selesai.
	AudioManager.stop_voice()
	if level < SaveManager.LEVELS - 1:
		GameManager.start_level(activity, level + 1)
	else:
		GameManager.go("ending")   # ending khusus menu ini (GameManager.current_activity)
