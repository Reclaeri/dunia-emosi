extends "res://scripts/activity_base.gd"
## Aktivitas 3 - Kenali Situasi: gambar "sebelum" berganti "sesudah" setelah jawaban benar.

var before_rect: TextureRect
var after_rect: TextureRect


func _instruction_voice() -> String:
	return "vo_recognize_situation"


func _intro_voice_sequence() -> Array[String]:
	var situation_keys: Array[String] = [
		"vo_situation_happy",
		"vo_situation_sad",
		"vo_situation_angry",
		"vo_situation_scared",
		"vo_situation_surprised",
	]
	var voices: Array[String] = []
	voices.append(_instruction_voice())
	voices.append(situation_keys[level])
	voices.append("vo_choose_answer")
	return voices


func _question_voice() -> String:
	return ""


func _wrong_voice() -> String:
	# Narasi situasi tidak diulang otomatis saat anak menjawab salah.
	return ""


func _on_answer(emotion: int, button: Button) -> void:
	# Anak mulai menjawab setelah narasi situasi selesai.
	if AudioManager.is_voice_playing():
		return
	super._on_answer(emotion, button)


func _build_content() -> void:
	# Level 1..5 = Senang, Sedih, Marah, Takut, Terkejut (indeks EMOTIONS yang sama).
	correct_emotion = level
	wrong_message = "Belum tepat, coba lagi ya!"
	var e: Dictionary = UI.EMOTIONS[correct_emotion]
	_question_pill(String(e["question"]))
	var frame := UI.panel(Vector2(36, 182), Vector2(728, 412), Color.WHITE, 34, UI.C_YELLOW, 6)
	stage.add_child(frame)
	var holder := Control.new()
	holder.position = Vector2(14, 9)
	holder.size = Vector2(700, 394)
	holder.clip_contents = true
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(holder)
	before_rect = _scene_rect(UI.tex(String(e["before"])))
	holder.add_child(before_rect)
	after_rect = _scene_rect(UI.tex(String(e["after"])))
	after_rect.modulate.a = 0.0
	holder.add_child(after_rect)
	var situation_keys: Array[String] = [
		"vo_situation_happy",
		"vo_situation_sad",
		"vo_situation_angry",
		"vo_situation_scared",
		"vo_situation_surprised",
	]
	var speaker := UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_BLUE, 68.0)
	speaker.position = Vector2(680, 500)
	speaker.pressed.connect(func() -> void:
		AudioManager.replay_voice(situation_keys[level]))
	stage.add_child(speaker)
	for i in range(5):
		_answer_button(i, Vector2(440, 70), Vector2(800, 186 + i * 81), 36)


func _scene_rect(texture: Texture2D) -> TextureRect:
	var r := TextureRect.new()
	r.texture = texture
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.position = Vector2.ZERO
	r.size = Vector2(700, 394)
	return r


func _after_correct() -> void:
	# Jawaban sudah dikunci oleh _on_correct(). Crossfade sebelum -> sesudah.
	var tw := create_tween()
	tw.tween_property(after_rect, "modulate:a", 1.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void:
		before_rect.visible = false)
