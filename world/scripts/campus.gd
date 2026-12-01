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
var sun: DirectionalLight3D
var env: WorldEnvironment
var lamps: Array = []
var npcs: Dictionary = {}
var quality := "balanced"

func build() -> void:
	_environment()
	_ground()
	_plaza()
	vegetation = Node3D.new()
	vegetation.name = "Vegetation"
	add_child(vegetation)
	var i := 0
	for key in LAYOUT:
		_building(key, deg_to_rad(LAYOUT[key]), i)
		i += 1
	_trees()
	_boundary()

func _environment() -> void:
	env = WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.22, 0.5, 0.92)
	sm.sky_horizon_color = Color(0.62, 0.8, 0.95)
	sm.ground_bottom_color = Color(0.45, 0.6, 0.4)
	sm.ground_horizon_color = Color(0.75, 0.88, 0.98)
	sm.sun_angle_max = 30.0
	sky.sky_material = sm
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.fog_enabled = true
	e.fog_light_color = Color(0.78, 0.88, 0.98)
	e.fog_density = 0.0012
	env.environment = e
	add_child(env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_energy = 1.15
	sun.light_color = Color(1.0, 0.97, 0.9)
	sun.directional_shadow_max_distance = 45.0
	add_child(sun)

func _ground() -> void:
	var g := PlaneMesh.new()
	g.size = Vector2(220, 220)
	P.mesh(self, g, Vector3.ZERO, Color(0.47, 0.75, 0.38))
	P.solid(self, Vector3(220, 1, 220), Vector3(0, -0.5, 0))
	for key in LAYOUT:
		var a := deg_to_rad(LAYOUT[key])
		var dir := Vector3(cos(a), 0, sin(a))
		var length := RING - 16.0
		var road := P.box(self, Vector3(length, 0.04, 4.0), dir * (14.0 + length / 2.0) + Vector3(0, 0.02, 0), Color(0.86, 0.82, 0.74))
		road.rotation.y = -a
		for s in [-1, 1]:
			var edge := P.box(self, Vector3(length, 0.08, 0.25), dir * (14.0 + length / 2.0) + dir.rotated(Vector3.UP, PI / 2) * 2.1 * s + Vector3(0, 0.04, 0), Color(0.95, 0.95, 0.92))
			edge.rotation.y = -a

func _plaza() -> void:
	P.cyl(self, 16.0, 0.06, Vector3(0, 0.03, 0), Color(0.93, 0.87, 0.76), false, -1, 48)
	P.cyl(self, 12.0, 0.07, Vector3(0, 0.035, 0), Color(0.88, 0.8, 0.68), false, -1, 48)
	P.cyl(self, 3.4, 0.7, Vector3(0, 0.35, 0), Color(0.75, 0.78, 0.85), true, -1, 32)
	P.cyl(self, 3.0, 0.72, Vector3(0, 0.37, 0), Color(0.35, 0.65, 0.95, 0.85), false, -1, 32)
	P.cyl(self, 0.45, 2.2, Vector3(0, 1.1, 0), Color(0.8, 0.82, 0.9), true)
	P.sphere(self, 0.7, Vector3(0, 2.6, 0), Color(0.98, 0.78, 0.25), 20, 0.4)
	P.sphere(self, 0.16, Vector3(-0.25, 2.75, 0.6), Color(0.1, 0.1, 0.12), 8)
	P.sphere(self, 0.16, Vector3(0.25, 2.75, 0.6), Color(0.1, 0.1, 0.12), 8)
	P.box(self, Vector3(0.4, 0.06, 0.05), Vector3(0, 2.45, 0.66), Color(0.6, 0.15, 0.15))
	P.cyl(self, 0.04, 0.5, Vector3(0, 3.5, 0), Color(0.3, 0.3, 0.35))
	P.sphere(self, 0.1, Vector3(0, 3.8, 0), Color(1, 0.3, 0.3), 8, 0.3)
	P.label(self, "BOBO", Vector3(0, 0.9, 3.45), 90, Color(1, 0.85, 0.3))
	var sign := Node3D.new()
	sign.position = Vector3(0, 0, 9)
	add_child(sign)
	P.box(sign, Vector3(0.2, 2.6, 0.2), Vector3(-2.2, 1.3, 0), Color(0.45, 0.3, 0.2), true)
	P.box(sign, Vector3(0.2, 2.6, 0.2), Vector3(2.2, 1.3, 0), Color(0.45, 0.3, 0.2), true)
	P.box(sign, Vector3(4.8, 1.3, 0.12), Vector3(0, 2.2, 0), Color(0.98, 0.95, 0.85))
	P.label(sign, "Kampus BOBO Belajar", Vector3(0, 2.45, 0.08), 56, Color(0.2, 0.3, 0.6), Color.WHITE)
	P.label(sign, "Selamat datang, %s!" % Game.nickname(), Vector3(0, 2.0, 0.08), 44, Color(0.9, 0.4, 0.1), Color.WHITE)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var pos := Vector3(cos(a), 0, sin(a)) * 14.5
		_bench(pos, a)
		_lamp(Vector3(cos(a + 0.2), 0, sin(a + 0.2)) * 15.5)
	for i in 6:
		var a := TAU * i / 6.0
		var bed := Vector3(cos(a), 0, sin(a)) * 7.5
		P.cyl(self, 1.3, 0.35, bed + Vector3(0, 0.17, 0), Color(0.55, 0.38, 0.25), true)
		for k in 6:
			var fa := TAU * k / 6.0
			P.sphere(self, 0.22, bed + Vector3(cos(fa) * 0.8, 0.5, sin(fa) * 0.8), [Color(1, 0.4, 0.5), Color(1, 0.85, 0.3), Color(0.7, 0.45, 1.0)][k % 3], 8)
	var plaza_area := P.area(self, Vector3(30, 4, 30), Vector3(0, 2, 0))
	plaza_area.body_entered.connect(func(b): if b is Player: entered_area.emit("plaza"))

func _bench(pos: Vector3, a: float) -> void:
	var n := Node3D.new()
	n.position = pos
	n.rotation.y = -a + PI / 2
	add_child(n)
	P.box(n, Vector3(1.8, 0.1, 0.5), Vector3(0, 0.45, 0), Color(0.7, 0.45, 0.25))
	P.box(n, Vector3(1.8, 0.5, 0.08), Vector3(0, 0.75, -0.22), Color(0.7, 0.45, 0.25))
	P.box(n, Vector3(0.08, 0.45, 0.4), Vector3(-0.8, 0.22, 0), Color(0.3, 0.3, 0.32))
	P.box(n, Vector3(0.08, 0.45, 0.4), Vector3(0.8, 0.22, 0), Color(0.3, 0.3, 0.32))
	P.solid(self, Vector3(1.8, 0.9, 0.6), pos + Vector3(0, 0.45, 0), -a + PI / 2)

func _lamp(pos: Vector3) -> void:
	P.cyl(self, 0.08, 3.2, pos + Vector3(0, 1.6, 0), Color(0.25, 0.27, 0.32), true)
	P.sphere(self, 0.25, pos + Vector3(0, 3.35, 0), Color(1.0, 0.95, 0.75), 10, 0.3).material_override = P.mat(Color(1.0, 0.95, 0.75), 0.3, 0.6)

func _building(key: String, a: float, idx: int) -> void:
	var info: Dictionary = Game.building(key)
	var dir := Vector3(cos(a), 0, sin(a))
	var root := Node3D.new()
	root.name = "Building_%s" % key
	root.position = dir * RING
	root.rotation.y = -a - PI / 2
	add_child(root)
	var col: Color = info["color"]
	var wall := col.lerp(Color.WHITE, 0.55)
	var w := 16.0
	var d := 11.0
	var h := 7.0 if key != "hall" else 8.5
	P.box(root, Vector3(w, h, d), Vector3(0, h / 2.0, 0), wall)
	var body := P.solid(self, Vector3(w, h, d), root.position + Vector3(0, h / 2.0, 0), root.rotation.y)
	body.name = "Wall_%s" % key
	P.box(root, Vector3(w + 0.6, 0.4, d + 0.6), Vector3(0, h + 0.2, 0), col)
	if key in ["hall", "library"]:
		var dome := P.sphere(root, 3.2, Vector3(0, h + 0.4, 0), col.lightened(0.15), 24, 0.4)
		dome.scale = Vector3(1, 0.6, 1)
	else:
		var roof := PrismMesh.new()
		roof.size = Vector3(w + 0.8, 2.4, d + 0.8)
		P.mesh(root, roof, Vector3(0, h + 1.6, 0), col)
	for row in 2:
		for c in 5:
			if row == 0 and c == 2:
				continue
			var x := -6.0 + c * 3.0
			var y := 2.0 + row * 2.8
			P.box(root, Vector3(1.6, 1.4, 0.08), Vector3(x, y, d / 2.0 + 0.02), Color(0.6, 0.85, 1.0), false, 0.15)
			P.box(root, Vector3(1.8, 0.12, 0.14), Vector3(x, y - 0.76, d / 2.0 + 0.04), Color.WHITE)
	P.box(root, Vector3(2.6, 3.2, 0.1), Vector3(0, 1.6, d / 2.0 + 0.03), col.darkened(0.25))
	P.box(root, Vector3(3.0, 0.3, 0.3), Vector3(0, 3.35, d / 2.0 + 0.1), col)
	P.box(root, Vector3(4.2, 0.2, 2.6), Vector3(0, 0.1, d / 2.0 + 1.3), Color(0.82, 0.8, 0.78))
	var sign_text := str(info["title"])
	P.box(root, Vector3(9.0, 1.2, 0.15), Vector3(0, h - 1.0, d / 2.0 + 0.1), Color.WHITE)
	P.label(root, sign_text, Vector3(0, h - 1.0, d / 2.0 + 0.2), 72, col.darkened(0.35), Color.WHITE)
	var icons := {"math": "➗", "science": "🔬", "language": "📖", "social": "🗺️", "library": "💻", "hall": "🏆"}
	P.label(root, icons.get(key, "⭐"), Vector3(0, h + 3.0 if key not in ["hall", "library"] else h + 3.4, 0), 220, Color.WHITE, Color(0, 0, 0, 0), true)
	var door_world := root.to_global(Vector3(0, 0, d / 2.0 + 2.2))
	doors[key] = {"pos": door_world, "yaw": root.rotation.y}
	var trigger := Door.new()
	trigger.key = key
	trigger.prompt = "Masuk %s" % sign_text
	trigger.mode = "enter"
	trigger.position = door_world + Vector3(0, 1.2, 0)
	trigger.rotation.y = root.rotation.y
	add_child(trigger)
	var near := P.area(self, Vector3(14, 4, 10), root.to_global(Vector3(0, 2, d / 2.0 + 5.0)))
	near.body_entered.connect(func(b): if b is Player: entered_area.emit(key))
	_interior(key, idx)

func _interior(key: String, idx: int) -> void:
	var info: Dictionary = Game.building(key)
	var room := Node3D.new()
	room.name = "Interior_%s" % key
	room.position = INTERIOR_ORIGIN + Vector3(idx * 60.0, 0, 0)
	add_child(room)
	var col: Color = info["color"]
	var w := 18.0
	var d := 14.0
	var h := 5.0
	P.box(room, Vector3(w, 0.2, d), Vector3(0, -0.1, 0), Color(0.86, 0.74, 0.58), true)
	P.box(room, Vector3(w, 0.2, d), Vector3(0, h + 0.1, 0), Color(0.97, 0.97, 0.95))
	P.box(room, Vector3(w, h, 0.3), Vector3(0, h / 2.0, -d / 2.0), col.lerp(Color.WHITE, 0.8), true)
	P.box(room, Vector3(0.3, h, d), Vector3(-w / 2.0, h / 2.0, 0), col.lerp(Color.WHITE, 0.75), true)
	P.box(room, Vector3(0.3, h, d), Vector3(w / 2.0, h / 2.0, 0), col.lerp(Color.WHITE, 0.75), true)
	P.box(room, Vector3(w / 2.0 - 1.5, h, 0.3), Vector3(-w / 4.0 - 0.75, h / 2.0, d / 2.0), col.lerp(Color.WHITE, 0.75), true)
	P.box(room, Vector3(w / 2.0 - 1.5, h, 0.3), Vector3(w / 4.0 + 0.75, h / 2.0, d / 2.0), col.lerp(Color.WHITE, 0.75), true)
	P.box(room, Vector3(3.0, h - 3.0, 0.3), Vector3(0, 3.0 + (h - 3.0) / 2.0, d / 2.0), col.lerp(Color.WHITE, 0.75), true)
	var light := OmniLight3D.new()
	light.position = Vector3(0, h - 0.6, 0)
	light.omni_range = 16.0
	light.light_energy = 1.4
	room.add_child(light)
	for x in [-6.0, 6.0]:
		P.box(room, Vector3(2.4, 0.08, 0.8), Vector3(x, h - 0.05, 0), Color(1, 1, 0.95), false, 0.3).material_override = P.mat(Color(1, 1, 0.95), 0.3, 0.8)
	var board := Node3D.new()
	board.name = "Board"
	board.position = Vector3(0, 2.4, -d / 2.0 + 0.2)
	room.add_child(board)
	P.box(board, Vector3(8.4, 3.2, 0.1), Vector3.ZERO, Color(0.15, 0.32, 0.25) if key != "library" else Color(0.12, 0.15, 0.25))
	P.box(board, Vector3(8.7, 3.5, 0.06), Vector3(0, 0, -0.03), Color(0.55, 0.38, 0.22))
	var title := P.label(board, str(info["title"]), Vector3(0, 1.1, 0.08), 64, Color.WHITE, Color(0, 0, 0, 0.6))
	title.name = "Title"
	var body_text := P.label(board, "Ayo belajar bersama!", Vector3(0, -0.2, 0.08), 60, Color(0.95, 0.95, 0.85), Color(0, 0, 0, 0.6), false, 1550)
	body_text.name = "Text"
	if key == "library":
		for i in 5:
			var shelf := Node3D.new()
			shelf.position = Vector3(-7.5 + i * 3.75, 0, -1.5 if i % 2 == 0 else 1.0)
			room.add_child(shelf)
			P.box(shelf, Vector3(2.6, 2.4, 0.6), Vector3(0, 1.2, 0), Color(0.55, 0.36, 0.2), true)
			for r in 3:
				for b in 7:
					P.box(shelf, Vector3(0.28, 0.5, 0.4), Vector3(-1.05 + b * 0.35, 0.45 + r * 0.75, 0.1), Color.from_hsv(fmod((i * 7 + b) * 0.13, 1.0), 0.6, 0.85))
		_screens(room)
	elif key == "hall":
		for i in 8:
			var a := PI * (0.15 + 0.7 * i / 7.0)
			var p := Vector3(cos(a) * 6.5, 0, -sin(a) * 4.5 + 1.0)
			P.cyl(room, 0.45, 1.0, p + Vector3(0, 0.5, 0), Color(0.95, 0.95, 0.97), true)
			var pedestal := Node3D.new()
			pedestal.name = "Trophy_%d" % i
			pedestal.position = p + Vector3(0, 1.0, 0)
			room.add_child(pedestal)
	else:
		for r in 3:
			for c in 4:
				var dp := Vector3(-5.4 + c * 3.6, 0, -0.5 + r * 2.4)
				P.box(room, Vector3(1.6, 0.08, 0.9), dp + Vector3(0, 0.75, 0), Color(0.75, 0.55, 0.35), false)
				for lx in [-0.7, 0.7]:
					P.box(room, Vector3(0.06, 0.75, 0.06), dp + Vector3(lx, 0.37, 0.35), Color(0.3, 0.3, 0.32))
					P.box(room, Vector3(0.06, 0.75, 0.06), dp + Vector3(lx, 0.37, -0.35), Color(0.3, 0.3, 0.32))
				P.solid(room, Vector3(1.6, 0.8, 0.9), dp + Vector3(0, 0.4, 0))
				P.box(room, Vector3(0.5, 0.45, 0.5), dp + Vector3(0, 0.22, 0.75), col.lerp(Color.WHITE, 0.3))
		if key == "science":
			P.box(room, Vector3(4.0, 1.0, 1.0), Vector3(-6.0, 0.5, -5.4), Color(0.9, 0.9, 0.92), true)
			for i in 4:
				P.cyl(room, 0.12, 0.4, Vector3(-7.4 + i * 0.9, 1.2, -5.4), Color.from_hsv(0.3 + i * 0.15, 0.5, 1.0, 0.7))
	var stage := Node3D.new()
	stage.name = "Stage"
	stage.position = Vector3(0, 0, -3.2)
	room.add_child(stage)
	var exit := Door.new()
	exit.key = key
	exit.mode = "exit"
	exit.prompt = "Keluar ke kampus"
	exit.position = room.position + Vector3(0, 1.2, d / 2.0 - 0.6)
	add_child(exit)
	interiors[key] = {"node": room, "spawn": room.position + Vector3(0, 0.2, d / 2.0 - 4.0), "board": board, "stage": stage, "teacher_pos": room.position + Vector3(-3.2, 0, -4.6)}

func _screens(room: Node3D) -> void:
	for i in 3:
		var p := Vector3(-5 + i * 5, 0, 4.0)
		P.box(room, Vector3(1.6, 0.8, 0.8), p + Vector3(0, 0.4, 0), Color(0.85, 0.85, 0.9), true)
		var scr := P.box(room, Vector3(1.0, 0.65, 0.05), p + Vector3(0, 1.15, -0.1), Color(0.3, 0.7, 1.0), false, 0.2)
		scr.material_override = P.mat(Color(0.3, 0.7, 1.0), 0.2, 0.5)

func _trees() -> void:
	for c in vegetation.get_children():
		c.queue_free()
	var count: int = {"low": 30, "balanced": 70, "high": 130}.get(quality, 70)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var placed := 0
	var tries := 0
	while placed < count and tries < count * 20:
		tries += 1
		var p := Vector3(rng.randf_range(-95, 95), 0, rng.randf_range(-95, 95))
		if p.length() < 19.0:
			continue
		var bad := false
		for key in LAYOUT:
			var a := deg_to_rad(LAYOUT[key])
			var dir := Vector3(cos(a), 0, sin(a))
			if p.distance_to(dir * RING) < 13.0:
				bad = true
				break
			var along := p.dot(dir)
			var perp := (p - dir * along).length()
			if along > 10 and along < RING and perp < 4.5:
				bad = true
				break
		if bad:
			continue
		_tree(vegetation, p, rng)
		placed += 1

func _tree(parent: Node3D, p: Vector3, rng: RandomNumberGenerator) -> void:
	var s := rng.randf_range(0.8, 1.4)
	P.cyl(parent, 0.18 * s, 2.0 * s, p + Vector3(0, s, 0), Color(0.45, 0.3, 0.18), false, 0.14 * s, 8)
	var kind := rng.randi() % 3
	var leaf: Color = [Color(0.25, 0.6, 0.3), Color(0.35, 0.7, 0.3), Color(0.2, 0.52, 0.35)][kind]
	if kind == 2:
		var cone := P.cyl(parent, 1.3 * s, 3.0 * s, p + Vector3(0, 3.0 * s, 0), leaf, false, 0.05, 10)
		cone.name = "Cone"
	else:
		P.sphere(parent, 1.3 * s, p + Vector3(0, 2.6 * s, 0), leaf, 10)
		P.sphere(parent, 0.9 * s, p + Vector3(0.6 * s, 3.2 * s, 0.2 * s), leaf.lightened(0.1), 8)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.3 * s
	shape.height = 3.0 * s
	cs.shape = shape
	body.add_child(cs)
	body.position = p + Vector3(0, 1.5 * s, 0)
	parent.add_child(body)

func _boundary() -> void:
	for side in [Vector3(0, 0, 100), Vector3(0, 0, -100), Vector3(100, 0, 0), Vector3(-100, 0, 0)]:
		var horizontal := absf(side.z) > 0.0
		var size := Vector3(200, 3, 1) if horizontal else Vector3(1, 3, 200)
		P.solid(self, size, side + Vector3(0, 1.5, 0))
		P.box(self, Vector3(size.x, 1.2, size.z) if horizontal else Vector3(size.x, 1.2, size.z), side + Vector3(0, 0.6, 0), Color(0.22, 0.5, 0.25))

func set_quality(q: String) -> void:
	quality = q
	if sun:
		sun.shadow_enabled = q != "low"
		sun.directional_shadow_max_distance = 60.0 if q == "high" else 35.0
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q == "high" else DirectionalLight3D.SHADOW_ORTHOGONAL
	if env:
		env.environment.fog_density = {"low": 0.004, "balanced": 0.002, "high": 0.0012}.get(q, 0.002)
		env.environment.glow_enabled = q == "high"
	if vegetation:
		_trees()
