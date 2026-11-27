extends Control
## Gameplay "Urutkan Ceritanya" - satu script untuk kelima level.
## Tiga gambar (masalah, tindakan, penyelesaian) tampil acak di bawah. Anak mengetuk gambar
## untuk menaruhnya ke slot Pertama / Lalu / Terakhir (ketuk lagi untuk mengembalikan),
## lalu menekan "Cek Urutan!". Salah: gambar yang keliru kembali dengan ramah. Benar: bintang.

const UI = preload("res://scripts/ui_kit.gd")
const VT = preload("res://scripts/voice_text.gd")
const Data = preload("res://scripts/urutkan_cerita/sequence_data.gd")

const PIECE_SIZE := Vector2(360, 202)
const GAP := 44.0
const SLOT_Y := 176.0
const TRAY_Y := 470.0
const STATUS_Y := 390.0

const COLOR_GOOD := Color("#4C9A2A")
const COLOR_WRONG := Color("#E0762A")
const SLOT_COLORS := [Color("#FFC94A"), Color("#69A9F5"), Color("#91D65B")]
## Kemiringan kecil gambar di tray (lurus saat sudah di slot).
const TILTS := [-2.5, 1.8, -1.5]

var stage: Control
var level := 0
var flow := 0
var feedback_token := 0
var busy := false
var solved := false
var nav_busy := false
var input_ready := false

var star_icons: Array = []
var count := 3                      # jumlah gambar pada level ini (2 untuk level 1-2, 3 setelahnya)
var steps: Array[int] = []          # langkah cerita yang dipakai: [0, 2] atau [0, 1, 2]
var order: Array[int] = []          # order[p] = slot yang benar (0..count-1) untuk potongan p
var pieces: Array[Button] = []
var slot_of: Array[int] = []        # slot yang ditempati potongan p (-1 = di tray)
var slot_piece: Array[int] = []     # potongan yang ada di slot s (-1 = kosong)
var number_badges: Array[Control] = []
var status_label: Label
var confirm_button: Button
var next_button: Button


func _ready() -> void:
	level = clampi(GameManager.current_level, 0, Data.COUNT - 1)
	steps = Data.steps_for(level)
	count = steps.size()
	for _i in range(count):
		slot_of.append(-1)
		slot_piece.append(-1)
	UI.background(self, UI.BG_LEARN)
	stage = UI.stage(self)
	UI.ambient_indoor(stage)
	_build_header()
	_build_instruction()
	_build_slots()
	_build_pieces()
	_build_status()
	# teks status mengikuti suara yang sedang diputar (Pertama / Lalu / Terakhir, pujian, dsb.)
	AudioManager.voice_started.connect(_on_voice_started)
	_start_intro()
	await _wait(0.8)
	input_ready = true


func _exit_tree() -> void:
	if AudioManager.voice_started.is_connected(_on_voice_started):
		AudioManager.voice_started.disconnect(_on_voice_started)


func _on_voice_started(key: String) -> void:
	var t := VT.of(key)
	if t == "" or status_label == null:
		return
	var k := key.get_file().get_basename()
	if not k.begins_with("vo_seq_") and k != "vo_star_reward":
		return
	status_label.text = t
	var good := k == "vo_seq_correct" or k == "vo_star_reward"
	var bad := k == "vo_seq_wrong"
	status_label.add_theme_color_override("font_color", COLOR_GOOD if good else (COLOR_WRONG if bad else UI.C_TEXT))
	UI.pulse_once(status_label, 1.08)


# ------------------------------------------------------------------ pembantu

func _wait(seconds: float) -> void:
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = maxf(seconds, 0.01)
	add_child(t)
	t.start()
	await t.timeout
	t.queue_free()


func _speak(path: String, fallback: float, my_flow: int) -> void:
	if AudioManager.has_voice(path):
		AudioManager.play_voice(path)
		await _wait(0.25)
		var waited := 0.0
		while my_flow == flow and AudioManager.is_voice_playing() and waited < 12.0:
			await _wait(0.1)
			waited += 0.1
		if waited >= 12.0:
			AudioManager.stop_voice()   # pengaman: suara tidak boleh berputar terus
	else:
		await _wait(fallback)


## Baris gambar selalu di tengah layar, berapa pun jumlahnya.
func _row_x0() -> float:
	var total := float(count) * PIECE_SIZE.x + float(count - 1) * GAP
	return (1280.0 - total) * 0.5


func _slot_pos(s: int) -> Vector2:
	return Vector2(_row_x0() + s * (PIECE_SIZE.x + GAP), SLOT_Y)


func _tray_pos(p: int) -> Vector2:
	return Vector2(_row_x0() + p * (PIECE_SIZE.x + GAP), TRAY_Y)


func _go_back() -> void:
	GameManager.go("independent_learning")


# ------------------------------------------------------------------ tampilan

func _build_header() -> void:
	var home := UI.round_button(UI.icon(UI.I_HOME), UI.C_YELLOW, 78.0)
	home.position = Vector2(28, 20)
	home.pressed.connect(_go_back)
	stage.add_child(home)
	var badge := UI.panel(Vector2(400, 12), Vector2(480, 96), UI.C_YELLOW, 42, UI.C_YELLOW.darkened(0.25), 4)
	stage.add_child(badge)
	var title := UI.label("Urutkan Ceritanya", 30, UI.C_TEXT)
	title.position = Vector2(10, 6)
	title.size = Vector2(460, 44)
	badge.add_child(title)
	badge.add_child(UI.pill("Level %d" % (level + 1), Vector2(150, 54), Vector2(180, 34), UI.C_CREAM, 24))
	UI.fly_in(badge, Vector2(0, -130), 0.0, 0.7)
	UI.breathe(badge, 0.02, 2.6, 0.9)
	UI.pop_in(home, 0.1)
	star_icons = UI.level_stars(stage, Data.ACTIVITY, Vector2(900, 22))


func _build_instruction() -> void:
	var speaker := UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_YELLOW, 54.0)
	speaker.position = Vector2(128, 113)
	speaker.pressed.connect(_start_intro)
	stage.add_child(speaker)
	var instruction := UI.pill(VT.of("vo_seq_instruction"), Vector2(196, 114), Vector2(900, 52), UI.C_CREAM, 28)
	stage.add_child(instruction)
	UI.fly_in(instruction, Vector2(0, -70), 0.25, 0.55)
	UI.float_loop_delayed(speaker, 4.0, 1.4, 1.0)


func _build_slots() -> void:
	for s in range(count):
		var color: Color = SLOT_COLORS[s if count == 3 else (0 if s == 0 else 2)]
		var slot := UI.panel(_slot_pos(s), PIECE_SIZE, Color(1, 1, 1, 0.55), 30, color, 4, false)
		stage.add_child(slot)
		var word := UI.label(Data.slot_name(count, s), 38, Color(0.36, 0.22, 0.14, 0.4))
		word.position = Vector2(0, 70)
		word.size = Vector2(PIECE_SIZE.x, 60)
		slot.add_child(word)
		slot.add_child(UI.pill(str(s + 1), Vector2(14, 14), Vector2(52, 52), color, 32))
		UI.pop_in(slot, 0.1 * float(s))
		# panah bergambar besar ke slot berikutnya
		if s < count - 1:
			var arrow := UI.picture(UI.icon(UI.I_NEXT), Vector2(60, 60), false)
			arrow.position = Vector2(_slot_pos(s).x + PIECE_SIZE.x + (GAP - 60.0) * 0.5, SLOT_Y + PIECE_SIZE.y * 0.5 - 30.0)
			stage.add_child(arrow)
			var at := arrow.create_tween().set_loops()
			at.tween_property(arrow, "position:x", arrow.position.x + 6.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			at.tween_property(arrow, "position:x", arrow.position.x, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _shuffled_order() -> Array[int]:
	var o: Array[int] = []
	for i in range(count):
		o.append(i)
	for _i in range(20):
		o.shuffle()
		var sorted_already := true
		for k in range(count):
			if o[k] != k:
				sorted_already = false
		if not sorted_already:
			break
	return o


func _build_pieces() -> void:
	order = _shuffled_order()
	for p in range(count):
		var step: int = steps[order[p]]
		var b := Button.new()
		b.name = "Piece%d" % p
		b.position = _tray_pos(p)
		b.size = PIECE_SIZE
		b.custom_minimum_size = PIECE_SIZE
		b.pivot_offset = PIECE_SIZE * 0.5
		b.rotation_degrees = float(TILTS[p % TILTS.size()])
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_stylebox_override("normal", UI.box(UI.C_CREAM, 30, UI.C_YELLOW, 5))
		b.add_theme_stylebox_override("hover", UI.box(UI.C_CREAM.lightened(0.5), 30, UI.C_YELLOW, 6))
		b.add_theme_stylebox_override("pressed", UI.box(UI.C_CREAM.darkened(0.05), 30, UI.C_YELLOW, 5))
		b.add_theme_stylebox_override("disabled", UI.box(UI.C_CREAM, 30, UI.C_YELLOW, 5))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		UI._wire_button(b)
		var idx := p
		b.pressed.connect(func() -> void:
			_on_piece_pressed(idx))
		stage.add_child(b)
		var frame := Panel.new()
		frame.position = Vector2(8, 8)
		frame.size = PIECE_SIZE - Vector2(16, 16)
		frame.clip_contents = true
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_theme_stylebox_override("panel", UI.box(Color.WHITE, 22, Color.WHITE, 0, -1, false))
		b.add_child(frame)
		frame.add_child(UI.picture(UI.tex(Data.image(level, step)), frame.size, true))
		# Suara per gambar bersifat opsional: tombol suara hanya muncul bila filenya ada.
		var voice_path := Data.piece_voice(level, step)
		if AudioManager.has_voice(voice_path):
			var sp := UI.round_button(UI.icon(UI.I_SPEAKER), UI.C_YELLOW, 52.0)
			sp.position = Vector2(PIECE_SIZE.x - 64.0, PIECE_SIZE.y - 64.0)
			sp.pressed.connect(func() -> void:
				AudioManager.play_voice(voice_path))
			b.add_child(sp)
		# angka urutan muncul di gambar setelah ditaruh di slot
		var badge := UI.pill("", Vector2(12, 12), Vector2(64, 64), UI.C_GREEN, 40, Color.WHITE)
		badge.visible = false
		b.add_child(badge)
		number_badges.append(badge)
		pieces.append(b)
		UI.pop_in(b, 0.1 * p)


func _build_status() -> void:
	status_label = UI.label(Data.TAP_HINT, 30, UI.C_TEXT)
	status_label.position = Vector2(50, STATUS_Y)
	status_label.size = Vector2(1180, 62)
	stage.add_child(status_label)

	confirm_button = UI.button("Cek Urutan!", UI.C_GREEN, Vector2(400, 66), null, 34, Color.WHITE)
	confirm_button.name = "ButtonConfirm"
	confirm_button.position = Vector2(440, STATUS_Y - 2.0)
	confirm_button.visible = false
	confirm_button.pressed.connect(_on_confirm)
	stage.add_child(confirm_button)
	UI.float_loop(confirm_button, 4.0, 1.0)

	var last_level := level >= Data.COUNT - 1
	next_button = UI.button("Selesai" if last_level else "Lanjut", UI.C_GREEN, Vector2(300, 66), UI.icon(UI.I_NEXT), 34, Color.WHITE)
	next_button.name = "ButtonContinue"
	next_button.position = Vector2(490, STATUS_Y + 50.0)
	next_button.visible = false
	next_button.pressed.connect(_on_next)
	stage.add_child(next_button)


# ------------------------------------------------------------------ alur

func _start_intro() -> void:
	flow += 1
	var lines: Array[String] = []
	var keys: Array = ["instruction"]
	if Data.PLAY_HINT:
		keys.append("hint")
	for key in keys:
		var path := Data.general(key)
		if AudioManager.has_voice(path):
			lines.append(path)
	if not lines.is_empty():
		AudioManager.play_voice_sequence(lines, 0.3)


func _is_full() -> bool:
	return not slot_piece.has(-1)


func _move_piece(p: int) -> void:
	var target := _tray_pos(p) if slot_of[p] < 0 else _slot_pos(slot_of[p])
	var tw := pieces[p].create_tween().set_parallel(true)
	tw.tween_property(pieces[p], "position", target, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(pieces[p], "rotation_degrees", float(TILTS[p % TILTS.size()]) if slot_of[p] < 0 else 0.0, 0.28)
	_refresh_badge(p)


func _refresh_badge(p: int) -> void:
	var badge := number_badges[p]
	badge.visible = slot_of[p] >= 0
	if badge.visible:
		var lb := badge.get_meta("label") as Label
		lb.text = str(slot_of[p] + 1)


func _return_piece(p: int) -> void:
	if slot_of[p] >= 0:
		slot_piece[slot_of[p]] = -1
		slot_of[p] = -1
	_move_piece(p)


func _update_status() -> void:
	feedback_token += 1
	var full := _is_full()
	confirm_button.visible = full
	status_label.visible = not full
	status_label.text = Data.TAP_HINT
	status_label.add_theme_color_override("font_color", UI.C_TEXT)
	if full and not confirm_button.is_visible_in_tree():
		return
	if full:
		UI.pop_in(confirm_button)


func _on_piece_pressed(p: int) -> void:
	if busy or solved or not input_ready:
		return
	flow += 1
	if slot_of[p] >= 0:
		_return_piece(p)
		_update_status()
	else:
		var s := slot_piece.find(-1)
		if s < 0:
			return
		slot_of[p] = s
		slot_piece[s] = p
		_move_piece(p)
		_update_status()
		# teks status ikut berubah ("Pertama", "Lalu", "Terakhir") lewat voice_started
		AudioManager.play_voice(Data.slot_voice_for(count, s))


func _on_confirm() -> void:
	if busy or solved or not input_ready or not _is_full():
		return
	var all_ok := true
	for s in range(count):
		if order[slot_piece[s]] != s:
			all_ok = false
	if all_ok:
		_on_correct()
	else:
		_on_wrong()


func _on_wrong() -> void:
	busy = true
	flow += 1
	AudioManager.play_sfx("wrong")
	AudioManager.play_voice(Data.general("wrong"))
	confirm_button.visible = false
	status_label.visible = true
	status_label.text = VT.of("vo_seq_wrong")
	status_label.add_theme_color_override("font_color", COLOR_WRONG)
	feedback_token += 1
	var token := feedback_token
	for s in range(count):
		if order[slot_piece[s]] != s:
			UI.shake(pieces[slot_piece[s]])
	await _wait(1.2)
	# Potongan yang sudah benar tetap di tempatnya; yang keliru kembali ke bawah.
	for s in range(count):
		var p := slot_piece[s]
		if p >= 0 and order[p] != s:
			_return_piece(p)
	busy = false
	await _wait(3.0)
	if token != feedback_token or solved:
		return
	_update_status()


func _on_correct() -> void:
	busy = true
	solved = true
	flow += 1
	var my_flow := flow
	feedback_token += 1
	AudioManager.play_sfx("correct")
	UI.star_burst(stage, Vector2(640, 280), 16)
	SaveManager.complete_level(Data.ACTIVITY, level)
	UI.refresh_level_stars(star_icons, Data.ACTIVITY, level)
	confirm_button.visible = false
	status_label.visible = true
	status_label.text = VT.of("vo_seq_correct")
	status_label.add_theme_color_override("font_color", COLOR_GOOD)
	UI.confetti_once(stage, 36)
	UI.praise_badge(stage, "Hebat!", Vector2(640, 300))
	AudioManager.play_voice(Data.general("correct"))   # satu pujian singkat; bintang lewat animasi
	for b in pieces:
		b.disabled = true
	status_label.position.y = STATUS_Y - 6.0
	status_label.size.y = 50.0
	await _wait(0.8)
	if my_flow != flow:
		return
	next_button.visible = true
	UI.pop_in(next_button)
	_replay_story(my_flow)


## Setelah urutan benar, cerita diputar ulang: tiap gambar menyala bergantian dengan
## kata Pertama / Lalu / Terakhir dan kalimat singkatnya, supaya anak paham urutan waktunya.
## Tombol Lanjut sudah muncul, jadi anak boleh langsung pindah kapan saja.
func _replay_story(my_flow: int) -> void:
	await _wait(1.0)
	for s in range(count):
		if my_flow != flow:
			return
		var pc := pieces[slot_piece[s]]
		UI.pulse_once(pc, 1.1)
		AudioManager.play_voice(Data.slot_voice_for(count, s))
		var caption := String(Data.CAPTIONS[level][steps[s]])
		# teks diatur setelah play_voice supaya menimpa teks "Pertama/Lalu/Terakhir" dari voice_started
		status_label.text = "%s: %s" % [Data.slot_name(count, s), caption]
		status_label.add_theme_color_override("font_color", UI.C_TEXT)
		await _wait(2.0)


func _on_next() -> void:
	if nav_busy or not input_ready:
		return
	nav_busy = true
	next_button.disabled = true
	flow += 1
	AudioManager.stop_voice()   # langsung pindah, tanpa menunggu suara "Ayo, kita lanjut!"
	if level < Data.COUNT - 1:
		GameManager.start_level(Data.ACTIVITY, level + 1)
	else:
		GameManager.go("ending")   # ending khusus menu ini (GameManager.current_activity)
