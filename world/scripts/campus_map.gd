class_name CampusMap
extends Control

signal travel(key: String)

var campus: Campus
var player: Player
var hot: Dictionary = {}

func setup(c: Campus, p: Player) -> void:
	campus = c
	player = p
	mouse_filter = Control.MOUSE_FILTER_STOP

func _to_map(v: Vector3) -> Vector2:
	var s: float = min(size.x, size.y) / 132.0
	return size / 2.0 + Vector2(v.x, v.z) * s

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if campus == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.55, 0.78, 0.45), true)
	var s: float = min(size.x, size.y) / 132.0
	draw_circle(size / 2.0, 16.0 * s, Color(0.93, 0.87, 0.76))
	hot.clear()
	for key in Campus.LAYOUT:
		var a := deg_to_rad(Campus.LAYOUT[key])
		var dir := Vector3(cos(a), 0, sin(a))
		draw_line(_to_map(dir * 14.0), _to_map(dir * (Campus.RING - 5.0)), Color(0.9, 0.86, 0.78), 4.0 * s)
		var b: Dictionary = Game.building(key)
		var c := _to_map(dir * Campus.RING)
		var r := Rect2(c - Vector2(8, 8) * s, Vector2(16, 16) * s)
		draw_rect(r, b["color"], true)
		draw_rect(r, Color.WHITE, false, 3.0)
		hot[key] = r
		var font := Game.font_bold if Game.font_bold else get_theme_default_font()
		var title := str(b["title"])
		var fs := 20
		var w := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(font, c + Vector2(-w / 2.0, 10 * s + 22), title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.1, 0.12, 0.2))
	var ma := deg_to_rad(Mengaji.ANGLE)
	var mdir := Vector3(cos(ma), 0, sin(ma))
	draw_line(_to_map(mdir * 14.0), _to_map(mdir * (Mengaji.RADIUS - 4.0)), Color(0.9, 0.86, 0.78), 3.0 * s)
	var mc := _to_map(Mengaji.position())
	var mr := Rect2(mc - Vector2(7, 7) * s, Vector2(14, 14) * s)
	draw_rect(mr, Game.building("mengaji")["color"], true)
	draw_rect(mr, Color.WHITE, false, 3.0)
	hot["mengaji"] = mr
	var mfont := Game.font_bold if Game.font_bold else get_theme_default_font()
	var mw := mfont.get_string_size("Ruang Mengaji", HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	draw_string(mfont, mc + Vector2(-mw / 2.0, 9 * s + 22), "Ruang Mengaji", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.1, 0.12, 0.2))
	var pr := Rect2(size / 2.0 - Vector2(6, 6) * s, Vector2(12, 12) * s)
	hot["plaza"] = pr
	if player:
		var pos := player.global_position
		if pos.x > 300:
			var key := ""
			for k in campus.interiors:
				if (campus.interiors[k]["node"] as Node3D).position.distance_to(pos) < 25:
					key = k
			if key != "":
				pos = campus.doors[key]["pos"]
		var pp := _to_map(pos)
		draw_circle(pp, 9.0, Color(0.95, 0.25, 0.25))
		draw_arc(pp, 12.0, 0, TAU, 24, Color.WHITE, 3.0)

func _gui_input(event: InputEvent) -> void:
	var pos := Vector2(-1, -1)
	if event is InputEventMouseButton and event.pressed:
		pos = event.position
	elif event is InputEventScreenTouch and event.pressed:
		pos = event.position
	if pos.x < 0:
		return
	for key in hot:
		if (hot[key] as Rect2).grow(10).has_point(pos):
			travel.emit(key)
			return
