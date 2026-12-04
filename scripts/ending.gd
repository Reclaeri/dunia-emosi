extends Control
## Halaman ending untuk SATU menu Belajar Mandiri, tampil setelah level terakhir menu itu selesai
## (menu yang dimaksud = GameManager.current_activity). Tidak lagi butuh 25 bintang.
## Balon naik, hati/bintang melayang di belakang karakter yang melompat girang, pita "Hebat!" jatuh
## memantul, teks "diketik" selama rekaman berbunyi, jumlah bintang menghitung naik, dan confetti.

const UI = preload("res://scripts/ui_kit.gd")

## Pesan ending tiap menu (teks saja; rekaman yang diputar tetap "Kamu mendapat bintang!").
const MESSAGES := [
	"Kamu sudah menyelesaikan Tebak Emosi. Kamu pandai mengenali ekspresi wajah!",
	"Kamu sudah menyelesaikan Cocokkan Emosi. Kamu pandai mencocokkan gambar dengan perasaannya!",
	"Kamu sudah menyelesaikan Kenali Situasi. Kamu pandai menebak perasaan dari situasinya!",
	"Kamu sudah menyelesaikan Apa yang Harus Aku Lakukan? Kamu tahu tindakan yang baik!",
	"Kamu sudah menyelesaikan Urutkan Ceritanya. Kamu pandai menyusun cerita dengan urutan yang benar!",
]

var activity := 0
var _restarting := false
var msg: Label
var type_tween: Tween


func _ready() -> void:
	activity = clampi(GameManager.current_activity, 0, SaveManager.ACTIVITIES - 1)
	UI.background(self, UI.BG_END)
	var stage := UI.stage(self)
	# balon naik pelan di seluruh layar
	UI.rise_particles(stage, UI.D_BALLOONS, 8, Rect2(0, 0, 1280, 780), Vector2(60, 84), Vector2(12.0, 20.0))
	var card := UI.panel(Vector2(520, 110), Vector2(720, 560), Color(1, 0.96, 0.9, 0.82), 60, UI.C_YELLOW, 5)
	stage.add_child(card)
	UI.pop_in(card, 0.1)
	# hati dan bintang melayang di belakang karakter
	UI.emotion_fx(stage, 0, Rect2(30, 110, 470, 580))
	var ch := TextureRect.new()
	ch.texture = UI.char_tex(0)
	ch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch.position = Vector2(70, 90)
	ch.size = Vector2(420, 620)
	stage.add_child(ch)
	var arrive := UI.fly_in(ch, Vector2(-520, 0), 0.2, 0.8)
	arrive.finished.connect(func() -> void:
		UI.emotion_idle(ch, 0))
	var star_pos := [Vector2(40, 130), Vector2(430, 110), Vector2(20, 470), Vector2(440, 520), Vector2(250, 40)]
	var star_size := [70.0, 56.0, 64.0, 80.0, 48.0]
	for i in range(star_pos.size()):
		var s := UI.deco(stage, UI.D_STAR if i % 2 == 0 else UI.D_STAR_S, star_pos[i], Vector2(star_size[i], star_size[i]), randf_range(-20.0, 20.0))
		UI.float_loop(s, 10.0, 1.2 + 0.2 * i)
		UI.twinkle_field(stage, [UI.D_SPARKLE], 1, Rect2(star_pos[i].x - 20.0, star_pos[i].y - 20.0, 100, 100), Vector2(24, 30))
	_build_ribbon(stage)
	_build_message(stage)
	_build_total(stage)
	_build_buttons(stage)
	UI.confetti(stage, 70)
	AudioManager.play_voice("vo_star_reward")   # "Kamu mendapat bintang!"
	_type_message()


func _type_message() -> void:
	msg.text = String(MESSAGES[activity])
	msg.visible_ratio = 1.0
	var seconds := AudioManager.voice_length("vo_star_reward")
	if seconds <= 0.0:
		seconds = 3.0
	type_tween = UI.type_text(msg, seconds)


func _build_ribbon(stage: Control) -> void:
	var tail_l := UI.panel(Vector2(560, 170), Vector2(90, 90), Color("#3E9A32"), 14, Color("#2B7524"), 3, false)
	tail_l.rotation_degrees = -8.0
	stage.add_child(tail_l)
	var tail_r := UI.panel(Vector2(1100, 170), Vector2(90, 90), Color("#3E9A32"), 14, Color("#2B7524"), 3, false)
	tail_r.rotation_degrees = 8.0
	stage.add_child(tail_r)
	var ribbon := UI.pill("Hebat!", Vector2(590, 140), Vector2(560, 130), Color("#55B947"), 88, Color.WHITE)
	ribbon.pivot_offset = ribbon.size * 0.5
	ribbon.rotation_degrees = -3.0
	UI.outline(ribbon.get_meta("label") as Label, Color("#2B7524"), 12)
	stage.add_child(ribbon)
	# pita dan ekornya jatuh memantul bersama, lalu pita bergoyang
	UI.fly_in(tail_l, Vector2(0, -400), 0.35, 0.9, Tween.TRANS_BOUNCE)
	UI.fly_in(tail_r, Vector2(0, -400), 0.35, 0.9, Tween.TRANS_BOUNCE)
	var drop := UI.fly_in(ribbon, Vector2(0, -400), 0.3, 0.9, Tween.TRANS_BOUNCE)
	drop.finished.connect(func() -> void:
		UI.sway(ribbon, 1.5, 2.6, -3.0)
		UI.star_burst(stage, Vector2(870, 205), 12))


func _build_message(stage: Control) -> void:
	msg = UI.label("", 32, UI.C_TEXT)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.position = Vector2(590, 300)
	msg.size = Vector2(560, 150)
	stage.add_child(msg)


## Baris "bintang + jumlah": angka menghitung naik dari 0.
func _build_total(stage: Control) -> void:
	var total_row := HBoxContainer.new()
	total_row.alignment = BoxContainer.ALIGNMENT_CENTER
	total_row.add_theme_constant_override("separation", 14)
	total_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	total_row.position = Vector2(590, 466)
	total_row.size = Vector2(560, 60)
	stage.add_child(total_row)
	var total_star := TextureRect.new()
	total_star.texture = UI.decor(UI.D_STAR_S)
	total_star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	total_star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	total_star.custom_minimum_size = Vector2(48, 48)
	total_star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	total_row.add_child(total_star)
	var total := UI.label("Bintang: 0 dari %d" % SaveManager.LEVELS, 34, UI.C_TEXT)
	total.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	total_row.add_child(total)
	var target: int = SaveManager.done_count(activity)
	var counter := create_tween()
	counter.tween_interval(1.0)
	var count_step := func(v: float) -> void:
		total.text = "Bintang: %d dari %d" % [int(round(v)), SaveManager.LEVELS]
	counter.tween_method(count_step, 0.0, float(target), 1.2)
	UI.fly_in(total_row, Vector2(0, 60), 0.9, 0.5)


func _build_buttons(stage: Control) -> void:
	var again := UI.button("Main Lagi", UI.C_GREEN, Vector2(240, 80), UI.icon(UI.I_REFRESH), 34, Color.WHITE)
	again.position = Vector2(560, 550)
	again.pressed.connect(func() -> void:
		_go_play_again())
	stage.add_child(again)
	UI.pop_in(again, 1.3)
	UI.float_loop_delayed(again, 5.0, 1.3, 2.0)
	var home := UI.button("Belajar Mandiri", UI.C_BLUE, Vector2(340, 80), UI.icon(UI.I_HOME), 30, Color.WHITE)
	home.position = Vector2(820, 550)
	home.pressed.connect(func() -> void:
		GameManager.go("independent_learning"))
	stage.add_child(home)
	UI.pop_in(home, 1.45)
	UI.float_loop_delayed(home, 5.0, 1.5, 2.2)


func _go_play_again() -> void:
	if _restarting:
		return
	_restarting = true
	# hanya menu ini yang diulang dari level 1; menu lain dan pengaturan suara tidak berubah
	SaveManager.reset_activity(activity)
	GameManager.reshuffle_activity(activity)
	await AudioManager.play_voice_and_wait("vo_play_again")
	GameManager.start_level(activity, 0)
