class_name Joystick
extends Control

signal moved(v: Vector2)

var radius := 110.0
var knob := 48.0
var touch := -1
var center := Vector2.ZERO
var knob_pos := Vector2.ZERO
var value := Vector2.ZERO
var home := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	home = Vector2(radius + 40, size.y - radius - 40)
	center = home
	knob_pos = center

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		home = Vector2(radius + 40, size.y - radius - 40)
		if touch == -1:
			center = home
			knob_pos = home
		queue_redraw()

func owns(pos: Vector2) -> bool:
	return pos.x < size.x and pos.y > size.y * 0.35

func handle(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		if event.pressed and touch == -1 and owns(event.position):
			touch = event.index
			center = event.position
			knob_pos = center
			_update(event.position)
			return true
		if not event.pressed and event.index == touch:
			touch = -1
			center = home
			knob_pos = home
			value = Vector2.ZERO
			moved.emit(value)
			queue_redraw()
			return true
	elif event is InputEventScreenDrag and event.index == touch:
		_update(event.position)
		return true
	return false

func _update(pos: Vector2) -> void:
	var d := pos - center
	if d.length() > radius:
		d = d.normalized() * radius
	knob_pos = center + d
	value = d / radius
	if value.length() < 0.12:
		value = Vector2.ZERO
	moved.emit(value)
	queue_redraw()

func _draw() -> void:
	draw_circle(center, radius, Color(0.06, 0.11, 0.24, 0.32))
	draw_arc(center, radius, 0, TAU, 64, Color(1, 1, 1, 0.45), 2.5, true)
	for i in 4:
		var a := TAU * i / 4.0
		draw_circle(center + Vector2(cos(a), sin(a)) * (radius - 14.0), 3.0, Color(1, 1, 1, 0.5))
	draw_circle(knob_pos, knob, Color(1, 1, 1, 0.88))
	draw_arc(knob_pos, knob, 0, TAU, 40, Color(0.98, 0.75, 0.15, 0.9), 3.0, true)
