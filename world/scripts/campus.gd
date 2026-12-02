class_name Campus
extends Node3D

signal entered_area(key: String)

const RING := 38.0
const LAYOUT := {
	"math": -90.0,
	"science": -30.0,
	"language": 30.0,
	"social": 90.0,
	"library": 150.0,
	"hall": 210.0,
}
const INTERIOR_ORIGIN := Vector3(400, 0, 0)

var doors: Dictionary = {}
var interiors: Dictionary = {}
var spawn := Vector3(0, 0.2, 12)
var vegetation: Node3D
var outdoor: Node3D
var indoor: Node3D
var sun: DirectionalLight3D
var env: WorldEnvironment
var lamps: Array = []
var quality := "balanced"
var clouds: Array = []
var spinners: Array = []
var door_panels: Array = []
var birds: Array = []
var t := 0.0
var rng := RandomNumberGenerator.new()

func build() -> void:
	rng.seed = 2026
	outdoor = Node3D.new()
	outdoor.name = "Outdoor"
	add_child(outdoor)
	indoor = Node3D.new()
	indoor.name = "Indoor"
	add_child(indoor)
	vegetation = Node3D.new()
	vegetation.name = "Vegetation"
	outdoor.add_child(vegetation)
	_environment()
	_ground()
	_plaza()
	_entrance()
	var i := 0
	for key in LAYOUT:
		_building(key, deg_to_rad(LAYOUT[key]), i)
		i += 1
	Mengaji.build(self, i)
	_trees()
	_boundary()
	_sky_life()

func _environment() -> void:
	env = WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("#2f74d0")
	sm.sky_horizon_color = Color("#a9d4f2")
	sm.sky_curve = 0.12
	sm.ground_bottom_color = Color("#3d6b3a")
	sm.ground_horizon_color = Color("#a9d4f2")
	sm.sun_angle_max = 20.0
	sm.sun_curve = 0.1
	sky.sky_material = sm
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_color = Color("#d9dee6")
	e.ambient_light_energy = 0.5
	e.ambient_light_sky_contribution = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.0
	e.tonemap_white = 6.0
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.12
	e.adjustment_contrast = 1.06
	e.fog_enabled = true
	e.fog_light_color = Color("#bcd9f0")
	e.fog_density = 0.0015
	e.fog_aerial_perspective = 0.4
	e.glow_enabled = false
	env.environment = e
	add_child(env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-47, -38, 0)
	sun.light_energy = 1.2
	sun.light_color = Color("#fff1d8")
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5
	sun.shadow_bias = 0.04
	sun.directional_shadow_max_distance = 42.0
	add_child(sun)

func _ground() -> void:
	var g := PlaneMesh.new()
	g.size = Vector2(240, 240)
	var gm := MeshInstance3D.new()
	gm.mesh = g
	gm.material_override = Mats.grass()
	outdoor.add_child(gm)
	P.solid(self, Vector3(240, 1, 240), Vector3(0, -0.5, 0))
	for key in LAYOUT:
		var a := deg_to_rad(LAYOUT[key])
		var dir := Vector3(cos(a), 0, sin(a))
		var side_dir := dir.rotated(Vector3.UP, PI / 2)
		var length := RING - 20.0
		var mid := dir * (16.0 + length / 2.0)
		var road := P.bbox(outdoor, Vector3(length, 0.08, 4.2), mid + Vector3(0, 0.02, 0), Mats.path_stone(), 0.02)
		road.rotation.y = -a
		for s in [-1, 1]:
			var curb := P.bbox(outdoor, Vector3(length, 0.16, 0.3), mid + side_dir * 2.3 * s + Vector3(0, 0.06, 0), P.mat(Color("#e8e2d6")), 0.04)
			curb.rotation.y = -a
			Env.lamp(outdoor, dir * 25.5 + side_dir * 3.2 * s, lamps)
		var hedge_pts := []
		for k in 8:
			for s in [-1, 1]:
				hedge_pts.append(dir * (18.0 + k * 2.4) + side_dir * 4.0 * s)
		Env.bushes(outdoor, hedge_pts, rng)

func _plaza() -> void:
	var paving := P.cyl(outdoor, 16.0, 0.1, Vector3(0, 0.03, 0), Color.WHITE, false, -1, 64)
	paving.material_override = Mats.paving()
	for r in [15.6, 11.6, 7.6]:
		var ring := P.cyl(outdoor, r, 0.11, Vector3(0, 0.035, 0), Color("#b9946c"), false, -1, 64)
		ring.material_override = P.mat(Color("#b9946c"), 0.85)
		var inner := P.cyl(outdoor, r - 0.35, 0.115, Vector3(0, 0.036, 0), Color.WHITE, false, -1, 64)
		inner.material_override = Mats.paving()
	var stone := Mats.plaster(Color("#e6dccb"))
	var b1 := P.cyl(outdoor, 4.2, 0.6, Vector3(0, 0.3, 0), Color.WHITE, true, -1, 40)
	b1.material_override = stone
	var w1 := P.cyl(outdoor, 3.9, 0.08, Vector3(0, 0.55, 0), Color.WHITE, false, -1, 40)
	w1.material_override = Mats.water()
	var b2 := P.cyl(outdoor, 0.6, 1.3, Vector3(0, 1.2, 0), Color.WHITE, true, 0.45, 20)
	b2.material_override = stone
	var b3 := P.cyl(outdoor, 1.9, 0.25, Vector3(0, 1.9, 0), Color.WHITE, false, 1.6, 32)
	b3.material_override = stone
	var w2 := P.cyl(outdoor, 1.7, 0.06, Vector3(0, 2.03, 0), Color.WHITE, false, -1, 32)
	w2.material_override = Mats.water()
	var spray := CPUParticles3D.new()
	spray.position = Vector3(0, 2.1, 0)
	spray.amount = 60
	spray.lifetime = 1.3
	spray.direction = Vector3(0, 1, 0)
	spray.spread = 18.0
	spray.initial_velocity_min = 3.0
	spray.initial_velocity_max = 4.2
	spray.gravity = Vector3(0, -6.5, 0)
	spray.scale_amount_min = 0.05
	spray.scale_amount_max = 0.09
	var drop := SphereMesh.new()
	drop.radius = 0.5
	drop.height = 1.0
	drop.radial_segments = 6
	drop.rings = 3
	spray.mesh = drop
	spray.material_override = P.mat(Color(0.7, 0.9, 1.0, 0.75), 0.1)
	spray.name = "FountainSpray"
	outdoor.add_child(spray)
	_mascot(Vector3(0, 2.1, 0))
	Env.flagpole(outdoor, Vector3(-6.0, 0, -11.0))
	for i in 8:
		var a := TAU * i / 8.0 + PI / 8.0
		var pos := Vector3(cos(a), 0, sin(a)) * 13.6
		Env.bench(outdoor, pos, -a - PI / 2)
		Env.lamp(outdoor, Vector3(cos(a + 0.25), 0, sin(a + 0.25)) * 15.0, lamps)
	for i in 6:
		var a := TAU * i / 6.0
		Env.planter(outdoor, Vector3(cos(a), 0, sin(a)) * 8.6, 1.5, rng)
	var shade := []
	for i in 6:
		if i == 2:
			continue
		var a := TAU * i / 6.0
		shade.append(Vector3(cos(a), 0, sin(a)) * 19.5)
	var shade_node := Node3D.new()
	shade_node.name = "ShadeTrees"
	vegetation.add_child(shade_node)
	Env.forest(shade_node, shade, rng)
	var board := Node3D.new()
	board.position = Vector3(3.6, 0, 10.5)
	board.rotation.y = -0.3
	outdoor.add_child(board)
	P.bbox(board, Vector3(0.12, 2.2, 0.12), Vector3(-1.1, 1.1, 0), Mats.wood(), 0.03, true)
	P.bbox(board, Vector3(0.12, 2.2, 0.12), Vector3(1.1, 1.1, 0), Mats.wood(), 0.03, true)
	P.bbox(board, Vector3(2.5, 1.5, 0.1), Vector3(0, 1.55, 0), P.mat(Color("#1e3a8a")), 0.04)
	P.label(board, "PETA SEKOLAH", Vector3(0, 2.1, 0.07), 40, Color("#fde68a"), Color("#1e3a8a"))
	var y := 1.88
	for key in LAYOUT.keys() + ["mengaji"]:
		P.label(board, "• %s" % Game.building(key)["title"], Vector3(0, y, 0.07), 24, Color.WHITE, Color("#1e3a8a"))
		y -= 0.15
	var plaza_area := P.area(self, Vector3(30, 4, 30), Vector3(0, 2, 0))
	plaza_area.body_entered.connect(func(b): if b is Player: entered_area.emit("plaza"))

func _mascot(base: Vector3) -> void:
	var m := Node3D.new()
	m.name = "BoboStatue"
	m.position = base
	outdoor.add_child(m)
	var gold := P.mat(Color("#f2b632"), 0.28).duplicate()
	gold.metallic = 0.65
	var body := P.sphere(m, 0.75, Vector3(0, 1.0, 0), Color.WHITE, 24, 0.3)
	body.material_override = gold
	var headm := P.sphere(m, 0.58, Vector3(0, 1.95, 0), Color.WHITE, 24, 0.3)
	headm.material_override = gold
	P.bbox(m, Vector3(0.78, 0.36, 0.16), Vector3(0, 1.98, 0.46), P.mat(Color("#1f2a44"), 0.2), 0.08)
	for s in [-1, 1]:
		var eye := P.sphere(m, 0.07, Vector3(0.16 * s, 2.0, 0.55), Color("#7dd3fc"), 10, 0.2)
		eye.material_override = P.mat(Color("#7dd3fc"), 0.2, 1.5)
		var arm := P.capsule(m, 0.12, 0.6, Vector3(0.82 * s, 1.15, 0), Color.WHITE)
		arm.material_override = gold
		arm.rotation.z = -0.5 * s
	P.cyl(m, 0.03, 0.42, Vector3(0, 2.68, 0), Color("#374151"))
	var tip := P.sphere(m, 0.09, Vector3(0, 2.92, 0), Color("#ef4444"), 10, 0.3)
	tip.material_override = P.mat(Color("#ef4444"), 0.3, 1.2)
	var book := P.bbox(m, Vector3(0.7, 0.08, 0.5), Vector3(0, 1.0, 0.82), P.mat(Color("#2563eb")), 0.02)
	book.rotation.x = -0.5
	spinners.append({"node": m, "speed": 0.25})

func _entrance() -> void:
	var g := Node3D.new()
	g.name = "Gerbang"
	g.position = Vector3(0, 0, 16.5)
	outdoor.add_child(g)
	var brick := Mats.brick(Color("#c2410c"))
	for x in [-3.3, 3.3]:
		P.bbox(g, Vector3(1.1, 4.4, 1.1), Vector3(x, 2.2, 0), brick, 0.06, true)
		P.bbox(g, Vector3(1.4, 0.3, 1.4), Vector3(x, 4.5, 0), P.mat(Color("#f3e8d2")), 0.05)
		var lampb := P.sphere(g, 0.25, Vector3(x, 4.95, 0), Color("#fff3c4"), 12, 0.2)
		lampb.material_override = P.mat(Color("#fff3c4"), 0.2, 1.2)
	P.bbox(g, Vector3(7.8, 0.9, 0.7), Vector3(0, 4.15, 0), P.mat(Color("#1e3a8a"), 0.6), 0.08)
	P.label(g, "SEKOLAH BOBO BELAJAR", Vector3(0, 4.22, 0.37), 64, Color("#fde68a"), Color("#1e3a8a"))
	var back := P.label(g, "Selamat datang, %s!" % Game.nickname(), Vector3(0, 4.22, -0.37), 52, Color("#fde68a"), Color("#1e3a8a"))
	back.rotation.y = PI

func _window(root: Node3D, pos: Vector3, w: float, h: float, frame: Material, arched: bool = false) -> void:
	P.bbox(root, Vector3(w + 0.22, h + 0.22, 0.12), pos + Vector3(0, 0, 0.02), frame, 0.03)
	P.bbox(root, Vector3(w, h, 0.1), pos + Vector3(0, 0, 0.06), Mats.glass(), 0.01)
	P.bbox(root, Vector3(0.06, h, 0.06), pos + Vector3(0, 0, 0.12), frame, 0.01)
	P.bbox(root, Vector3(w, 0.06, 0.06), pos + Vector3(0, h * 0.15, 0.12), frame, 0.01)
	P.bbox(root, Vector3(w + 0.4, 0.1, 0.3), pos + Vector3(0, -h / 2.0 - 0.12, 0.12), P.mat(Color("#f3efe7")), 0.03)
	if arched:
		var arch := P.cyl(root, w / 2.0 + 0.11, 0.12, pos + Vector3(0, h / 2.0, 0.02), Color.WHITE, false, -1, 20)
		arch.rotation.x = PI / 2
		arch.material_override = frame
		var ag := P.cyl(root, w / 2.0, 0.1, pos + Vector3(0, h / 2.0, 0.06), Color.WHITE, false, -1, 20)
		ag.rotation.x = PI / 2
		ag.material_override = Mats.glass()

func _building(key: String, a: float, idx: int) -> void:
	var info: Dictionary = Game.building(key)
	var dir := Vector3(cos(a), 0, sin(a))
	var root := Node3D.new()
	root.name = "Building_%s" % key
	root.position = dir * RING
	root.rotation.y = -a - PI / 2
	outdoor.add_child(root)
	var col: Color = info["color"]
	var w := 16.0
	var d := 11.0
	var h := 7.0 if key != "hall" else 8.0
	var wall_col := col.lerp(Color("#fff7ed"), 0.62)
	var wall: Material = Mats.plaster(wall_col)
	if key == "social":
		wall = Mats.brick(Color("#b4532a"))
	var trim: Material = P.mat(Color("#fbf7f0"), 0.7)
	var accent: Material = P.mat(col.darkened(0.1), 0.6)
	P.bbox(root, Vector3(w + 0.6, 0.6, d + 0.6), Vector3(0, 0.3, 0), Mats.plaster(Color("#d8d0c4")), 0.08)
	P.bbox(root, Vector3(w, h, d), Vector3(0, h / 2.0 + 0.3, 0), wall, 0.12)
	P.solid(self, Vector3(w + 0.6, h, d + 0.6), root.position + Vector3(0, h / 2.0, 0), root.rotation.y)
	P.bbox(root, Vector3(w + 0.5, 0.35, d + 0.5), Vector3(0, h + 0.4, 0), trim, 0.06)
	for x in [-w / 2.0 + 0.35, w / 2.0 - 0.35]:
		P.bbox(root, Vector3(0.6, h, 0.6), Vector3(x, h / 2.0 + 0.3, d / 2.0), accent, 0.08)
	var arched := key in ["language", "hall"]
	for row in 2:
		for c in 6:
			var x := -6.25 + c * 2.5
			if row == 0 and absf(x) < 2.0:
				continue
			_window(root, Vector3(x, 2.3 + row * 2.7, d / 2.0 + 0.02), 1.3, 1.5, trim if key != "science" else accent, arched)
	_door(root, d, col)
	_roof(root, key, w, d, h, col)
	_landmark(root, key, d)
	P.bbox(root, Vector3(8.6, 1.1, 0.18), Vector3(0, h - 0.65, d / 2.0 + 0.12), P.mat(Color("#ffffff"), 0.6), 0.08)
	P.label(root, str(info["title"]), Vector3(0, h - 0.65, d / 2.0 + 0.23), 64, col.darkened(0.45), Color.WHITE)
	var icons := {"math": "➗", "science": "🔬", "language": "📖", "social": "🗺️", "library": "💻", "hall": "🏆"}
	P.label(root, icons.get(key, "⭐"), Vector3(-5.2, h - 0.65, d / 2.0 + 0.23), 90, Color.WHITE, Color(0, 0, 0, 0))
	var door_world := root.to_global(Vector3(0, 0, d / 2.0 + 2.6))
	doors[key] = {"pos": door_world, "yaw": root.rotation.y}
	var trigger := Door.new()
	trigger.key = key
	trigger.prompt = "Masuk %s" % info["title"]
	trigger.mode = "enter"
	trigger.position = door_world + Vector3(0, 1.2, 0)
	trigger.rotation.y = root.rotation.y
	add_child(trigger)
	var near := P.area(self, Vector3(14, 4, 10), root.to_global(Vector3(0, 2, d / 2.0 + 5.0)))
	near.body_entered.connect(func(b): if b is Player: entered_area.emit(key))
	var bush_pts := []
	for x in [-7.2, -5.6, -4.0, 4.0, 5.6, 7.2]:
		bush_pts.append(root.to_global(Vector3(x, 0, d / 2.0 + 0.9)))
	Env.bushes(outdoor, bush_pts, rng)
	Env.flowers(outdoor, root.to_global(Vector3(-5.6, 0, d / 2.0 + 1.6)), 1.4, 22, rng)
	Env.flowers(outdoor, root.to_global(Vector3(5.6, 0, d / 2.0 + 1.6)), 1.4, 22, rng)
	_interior(key, idx)

func _door(root: Node3D, d: float, col: Color) -> void:
	var frame := P.mat(col.darkened(0.35), 0.5)
	P.bbox(root, Vector3(3.2, 3.6, 0.3), Vector3(0, 2.1, d / 2.0 + 0.05), frame, 0.06)
	P.bbox(root, Vector3(2.7, 3.2, 0.1), Vector3(0, 1.95, d / 2.0 + 0.16), P.mat(Color("#2b2f3a")), 0.02)
	var panels := []
	for s in [-1, 1]:
		var p := P.bbox(root, Vector3(1.3, 3.1, 0.08), Vector3(0.66 * s, 1.95, d / 2.0 + 0.22), Mats.glass(Color(0.6, 0.85, 0.95)), 0.02)
		P.bbox(p, Vector3(0.06, 0.5, 0.06), Vector3(-0.5 * s, 0, 0.06), P.mat(Color("#d1d5db"), 0.3), 0.02)
		panels.append({"node": p, "closed": p.position.x, "dir": s})
	door_panels.append({"panels": panels, "world": root.to_global(Vector3(0, 0, d / 2.0 + 1.0)), "open": 0.0})
	P.bbox(root, Vector3(4.6, 0.25, 2.2), Vector3(0, 3.95, d / 2.0 + 1.1), P.mat(col, 0.5), 0.06)
	for x in [-2.0, 2.0]:
		P.bbox(root, Vector3(0.16, 3.7, 0.16), Vector3(x, 2.05, d / 2.0 + 2.0), P.mat(Color("#f8fafc"), 0.4), 0.04)
	for k in 3:
		P.bbox(root, Vector3(4.6 - k * 0.3, 0.16, 0.5), Vector3(0, 0.08 + k * 0.16, d / 2.0 + 2.6 - k * 0.45), P.mat(Color("#e5ded2")), 0.03)

func _roof(root: Node3D, key: String, w: float, d: float, h: float, col: Color) -> void:
	match key:
		"math":
			for x in range(-7, 8, 2):
				P.bbox(root, Vector3(1.4, 0.7, 0.4), Vector3(x, h + 0.95, d / 2.0 - 0.2), P.mat(col.lightened(0.1)), 0.05)
			for i in 4:
				var tri := PrismMesh.new()
				tri.size = Vector3(1.6, 1.4, 0.3)
				var tm := P.mesh(root, tri, Vector3(-4.5 + i * 3.0, h + 1.3, d / 2.0 - 0.5), Color.WHITE)
				tm.material_override = P.mat([Color("#f97316"), Color("#fbbf24"), Color("#ef4444"), Color("#22c55e")][i], 0.6)
		"science":
			var dome := P.sphere(root, 2.6, Vector3(3.0, h + 0.6, 0), Color.WHITE, 24, 0.3)
			dome.scale = Vector3(1, 0.85, 1)
			dome.material_override = P.mat(Color("#f1f5f9"), 0.3)
			var slit := P.bbox(root, Vector3(0.6, 2.4, 0.2), Vector3(3.0, h + 1.6, 2.2), P.mat(Color("#1e293b")), 0.05)
			slit.rotation.x = -0.4
			for i in 3:
				var panel := P.bbox(root, Vector3(2.2, 0.08, 1.4), Vector3(-5.0 + i * 2.6, h + 1.0, -1.0), Mats.glass(Color("#1d4ed8")), 0.02)
				panel.rotation.x = -0.45
		"language", "library":
			var roof := PrismMesh.new()
			roof.size = Vector3(w + 1.2, 2.8, d + 1.2)
			var rm := P.mesh(root, roof, Vector3(0, h + 1.95, 0), Color.WHITE)
			rm.material_override = Mats.roof(col.darkened(0.15))
			if key == "library":
				var dome := P.sphere(root, 2.2, Vector3(0, h + 3.2, 0), Color.WHITE, 24, 0.3)
				dome.scale = Vector3(1, 0.8, 1)
				dome.material_override = Mats.glass(Color("#7dd3fc"))
		"social":
			var r1 := CylinderMesh.new()
			r1.top_radius = 4.0
			r1.bottom_radius = 11.5
			r1.height = 2.0
			r1.radial_segments = 4
			var m1 := P.mesh(root, r1, Vector3(0, h + 1.5, 0), Color.WHITE)
			m1.rotation.y = PI / 4
			m1.scale = Vector3(1.0, 1.0, 0.72)
			m1.material_override = Mats.roof(Color("#7c2d12"))
			var r2 := CylinderMesh.new()
			r2.top_radius = 0.6
			r2.bottom_radius = 4.6
			r2.height = 2.4
			r2.radial_segments = 4
			var m2 := P.mesh(root, r2, Vector3(0, h + 3.7, 0), Color.WHITE)
			m2.rotation.y = PI / 4
			m2.scale = Vector3(1.0, 1.0, 0.72)
			m2.material_override = Mats.roof(Color("#9a3412"))
		"hall":
			var ped := PrismMesh.new()
			ped.size = Vector3(10.0, 2.2, 1.2)
			var pm := P.mesh(root, ped, Vector3(0, h + 1.5, d / 2.0 + 2.4), Color.WHITE)
			pm.material_override = P.mat(Color("#fef3c7"), 0.6)
			P.bbox(root, Vector3(10.4, 0.4, 3.2), Vector3(0, h + 0.3, d / 2.0 + 1.4), P.mat(Color("#fde68a"), 0.6), 0.06)
			for x in [-4.4, -2.2, 2.2, 4.4]:
				P.cyl(root, 0.38, h, Vector3(x, h / 2.0 + 0.3, d / 2.0 + 2.6), Color("#fffbeb"), false, 0.32)
				P.solid(self, Vector3(0.8, h, 0.8), root.to_global(Vector3(x, h / 2.0, d / 2.0 + 2.6)))
			P.label(root, "⭐", Vector3(0, h + 1.6, d / 2.0 + 3.05), 160, Color.WHITE, Color(0, 0, 0, 0))

func _landmark(root: Node3D, key: String, d: float) -> void:
	var front := Vector3(0, 0, d / 2.0 + 6.5)
	match key:
		"math":
			var n := Node3D.new()
			n.position = front + Vector3(-5.5, 0, 0)
			root.add_child(n)
			for i in 3:
				var blk := P.bbox(n, Vector3(1.1, 1.1, 1.1), Vector3(i * 1.25 - 1.25, 0.55 + (1.1 if i == 1 else 0.0), 0), P.mat([Color("#f97316"), Color("#3b82f6"), Color("#22c55e")][i], 0.5), 0.12)
				P.label(blk, ["1", "2", "3"][i], Vector3(0, 0, 0.57), 110, Color.WHITE, Color(0, 0, 0, 0.25))
			P.bbox(n, Vector3(1.1, 1.1, 1.1), Vector3(0, 0.55, 0), P.mat(Color("#fbbf24"), 0.5), 0.12)
			P.solid(self, Vector3(3.8, 2.2, 1.2), root.to_global(n.position + Vector3(0, 1.1, 0)), root.rotation.y)
		"science":
			var atom := Node3D.new()
			atom.position = front + Vector3(5.5, 2.2, 0)
			root.add_child(atom)
			P.cyl(root, 0.5, 1.2, front + Vector3(5.5, 0.6, 0), Color("#e2e8f0"))
			P.solid(self, Vector3(1.0, 1.2, 1.0), root.to_global(front + Vector3(5.5, 0.6, 0)), root.rotation.y)
			var core := P.sphere(atom, 0.45, Vector3.ZERO, Color("#ef4444"), 16, 0.3)
			core.material_override = P.mat(Color("#ef4444"), 0.3, 0.4)
			for i in 3:
				var ring := TorusMesh.new()
				ring.inner_radius = 1.05
				ring.outer_radius = 1.15
				ring.rings = 24
				var rmi := P.mesh(atom, ring, Vector3.ZERO, Color("#38bdf8"), 0.3)
				rmi.rotation = Vector3(PI / 2 + i * 0.6, i * 1.0, 0)
			spinners.append({"node": atom, "speed": 0.8})
		"language":
			var n := Node3D.new()
			n.position = front + Vector3(5.0, 0, 0)
			root.add_child(n)
			for i in 3:
				var bk := P.bbox(n, Vector3(2.2 - i * 0.25, 0.45, 1.6 - i * 0.15), Vector3(0, 0.23 + i * 0.46, 0), P.mat([Color("#8b5cf6"), Color("#ec4899"), Color("#14b8a6")][i], 0.6), 0.05)
				bk.rotation.y = i * 0.18
			P.label(n, "A B C", Vector3(0, 1.9, 0), 120, Color("#fde68a"), Color("#4c1d95"), true)
			P.solid(self, Vector3(2.2, 1.4, 1.6), root.to_global(n.position + Vector3(0, 0.7, 0)), root.rotation.y)
		"social":
			P.cyl(root, 0.6, 1.0, front + Vector3(-5.0, 0.5, 0), Color("#d6c4a8"))
			P.solid(self, Vector3(1.2, 1.0, 1.2), root.to_global(front + Vector3(-5.0, 0.5, 0)), root.rotation.y)
			var globe := Node3D.new()
			globe.position = front + Vector3(-5.0, 2.1, 0)
			root.add_child(globe)
			var g := P.sphere(globe, 1.0, Vector3.ZERO, Color("#2563eb"), 24, 0.4)
			g.material_override = P.mat(Color("#2563eb"), 0.4)
			for i in 7:
				var land := P.sphere(globe, 0.35 + (i % 3) * 0.08, Vector3(cos(i * 0.9) * 0.82, sin(i * 1.7) * 0.5, sin(i * 0.9) * 0.82), Color("#22c55e"), 10)
				land.scale = Vector3(1.0, 0.5, 1.0)
			spinners.append({"node": globe, "speed": 0.35})
			Env.flagpole(root, front + Vector3(5.0, 0, -1.0))
		"library":
			var n := Node3D.new()
			n.position = front + Vector3(5.0, 0, 0)
			root.add_child(n)
			for i in 6:
				P.bbox(n, Vector3(0.4, 2.0 - (i % 3) * 0.3, 1.4), Vector3(-1.2 + i * 0.45, 1.0 - (i % 3) * 0.15, 0), P.mat(Color.from_hsv(0.55 + i * 0.07, 0.6, 0.85), 0.6), 0.04)
			P.solid(self, Vector3(2.8, 2.0, 1.4), root.to_global(n.position + Vector3(0, 1.0, 0)), root.rotation.y)
			Env.bench(root, front + Vector3(-4.5, 0, 0), 0.0)
		"hall":
			P.bbox(root, Vector3(1.4, 1.6, 1.4), front + Vector3(0, 0.8, 0.5), P.mat(Color("#f5f5f4"), 0.4), 0.08)
			P.solid(self, Vector3(1.4, 1.6, 1.4), root.to_global(front + Vector3(0, 0.8, 0.5)), root.rotation.y)
			var cup := Node3D.new()
			cup.position = front + Vector3(0, 1.6, 0.5)
			root.add_child(cup)
			var gold := P.mat(Color("#f2b632"), 0.25).duplicate()
			gold.metallic = 0.7
			P.cyl(cup, 0.35, 0.2, Vector3(0, 0.1, 0), Color.WHITE).material_override = gold
			P.cyl(cup, 0.1, 0.5, Vector3(0, 0.45, 0), Color.WHITE).material_override = gold
			P.cyl(cup, 0.6, 0.9, Vector3(0, 1.1, 0), Color.WHITE, false, 0.35).material_override = gold
			spinners.append({"node": cup, "speed": 0.5})

func _interior(key: String, idx: int) -> void:
	var info: Dictionary = Game.building(key)
	var room := Classroom.new()
	room.name = "Interior_%s" % key
	room.position = INTERIOR_ORIGIN + Vector3(idx * 60.0, 0, 0)
	indoor.add_child(room)
	room.build(key, info)
	var exit := Door.new()
	exit.key = key
	exit.mode = "exit"
	exit.prompt = "Keluar ke halaman sekolah"
	exit.position = room.position + Vector3(0, 1.2, Classroom.D / 2.0 - 0.6)
	add_child(exit)
	interiors[key] = {"node": room, "spawn": room.position + Vector3(0.2, 0.2, Classroom.D / 2.0 - 3.0), "board": room.board, "stage": room.stage, "teacher_pos": room.position + Vector3(-3.4, 0, -Classroom.D / 2.0 + 1.9)}

func _trees() -> void:
	for c in vegetation.get_children():
		if c.name == "ShadeTrees":
			continue
		c.queue_free()
	var count: int = {"low": 40, "balanced": 80, "high": 140}.get(quality, 80)
	var pts := []
	var tries := 0
	while pts.size() < count and tries < count * 30:
		tries += 1
		var p := Vector3(rng.randf_range(-105, 105), 0, rng.randf_range(-105, 105))
		if _blocked(p, 13.0):
			continue
		pts.append(p)
	var holder := Node3D.new()
	holder.name = "Forest"
	vegetation.add_child(holder)
	Env.forest(holder, pts, rng, quality != "low")
	var bush_pts := []
	tries = 0
	var nb: int = {"low": 30, "balanced": 70, "high": 120}.get(quality, 70)
	while bush_pts.size() < nb and tries < nb * 30:
		tries += 1
		var p := Vector3(rng.randf_range(-80, 80), 0, rng.randf_range(-80, 80))
		if _blocked(p, 10.0):
			continue
		bush_pts.append(p)
	Env.bushes(holder, bush_pts, rng)
	if quality != "low":
		var grass := []
		var ng: int = 900 if quality == "high" else 450
		tries = 0
		while grass.size() < ng and tries < ng * 10:
			tries += 1
			var p := Vector3(rng.randf_range(-60, 60), 0, rng.randf_range(-60, 60))
			if p.length() < 17.5 or _blocked(p, 9.0, true):
				continue
			grass.append(p)
		Env.grass_tufts(holder, grass, rng)

func _blocked(p: Vector3, building_r: float, roads_only: bool = false) -> bool:
	if p.length() < 21.0 and not roads_only:
		return true
	if absf(p.x) < 5.0 and p.z > 10.0 and p.z < 24.0:
		return true
	var ma := deg_to_rad(Mengaji.ANGLE)
	var mdir := Vector3(cos(ma), 0, sin(ma))
	if p.distance_to(mdir * Mengaji.RADIUS) < building_r + 1.0:
		return true
	var malong := p.dot(mdir)
	if malong > 12.0 and malong < Mengaji.RADIUS and (p - mdir * malong).length() < 5.0:
		return true
	for key in LAYOUT:
		var a := deg_to_rad(LAYOUT[key])
		var dir := Vector3(cos(a), 0, sin(a))
		if p.distance_to(dir * RING) < building_r + 3.0:
			return true
		var along := p.dot(dir)
		var perp := (p - dir * along).length()
		if along > 12.0 and along < RING and perp < 5.0:
			return true
	return false

func _boundary() -> void:
	for side in [Vector3(0, 0, 110), Vector3(0, 0, -110), Vector3(110, 0, 0), Vector3(-110, 0, 0)]:
		var horizontal := absf(side.z) > 0.0
		var size := Vector3(220, 3, 1) if horizontal else Vector3(1, 3, 220)
		P.solid(self, size, side + Vector3(0, 1.5, 0))
	var xs := []
	for i in 40:
		var a := TAU * i / 40.0
		var p := Vector3(cos(a), 0, sin(a)) * rng.randf_range(112, 125)
		var s := rng.randf_range(10, 18)
		xs.append(Transform3D(Basis().scaled(Vector3(s, s * 0.45, s)), p - Vector3(0, s * 0.12, 0)))
	Env.multimesh(outdoor, P.blobby_sphere(1.0, 3, 16, 0.15), xs, Mats.foliage(Color("#6fae4f"), Color("#3c7a37"), 0.0, 10.0), [], false)

func _sky_life() -> void:
	for i in 9:
		var a := TAU * i / 9.0
		clouds.append(Env.cloud(outdoor, Vector3(cos(a) * 90.0, 42.0 + (i % 3) * 6.0, sin(a) * 90.0), rng.randf_range(18, 30)))
	for f in 3:
		var flock := Node3D.new()
		flock.name = "Flock%d" % f
		outdoor.add_child(flock)
		for k in 5:
			var bird := Node3D.new()
			bird.position = Vector3(k * 0.9 - 1.8, absf(k - 2) * -0.3, absf(k - 2) * -0.8)
			flock.add_child(bird)
			for s in [-1, 1]:
				var wing := P.bbox(bird, Vector3(0.5, 0.03, 0.18), Vector3(0.25 * s, 0, 0), P.mat(Color("#334155")), 0.01)
				wing.name = "W%d" % s
		birds.append({"node": flock, "r": 30.0 + f * 12.0, "h": 16.0 + f * 4.0, "speed": 0.12 + f * 0.03, "phase": f * 2.0})

func show_outdoor(on: bool) -> void:
	outdoor.visible = on
	sun.visible = on
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY if on else Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#fff4e6")
	env.environment.ambient_light_energy = 0.45 if on else 0.55
	env.environment.fog_enabled = on

func _process(delta: float) -> void:
	t += delta
	if outdoor == null or not outdoor.visible:
		return
	for s in spinners:
		(s["node"] as Node3D).rotation.y += delta * float(s["speed"])
	for i in clouds.size():
		var c: Node3D = clouds[i]
		var a := TAU * i / clouds.size() + t * 0.004
		c.position = Vector3(cos(a) * 90.0, c.position.y, sin(a) * 90.0)
		c.rotation.y = -a - PI / 2
	for b in birds:
		var n: Node3D = b["node"]
		var a: float = t * float(b["speed"]) + float(b["phase"])
		n.position = Vector3(cos(a) * float(b["r"]), float(b["h"]) + sin(t * 0.5 + float(b["phase"])) * 1.5, sin(a) * float(b["r"]))
		n.rotation.y = -a
		var flap := sin(t * 9.0 + float(b["phase"])) * 0.6
		for bird in n.get_children():
			(bird.get_node("W-1") as Node3D).rotation.z = -flap
			(bird.get_node("W1") as Node3D).rotation.z = flap
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player:
		for dp in door_panels:
			var near: bool = player.global_position.distance_to(dp["world"]) < 5.0
			dp["open"] = move_toward(float(dp["open"]), 1.0 if near else 0.0, delta * 2.5)
			for p in dp["panels"]:
				var node: Node3D = p["node"]
				node.position.x = float(p["closed"]) + float(p["dir"]) * 1.15 * float(dp["open"])

func set_quality(q: String) -> void:
	quality = q
	if sun:
		sun.shadow_enabled = q != "low"
		sun.directional_shadow_max_distance = 55.0 if q == "high" else 32.0
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q == "high" else DirectionalLight3D.SHADOW_ORTHOGONAL
	if env:
		env.environment.fog_density = {"low": 0.004, "balanced": 0.0018, "high": 0.0012}.get(q, 0.0018)
	if vegetation:
		_trees()
	var spray := outdoor.get_node_or_null("FountainSpray") if outdoor else null
	if spray:
		spray.amount = 24 if q == "low" else 60
