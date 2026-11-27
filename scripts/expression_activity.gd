extends "res://scripts/activity_base.gd"
## Aktivitas 1 - Tebak Emosi: lihat ekspresi lalu pilih satu dari lima emosi.
## Tanda tanya berkedip di sekitar bingkai; setelah benar, karakter bersorak dan efek emosinya muncul.

var frame: Panel
var face: TextureRect
var q_marks: Control


func _instruction_voice() -> String:
	return "vo_guess_expression"


func _build_content() -> void:
	# Urutan emosi diacak per sesi (GameManager), jadi jawaban tidak bisa ditebak dari pola.
	correct_emotion = GameManager.emotion_for_level(activity, level)
	_question_pill(VT.of("vo_question_emotion"))
	frame = UI.panel(Vector2(70, 185), Vector2(540, 405), Color("#DCEBFF"), 70, Color.WHITE, 6)
	frame.clip_contents = true
	stage.add_child(frame)
	UI.pop_in(frame, 0.2)
	# garis tepi bingkai berdenyut kuning-putih (tidak membocorkan warna jawaban)
	var sb := frame.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		var ring := frame.create_tween().set_loops()
		ring.tween_property(sb, "border_color", UI.C_YELLOW, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		ring.tween_property(sb, "border_color", Color.WHITE, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# wadah yang melayang pelan; karakter di dalamnya bebas bersorak
	var holder := Control.new()
	holder.size = frame.size
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(holder)
	face = TextureRect.new()
	face.texture = UI.char_crop(correct_emotion)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.position = Vector2(60, 40)
	face.size = Vector2(420, 470)
	holder.add_child(face)
	UI.float_loop_delayed(holder, 8.0, 2.0, 0.6)
	# tanda tanya berkedip di luar bingkai
	q_marks = Control.new()
	q_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(q_marks)
	var spots := [Vector2(28, 210), Vector2(572, 236), Vector2(36, 500), Vector2(566, 520)]
	for k in range(spots.size()):
		var l := UI.label("?", 60, UI.C_PURPLE)
		UI.outline(l, Color.WHITE, 10)
		l.size = Vector2(44, 84)
		l.position = spots[k]
		q_marks.add_child(l)
		UI.twinkle(l, 1.5, 0.3 * float(k))
	UI.deco(stage, UI.D_STAR_S, Vector2(30, 190), Vector2(50, 46), -12.0)
	UI.deco(stage, UI.D_SPARK, Vector2(600, 200), Vector2(40, 52), 8.0)
	_build_answer_column(690.0, 540.0)


func _after_correct() -> void:
	# tanda tanya menghilang, karakter bersorak, efek emosi muncul di dalam bingkai
	var fade := q_marks.create_tween()
	fade.tween_property(q_marks, "modulate:a", 0.0, 0.3)
	UI.cheer(face)
	var fx := UI.emotion_fx(frame, correct_emotion, Rect2(8, 8, frame.size.x - 16, frame.size.y - 16))
	frame.move_child(fx, 0)
