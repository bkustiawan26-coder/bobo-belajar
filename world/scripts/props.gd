class_name P
extends RefCounted

static var _mats: Dictionary = {}

static func mat(c: Color, rough: float = 0.85, emit: float = 0.0) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f" % [c.to_html(), rough, emit]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	_mats[key] = m
	return m

static func mesh(parent: Node, m: Mesh, pos: Vector3, c: Color, rough: float = 0.85, emit: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat(c, rough, emit)
	parent.add_child(mi)
	return mi

static func box(parent: Node, size: Vector3, pos: Vector3, c: Color, collide: bool = false, rough: float = 0.85) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	var mi := mesh(parent, bm, pos, c, rough)
	if collide:
		solid(parent, size, pos)
	return mi

static func solid(parent: Node, size: Vector3, pos: Vector3, rot_y: float = 0.0) -> StaticBody3D:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	body.position = pos
	body.rotation.y = rot_y
	parent.add_child(body)
	return body

static func cyl(parent: Node, radius: float, height: float, pos: Vector3, c: Color, collide: bool = false, top: float = -1.0, segments: int = 16) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = radius if top < 0 else top
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = segments
	cm.rings = 1
	var mi := mesh(parent, cm, pos, c)
	if collide:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		cs.shape = shape
		body.add_child(cs)
		body.position = pos
		parent.add_child(body)
	return mi

static func sphere(parent: Node, radius: float, pos: Vector3, c: Color, segments: int = 16, rough: float = 0.8) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = segments
	sm.rings = max(4, segments / 2)
	return mesh(parent, sm, pos, c, rough)

static func capsule(parent: Node, radius: float, height: float, pos: Vector3, c: Color) -> MeshInstance3D:
	var cm := CapsuleMesh.new()
	cm.radius = radius
	cm.height = height
	cm.radial_segments = 12
	cm.rings = 4
	return mesh(parent, cm, pos, c)

static func label(parent: Node, text: String, pos: Vector3, size: int = 64, c: Color = Color.WHITE, outline: Color = Color(0.1, 0.1, 0.2), billboard: bool = false, width: float = 0.0) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.font_size = size
	l.outline_size = max(4, size / 6)
	l.modulate = c
	l.outline_modulate = outline
	l.pixel_size = 0.005
	if Game.font_bold:
		l.font = Game.font_bold
	if billboard:
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	if width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.width = width
	l.double_sided = true
	parent.add_child(l)
	return l

static func area(parent: Node, size: Vector3, pos: Vector3) -> Area3D:
	var a := Area3D.new()
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	a.add_child(cs)
	a.position = pos
	a.monitoring = true
	parent.add_child(a)
	return a
