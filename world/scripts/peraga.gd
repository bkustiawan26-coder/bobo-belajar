class_name Peraga
extends Node3D

var kind := ""
var t := 0.0
var pivot: Node3D
var info: Label3D
var faces: Array = []
var unfold := 0.0
var unfold_target := 0.0
var dims := Vector3(1.2, 1.2, 1.2)
var minutes := 7 * 60 + 15
var hour_hand: Node3D
var minute_hand: Node3D
var frog: Node3D
var frog_pos := 0
var frog_target := 0.0
var planets: Array = []
var angle_deg := 45.0
var angle_arm: Node3D
var angle_arc: MeshInstance3D
var water_step := 0
var water_nodes: Dictionary = {}
var drops: Array = []

static func kind_for(topic: Dictionary) -> String:
	var title := str(topic.get("title", "")).to_lower()
	var rules := [
		["solid", ["kubus", "balok", "bangun ruang", "jaring-jaring", "prisma", "limas"]],
		["clock", ["waktu", "jam", "telling the time", "lama kegiatan", "pukul"]],
		["numberline", ["bilangan bulat", "garis bilangan", "negatif", "bilangan cacah"]],
		["solar", ["tata surya", "planet", "bumi dan antariksa", "rotasi dan revolusi"]],
		["water", ["daur air", "siklus air"]],
		["angle", ["sudut"]],
	]
	for r in rules:
		for k in r[1]:
			if title.contains(k):
				return r[0]
	return ""

func setup(k: String) -> void:
	kind = k
	pivot = Node3D.new()
	pivot.position = Vector3(0, 1.6, 0)
	add_child(pivot)
	info = P.label(self, "", Vector3(0, 3.35, 0.4), 40, Color(0.12, 0.15, 0.3), Color.WHITE, false, 1500)
	match kind:
		"solid":
			_solid()
		"clock":
			_clock()
		"numberline":
			_numberline()
		"solar":
			_solar()
		"water":
			_water()
		"angle":
			pivot.scale = Vector3.ONE * 1.5
			_angle()

func controls() -> Array:
	match kind:
		"solid":
			return [["📦 Buka / tutup jaring-jaring", func(): unfold_target = 1.0 - unfold_target], ["🔁 Kubus ↔ balok", toggle_solid]]
		"clock":
			return [["+15 menit", func(): set_minutes(minutes + 15)], ["+1 jam", func(): set_minutes(minutes + 60)], ["−15 menit", func(): set_minutes(minutes - 15)]]
		"numberline":
			return [["+1 ➡", func(): hop(1)], ["⬅ −1", func(): hop(-1)], ["+3 ➡", func(): hop(3)], ["⬅ −3", func(): hop(-3)]]
		"solar":
			return [["⏩ Cepat / pelan", func(): orbit_speed = 4.0 if orbit_speed < 2.0 else 1.0], ["🔎 Planet berikutnya", next_planet]]
		"water":
			return [["➡ Tahap berikutnya", next_water]]
		"angle":
			return [["Sudut lancip (45°)", func(): set_angle(45.0)], ["Sudut siku-siku (90°)", func(): set_angle(90.0)], ["Sudut tumpul (135°)", func(): set_angle(135.0)], ["Sudut lurus (180°)", func(): set_angle(180.0)]]
	return []

func _face(size: Vector2, c: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := BoxMesh.new()
	q.size = Vector3(size.x, size.y, 0.03)
	m.mesh = q
	m.material_override = P.mat(c, 0.6)
	return m

func _solid() -> void:
	for c in pivot.get_children():
		c.queue_free()
	faces.clear()
	var a := dims.x
	var b := dims.y
	var c := dims.z
	var cols := [Color("#ef4444"), Color("#f59e0b"), Color("#22c55e"), Color("#3b82f6"), Color("#a855f7"), Color("#ec4899")]
	var base := Node3D.new()
	pivot.add_child(base)
	var bottom := _face(Vector2(a, c), cols[0])
	bottom.rotation.x = -PI / 2
	bottom.position = Vector3(0, -b / 2.0, 0)
	base.add_child(bottom)
	var specs := [
		[Vector3(0, -b / 2.0, c / 2.0), Vector3(1, 0, 0), Vector2(a, b), 1, Vector3(0, b / 2.0, 0)],
		[Vector3(0, -b / 2.0, -c / 2.0), Vector3(-1, 0, 0), Vector2(a, b), 2, Vector3(0, b / 2.0, 0)],
		[Vector3(a / 2.0, -b / 2.0, 0), Vector3(0, 0, -1), Vector2(c, b), 3, Vector3(0, b / 2.0, 0)],
		[Vector3(-a / 2.0, -b / 2.0, 0), Vector3(0, 0, 1), Vector2(c, b), 4, Vector3(0, b / 2.0, 0)],
	]
	for s in specs:
		var hinge := Node3D.new()
		hinge.position = s[0]
		var axis: Vector3 = s[1]
		if absf(axis.z) > 0.0:
			hinge.rotation.y = -PI / 2 * axis.z
		elif axis.x < 0:
			hinge.rotation.y = PI
		base.add_child(hinge)
		var f := _face(s[2], cols[s[3]])
		f.position = s[4]
		hinge.add_child(f)
		faces.append(hinge)
		if s[3] == 1:
			var top_h := Node3D.new()
			top_h.position = Vector3(0, b, 0)
			hinge.add_child(top_h)
			var top := _face(Vector2(a, c), cols[5])
			top.rotation.x = -PI / 2
			top.position = Vector3(0, 0, -c / 2.0)
			top_h.add_child(top)
			faces.append(top_h)
	var nm := "Kubus" if is_equal_approx(a, b) and is_equal_approx(b, c) else "Balok"
	info.text = "%s: 6 sisi, 12 rusuk, 8 titik sudut. Ketuk tombol untuk membuka jaring-jaringnya." % nm

func toggle_solid() -> void:
	dims = Vector3(1.8, 1.0, 1.1) if is_equal_approx(dims.x, dims.y) else Vector3(1.2, 1.2, 1.2)
	unfold = 0.0
	unfold_target = 0.0
	_solid()

func _clock() -> void:
	var face := P.cyl(pivot, 1.2, 0.08, Vector3.ZERO, Color("#fffbeb"), false, -1.0, 48)
	face.rotation.x = PI / 2
	var rim := P.cyl(pivot, 1.28, 0.06, Vector3(0, 0, -0.02), Color("#1e3a8a"), false, -1.0, 48)
	rim.rotation.x = PI / 2
	for h in 12:
		var a := TAU * h / 12.0
		P.label(pivot, str(12 if h == 0 else h), Vector3(sin(a) * 0.98, cos(a) * 0.98, 0.06), 60, Color("#1e3a8a"), Color.WHITE)
	for m in 60:
		if m % 5 == 0:
			continue
		var a2 := TAU * m / 60.0
		P.box(pivot, Vector3(0.02, 0.06, 0.02), Vector3(sin(a2) * 1.14, cos(a2) * 1.14, 0.05), Color("#64748b"))
	hour_hand = Node3D.new()
	pivot.add_child(hour_hand)
	P.box(hour_hand, Vector3(0.08, 0.6, 0.03), Vector3(0, 0.28, 0.07), Color("#0f172a"))
	minute_hand = Node3D.new()
	pivot.add_child(minute_hand)
	P.box(minute_hand, Vector3(0.05, 0.92, 0.03), Vector3(0, 0.44, 0.1), Color("#dc2626"))
	P.sphere(pivot, 0.07, Vector3(0, 0, 0.12), Color("#0f172a"), 12)
	set_minutes(minutes)

func set_minutes(m: int) -> void:
	minutes = posmod(m, 24 * 60)
	var h := minutes / 60
	var mm := minutes % 60
	hour_hand.rotation.z = -TAU * ((h % 12) + mm / 60.0) / 12.0
	minute_hand.rotation.z = -TAU * mm / 60.0
	var part := "pagi" if h < 11 else ("siang" if h < 15 else ("sore" if h < 18 else "malam"))
	info.text = "Pukul %02d.%02d (%s). Jarum pendek menunjuk jam, jarum panjang menunjuk menit." % [h, mm, part]

func _numberline() -> void:
	P.box(pivot, Vector3(6.6, 0.06, 0.06), Vector3(0, -0.6, 0), Color("#1e3a8a"))
	for n in range(-5, 6):
		var x := n * 0.6
		P.box(pivot, Vector3(0.04, 0.24, 0.05), Vector3(x, -0.6, 0), Color("#1e3a8a"))
		P.label(pivot, str(n), Vector3(x, -0.95, 0.05), 52, Color("#dc2626") if n < 0 else (Color("#16a34a") if n > 0 else Color("#1e3a8a")), Color.WHITE)
	frog = Node3D.new()
	pivot.add_child(frog)
	P.sphere(frog, 0.2, Vector3(0, -0.3, 0), Color("#22c55e"), 16)
	P.sphere(frog, 0.06, Vector3(-0.08, -0.14, 0.14), Color.WHITE, 8)
	P.sphere(frog, 0.06, Vector3(0.08, -0.14, 0.14), Color.WHITE, 8)
	hop(0)

func hop(d: int) -> void:
	var before := frog_pos
	frog_pos = clampi(frog_pos + d, -5, 5)
	frog_target = frog_pos * 0.6
	if d == 0:
		info.text = "Katak mulai di 0. Ke kanan berarti tambah, ke kiri berarti kurang."
	else:
		info.text = "%d %s %d = %d" % [before, "+" if d > 0 else "−", absi(frog_pos - before), frog_pos]

const PLANETS := [
	["Merkurius", 0.08, 0.7, Color("#a8a29e"), "Planet terdekat dengan Matahari."],
	["Venus", 0.12, 0.95, Color("#fbbf24"), "Planet paling panas."],
	["Bumi", 0.13, 1.2, Color("#3b82f6"), "Rumah kita, punya air dan udara."],
	["Mars", 0.1, 1.45, Color("#ef4444"), "Planet merah."],
	["Jupiter", 0.24, 1.85, Color("#d97706"), "Planet terbesar."],
	["Saturnus", 0.2, 2.25, Color("#eab308"), "Punya cincin yang indah."],
	["Uranus", 0.16, 2.6, Color("#67e8f9"), "Berputar miring."],
	["Neptunus", 0.16, 2.9, Color("#2563eb"), "Planet terjauh, sangat dingin."],
]
var planet_i := 2
var orbit_speed := 1.0

func _solar() -> void:
	pivot.rotation.x = deg_to_rad(18)
	var sun := P.sphere(pivot, 0.42, Vector3.ZERO, Color("#fde047"), 24)
	sun.material_override = P.mat(Color("#fde047"), 0.4, 2.0)
	for i in PLANETS.size():
		var pl: Array = PLANETS[i]
		var orbit := Node3D.new()
		orbit.rotation.y = i * 0.8
		pivot.add_child(orbit)
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = pl[2] - 0.005
		tm.outer_radius = pl[2] + 0.005
		ring.mesh = tm
		ring.material_override = P.mat(Color(1, 1, 1, 0.5))
		pivot.add_child(ring)
		var body := P.sphere(orbit, pl[1], Vector3(pl[2], 0, 0), pl[3], 16)
		var tag := P.label(orbit, pl[0], Vector3(pl[2], pl[1] + 0.18, 0), 30, Color.WHITE, Color(0.1, 0.1, 0.25), true)
		if i == 5:
			var r2 := MeshInstance3D.new()
			var t2 := TorusMesh.new()
			t2.inner_radius = 0.26
			t2.outer_radius = 0.34
			r2.mesh = t2
			r2.position = Vector3(pl[2], 0, 0)
			r2.rotation.x = 0.4
			r2.material_override = P.mat(Color("#fde68a"))
			orbit.add_child(r2)
		planets.append({"orbit": orbit, "body": body, "tag": tag, "speed": 1.6 / pow(pl[2], 1.5)})
	_show_planet()

func next_planet() -> void:
	planet_i = (planet_i + 1) % PLANETS.size()
	_show_planet()

func _show_planet() -> void:
	var pl: Array = PLANETS[planet_i]
	info.text = "%s: %s Urutan ke-%d dari Matahari." % [pl[0], pl[4], planet_i + 1]
	for i in planets.size():
		(planets[i]["body"] as Node3D).scale = Vector3.ONE * (1.5 if i == planet_i else 1.0)

func _water() -> void:
	var sea := P.box(pivot, Vector3(3.4, 0.2, 1.4), Vector3(-0.6, -1.2, 0), Color("#0ea5e9"))
	sea.material_override = P.mat(Color("#0ea5e9"), 0.2)
	P.box(pivot, Vector3(2.2, 0.8, 1.4), Vector3(2.1, -0.9, 0), Color("#65a30d"))
	P.cyl(pivot, 0.9, 1.2, Vector3(2.4, 0.1, 0), Color("#4d7c0f"), false, 0.0, 4)
	var sun := P.sphere(pivot, 0.32, Vector3(-2.2, 1.3, 0), Color("#fde047"), 20)
	sun.material_override = P.mat(Color("#fde047"), 0.4, 2.0)
	var cloud := Node3D.new()
	cloud.position = Vector3(0.6, 1.2, 0)
	pivot.add_child(cloud)
	for k in 4:
		P.sphere(cloud, 0.32, Vector3(k * 0.35 - 0.5, sin(k) * 0.08, 0), Color.WHITE, 12)
	var river := P.box(pivot, Vector3(1.6, 0.05, 0.3), Vector3(0.9, -0.48, 0.4), Color("#38bdf8"))
	river.rotation.z = 0.35
	water_nodes = {"sun": sun, "cloud": cloud, "river": river, "sea": sea}
	for k in 10:
		var d := P.sphere(pivot, 0.05, Vector3.ZERO, Color("#38bdf8"), 8)
		d.visible = false
		drops.append(d)
	water_step = 0
	_water_text()

func next_water() -> void:
	water_step = (water_step + 1) % 4
	_water_text()

func _water_text() -> void:
	info.text = [
		"1. Penguapan: panas Matahari mengubah air laut menjadi uap air yang naik ke udara.",
		"2. Pengembunan: uap air mendingin di atas dan berkumpul menjadi awan.",
		"3. Hujan: awan yang berat menjatuhkan air hujan ke daratan.",
		"4. Aliran: air mengalir lewat sungai dan tanah kembali ke laut. Lalu berulang!",
	][water_step]

func _angle() -> void:
	P.box(pivot, Vector3(1.8, 0.06, 0.06), Vector3(0.9, -0.5, 0), Color("#1e3a8a"))
	angle_arm = Node3D.new()
	angle_arm.position = Vector3(0, -0.5, 0)
	pivot.add_child(angle_arm)
	P.box(angle_arm, Vector3(1.8, 0.06, 0.06), Vector3(0.9, 0, 0), Color("#dc2626"))
	P.sphere(pivot, 0.07, Vector3(0, -0.5, 0), Color("#0f172a"), 10)
	angle_arc = MeshInstance3D.new()
	angle_arc.position = Vector3(0, -0.5, -0.01)
	pivot.add_child(angle_arc)
	set_angle(45.0)

func set_angle(d: float) -> void:
	angle_deg = d
	angle_arm.rotation.z = deg_to_rad(d)
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 24
	for i in steps:
		var a0 := deg_to_rad(d) * i / steps
		var a1 := deg_to_rad(d) * (i + 1) / steps
		im.surface_add_vertex(Vector3.ZERO)
		im.surface_add_vertex(Vector3(cos(a0), sin(a0), 0) * 0.55)
		im.surface_add_vertex(Vector3(cos(a1), sin(a1), 0) * 0.55)
	im.surface_end()
	angle_arc.mesh = im
	var mat := P.mat(Color("#fde047"), 0.6)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	angle_arc.material_override = mat
	var nm := "lancip (kurang dari 90°)" if d < 90.0 else ("siku-siku (tepat 90°)" if is_equal_approx(d, 90.0) else ("tumpul (lebih dari 90°)" if d < 180.0 else "lurus (180°)"))
	info.text = "Sudut %d° termasuk sudut %s." % [int(d), nm]

func _process(delta: float) -> void:
	t += delta
	match kind:
		"solid":
			if unfold_target > 0.5:
				pivot.rotation.y = lerp_angle(pivot.rotation.y, 0.0, delta * 3.0)
			else:
				pivot.rotation.y += delta * 0.4
			pivot.rotation.x = lerpf(pivot.rotation.x, -0.35 * (1.0 - unfold) - 1.15 * unfold, delta * 3.0)
			unfold = move_toward(unfold, unfold_target, delta * 0.7)
			for i in faces.size():
				var hinge: Node3D = faces[i]
				hinge.rotation.x = deg_to_rad(90.0) * unfold
		"numberline":
			frog.position.x = move_toward(frog.position.x, frog_target, delta * 2.0)
			frog.position.y = absf(sin((frog.position.x - frog_target) * 5.0)) * 0.25
		"solar":
			for p in planets:
				(p["orbit"] as Node3D).rotation.y += delta * float(p["speed"]) * orbit_speed
		"water":
			var cloud: Node3D = water_nodes["cloud"]
			cloud.position.x = 0.6 + sin(t * 0.5) * 0.2
			for k in drops.size():
				var d: MeshInstance3D = drops[k]
				var ph := fmod(t * 0.6 + k * 0.1, 1.0)
				match water_step:
					0:
						d.visible = true
						d.position = Vector3(-1.4 + (k % 5) * 0.4, -1.1 + ph * 2.0, 0.3)
					1:
						d.visible = true
						d.position = Vector3(0.6 + (k % 5) * 0.2 - 0.4, 0.8 + ph * 0.3, 0.3)
					2:
						d.visible = true
						d.position = Vector3(0.9 + (k % 5) * 0.25 - 0.3, 1.0 - ph * 1.6, 0.3)
					3:
						d.visible = true
						d.position = Vector3(1.6 - ph * 2.2, -0.45 - ph * 0.7, 0.45)
