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

static var _bmeshes: Dictionary = {}

static func _poly(st: SurfaceTool, pts: Array) -> void:
	var c := Vector3.ZERO
	for p in pts:
		c += p
	c /= pts.size()
	var n: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
	if n.dot(c) < 0:
		pts.reverse()
		n = -n
	for i in range(1, pts.size() - 1):
		st.set_normal(n)
		st.set_uv(Vector2(pts[0].x + pts[0].z, pts[0].y))
		st.add_vertex(pts[0])
		st.set_normal(n)
		st.set_uv(Vector2(pts[i + 1].x + pts[i + 1].z, pts[i + 1].y))
		st.add_vertex(pts[i + 1])
		st.set_normal(n)
		st.set_uv(Vector2(pts[i].x + pts[i].z, pts[i].y))
		st.add_vertex(pts[i])

static func bevel_mesh(size: Vector3, r: float) -> ArrayMesh:
	var key := "%s|%.3f" % [str(size), r]
	if _bmeshes.has(key):
		return _bmeshes[key]
	var h := size / 2.0
	r = min(r, min(h.x, min(h.y, h.z)) * 0.9)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var X := func(sx, sy, sz): return Vector3(sx * h.x, sy * (h.y - r), sz * (h.z - r))
	var Y := func(sx, sy, sz): return Vector3(sx * (h.x - r), sy * h.y, sz * (h.z - r))
	var Z := func(sx, sy, sz): return Vector3(sx * (h.x - r), sy * (h.y - r), sz * h.z)
	for s in [-1, 1]:
		_poly(st, [X.call(s, -1, -1), X.call(s, 1, -1), X.call(s, 1, 1), X.call(s, -1, 1)])
		_poly(st, [Y.call(-1, s, -1), Y.call(1, s, -1), Y.call(1, s, 1), Y.call(-1, s, 1)])
		_poly(st, [Z.call(-1, -1, s), Z.call(1, -1, s), Z.call(1, 1, s), Z.call(-1, 1, s)])
	for a in [-1, 1]:
		for b in [-1, 1]:
			_poly(st, [X.call(a, b, -1), X.call(a, b, 1), Y.call(a, b, 1), Y.call(a, b, -1)])
			_poly(st, [X.call(a, -1, b), X.call(a, 1, b), Z.call(a, 1, b), Z.call(a, -1, b)])
			_poly(st, [Y.call(-1, a, b), Y.call(1, a, b), Z.call(1, a, b), Z.call(-1, a, b)])
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			for sz in [-1, 1]:
				_poly(st, [X.call(sx, sy, sz), Y.call(sx, sy, sz), Z.call(sx, sy, sz)])
	var m := st.commit()
	_bmeshes[key] = m
	return m

static func bbox(parent: Node, size: Vector3, pos: Vector3, material: Material, bevel: float = 0.06, collide: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = bevel_mesh(size, bevel)
	mi.position = pos
	mi.material_override = material
	parent.add_child(mi)
	if collide:
		solid(parent, size, pos)
	return mi

static func blob(parent: Node, radius: float, pos: Vector3, strength: float = 0.38) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(radius * 2.0, radius * 2.0)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.rotation.x = -PI / 2
	mi.position = pos + Vector3(0, 0.02, 0)
	mi.material_override = Mats.blob(strength)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func blobby_sphere(radius: float, seed_v: int, segments: int = 10, jitter: float = 0.18) -> ArrayMesh:
	var key := "blobby|%.2f|%d|%d" % [radius, seed_v, segments]
	if _bmeshes.has(key):
		return _bmeshes[key]
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = segments
	sm.rings = max(4, segments / 2)
	var arrays := sm.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var noise := FastNoiseLite.new()
	noise.seed = seed_v
	noise.frequency = 1.2 / radius
	for i in verts.size():
		var v := verts[i]
		var k := 1.0 + noise.get_noise_3dv(v) * jitter
		verts[i] = v * k
	arrays[Mesh.ARRAY_VERTEX] = verts
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var st := SurfaceTool.new()
	st.create_from(am, 0)
	st.generate_normals()
	var out := st.commit()
	_bmeshes[key] = out
	return out
