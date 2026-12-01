class_name FractionPie
extends Node3D

signal slice_tapped(index: int)

const EMPTY := Color(0.96, 0.92, 0.82)
const FULL := Color(1.0, 0.55, 0.25)

var parts := 2
var radius := 1.0
var filled: Array = []
var slices: Array = []
var interactive := false
static var _m_empty: StandardMaterial3D
static var _m_full: StandardMaterial3D

static func _m(full: bool) -> StandardMaterial3D:
	if _m_empty == null:
		_m_empty = StandardMaterial3D.new()
		_m_empty.albedo_color = EMPTY
		_m_empty.roughness = 0.7
		_m_empty.cull_mode = BaseMaterial3D.CULL_DISABLED
		_m_full = _m_empty.duplicate()
		_m_full.albedo_color = FULL
	return _m_full if full else _m_empty

func setup(d: int, r: float = 1.0, can_tap: bool = false) -> void:
	parts = max(1, d)
	radius = r
	interactive = can_tap
	for c in get_children():
		c.queue_free()
	slices.clear()
	filled.clear()
	P.cyl(self, r * 1.06, 0.08, Vector3(0, -0.06, 0), Color(0.55, 0.38, 0.25), false, -1, 40)
	for i in parts:
		var mi := MeshInstance3D.new()
		mi.mesh = _wedge(i)
		mi.material_override = _m(false)
		add_child(mi)
		slices.append(mi)
		filled.append(false)
		if interactive:
			var a := Area3D.new()
			a.input_ray_pickable = true
			var cs := CollisionShape3D.new()
			var shape := ConvexPolygonShape3D.new()
			shape.points = _wedge_points(i)
			cs.shape = shape
			a.add_child(cs)
			add_child(a)
			var idx := i
			a.input_event.connect(func(_cam, ev, _p, _n, _s): _on_input(ev, idx))

func _on_input(ev: InputEvent, idx: int) -> void:
	var tapped: bool = (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed)
	if tapped:
		toggle(idx)
		slice_tapped.emit(idx)

func _wedge_points(i: int) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var a0 := TAU * i / parts
	var a1 := TAU * (i + 1) / parts
	var steps: int = max(2, int(24 / parts) + 1)
	for y in [0.0, 0.18]:
		pts.append(Vector3(0, y, 0))
		for k in steps + 1:
			var a: float = lerp(a0, a1, float(k) / steps)
			pts.append(Vector3(sin(a) * radius, y, cos(a) * radius))
	return pts

func _wedge(i: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a0 := TAU * i / parts + 0.012
	var a1 := TAU * (i + 1) / parts - 0.012
	var steps: int = max(2, int(48 / parts) + 1)
	var h := 0.18
	var gap := 0.025
	var mid := (a0 + a1) / 2.0
	var off := Vector3(sin(mid), 0, cos(mid)) * gap
	for k in steps:
		var b0: float = lerp(a0, a1, float(k) / steps)
		var b1: float = lerp(a0, a1, float(k + 1) / steps)
		var p0 := Vector3(sin(b0) * radius, 0, cos(b0) * radius) + off
		var p1 := Vector3(sin(b1) * radius, 0, cos(b1) * radius) + off
		var c := off
		var up := Vector3(0, h, 0)
		st.set_normal(Vector3.UP)
		st.add_vertex(c + up)
		st.add_vertex(p1 + up)
		st.add_vertex(p0 + up)
		var n := Vector3(sin((b0 + b1) / 2.0), 0, cos((b0 + b1) / 2.0))
		st.set_normal(n)
		st.add_vertex(p0)
		st.add_vertex(p0 + up)
		st.add_vertex(p1 + up)
		st.add_vertex(p0)
		st.add_vertex(p1 + up)
		st.add_vertex(p1)
	for side in [[a0, -1], [a1, 1]]:
		var p := Vector3(sin(side[0]) * radius, 0, cos(side[0]) * radius) + off
		var up := Vector3(0, h, 0)
		st.set_normal(Vector3(cos(side[0]), 0, -sin(side[0])) * side[1])
		if side[1] < 0:
			st.add_vertex(off)
			st.add_vertex(off + up)
			st.add_vertex(p + up)
			st.add_vertex(off)
			st.add_vertex(p + up)
			st.add_vertex(p)
		else:
			st.add_vertex(off)
			st.add_vertex(p + up)
			st.add_vertex(off + up)
			st.add_vertex(off)
			st.add_vertex(p)
			st.add_vertex(p + up)
	return st.commit()

func toggle(i: int) -> void:
	if i < 0 or i >= parts:
		return
	filled[i] = not filled[i]
	_paint(i)

func fill(n: int) -> void:
	for i in parts:
		filled[i] = i < n
		_paint(i)

func _paint(i: int) -> void:
	(slices[i] as MeshInstance3D).material_override = _m(filled[i])

func count() -> int:
	var c := 0
	for f in filled:
		if f:
			c += 1
	return c
