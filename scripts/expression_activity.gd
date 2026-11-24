extends "res://scripts/activity_base.gd"
## Aktivitas 1 - Tebak Emosi: lihat ekspresi lalu pilih satu dari lima emosi.

const ORDER := [0, 1, 2, 3, 4]


func _instruction_voice() -> String:
	return "vo_guess_expression"


func _build_content() -> void:
	correct_emotion = ORDER[level]
	_question_pill("Emosi apa yang sedang ditunjukkan anak ini?")
	var frame := UI.panel(Vector2(70, 185), Vector2(540, 405), Color("#DCEBFF"), 70, Color.WHITE, 6)
	frame.clip_contents = true
	stage.add_child(frame)
	var face := TextureRect.new()
	face.texture = UI.char_crop(correct_emotion)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.position = Vector2(60, 8)
	face.size = Vector2(420, 470)
	frame.add_child(face)
	UI.float_loop(face, 8.0, 2.0)
	UI.deco(stage, UI.D_STAR_S, Vector2(30, 190), Vector2(50, 46), -12.0)
	UI.deco(stage, UI.D_SPARK, Vector2(600, 200), Vector2(40, 52), 8.0)
	for i in range(5):
		_answer_button(i, Vector2(540, 72), Vector2(690, 185 + i * 83))
