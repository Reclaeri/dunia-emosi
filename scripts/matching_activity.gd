extends "res://scripts/activity_base.gd"
## Aktivitas 2 - Cocokkan Emosi: tarik garis dari gambar karakter ke nama emosinya
## (seperti permainan wiring), dengan tampilan ramah anak 3-6 tahun.
##
## Level 1..5 = 2, 3, 3, 4, 5 pasangan (maksimal 3 pasang sampai level 3). Emosi yang dipakai,
## posisi karakter, dan posisi jawaban diacak setiap level dimainkan; mulai level 3 tidak ada
## pasangan yang sejajar, jadi garis menyilang.
## Dua cara menyambung: TARIK garis, atau KETUK gambar lalu KETUK wajahnya (atau sebaliknya).
## Tidak ada batas waktu dan tidak ada nyawa. Jawaban salah boleh dicoba lagi.
##
## Input: mouse DAN layar sentuh memakai jalur yang sama (_pointer_down / _pointer_move /
## _pointer_up). Seluruh koordinat dihitung di ruang "stage" 1280x720, sehingga garis tetap
## tepat ketika ukuran jendela/layar berubah.

## Jumlah pasangan tiap level. Emosinya dipilih acak dari lima emosi (indeks UI.EMOTIONS).
const LEVEL_PAIRS := [2, 3, 3, 4, 5]
## Jarak (piksel) di bawah ini dianggap ketukan, bukan tarikan.
const TAP_DISTANCE := 22.0
## Rekaman nama emosi (sudah ada di AudioManager), diputar saat sepasang berhasil tersambung.
const NAME_VOICES := ["vo_happy_name", "vo_sad_name", "vo_angry_name", "vo_scared_name", "vo_surprised_name"]
## Warna garis per baris karakter, supaya tiap pasangan mudah dibedakan.
const LINE_COLORS := [Color("#FF6FA3"), Color("#4DA3FF"), Color("#FFA62B"), Color("#A06BFF"), Color("#17C3B2")]
const OK_COLOR := Color("#3FBF4F")

const AREA := Rect2(60, 176, 1160, 428)
const AREA_PAD := 8.0
const ROW_GAP := 6.0
const MAX_ROW := 150.0
const RIGHT_W := 330.0
const LINE_SPAN := 400.0
const CONNECTOR := 54.0
const CONNECTOR_OFFSET := 10.0
## Area sentuh jauh lebih besar daripada titik konektor yang terlihat (mudah untuk jari kecil).
const HIT_RADIUS := 40.0

var pairs := 0
var matched := 0
var left_order: Array[int] = []   # indeks emosi pada tiap baris kiri (atas -> bawah)
var right_order: Array[int] = []  # indeks emosi pada tiap baris kanan
var left_cards: Array[Panel] = []
var right_cards: Array[Panel] = []
var left_conns: Array[Panel] = []
var right_conns: Array[Panel] = []
var left_center: Array[Vector2] = []   # titik konektor kiri (ruang stage)
var right_center: Array[Vector2] = []  # titik konektor kanan (ruang stage)
var left_hit: Array[Rect2] = []
var right_hit: Array[Rect2] = []
var left_locked: Array[bool] = []
var right_locked: Array[bool] = []
var pulse_tweens: Array[Tween] = []

var cable_layer: Control
var dragging := false
var drag_index := -1  # -1 = mouse, >= 0 = nomor jari pada layar sentuh
var drag_row := -1
var drag_cable: Cable
var hover_row := -1
var demo_cable: Cable
var demo_tween: Tween
var drag_start := Vector2.ZERO
var selected_left := -1    # baris kiri yang dipilih lewat ketukan (-1 = tidak ada)
var selected_right := -1   # baris kanan yang dipilih lewat ketukan


func _instruction_voice() -> String:
	if AudioManager.has_voice("vo_drag_line"):
		return "vo_drag_line"
	return "vo_match_emotion"


func _question_voice() -> String:
	# Cukup instruksi menarik garis agar tidak terlalu ramai.
	return ""


func _explain_text() -> String:
	return "Kamu berhasil menyambungkan semua pasangan!"


func _build_feedback_bar() -> void:
	super()
	feedback_label.text = VT.of(_instruction_voice())
	explain_label.text = "Tarik garis, atau ketuk gambar lalu ketuk wajahnya!"


func _build_content() -> void:
	_question_pill(VT.of("vo_match_emotion"))
	_make_orders()
	var backdrop := UI.panel(AREA.position, AREA.size, Color(1.0, 0.96, 0.88, 0.74), 46, Color.WHITE, 5)
	stage.add_child(backdrop)
	# Urutan lapisan: kabel di bawah kartu, konektor di atas kartu. Garis tidak menutupi
	# gambar karakter maupun teks jawaban.
	cable_layer = Control.new()
	cable_layer.name = "Cables"
	cable_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(cable_layer)
	_build_columns()
	if level == 0:
		_start_demo.call_deferred()


# ------------------------------------------------------------------ penyusunan level

func _make_orders() -> void:
	pairs = int(LEVEL_PAIRS[clampi(level, 0, LEVEL_PAIRS.size() - 1)])
	var all: Array[int] = []
	for i in range(UI.EMOTIONS.size()):
		all.append(i)
	all.shuffle()
	left_order = []
	for k in range(pairs):
		left_order.append(all[k])
	right_order = []
	for id in left_order:
		right_order.append(id)
	right_order.shuffle()
	if pairs >= 3:
		# tidak ada pasangan yang sejajar: garis menyilang, jadi anak benar-benar mencocokkan
		var guard := 0
		while _has_aligned_pair() and guard < 60:
			right_order.shuffle()
			guard += 1


func _has_aligned_pair() -> bool:
	for i in range(pairs):
		if left_order[i] == right_order[i]:
			return true
	return false


func _build_columns() -> void:
	var n := pairs
	var inner_h := AREA.size.y - AREA_PAD * 2.0
	var row_h := minf(MAX_ROW, (inner_h - (n - 1) * ROW_GAP) / n)
	var block := n * row_h + (n - 1) * ROW_GAP
	var top := AREA.position.y + (AREA.size.y - block) * 0.5
	var total_w := row_h + LINE_SPAN + RIGHT_W
	var left_x := (1280.0 - total_w) * 0.5
	var right_x := left_x + row_h + LINE_SPAN
	var right_h := minf(row_h, 96.0)
	var left_rects: Array[Rect2] = []
	var right_rects: Array[Rect2] = []
	for i in range(n):
		var cy := top + i * (row_h + ROW_GAP) + row_h * 0.5
		var lr := Rect2(left_x, cy - row_h * 0.5, row_h, row_h)
		var rr := Rect2(right_x, cy - right_h * 0.5, RIGHT_W, right_h)
		left_rects.append(lr)
		right_rects.append(rr)
		_add_left_card(i, lr)
		_add_right_card(i, rr)
	# Konektor dibuat setelah semua kartu supaya tampil di atasnya.
	for i in range(n):
		var lc := Vector2(left_rects[i].end.x + CONNECTOR_OFFSET, left_rects[i].get_center().y)
		var rc := Vector2(right_rects[i].position.x - CONNECTOR_OFFSET, right_rects[i].get_center().y)
		left_center.append(lc)
		right_center.append(rc)
		left_hit.append(_hit_rect(left_rects[i], lc))
		right_hit.append(_hit_rect(right_rects[i], rc))
		left_locked.append(false)
		right_locked.append(false)
		left_conns.append(_make_connector(lc, LINE_COLORS[i], Color.WHITE))
		right_conns.append(_make_connector(rc, Color("#FFF5E8"), UI.C_TEXT))
		_start_pulse(left_conns[i])


func _hit_rect(card: Rect2, center: Vector2) -> Rect2:
	var dot := Rect2(center - Vector2(HIT_RADIUS, HIT_RADIUS), Vector2(HIT_RADIUS, HIT_RADIUS) * 2.0)
	return card.merge(dot).grow(4.0)


func _add_left_card(i: int, rect: Rect2) -> void:
	var emotion := left_order[i]
	var card := UI.panel(rect.position, rect.size, Color("#FFF0C9"), int(rect.size.y * 0.24), LINE_COLORS[i], 6)
	card.pivot_offset = rect.size * 0.5
	card.clip_contents = true
	card.add_child(_face(emotion, rect.size))
	stage.add_child(card)
	left_cards.append(card)


func _face(emotion: int, card_size: Vector2) -> TextureRect:
	var face := UI.picture(UI.head_crop(emotion), card_size - Vector2(12, 12))
	face.position = Vector2(6, 6)
	return face


func _add_right_card(i: int, rect: Rect2) -> void:
	var emotion := right_order[i]
	var e: Dictionary = UI.EMOTIONS[emotion]
	var color: Color = e["color"]
	var card := Panel.new()
	card.position = rect.position
	card.size = rect.size
	card.pivot_offset = rect.size * 0.5
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.set_meta("base_x", rect.position.x)
	card.add_theme_stylebox_override("panel", UI.box(color, 34, color.darkened(0.3), 4, 9))
	# wajah kecil menggantikan teks sebagai petunjuk utama; nama kecil tetap ada di sampingnya
	var fd := minf(rect.size.y - 14.0, 78.0)
	var face: Control = FaceIcon.make(emotion, fd)
	face.position = Vector2(16.0, (rect.size.y - fd) * 0.5)
	card.add_child(face)
	var d := minf(rect.size.y - 20.0, 52.0)
	var name_x := 16.0 + fd + 8.0
	var name_label := UI.label(String(e["name"]), 30, UI.C_TEXT)
	name_label.position = Vector2(name_x, 0)
	name_label.size = Vector2(rect.size.x - name_x - d - 18.0, rect.size.y)
	card.add_child(name_label)
	# speaker: dengar nama emosi ini
	UI.emotion_speaker(card, emotion, Vector2(rect.size.x - d - 14.0, (rect.size.y - d) * 0.5), d)
	stage.add_child(card)
	right_cards.append(card)


func _make_connector(center: Vector2, fill: Color, border: Color) -> Panel:
	var p := Panel.new()
	p.size = Vector2(CONNECTOR, CONNECTOR)
	p.position = center - p.size * 0.5
	p.pivot_offset = p.size * 0.5
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UI.box(fill, int(CONNECTOR * 0.5), border, 5))
	stage.add_child(p)
	return p


# ------------------------------------------------------------------ input (mouse + sentuh)

func _input(event: InputEvent) -> void:
	if stage == null or solved or next_busy:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_pointer_down(_to_stage(mb.position), -1)
		else:
			_pointer_up(_to_stage(mb.position))
	elif event is InputEventMouseMotion:
		if dragging:
			_pointer_move(_to_stage((event as InputEventMouseMotion).position))
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_pointer_down(_to_stage(st.position), st.index)
		elif dragging and (drag_index == -1 or st.index == drag_index):
			_pointer_up(_to_stage(st.position))
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if dragging and (drag_index == -1 or sd.index == drag_index):
			_pointer_move(_to_stage(sd.position))
	# Pada layar sentuh Godot juga mengirim klik mouse buatan. Itu aman: _pointer_down diabaikan
	# selama drag aktif dan _pointer_up diabaikan bila tidak sedang drag.


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_cancel_drag()


func _to_stage(viewport_pos: Vector2) -> Vector2:
	return stage.get_global_transform_with_canvas().affine_inverse() * viewport_pos


## Baris terdekat (secara vertikal) yang area sentuhnya memuat titik pos, atau -1.
func _row_at(hits: Array[Rect2], pos: Vector2) -> int:
	var best := -1
	var best_d := INF
	for i in range(hits.size()):
		if hits[i].has_point(pos):
			var d := absf(pos.y - hits[i].get_center().y)
			if d < best_d:
				best_d = d
				best = i
	return best


func _pointer_down(pos: Vector2, index: int) -> void:
	if dragging or solved or next_busy:
		return
	var row := _row_at(left_hit, pos)
	if row >= 0 and not left_locked[row]:
		# Mulai tarik garis. Bila ternyata hanya ketukan, dianggap "pilih gambar ini" (lihat _pointer_up).
		dragging = true
		drag_index = index
		drag_row = row
		drag_start = pos
		_stop_demo()
		drag_cable = Cable.new(LINE_COLORS[row])
		cable_layer.add_child(drag_cable)
		drag_cable.set_ends(left_center[row], pos)
		UI.scale_to(left_cards[row], 1.08, 0.1)
		get_viewport().set_input_as_handled()
		return
	# Ketuk kartu kanan: sambungkan ke gambar yang sudah dipilih, atau pilih kartu ini lebih dulu.
	var target := _row_at(right_hit, pos)
	if target >= 0 and not right_locked[target]:
		_stop_demo()
		_tap_right(target)
		get_viewport().set_input_as_handled()


func _pointer_move(pos: Vector2) -> void:
	if not dragging:
		return
	drag_cable.set_ends(left_center[drag_row], pos)
	var over := _row_at(right_hit, pos)
	if over >= 0 and right_locked[over]:
		over = -1
	_set_hover(over)


func _pointer_up(pos: Vector2) -> void:
	if not dragging:
		return
	var row := drag_row
	var cable := drag_cable
	var was_tap := pos.distance_to(drag_start) < TAP_DISTANCE
	var target := _row_at(right_hit, pos)
	_end_drag()
	if was_tap:
		_retract(cable)
		_tap_left(row)
		return
	if target < 0 or right_locked[target] or left_locked[row]:
		# Dilepas di tempat kosong / pada pasangan terkunci: garis kembali, tidak dihitung salah.
		_retract(cable)
		return
	_clear_selection()
	if left_order[row] == right_order[target]:
		_connect_ok(row, target, cable)
	else:
		_connect_wrong(target, cable)


## Ketukan pada gambar kiri: sambungkan ke wajah kanan yang sudah dipilih, atau pilih gambar ini.
func _tap_left(row: int) -> void:
	if left_locked[row]:
		return
	if selected_right >= 0:
		var target := selected_right
		_clear_selection()
		_pair_by_tap(row, target)
		return
	if selected_left == row:
		_clear_selection()
		return
	_clear_selection()
	selected_left = row
	UI.scale_to(left_cards[row], 1.1, 0.1)
	_set_card_border(left_cards[row], Color.WHITE)


func _tap_right(target: int) -> void:
	if selected_left >= 0:
		var row := selected_left
		_clear_selection()
		_pair_by_tap(row, target)
		return
	if selected_right == target:
		_clear_selection()
		return
	_clear_selection()
	selected_right = target
	UI.scale_to(right_cards[target], 1.1, 0.1)
	UI.scale_to(right_conns[target], 1.2, 0.1)


func _clear_selection() -> void:
	if selected_left >= 0:
		if not left_locked[selected_left]:
			UI.scale_to(left_cards[selected_left], 1.0, 0.1)
			_set_card_border(left_cards[selected_left], LINE_COLORS[selected_left])
		selected_left = -1
	if selected_right >= 0:
		if not right_locked[selected_right]:
			UI.scale_to(right_cards[selected_right], 1.0, 0.1)
			UI.scale_to(right_conns[selected_right], 1.0, 0.1)
		selected_right = -1


func _set_card_border(card: Panel, color: Color) -> void:
	var radius := int(card.size.y * 0.24)
	card.add_theme_stylebox_override("panel", UI.box(Color("#FFF0C9"), radius, color, 6))


## Menyambung lewat dua ketukan: garis meluncur dari gambar ke wajah, hasilnya sama dengan menarik.
func _pair_by_tap(row: int, target: int) -> void:
	if left_locked[row] or right_locked[target]:
		return
	var cable := Cable.new(LINE_COLORS[row])
	cable_layer.add_child(cable)
	cable.set_ends(left_center[row], left_center[row])
	UI.scale_to(left_cards[row], 1.0, 0.1)
	var ok := left_order[row] == right_order[target]
	var tw := cable.create_tween()
	tw.tween_method(_move_cable_end.bind(cable), left_center[row], right_center[target], 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func() -> void:
		if ok:
			_connect_ok(row, target, cable)
		else:
			_connect_wrong(target, cable))


func _cancel_drag() -> void:
	if not dragging:
		return
	var cable := drag_cable
	_end_drag()
	_retract(cable)


func _end_drag() -> void:
	_set_hover(-1)
	if drag_row >= 0 and not left_locked[drag_row]:
		UI.scale_to(left_cards[drag_row], 1.0, 0.1)
	dragging = false
	drag_index = -1
	drag_row = -1
	drag_cable = null


func _set_hover(row: int) -> void:
	if row == hover_row:
		return
	if hover_row >= 0:
		UI.scale_to(right_cards[hover_row], 1.0, 0.1)
		UI.scale_to(right_conns[hover_row], 1.0, 0.1)
	hover_row = row
	if row >= 0:
		UI.scale_to(right_cards[row], 1.07, 0.1)
		UI.scale_to(right_conns[row], 1.2, 0.1)


# ------------------------------------------------------------------ hasil sambungan

func _connect_ok(row: int, target: int, cable: Cable) -> void:
	left_locked[row] = true
	right_locked[target] = true
	matched += 1
	var emotion := left_order[row]
	cable.set_color(OK_COLOR)
	_snap(cable, right_center[target])
	_stop_pulse(row)
	_mark_done(left_conns[row])
	_mark_done(right_conns[target])
	var left_radius := int(left_cards[row].size.y * 0.24)
	left_cards[row].add_theme_stylebox_override("panel", UI.box(Color("#E6F8D8"), left_radius, OK_COLOR, 6))
	_bounce(left_cards[row])
	_bounce(right_cards[target])
	AudioManager.play_sfx("correct")
	UI.star_burst(stage, (left_center[row] + right_center[target]) * 0.5, 8)
	if matched >= pairs:
		# Pasangan terakhir: sebentar lihat garisnya tersambung, lalu rayakan level selesai.
		solved = true
		var finish := create_tween()
		finish.tween_interval(0.5)
		finish.tween_callback(func() -> void:
			# Bunyi benar sudah diputar untuk pasangan terakhir di atas.
			_complete_level(AREA.get_center(), false))
		return
	var e: Dictionary = UI.EMOTIONS[emotion]
	feedback_label.text = "%s!" % String(e["name"])   # sama dengan nama emosi yang diucapkan
	feedback_label.add_theme_color_override("font_color", Color("#4C9A2A"))
	AudioManager.play_voice(NAME_VOICES[emotion])


func _connect_wrong(target: int, cable: Cable) -> void:
	# Konektor yang salah tidak dikunci; garis kembali dan pemain boleh mencoba lagi.
	feedback_label.text = wrong_message
	feedback_label.add_theme_color_override("font_color", Color("#E0762A"))
	AudioManager.play_sfx("wrong")
	if not AudioManager.is_voice_playing():
		AudioManager.play_voice(_wrong_voice())
	_shake(right_cards[target])
	_retract(cable)


func _after_correct() -> void:
	var all_cards: Array[Panel] = []
	all_cards.append_array(left_cards)
	all_cards.append_array(right_cards)
	for i in range(all_cards.size()):
		_bounce(all_cards[i], 0.04 * i)
	var mid_y := AREA.get_center().y
	UI.star_burst(stage, Vector2(AREA.position.x + 200.0, mid_y), 10)
	UI.star_burst(stage, Vector2(AREA.end.x - 200.0, mid_y), 10)


# ------------------------------------------------------------------ animasi

func _move_cable_end(point: Vector2, cable: Cable) -> void:
	cable.set_ends(cable.start, point)


func _snap(cable: Cable, target: Vector2) -> void:
	var tw := cable.create_tween()
	tw.tween_method(_move_cable_end.bind(cable), cable.finish, target, 0.12)


func _retract(cable: Cable) -> void:
	var tw := cable.create_tween()
	tw.tween_method(_move_cable_end.bind(cable), cable.finish, cable.start, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(cable.queue_free)


func _mark_done(connector: Panel) -> void:
	connector.add_theme_stylebox_override("panel", UI.box(OK_COLOR, int(CONNECTOR * 0.5), Color.WHITE, 5))
	var star := UI.deco(connector, UI.D_STAR_S, Vector2(11, 11), Vector2(32, 32))
	UI.pop_in(star)


func _start_pulse(connector: Panel) -> void:
	var tw := connector.create_tween().set_loops()
	tw.tween_property(connector, "scale", Vector2(1.14, 1.14), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(connector, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse_tweens.append(tw)


func _stop_pulse(row: int) -> void:
	pulse_tweens[row].kill()
	left_conns[row].scale = Vector2.ONE


func _bounce(node: Control, delay: float = 0.0) -> void:
	if node.has_meta("scale_tween"):
		var old: Variant = node.get_meta("scale_tween")
		if old is Tween:
			(old as Tween).kill()
	var tw := node.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(node, "scale", Vector2(1.1, 1.1), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", Vector2.ONE, 0.14)


func _shake(node: Control) -> void:
	var x: float = float(node.get_meta("base_x", node.position.x))
	var tw := node.create_tween()
	tw.tween_property(node, "position:x", x - 12.0, 0.05)
	tw.tween_property(node, "position:x", x + 12.0, 0.08)
	tw.tween_property(node, "position:x", x - 8.0, 0.07)
	tw.tween_property(node, "position:x", x, 0.06)


## Petunjuk level 1: garis bayangan menunjukkan cara menarik, berhenti saat anak mulai menarik.
func _start_demo() -> void:
	if pairs < 1 or solved:
		return
	var row := 0
	var target := right_order.find(left_order[row])
	if target < 0:
		return
	demo_cable = Cable.new(LINE_COLORS[row])
	demo_cable.modulate.a = 0.55
	demo_cable.visible = false
	cable_layer.add_child(demo_cable)
	demo_cable.set_ends(left_center[row], left_center[row])
	demo_tween = demo_cable.create_tween().set_loops()
	demo_tween.tween_interval(1.6)
	demo_tween.tween_callback(_set_demo_visible.bind(true))
	demo_tween.tween_method(_move_cable_end.bind(demo_cable), left_center[row], right_center[target], 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	demo_tween.tween_interval(0.6)
	demo_tween.tween_callback(_set_demo_visible.bind(false))


func _set_demo_visible(value: bool) -> void:
	if is_instance_valid(demo_cable):
		demo_cable.visible = value


func _stop_demo() -> void:
	if demo_tween != null:
		demo_tween.kill()
		demo_tween = null
	if is_instance_valid(demo_cable):
		demo_cable.queue_free()
	demo_cable = null


# ------------------------------------------------------------------ kabel

## Garis berbentuk kabel (kurva S) dengan tepi putih, digambar memakai dua Line2D.
class Cable extends Node2D:
	var rim := Line2D.new()
	var core := Line2D.new()
	var start := Vector2.ZERO
	var finish := Vector2.ZERO

	func _init(color: Color) -> void:
		_setup(rim, 24.0, Color(1, 1, 1, 0.92))
		_setup(core, 15.0, color)

	func _setup(line: Line2D, line_width: float, line_color: Color) -> void:
		line.width = line_width
		line.default_color = line_color
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.antialiased = true
		add_child(line)

	func set_color(color: Color) -> void:
		core.default_color = color

	func set_ends(a: Vector2, b: Vector2) -> void:
		start = a
		finish = b
		var half := (b.x - a.x) * 0.5
		var c1 := a + Vector2(half, 0.0)
		var c2 := b - Vector2(half, 0.0)
		var pts := PackedVector2Array()
		for i in range(25):
			pts.append(a.bezier_interpolate(c1, c2, b, float(i) / 24.0))
		rim.points = pts
		core.points = pts
