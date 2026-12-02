class_name Icon
extends Control

var kind := "star"
var color := Color.WHITE
var thickness := 3.0

func _init(k: String = "star", c: Color = Color.WHITE) -> void:
	kind = k
	color = c
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_kind(k: String) -> void:
	kind = k
	queue_redraw()

func _draw() -> void:
	var s: float = min(size.x, size.y)
	var o := (size - Vector2(s, s)) / 2.0
	var w := thickness * s / 32.0
	var P2 := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * s
	match kind:
		"target":
			for r in [0.42, 0.28, 0.12]:
				draw_arc(P2.call(0.5, 0.5), r * s, 0, TAU, 32, color, w, true)
			draw_circle(P2.call(0.5, 0.5), 0.05 * s, color)
		"map":
			var pts := PackedVector2Array([P2.call(0.12, 0.25), P2.call(0.38, 0.15), P2.call(0.62, 0.25), P2.call(0.88, 0.15), P2.call(0.88, 0.75), P2.call(0.62, 0.85), P2.call(0.38, 0.75), P2.call(0.12, 0.85), P2.call(0.12, 0.25)])
			draw_polyline(pts, color, w, true)
			draw_line(P2.call(0.38, 0.15), P2.call(0.38, 0.75), color, w, true)
			draw_line(P2.call(0.62, 0.25), P2.call(0.62, 0.85), color, w, true)
		"book":
			draw_polyline(PackedVector2Array([P2.call(0.5, 0.25), P2.call(0.3, 0.17), P2.call(0.1, 0.2), P2.call(0.1, 0.8), P2.call(0.3, 0.77), P2.call(0.5, 0.85), P2.call(0.7, 0.77), P2.call(0.9, 0.8), P2.call(0.9, 0.2), P2.call(0.7, 0.17), P2.call(0.5, 0.25), P2.call(0.5, 0.85)]), color, w, true)
		"shirt":
			draw_polyline(PackedVector2Array([P2.call(0.35, 0.15), P2.call(0.12, 0.28), P2.call(0.2, 0.45), P2.call(0.3, 0.4), P2.call(0.3, 0.85), P2.call(0.7, 0.85), P2.call(0.7, 0.4), P2.call(0.8, 0.45), P2.call(0.88, 0.28), P2.call(0.65, 0.15), P2.call(0.58, 0.24), P2.call(0.42, 0.24), P2.call(0.35, 0.15)]), color, w, true)
		"gear":
			for i in 8:
				var a := TAU * i / 8.0
				draw_line(P2.call(0.5, 0.5) + Vector2(cos(a), sin(a)) * 0.28 * s, P2.call(0.5, 0.5) + Vector2(cos(a), sin(a)) * 0.42 * s, color, w * 1.6, true)
			draw_arc(P2.call(0.5, 0.5), 0.28 * s, 0, TAU, 32, color, w, true)
			draw_arc(P2.call(0.5, 0.5), 0.1 * s, 0, TAU, 20, color, w, true)
		"exit":
			draw_polyline(PackedVector2Array([P2.call(0.55, 0.15), P2.call(0.2, 0.15), P2.call(0.2, 0.85), P2.call(0.55, 0.85)]), color, w, true)
			draw_line(P2.call(0.42, 0.5), P2.call(0.88, 0.5), color, w, true)
			draw_polyline(PackedVector2Array([P2.call(0.72, 0.33), P2.call(0.88, 0.5), P2.call(0.72, 0.67)]), color, w, true)
		"hand":
			draw_arc(P2.call(0.5, 0.62), 0.24 * s, 0, PI, 16, color, w, true)
			for i in 4:
				var x := 0.32 + i * 0.12
				draw_line(P2.call(x, 0.62), P2.call(x, 0.22 + absf(i - 1.5) * 0.06), color, w, true)
			draw_line(P2.call(0.26, 0.62), P2.call(0.14, 0.45), color, w, true)
		"jump":
			draw_line(P2.call(0.5, 0.82), P2.call(0.5, 0.2), color, w * 1.3, true)
			draw_polyline(PackedVector2Array([P2.call(0.26, 0.42), P2.call(0.5, 0.18), P2.call(0.74, 0.42)]), color, w * 1.3, true)
			draw_line(P2.call(0.25, 0.88), P2.call(0.75, 0.88), color, w, true)
		"eye":
			var up := PackedVector2Array()
			var dn := PackedVector2Array()
			for i in 17:
				var x := i / 16.0
				up.append(P2.call(0.08 + x * 0.84, 0.5 - sin(x * PI) * 0.28))
				dn.append(P2.call(0.08 + x * 0.84, 0.5 + sin(x * PI) * 0.28))
			draw_polyline(up, color, w, true)
			draw_polyline(dn, color, w, true)
			draw_circle(P2.call(0.5, 0.5), 0.12 * s, color)
		"run":
			draw_circle(P2.call(0.6, 0.15), 0.08 * s, color)
			draw_polyline(PackedVector2Array([P2.call(0.3, 0.88), P2.call(0.42, 0.65), P2.call(0.55, 0.45), P2.call(0.6, 0.3)]), color, w, true)
			draw_polyline(PackedVector2Array([P2.call(0.42, 0.65), P2.call(0.62, 0.72), P2.call(0.7, 0.9)]), color, w, true)
			draw_polyline(PackedVector2Array([P2.call(0.28, 0.42), P2.call(0.45, 0.35), P2.call(0.58, 0.32), P2.call(0.72, 0.48), P2.call(0.85, 0.42)]), color, w, true)
		"hide":
			draw_arc(P2.call(0.5, 0.5), 0.36 * s, 0, TAU, 28, color, w, true)
			draw_line(P2.call(0.22, 0.22), P2.call(0.78, 0.78), color, w, true)
		"close":
			draw_line(P2.call(0.25, 0.25), P2.call(0.75, 0.75), color, w * 1.2, true)
			draw_line(P2.call(0.75, 0.25), P2.call(0.25, 0.75), color, w * 1.2, true)
		"menu":
			for y in [0.28, 0.5, 0.72]:
				draw_line(P2.call(0.2, y), P2.call(0.8, y), color, w * 1.2, true)
		"replay":
			draw_arc(P2.call(0.5, 0.52), 0.3 * s, -PI * 0.35, PI * 1.45, 28, color, w, true)
			draw_colored_polygon(PackedVector2Array([P2.call(0.62, 0.12), P2.call(0.8, 0.28), P2.call(0.56, 0.34)]), color)
		"down":
			draw_polyline(PackedVector2Array([P2.call(0.22, 0.38), P2.call(0.5, 0.66), P2.call(0.78, 0.38)]), color, w * 1.3, true)
		"up":
			draw_polyline(PackedVector2Array([P2.call(0.22, 0.62), P2.call(0.5, 0.34), P2.call(0.78, 0.62)]), color, w * 1.3, true)
		"home":
			draw_polyline(PackedVector2Array([P2.call(0.15, 0.5), P2.call(0.5, 0.18), P2.call(0.85, 0.5)]), color, w, true)
			draw_polyline(PackedVector2Array([P2.call(0.26, 0.42), P2.call(0.26, 0.84), P2.call(0.74, 0.84), P2.call(0.74, 0.42)]), color, w, true)
			draw_rect(Rect2(P2.call(0.43, 0.6), Vector2(0.14, 0.24) * s), color, false, w)
		"game":
			draw_rect(Rect2(P2.call(0.12, 0.32), Vector2(0.76, 0.4) * s), color, false, w)
			draw_line(P2.call(0.3, 0.42), P2.call(0.3, 0.62), color, w, true)
			draw_line(P2.call(0.2, 0.52), P2.call(0.4, 0.52), color, w, true)
			draw_circle(P2.call(0.64, 0.46), 0.045 * s, color)
			draw_circle(P2.call(0.74, 0.58), 0.045 * s, color)
		"speed":
			draw_arc(P2.call(0.5, 0.62), 0.36 * s, PI, TAU, 24, color, w, true)
			draw_line(P2.call(0.5, 0.62), P2.call(0.7, 0.38), color, w * 1.2, true)
			draw_circle(P2.call(0.5, 0.62), 0.06 * s, color)
		"story":
			draw_polyline(PackedVector2Array([P2.call(0.5, 0.28), P2.call(0.12, 0.2), P2.call(0.12, 0.78), P2.call(0.5, 0.86), P2.call(0.88, 0.78), P2.call(0.88, 0.2), P2.call(0.5, 0.28), P2.call(0.5, 0.86)]), color, w, true)
		"medal":
			draw_circle(P2.call(0.5, 0.62), 0.24 * s, color)
			draw_polyline(PackedVector2Array([P2.call(0.32, 0.12), P2.call(0.44, 0.42)]), color, w, true)
			draw_polyline(PackedVector2Array([P2.call(0.68, 0.12), P2.call(0.56, 0.42)]), color, w, true)
		_:
			var pts := PackedVector2Array()
			for i in 11:
				var a := -PI / 2 + TAU * i / 10.0
				var r := 0.42 if i % 2 == 0 else 0.18
				pts.append(P2.call(0.5, 0.52) + Vector2(cos(a), sin(a)) * r * s)
			draw_polyline(pts, color, w, true)
