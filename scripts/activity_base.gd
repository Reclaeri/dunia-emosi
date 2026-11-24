extends Control
## Dasar untuk tiga aktivitas: header, indikator level, bar umpan balik, bintang, tombol Lanjut.
## Sub-kelas mengisi _build_content() dan memanggil _on_correct() / _on_wrong().

const UI = preload("res://scripts/ui_kit.gd")

var stage: Control
var activity := 0
var level := 0
var solved := false
var answer_buttons: Array[Button] = []
var feedback_label: Label
var explain_label: Label
var next_button: Button
var star_label: Label
var next_busy := false
var wrong_message := "Yuk, coba lagi! Kamu pasti bisa."
var correct_emotion := 0


func _ready() -> void:
	activity = GameManager.current_activity
	level = GameManager.current_level
	UI.background(self, _background_path())
	stage = UI.stage(self)
	_build_header()
	_build_content()
	_build_feedback_bar()
	var intro_voices := _intro_voice_sequence()
	if not intro_voices.is_empty():
		AudioManager.play_voice_sequence(intro_voices, 0.2)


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
	UI.header(stage, "Belajar Mandiri", _go_selection)
	star_label = UI.star_counter(stage, Vector2(930, 25))
	stage.add_child(UI.pill("%d / %d" % [level + 1, SaveManager.LEVELS], Vector2(1100, 26), Vector2(150, 60), UI.C_BLUE.lightened(0.4), 32))


func _question_pill(text: String) -> void:
	var font_size := 30 if text.length() <= 48 else 26
	var p := UI.pill(text, Vector2(50, 104), Vector2(1180, 64), UI.C_CREAM, font_size)
	stage.add_child(p)


func _build_feedback_bar() -> void:
	var bar := UI.panel(Vector2(40, 610), Vector2(1200, 98), UI.C_CREAM, 44, UI.C_YELLOW, 4)
	stage.add_child(bar)
	feedback_label = UI.label("Pilih jawabanmu ya!", 36, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	feedback_label.position = Vector2(40, 8)
	feedback_label.size = Vector2(880, 50)
	bar.add_child(feedback_label)
	explain_label = UI.label("", 24, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	explain_label.position = Vector2(40, 54)
	explain_label.size = Vector2(880, 36)
	bar.add_child(explain_label)
	var last_level := level >= SaveManager.LEVELS - 1
	var caption := "Selesai" if last_level else "Lanjut"
	next_button = UI.button(caption, UI.C_GREEN, Vector2(230, 74), UI.icon(UI.I_NEXT), 32, Color.WHITE)
	next_button.position = Vector2(950, 12)
	next_button.visible = false
	next_button.pressed.connect(_on_next)
	bar.add_child(next_button)


## Membuat tombol jawaban emosi. Warna tetap terlihat walau tombol dikunci.
## icon_tex (opsional) menampilkan ikon di samping nama emosi.
func _answer_button(emotion: int, size: Vector2, pos: Vector2, font_size: int = 36, icon_tex: Texture2D = null) -> Button:
	var e: Dictionary = UI.EMOTIONS[emotion]
	var b := UI.button(String(e["name"]), e["color"], size, icon_tex, font_size, UI.C_TEXT, false, true)
	b.position = pos
	var idx := emotion
	b.pressed.connect(func() -> void:
		_on_answer(idx, b))
	# speaker: dengar nama emosi ini tanpa memilihnya sebagai jawaban
	var d := minf(size.y - 16.0, 52.0)
	UI.emotion_speaker(b, emotion, Vector2(size.x - d - 14.0, (size.y - d) * 0.5), d)
	stage.add_child(b)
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
	feedback_label.add_theme_color_override("font_color", Color("#E0762A"))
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
	_complete_level(button.position + button.size * 0.5)


## Bagian bersama saat level selesai: simpan bintang, suara apresiasi, tombol Lanjut.
## Dipakai oleh _on_correct() dan oleh aktivitas yang punya cara menang sendiri (Cocokkan Emosi).
func _complete_level(burst_center: Vector2, play_correct_sfx: bool = true) -> void:
	solved = true
	var earned_star := SaveManager.complete_level(activity, level)
	star_label.text = str(SaveManager.total_stars)
	if play_correct_sfx:
		AudioManager.play_sfx("correct")
	var praise_voices: Array[String] = ["vo_correct"]
	if earned_star:
		praise_voices.append("vo_star_reward")
	AudioManager.play_voice_sequence(praise_voices, 0.2)
	feedback_label.text = _success_text()
	feedback_label.add_theme_color_override("font_color", Color("#4C9A2A"))
	explain_label.text = _explain_text()
	UI.star_burst(stage, burst_center, 14)
	next_button.visible = true
	UI.pop_in(next_button)
	UI.float_loop(next_button, 6.0, 1.1)
	_after_correct()


func _success_text() -> String:
	return "Hebat! Kamu benar!"


func _explain_text() -> String:
	return String(UI.EMOTIONS[correct_emotion]["explain"])


func _on_next() -> void:
	if next_busy:
		return
	next_busy = true
	next_button.disabled = true
	await AudioManager.play_voice_and_wait("vo_continue")
	if level < SaveManager.LEVELS - 1:
		GameManager.start_level(activity, level + 1)
	elif SaveManager.all_completed():
		GameManager.go("ending")
	else:
		GameManager.go("independent_learning")
