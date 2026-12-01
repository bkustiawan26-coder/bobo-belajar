class_name Card3D
extends Node3D

signal tapped

var base: Color
var face: MeshInstance3D
var frame: MeshInstance3D
var text_label: Label3D
var icon_label: Label3D
var locked := false
var hl := false
var w := 1.4
var h := 0.9

func setup(text: String, icon: String, c: Color, width: float = 1.4, height: float = 0.9) -> void:
	base = c
	w = width
	h = height
	frame = P.box(self, Vector3(w, h, 0.12), Vector3.ZERO, c)
	face = P.box(self, Vector3(w - 0.1, h - 0.1, 0.13), Vector3(0, 0, 0.005), Color(1, 1, 1, 0.95))
	if icon != "":
		icon_label = P.label(self, icon, Vector3(0, h * 0.18, 0.09), 80, Color.WHITE, Color(0, 0, 0, 0))
	text_label = P.label(self, text, Vector3(0, -h * 0.22 if icon != "" else 0.0, 0.09), 30, Color(0.12, 0.15, 0.28), Color.WHITE, false, w * 180.0)
	var a := Area3D.new()
	a.input_ray_pickable = true
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(w, h, 0.3)
	cs.shape = shape
	a.add_child(cs)
	add_child(a)
	a.input_event.connect(_on_input)

func _on_input(_cam: Node, ev: InputEvent, _p: Vector3, _n: Vector3, _s: int) -> void:
	var tap: bool = (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed)
	if tap:
		press()

func press() -> void:
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3.ONE * 1.08, 0.08)
	tw.tween_property(self, "scale", Vector3.ONE, 0.1)
	tapped.emit()

func set_text(t: String) -> void:
	text_label.text = t

func set_text_size(s: int) -> void:
	text_label.font_size = s

func paint(c: Color) -> void:
	face.material_override = P.mat(c)

func highlight(on: bool) -> void:
	frame.material_override = P.mat(Color(1, 0.85, 0.1) if on else base, 0.5, 0.6 if on else 0.0)
	if on != hl:
		position.z += 0.15 if on else -0.15
		hl = on

func mark(good: bool) -> void:
	if good:
		paint(Color(0.75, 0.95, 0.78))
		frame.material_override = P.mat(Color(0.2, 0.7, 0.35))
	else:
		paint(Color(1.0, 0.82, 0.82))
		var tw := create_tween()
		var x := position.x
		for k in 4:
			tw.tween_property(self, "position:x", x + (0.08 if k % 2 == 0 else -0.08), 0.05)
		tw.tween_property(self, "position:x", x, 0.05)
		tw.tween_callback(func(): if not locked: paint(Color(1, 1, 1, 0.95)))
