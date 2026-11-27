extends Control
## Ikon wajah bulat sederhana (digambar lewat kode) untuk lima emosi.
## Dipakai di tombol jawaban dan kartu pasangan supaya anak yang belum bisa membaca
## tetap bisa mengenali emosinya dari gambar. 0 Senang, 1 Sedih, 2 Marah, 3 Takut, 4 Terkejut.
##
## `amount` 0.0 = wajah datar, 1.0 = ekspresi penuh. Dipakai oleh animasi contoh
## di Tirukan Ekspresi (wajah berganti dari datar ke ekspresi, berulang).

const SKIN := [Color("#FFD85C"), Color("#8FC3FF"), Color("#FF8A80"), Color("#C9A8F2"), Color("#A5E07A")]
const EDGE := [Color("#D99A00"), Color("#3F78D4"), Color("#D2443B"), Color("#8A5BD0"), Color("#5BAA2A")]
const INK := Color("#4A2A17")

## Parameter ekspresi: mouth = lengkung (+ senyum, - cemberut), open = bukaan mulut,
## eye = ukuran mata, brow = kemiringan alis (+ marah, - sedih), lift = alis naik.
const PARAMS := [
	{"mouth": 1.0, "open": 0.0, "eye": 1.0, "brow": 0.0, "lift": 0.0},
	{"mouth": -0.9, "open": 0.0, "eye": 0.9, "brow": -0.7, "lift": 0.25},
	{"mouth": -0.6, "open": 0.0, "eye": 0.75, "brow": 1.0, "lift": -0.1},
	{"mouth": -0.2, "open": 0.35, "eye": 1.5, "brow": -0.4, "lift": 0.6},
	{"mouth": 0.0, "open": 0.8, "eye": 1.55, "brow": 0.0, "lift": 0.8},
]
const NEUTRAL := {"mouth": 0.0, "open": 0.0, "eye": 1.0, "brow": 0.0, "lift": 0.0}

@export var emotion := 0:
	set(value):
		emotion = clampi(value, 0, 4)
		queue_redraw()
@export var amount := 1.0:
	set(value):
		amount = clampf(value, 0.0, 1.0)
		queue_redraw()


static func make(emotion_index: int, diameter: float) -> Control:
	var f = (load("res://scripts/face_icon.gd") as GDScript).new()
	f.emotion = emotion_index
	f.custom_minimum_size = Vector2(diameter, diameter)
	f.size = Vector2(diameter, diameter)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return f


func _p(key: String) -> float:
	var target: float = float((PARAMS[emotion] as Dictionary)[key])
	var base: float = float(NEUTRAL[key])
	return lerpf(base, target, amount)


func _draw() -> void:
	var d := minf(size.x, size.y)
	var c := Vector2(size.x, size.y) * 0.5
	var r := d * 0.5 - 2.0
	draw_circle(c, r, EDGE[emotion])
	draw_circle(c, r - maxf(3.0, d * 0.05), SKIN[emotion])
	var eye_r := d * 0.075 * _p("eye")
	var ex := d * 0.19
	var ey := c.y - d * 0.07
	var wide := _p("eye") > 1.25
	for sx in [-1.0, 1.0]:
		var ep := Vector2(c.x + sx * ex, ey)
		if wide:
			draw_circle(ep, eye_r * 1.25, Color.WHITE)
			draw_arc(ep, eye_r * 1.25, 0.0, TAU, 20, INK, maxf(1.5, d * 0.02), true)
			draw_circle(ep, eye_r * 0.55, INK)
		else:
			draw_circle(ep, eye_r, INK)
			draw_circle(ep + Vector2(-eye_r * 0.3, -eye_r * 0.3), eye_r * 0.3, Color.WHITE)
		# alis
		var brow_y := ey - d * 0.15 - _p("lift") * d * 0.06
		var tilt := _p("brow") * d * 0.07
		var inner := Vector2(c.x + sx * ex * 0.35, brow_y + tilt)
		var outer := Vector2(c.x + sx * ex * 1.45, brow_y - tilt)
		if absf(_p("brow")) > 0.05 or _p("lift") > 0.05:
			draw_line(inner, outer, INK, maxf(2.0, d * 0.045), true)
	# mulut
	var my := c.y + d * 0.24
	var mw := d * 0.2
	var open_amt := _p("open")
	if open_amt > 0.06:
		var rx := mw * (0.55 + 0.35 * open_amt)
		var ry := d * 0.2 * open_amt
		var pts := PackedVector2Array()
		for i in range(24):
			var a := TAU * float(i) / 24.0
			pts.append(Vector2(c.x + cos(a) * rx, my + sin(a) * ry))
		draw_colored_polygon(pts, INK)
	else:
		var curve := _p("mouth")
		var line := PackedVector2Array()
		for i in range(17):
			var t := float(i) / 16.0 * 2.0 - 1.0
			line.append(Vector2(c.x + t * mw, my + curve * d * 0.09 * (1.0 - t * t) - curve * d * 0.0))
		draw_polyline(line, INK, maxf(2.5, d * 0.05), true)
	# air mata untuk sedih
	if emotion == 1 and amount > 0.5:
		var tear := Vector2(c.x + ex * 1.1, ey + d * 0.16)
		draw_circle(tear, d * 0.04, Color("#6FB7FF"))
