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
	draw_circle(center, radius, Color(1, 1, 1, 0.22))
	draw_arc(center, radius, 0, TAU, 48, Color(1, 1, 1, 0.6), 4.0, true)
	draw_circle(knob_pos, knob, Color(1, 1, 1, 0.75))
	draw_arc(knob_pos, knob, 0, TAU, 32, Color(0.2, 0.45, 0.95, 0.8), 4.0, true)
