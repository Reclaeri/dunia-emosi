extends Control
## Gameplay "Apa yang Harus Aku Lakukan?" - satu script untuk kelima level.
## Isi level (narasi, pertanyaan, pilihan, audio, gambar) dibaca dari story_data.gd
## berdasarkan GameManager.current_level.
##
## Alur: narasi + voice-over -> pertanyaan + 3 pilihan -> (pilih, dengar, konfirmasi)
##       -> salah: respons ramah, boleh coba lagi / benar: bintang + ilustrasi penyelesaian
##       -> Lanjut ke cerita berikutnya atau kembali ke daftar cerita.

const UI = preload("res://scripts/ui_kit.gd")
const VT = preload("res://scripts/voice_text.gd")
const Data = preload("res://scripts/apa_yang_harus_aku_lakukan/story_data.gd")

enum Phase { NARRATION, QUESTION, SOLVED }

const NARR_POS := Vector2(60, 486)
const NARR_SIZE := Vector2(1160, 200)
const Q_POS := Vector2(60, 446)
const Q_SIZE := Vector2(870, 86)
const CONFIRM_POS := Vector2(950, 446)
const CONFIRM_SIZE := Vector2(270, 86)
const ANS_Y := 548.0
const ANS_SIZE := Vector2(372, 154)
const ANS_GAP := 22.0
const SOLVED_POS := Vector2(60, 532)
const SOLVED_SIZE := Vector2(1160, 150)

const COLOR_WRONG := Color("#E0762A")
const COLOR_GOOD := Color("#4C9A2A")

var stage: Control
var level := 0
var phase: int = Phase.NARRATION
var flow := 0              # naik setiap alur narasi/pertanyaan dimulai ulang -> membatalkan alur lama
var feedback_token := 0
var selected := -1         # posisi kartu (0..2) yang sedang dipilih
var perm: Array[int] = []  # perm[posisi kartu] = nomor pilihan pada data cerita (diacak tiap level dimulai)
var busy := false
var nav_busy := false
var type_tween: Tween      # teks narasi/pertanyaan "diketik" selama suara berbunyi

var problem_rect: TextureRect
var solution_rect: TextureRect
var star_icons: Array = []

var narration_panel: Panel
var narration_label: Label
var question_row: Control
var question_label: Label
var question_pill: Panel
var confirm_button: Button
var answers_row: Control
var answer_cards: Array[Button] = []
var solved_panel: Panel
var solved_label: Label
var next_button: Button


func _ready() -> void:
	level = clampi(GameManager.current_level, 0, Data.COUNT - 1)
	# Posisi jawaban diacak supaya jawaban benar tidak selalu di kartu A.
	perm = [0, 1, 2]
	perm.shuffle()
	# Ilustrasi menjadi latar penuh layar; ilustrasi penyelesaian menunggu di atasnya (transparan).
	problem_rect = UI.background(self, Data.problem_image(level))
	solution_rect = UI.background(self, Data.solution_image(level))
	solution_rect.modulate.a = 0.0
	stage = UI.stage(self)
	UI.twinkle_field(stage, [UI.D_SPARKLE, UI.D_SPARK], 8, Rect2(40, 120, 1200, 320), Vector2(20, 34))
	_build_header()
	_build_narration()
	_build_question_row()
	_build_answers()
	_build_solved_panel()
	AudioManager.voice_started.connect(_on_voice_started)
	_start_narration()


func _exit_tree() -> void:
	if AudioManager.voice_started.is_connected(_on_voice_started):
		AudioManager.voice_started.disconnect(_on_voice_started)


## Teks pujian mengikuti rekaman yang sedang diputar (mis. "Kamu mendapat bintang!").
func _on_voice_started(key: String) -> void:
	if phase != Phase.SOLVED:
		return
	var t := VT.of(key)
	if t == "" or key.get_file().get_basename() == "vo_continue":
		return
	solved_label.text = t


## Mengetik teks selama lama rekaman; tanpa rekaman teks langsung tampil utuh.
func _type_for(label: Label, voice_path: String) -> void:
	if type_tween != null and type_tween.is_valid():
		type_tween.kill()
	label.visible_ratio = 1.0
	var seconds := AudioManager.voice_length(voice_path)
	if seconds > 0.0:
		type_tween = UI.type_text(label, seconds * 0.92)


func _show_full(label: Label) -> void:
	if type_tween != null and type_tween.is_valid():
		type_tween.kill()
	label.visible_ratio = 1.0


# ------------------------------------------------------------------ pembantu waktu & suara

## Menunggu tanpa error bila scene sudah dilepas (Timer ikut terhapus bersama scene).
func _wait(seconds: float) -> void:
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = maxf(seconds, 0.01)
	add_child(t)
	t.start()
	await t.timeout
	t.queue_free()


## Memutar satu voice-over lalu menunggu sampai selesai (atau alur dibatalkan).
## Bila file belum ada, menunggu fallback detik agar alur tetap berjalan.
func _speak(path: String, fallback: float, my_flow: int) -> void:
	if AudioManager.has_voice(path):
		AudioManager.play_voice(path)
		await _wait(0.25)
		var waited := 0.0
		while my_flow == flow and AudioManager.is_voice_playing() and waited < 60.0:
			await _wait(0.1)
			waited += 0.1
	else:
		await _wait(fallback)


func _play(path: String) -> void:
	AudioManager.play_voice(path)


# ------------------------------------------------------------------ header

func _build_header() -> void:
	var home := UI.round_button(UI.icon(UI.I_HOME), UI.C_YELLOW, 78.0)
	home.position = Vector2(28, 20)
	home.pressed.connect(_go_back)
	stage.add_child(home)

	var badge := UI.panel(Vector2(400, 12), Vector2(480, 96), UI.C_YELLOW, 42, UI.C_YELLOW.darkened(0.25), 4)
	stage.add_child(badge)
	var title := UI.label("Apa yang Harus Aku Lakukan?", 28, UI.C_TEXT)
	title.position = Vector2(10, 6)
	title.size = Vector2(460, 44)
	badge.add_child(title)
	var level_pill := UI.pill("Level %d" % (level + 1), Vector2(150, 54), Vector2(180, 34), UI.C_CREAM, 24)
	badge.add_child(level_pill)
	UI.fly_in(badge, Vector2(0, -130), 0.0, 0.7)
	UI.breathe(badge, 0.02, 2.6, 0.9)
	UI.pop_in(home, 0.1)

	star_icons = UI.level_stars(stage, Data.ACTIVITY, Vector2(900, 22))


func _go_back() -> void:
	GameManager.go("independent_learning")


# ------------------------------------------------------------------ narasi

func _build_narration() -> void:
	narration_panel = UI.panel(NARR_POS, NARR_SIZE, UI.C_CREAM, 44, UI.C_YELLOW, 4)
	stage.add_child(narration_panel)
	UI.fly_in(narration_panel, Vector2(0, 280), 0.3, 0.65)
	var speaker := UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_YELLOW, 70.0)
	speaker.position = Vector2(26, 65)
	speaker.pressed.connect(_start_narration)
	narration_panel.add_child(speaker)
	UI.float_loop_delayed(speaker, 5.0, 1.3, 1.2)
	narration_label = UI.label(String(Data.story(level)["narration"]), 32, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	narration_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	narration_label.position = Vector2(116, 12)
	narration_label.size = Vector2(840, 176)
	narration_panel.add_child(narration_label)
	var skip := UI.round_button(UI.icon(UI.I_NEXT), UI.C_GREEN, 76.0)
	skip.position = Vector2(1056, 62)
	skip.pressed.connect(_skip_narration)
	narration_panel.add_child(skip)


func _start_narration() -> void:
	flow += 1
	var my_flow := flow
	phase = Phase.NARRATION
	selected = -1
	narration_panel.visible = true
	question_row.visible = false
	answers_row.visible = false
	var narration: String = String(Data.story(level)["narration"])
	await _wait(0.45)
	if my_flow != flow:
		return
	_type_for(narration_label, Data.voice(level, "intro"))
	await _speak(Data.voice(level, "intro"), 4.0 + narration.length() * 0.06, my_flow)
	# Cek dulu: bila narasi sudah dilewati, jangan sentuh type_tween (sekarang milik animasi teks pertanyaan).
	if my_flow != flow:
		return
	_show_full(narration_label)
	_show_question()


func _skip_narration() -> void:
	if phase != Phase.NARRATION:
		return
	flow += 1
	AudioManager.stop_voice()
	_show_full(narration_label)
	_show_question()


# ------------------------------------------------------------------ pertanyaan & pilihan

func _build_question_row() -> void:
	question_row = Control.new()
	question_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	question_row.visible = false
	stage.add_child(question_row)

	question_pill = UI.panel(Q_POS, Q_SIZE, UI.C_CREAM, 43, UI.C_YELLOW, 4)
	question_row.add_child(question_pill)
	var speaker := UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_YELLOW, 62.0)
	speaker.position = Vector2(16, 12)
	speaker.pressed.connect(func() -> void:
		AudioManager.replay_voice(Data.voice(level, "question")))
	question_pill.add_child(speaker)
	question_label = UI.label(String(Data.story(level)["question"]), 28, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	question_label.position = Vector2(94, 4)
	question_label.size = Vector2(760, 78)
	question_pill.add_child(question_label)

	confirm_button = UI.button("Pilih Ini!", UI.C_GREEN, CONFIRM_SIZE, null, 34, Color.WHITE)
	confirm_button.position = CONFIRM_POS
	confirm_button.visible = false
	confirm_button.pressed.connect(_on_confirm)
	question_row.add_child(confirm_button)


func _build_answers() -> void:
	answers_row = Control.new()
	answers_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	answers_row.visible = false
	stage.add_child(answers_row)
	var choices: Array = Data.story(level)["choices"]
	for i in range(3):
		_build_answer_card(i, String(choices[perm[i]]))


func _style_card(b: Button, i: int, picked: bool) -> void:
	var color: Color = Data.CHOICE_COLORS[i]
	var bg := color.lightened(0.78)
	var edge := color.darkened(0.1)
	var w := 6
	if picked:
		bg = color.lightened(0.55)
		edge = color.darkened(0.4)
		w = 10
	b.add_theme_stylebox_override("normal", UI.box(bg, 36, edge, w))
	b.add_theme_stylebox_override("hover", UI.box(bg.lightened(0.1), 36, edge, w))
	b.add_theme_stylebox_override("pressed", UI.box(bg.darkened(0.05), 36, edge, w))
	b.add_theme_stylebox_override("disabled", UI.box(bg, 36, edge, w))


func _build_answer_card(i: int, text: String) -> void:
	var color: Color = Data.CHOICE_COLORS[i]
	var b := Button.new()
	b.name = "AnswerButton%s" % String(Data.CHOICE_LETTERS[i])
	b.position = Vector2(60.0 + i * (ANS_SIZE.x + ANS_GAP), ANS_Y)
	b.size = ANS_SIZE
	b.custom_minimum_size = ANS_SIZE
	b.pivot_offset = ANS_SIZE * 0.5
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_style_card(b, i, false)
	UI._wire_button(b)
	var idx := i
	b.pressed.connect(func() -> void:
		_on_card_pressed(idx))
	answers_row.add_child(b)
	# Gambar pilihan (opsional): dipakai bila file-nya ada di assets/.../choices/
	var image_path := Data.choice_image(level, perm[i])
	var has_image := ResourceLoader.exists(image_path)
	if has_image:
		var pic := UI.picture(UI.tex(image_path), Vector2(96, 96), false)
		pic.position = Vector2(ANS_SIZE.x - 96.0 - 12.0, 14.0)
		b.add_child(pic)

	var letter := UI.pill(String(Data.CHOICE_LETTERS[i]), Vector2(16, 16), Vector2(54, 54), color, 32)
	b.add_child(letter)
	var speaker := UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_YELLOW, 58.0)
	speaker.position = Vector2(14, ANS_SIZE.y - 14.0 - 58.0)
	speaker.pressed.connect(func() -> void:
		_play(Data.choice_voice(level, perm[idx])))
	b.add_child(speaker)
	var label := UI.label(text, 26, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position = Vector2(84, 10)
	var text_w := ANS_SIZE.x - 84.0 - 14.0 - (108.0 if has_image else 0.0)
	label.size = Vector2(text_w, ANS_SIZE.y - 20.0)
	b.add_child(label)
	answer_cards.append(b)


func _show_question() -> void:
	phase = Phase.QUESTION
	narration_panel.visible = false
	question_label.text = String(Data.story(level)["question"])
	question_label.add_theme_color_override("font_color", UI.C_TEXT)
	confirm_button.visible = false
	question_row.visible = true
	answers_row.visible = true
	question_row.modulate.a = 0.0
	answers_row.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(question_row, "modulate:a", 1.0, 0.35)
	tw.tween_property(answers_row, "modulate:a", 1.0, 0.35)
	for k in range(answer_cards.size()):
		UI.pop_in(answer_cards[k], 0.12 * float(k))
	_type_for(question_label, Data.voice(level, "question"))
	_play(Data.voice(level, "question"))


func _set_selected(i: int) -> void:
	selected = i
	for k in range(answer_cards.size()):
		_style_card(answer_cards[k], k, k == i)


## Menekan kartu = memilih + mendengar pilihan itu. Jawaban baru ditentukan saat "Pilih Ini!".
func _on_card_pressed(i: int) -> void:
	if phase != Phase.QUESTION or busy:
		return
	answer_cards[i].modulate = Color.WHITE
	_set_selected(i)
	UI.pulse_once(answer_cards[i], 1.05)
	_play(Data.choice_voice(level, perm[i]))
	if not confirm_button.visible:
		confirm_button.visible = true
		UI.pop_in(confirm_button)


func _on_confirm() -> void:
	if phase != Phase.QUESTION or busy or selected < 0:
		return
	if perm[selected] == Data.correct_index(level):
		_on_correct()
	else:
		_on_wrong()


func _on_wrong() -> void:
	var card := answer_cards[selected]
	AudioManager.play_sfx("wrong")
	AudioManager.play_voice("vo_try_again")
	UI.shake(card)
	card.modulate = Color(1, 1, 1, 0.55)
	_set_selected(-1)
	confirm_button.visible = false
	_show_full(question_label)
	question_label.text = VT.of("vo_try_again")
	question_label.add_theme_color_override("font_color", COLOR_WRONG)
	feedback_token += 1
	var token := feedback_token
	await _wait(4.5)
	if token != feedback_token or phase != Phase.QUESTION:
		return
	question_label.text = String(Data.story(level)["question"])
	question_label.add_theme_color_override("font_color", UI.C_TEXT)


func _on_correct() -> void:
	busy = true
	phase = Phase.SOLVED
	flow += 1
	feedback_token += 1
	var card := answer_cards[selected]
	for k in range(answer_cards.size()):
		answer_cards[k].disabled = true
		if k != selected:
			answer_cards[k].modulate = Color(1, 1, 1, 0.45)
	card.add_theme_stylebox_override("disabled", UI.box(Color("#DDF7BE"), 36, Color("#3FBF4F"), 10))
	confirm_button.visible = false
	_show_full(question_label)
	question_label.text = VT.of("vo_correct")
	question_label.add_theme_color_override("font_color", COLOR_GOOD)
	AudioManager.play_sfx("correct")
	UI.star_burst(stage, card.position + card.size * 0.5, 14)
	UI.confetti_once(stage, 36)
	UI.pulse_once(card, 1.08)
	UI.praise_badge(stage, "Hebat!", Vector2(640, 300))
	SaveManager.complete_level(Data.ACTIVITY, level)
	UI.refresh_level_stars(star_icons, Data.ACTIVITY, level)
	AudioManager.play_voice("vo_correct")   # pujian singkat; bintang tampil lewat animasi
	await _wait(1.3)
	_show_solution()


# ------------------------------------------------------------------ ilustrasi penyelesaian

func _build_solved_panel() -> void:
	solved_panel = UI.panel(SOLVED_POS, SOLVED_SIZE, UI.C_CREAM, 44, UI.C_GREEN, 5)
	solved_panel.visible = false
	stage.add_child(solved_panel)

	solved_label = UI.label(VT.of("vo_correct"), 30, COLOR_GOOD, HORIZONTAL_ALIGNMENT_LEFT)
	solved_label.position = Vector2(34, 18)
	solved_label.size = Vector2(740, 48)
	solved_panel.add_child(solved_label)
	var caption := UI.label(String(Data.story(level)["solution"]), 22, UI.C_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.position = Vector2(34, 70)
	caption.size = Vector2(740, 68)
	solved_panel.add_child(caption)

	var last_level := level >= Data.COUNT - 1
	var caption_next := "Selesai" if last_level else "Lanjut"
	next_button = UI.button(caption_next, UI.C_GREEN, Vector2(300, 84), UI.icon(UI.I_NEXT), 34, Color.WHITE)
	next_button.name = "ButtonContinue"
	next_button.position = Vector2(810, 33)
	next_button.pressed.connect(_on_next)
	solved_panel.add_child(next_button)


func _show_solution() -> void:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(solution_rect, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(question_row, "modulate:a", 0.0, 0.35)
	tw.tween_property(answers_row, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(func() -> void:
		question_row.visible = false
		answers_row.visible = false
		problem_rect.visible = false)
	solved_panel.visible = true
	UI.pop_in(solved_panel, 0.25)
	UI.float_loop(next_button, 5.0, 1.2)


func _on_next() -> void:
	if nav_busy:
		return
	nav_busy = true
	next_button.disabled = true
	flow += 1
	AudioManager.stop_voice()   # langsung pindah, tanpa menunggu suara "Ayo, kita lanjut!"
	if level < Data.COUNT - 1:
		GameManager.start_level(Data.ACTIVITY, level + 1)
	else:
		GameManager.go("ending")   # ending khusus menu ini (GameManager.current_activity)
