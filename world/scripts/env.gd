class_name Env
extends RefCounted

const LEAF_SETS := [
	[Color("#7cc456"), Color("#2f7a33")],
	[Color("#9bd162"), Color("#3c8a3a")],
	[Color("#f4a6c8"), Color("#c2557f")],
	[Color("#5fb35a"), Color("#245e2c")],
]

static func multimesh(parent: Node, m: Mesh, xforms: Array, mat: Material, colors: Array = [], shadow: bool = true, vis_end: float = 0.0) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not colors.is_empty()
	mm.mesh = m
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
		if mm.use_colors:
			mm.set_instance_color(i, colors[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if vis_end > 0.0:
		mi.visibility_range_end = vis_end
		mi.visibility_range_end_margin = 4.0
	parent.add_child(mi)
	return mi

static func trunk_mesh() -> Mesh:
	var c := CylinderMesh.new()
	c.top_radius = 0.12
	c.bottom_radius = 0.22
	c.height = 2.4
	c.radial_segments = 8
	c.rings = 2
	return c

static func cone_mesh() -> Mesh:
	var c := CylinderMesh.new()
	c.top_radius = 0.0
	c.bottom_radius = 1.4
	c.height = 2.2
	c.radial_segments = 10
	c.rings = 2
	return c

static func forest(parent: Node, positions: Array, rng: RandomNumberGenerator, density_shadow: bool = true) -> void:
	var trunks := []
	var canopies := {0: [], 1: [], 2: [], 3: []}
	var cones := []
	var palms_trunk := []
	var palms_leaf := []
	for p in positions:
		var s := rng.randf_range(0.85, 1.35)
		var yaw := rng.randf() * TAU
		var kind := rng.randi() % 10
		var base := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p)
		if kind < 2:
			trunks.append(base.translated_local(Vector3(0, 1.0, 0)))
			for k in 3:
				var o := Vector3(0, 2.6 + k * 1.1, 0)
				cones.append(base * Transform3D(Basis().scaled(Vector3.ONE * (1.0 - k * 0.25)), o))
		elif kind == 2:
			for k in 4:
				var t := Transform3D(Basis(Vector3(1, 0, 0), 0.08 * k).scaled(Vector3(0.6, 0.55, 0.6)), Vector3(0.12 * k, 0.65 + k * 1.2, 0))
				palms_trunk.append(base * t)
			for k in 6:
				var a := TAU * k / 6.0
				var lb := Basis(Vector3.UP, a) * Basis(Vector3(1, 0, 0), 0.5)
				palms_leaf.append(base * Transform3D(lb.scaled(Vector3(0.45, 0.12, 1.6)), Vector3(0.5, 5.0, 0) + Vector3(sin(a), -0.2, cos(a)) * 1.2))
		else:
			trunks.append(base.translated_local(Vector3(0, 1.1, 0)))
			var set_i := 2 if kind == 9 else (rng.randi() % 2 if kind < 7 else 3)
			canopies[set_i].append(base * Transform3D(Basis().scaled(Vector3(1.0, 0.85, 1.0)), Vector3(0, 3.0, 0)))
			canopies[set_i].append(base * Transform3D(Basis().scaled(Vector3(0.7, 0.65, 0.7)), Vector3(0.75, 3.6, 0.3)))
			canopies[set_i].append(base * Transform3D(Basis().scaled(Vector3(0.65, 0.6, 0.65)), Vector3(-0.7, 3.4, -0.35)))
	var bark := P.mat(Color("#7a5232"), 0.95)
	multimesh(parent, trunk_mesh(), trunks + palms_trunk, bark, [], density_shadow)
	for i in canopies:
		if canopies[i].is_empty():
			continue
		var c: Array = LEAF_SETS[i]
		multimesh(parent, P.blobby_sphere(1.5, 11 + i, 12, 0.22), canopies[i], Mats.foliage(c[0], c[1], 0.07, 5.0), [], density_shadow)
	if not cones.is_empty():
		multimesh(parent, cone_mesh(), cones, Mats.foliage(Color("#4f9e4a"), Color("#1f5a2c"), 0.05, 6.0), [], density_shadow)
	if not palms_leaf.is_empty():
		multimesh(parent, SphereMesh.new(), palms_leaf, Mats.foliage(Color("#8fd15a"), Color("#3a8a35"), 0.12, 6.0), [], density_shadow)

static func bushes(parent: Node, positions: Array, rng: RandomNumberGenerator) -> void:
	var xs := []
	for p in positions:
		var s := rng.randf_range(0.5, 0.9)
		xs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * 0.8, s)), p + Vector3(0, s * 0.45, 0)))
	multimesh(parent, P.blobby_sphere(0.8, 5, 10, 0.25), xs, Mats.foliage(Color("#6dbb4f"), Color("#2b6e30"), 0.03, 1.2), [], true, 70.0)

static func flowers(parent: Node, center: Vector3, radius: float, count: int, rng: RandomNumberGenerator) -> void:
	var xs := []
	var cols := []
	var palette := [Color("#ff6b8b"), Color("#ffd43b"), Color("#ffffff"), Color("#c084fc"), Color("#ff922b")]
	for i in count:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * radius
		var p := center + Vector3(cos(a) * r, 0.28 + rng.randf() * 0.1, sin(a) * r)
		xs.append(Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.7, 1.2)), p))
		cols.append(palette[rng.randi() % palette.size()])
	var sm := SphereMesh.new()
	sm.radius = 0.09
	sm.height = 0.14
	sm.radial_segments = 6
	sm.rings = 3
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.7
	multimesh(parent, sm, xs, m, cols, false, 45.0)

static func grass_tufts(parent: Node, positions: Array, rng: RandomNumberGenerator) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.5, 0.35)
	q.center_offset = Vector3(0, 0.175, 0)
	var xs := []
	for p in positions:
		var b := Basis(Vector3.UP, rng.randf() * PI).scaled(Vector3.ONE * rng.randf_range(0.7, 1.3))
		xs.append(Transform3D(b, p))
		xs.append(Transform3D(b * Basis(Vector3.UP, PI / 2), p))
	multimesh(parent, q, xs, Mats.foliage(Color("#8fd16a"), Color("#3f8a3a"), 0.06, 0.35), [], false, 40.0)

static func bench(parent: Node, pos: Vector3, yaw: float) -> void:
	var n := Node3D.new()
	n.position = pos
	n.rotation.y = yaw
	parent.add_child(n)
	var wood := Mats.wood(Color("#b77b45"))
	var metal := P.mat(Color("#2f3640"), 0.4)
	for i in 3:
		P.bbox(n, Vector3(1.9, 0.06, 0.12), Vector3(0, 0.46, -0.16 + i * 0.16), wood, 0.02)
	for i in 2:
		P.bbox(n, Vector3(1.9, 0.1, 0.05), Vector3(0, 0.68 + i * 0.16, -0.27), wood, 0.02)
	for x in [-0.82, 0.82]:
		P.bbox(n, Vector3(0.06, 0.44, 0.5), Vector3(x, 0.22, -0.02), metal, 0.02)
		P.bbox(n, Vector3(0.06, 0.5, 0.06), Vector3(x, 0.7, -0.28), metal, 0.02)
		P.bbox(n, Vector3(0.07, 0.05, 0.48), Vector3(x, 0.6, -0.02), metal, 0.02)
	P.blob(n, 1.1, Vector3.ZERO, 0.25)
	P.solid(parent, Vector3(1.9, 0.9, 0.6), pos + Vector3(0, 0.45, 0), yaw)

static func lamp(parent: Node, pos: Vector3, lights: Array) -> void:
	var metal := P.mat(Color("#2b3340"), 0.35)
	P.cyl(parent, 0.13, 0.35, pos + Vector3(0, 0.17, 0), Color("#2b3340"), true)
	var pole := P.cyl(parent, 0.06, 3.4, pos + Vector3(0, 1.85, 0), Color("#2b3340"), true)
	pole.material_override = metal
	var arm := P.bbox(parent, Vector3(0.6, 0.05, 0.05), pos + Vector3(0.25, 3.5, 0), metal, 0.02)
	arm.name = "LampArm"
	var head := P.cyl(parent, 0.22, 0.18, pos + Vector3(0.5, 3.42, 0), Color("#2b3340"), false, 0.08)
	head.material_override = metal
	var bulb := P.sphere(parent, 0.14, pos + Vector3(0.5, 3.3, 0), Color("#fff3c4"), 10, 0.2)
	bulb.material_override = P.mat(Color("#fff3c4"), 0.2, 1.4)
	lights.append(bulb)

static func planter(parent: Node, pos: Vector3, radius: float, rng: RandomNumberGenerator, stone: Color = Color("#c9b79c")) -> void:
	var ring := P.cyl(parent, radius, 0.45, pos + Vector3(0, 0.22, 0), stone, true, -1, 24)
	ring.material_override = Mats.plaster(stone)
	var soil := P.cyl(parent, radius - 0.12, 0.05, pos + Vector3(0, 0.44, 0), Color("#5a3d27"), false, -1, 24)
	soil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bp := []
	for i in 5:
		var a := rng.randf() * TAU
		bp.append(pos + Vector3(cos(a), 0.3, sin(a)) * (radius * 0.45))
	bushes(parent, bp, rng)
	flowers(parent, pos + Vector3(0, 0.25, 0), radius * 0.8, int(radius * 18), rng)

static func cloud(parent: Node, pos: Vector3, size: float) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	for i in 3:
		var q := QuadMesh.new()
		q.size = Vector2(size * (1.0 - i * 0.2), size * 0.45)
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.material_override = Mats.cloud()
		mi.position = Vector3((i - 1) * size * 0.3, i * 0.6, 0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	return n

static func flagpole(parent: Node, pos: Vector3) -> void:
	P.cyl(parent, 0.3, 0.3, pos + Vector3(0, 0.15, 0), Color("#d8d2c6"), true)
	var pole := P.cyl(parent, 0.05, 7.0, pos + Vector3(0, 3.5, 0), Color("#e5e7eb"))
	pole.material_override = P.mat(Color("#e5e7eb"), 0.3)
	P.sphere(parent, 0.09, pos + Vector3(0, 7.05, 0), Color("#f5c84b"), 8, 0.3)
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.8, 1.2)
	plane.subdivide_width = 12
	plane.subdivide_depth = 4
	var f := MeshInstance3D.new()
	f.mesh = plane
	f.rotation = Vector3(PI / 2, 0, 0)
	f.position = pos + Vector3(0.95, 6.3, 0)
	f.material_override = Mats.flag()
	parent.add_child(f)
