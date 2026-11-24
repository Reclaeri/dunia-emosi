extends Control
## Ikon gembok sederhana yang digambar lewat kode (sprite sheet UI tidak punya gembok).

@export var body_color := Color("#9A94A8")


func _draw() -> void:
	var w := size.x
	var h := size.y
	var body_w := w * 0.72
	var body_h := h * 0.5
	var bx := (w - body_w) * 0.5
	var by := h - body_h - h * 0.04
	var dark := body_color.darkened(0.35)
	var shackle_r := body_w * 0.28
	draw_arc(Vector2(w * 0.5, by), shackle_r, PI, TAU, 24, dark, maxf(3.0, w * 0.11), true)
	draw_line(Vector2(w * 0.5 - shackle_r, by), Vector2(w * 0.5 - shackle_r, by + h * 0.06), dark, maxf(3.0, w * 0.11))
	draw_line(Vector2(w * 0.5 + shackle_r, by), Vector2(w * 0.5 + shackle_r, by + h * 0.06), dark, maxf(3.0, w * 0.11))
	var sb := StyleBoxFlat.new()
	sb.bg_color = body_color
	sb.border_color = dark
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(int(w * 0.14))
	draw_style_box(sb, Rect2(bx, by, body_w, body_h))
	draw_circle(Vector2(w * 0.5, by + body_h * 0.4), body_w * 0.09, dark)
	draw_rect(Rect2(w * 0.5 - body_w * 0.03, by + body_h * 0.4, body_w * 0.06, body_h * 0.3), dark)
