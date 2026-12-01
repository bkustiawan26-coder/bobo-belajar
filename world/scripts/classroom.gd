class_name Classroom
extends Node3D

const W := 15.0
const D := 12.0
const H := 3.8

var key := ""
var board: Node3D
var stage: Node3D
var clock_hands: Array = []
var fans: Array = []

func build(k: String, info: Dictionary) -> void:
	key = k
	var col: Color = info["color"]
	var floor_col: Color = {"math": Color("#e9d8bd"), "science": Color("#dfe7ea"), "language": Color("#e8dcef"), "social": Color("#ead6c3"), "library": Color("#d9e3f1"), "hall": Color("#f1e6c9")}.get(k, Color("#e9d8bd"))
	var fl := P.bbox(self, Vector3(W, 0.2, D), Vector3(0, -0.1, 0), Mats.floor_tiles(floor_col), 0.02, true)
	fl.name = "Floor"
	P.bbox(self, Vector3(W, 0.15, D), Vector3(0, H + 0.07, 0), P.mat(Color("#fbfaf7"), 0.9), 0.02)
	var upper := Mats.plaster(col.lerp(Color("#fffaf2"), 0.82))
	var lower := Mats.wood(Color("#b98552"))
	_wall(Vector3(W, H, 0.25), Vector3(0, H / 2.0, -D / 2.0), upper, lower, true)
	_wall(Vector3(0.25, H, D), Vector3(-W / 2.0, H / 2.0, 0), upper, lower, false)
	_wall(Vector3(0.25, H, D), Vector3(W / 2.0, H / 2.0, 0), upper, lower, false)
	var seg := (W - 2.6) / 2.0
	_wall(Vector3(seg, H, 0.25), Vector3(-W / 2.0 + seg / 2.0, H / 2.0, D / 2.0), upper, lower, true)
	_wall(Vector3(seg, H, 0.25), Vector3(W / 2.0 - seg / 2.0, H / 2.0, D / 2.0), upper, lower, true)
	P.bbox(self, Vector3(2.6, H - 2.8, 0.25), Vector3(0, 2.8 + (H - 2.8) / 2.0, D / 2.0), upper, 0.02, true)
	var frame := P.mat(col.darkened(0.3), 0.5)
	for x in [-1.38, 1.38]:
		P.bbox(self, Vector3(0.16, 2.9, 0.34), Vector3(x, 1.45, D / 2.0), frame, 0.03)
	P.bbox(self, Vector3(2.92, 0.16, 0.34), Vector3(0, 2.86, D / 2.0), frame, 0.03)
	var door := P.bbox(self, Vector3(2.5, 2.75, 0.08), Vector3(0, 1.38, D / 2.0 + 0.04), Mats.wood(Color("#8b5a2b")), 0.02, true)
	door.name = "ExitDoor"
	P.bbox(self, Vector3(0.6, 0.9, 0.02), Vector3(0, 1.75, D / 2.0 - 0.01), P.mat(Color("#cfeaff"), 0.2, 0.6), 0.01)
	P.sphere(self, 0.05, Vector3(0.95, 1.2, D / 2.0 - 0.03), Color("#d4af37"), 8, 0.3)
	P.label(self, "KELUAR", Vector3(0, 3.15, D / 2.0 - 0.15), 34, Color.WHITE, Color("#15803d")).rotation.y = PI
	for z in [-3.2, 0.0, 3.2]:
		_side_window(Vector3(W / 2.0 - 0.13, 1.9, z), -1)
	for z in [-3.2, 3.2]:
		_side_window(Vector3(-W / 2.0 + 0.13, 1.9, z), 1)
	_lights(col)
	_board_build(col, info)
	stage = Node3D.new()
	stage.name = "Stage"
	stage.position = Vector3(0, 0, -D / 2.0 + 3.0)
	add_child(stage)
	_teacher_desk()
	_clock(Vector3(4.6, 3.05, -D / 2.0 + 0.14))
	match k:
		"library":
			_library()
		"hall":
			_hall(col)
		"science":
			_desks(col, true)
			_science_props()
		_:
			_desks(col, false)
	_posters(k, col)
	_plants()

func _wall(size: Vector3, pos: Vector3, upper: Material, lower: Material, along_x: bool) -> void:
	P.bbox(self, size, pos, upper, 0.02, true)
	var wain := Vector3(size.x, 1.0, size.z + 0.04) if along_x else Vector3(size.x + 0.04, 1.0, size.z)
	P.bbox(self, wain, Vector3(pos.x, 0.5, pos.z), lower, 0.02)
	var rail := Vector3(size.x, 0.06, size.z + 0.08) if along_x else Vector3(size.x + 0.08, 0.06, size.z)
	P.bbox(self, rail, Vector3(pos.x, 1.02, pos.z), P.mat(Color("#7c4a26"), 0.6), 0.01)

func _side_window(pos: Vector3, facing: int) -> void:
	var n := Node3D.new()
	n.position = pos
	n.rotation.y = PI / 2 * facing
	add_child(n)
	P.bbox(n, Vector3(2.0, 1.6, 0.1), Vector3.ZERO, P.mat(Color("#f8fafc"), 0.5), 0.03)
	var pane := P.bbox(n, Vector3(1.8, 1.4, 0.06), Vector3(0, 0, 0.03), P.mat(Color("#cfeaff"), 0.2, 1.1), 0.01)
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	P.bbox(n, Vector3(0.05, 1.4, 0.08), Vector3(0, 0, 0.06), P.mat(Color("#f8fafc"), 0.5), 0.01)
	P.bbox(n, Vector3(2.2, 0.08, 0.25), Vector3(0, -0.84, 0.1), P.mat(Color("#f1ece4")), 0.02)
	var light := SpotLight3D.new()
	light.position = Vector3(0, 0.3, 0.4)
	light.rotation.x = -0.5
	light.spot_range = 7.0
	light.spot_angle = 50.0
	light.light_energy = 0.9
	light.light_color = Color("#fff4dc")
	n.add_child(light)

func _lights(col: Color) -> void:
	for x in [-3.6, 3.6]:
		for z in [-2.8, 2.4]:
			var lamp := P.bbox(self, Vector3(1.4, 0.08, 0.35), Vector3(x, H - 0.06, z), P.mat(Color("#fffdf2"), 0.3, 1.4), 0.02)
			lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for p in [Vector3(-3.0, H - 0.5, -1.5), Vector3(3.0, H - 0.5, 1.5)]:
		var o := OmniLight3D.new()
		o.position = p
		o.omni_range = 11.0
		o.light_energy = 1.05
		o.light_color = Color("#fff3e0")
		add_child(o)
	var front := OmniLight3D.new()
	front.position = Vector3(0, 2.8, -D / 2.0 + 2.5)
	front.omni_range = 7.0
	front.light_energy = 0.8
	add_child(front)
	for x in [-3.6, 3.6]:
		var fan := Node3D.new()
		fan.position = Vector3(x, H - 0.45, 0)
		add_child(fan)
		P.cyl(self, 0.02, 0.4, Vector3(x, H - 0.25, 0), Color("#e5e7eb"))
		P.cyl(fan, 0.12, 0.1, Vector3.ZERO, Color("#f1f5f9"))
		for i in 3:
			var blade := P.bbox(fan, Vector3(0.9, 0.02, 0.16), Vector3(cos(TAU * i / 3.0) * 0.5, 0, sin(TAU * i / 3.0) * 0.5), P.mat(Color("#f8fafc")), 0.01)
			blade.rotation.y = -TAU * i / 3.0
		fans.append(fan)

func _board_build(col: Color, info: Dictionary) -> void:
	board = Node3D.new()
	board.name = "Board"
	board.position = Vector3(0.6, 2.05, -D / 2.0 + 0.16)
	add_child(board)
	var green := Color("#1f4d3a") if key != "library" else Color("#18233f")
	P.bbox(board, Vector3(6.6, 2.4, 0.1), Vector3.ZERO, P.mat(green, 0.85), 0.02)
	P.bbox(board, Vector3(6.9, 2.7, 0.06), Vector3(0, 0, -0.03), Mats.wood(Color("#8a5a33")), 0.03)
	P.bbox(board, Vector3(6.6, 0.06, 0.14), Vector3(0, -1.25, 0.06), Mats.wood(Color("#8a5a33")), 0.02)
	for i in 4:
		P.bbox(board, Vector3(0.12, 0.025, 0.025), Vector3(-2.8 + i * 0.18, -1.21, 0.09), P.mat([Color.WHITE, Color("#fde047"), Color("#f9a8d4"), Color("#93c5fd")][i]), 0.005)
	var title := P.label(board, str(info["title"]), Vector3(0, 0.82, 0.07), 60, Color.WHITE, Color(0, 0, 0, 0.5))
	title.name = "Title"
	var text := P.label(board, "Ayo belajar bersama!", Vector3(0, -0.15, 0.07), 52, Color("#f1f5e9"), Color(0, 0, 0, 0.5), false, 1240)
	text.name = "Text"
	var strip := P.bbox(self, Vector3(6.6, 0.32, 0.04), Vector3(0.6, 3.5, -D / 2.0 + 0.14), P.mat(Color("#fef3c7")), 0.01)
	strip.name = "Strip"
	var labels := {"math": "0  1  2  3  4  5  6  7  8  9  10", "science": "Amati · Tanya · Coba · Simpulkan", "language": "A  B  C  D  E  F  G  H  I  J  K", "social": "Bhinneka Tunggal Ika", "library": "Membaca membuka jendela dunia", "hall": "Terus belajar, terus berprestasi"}
	P.label(self, labels.get(key, ""), Vector3(0.6, 3.5, -D / 2.0 + 0.17), 34, col.darkened(0.45), Color(1, 1, 1, 0))

func _teacher_desk() -> void:
	var n := Node3D.new()
	n.position = Vector3(-4.6, 0, -D / 2.0 + 2.3)
	add_child(n)
	var wood := Mats.wood(Color("#9a643a"))
	P.bbox(n, Vector3(1.9, 0.08, 0.85), Vector3(0, 0.78, 0), wood, 0.02)
	P.bbox(n, Vector3(1.8, 0.7, 0.06), Vector3(0, 0.4, 0.38), wood, 0.02)
	for x in [-0.88, 0.88]:
		P.bbox(n, Vector3(0.06, 0.74, 0.8), Vector3(x, 0.37, 0), wood, 0.02)
	P.bbox(n, Vector3(0.5, 0.06, 0.35), Vector3(-0.4, 0.84, 0), P.mat(Color("#2563eb")), 0.01)
	P.bbox(n, Vector3(0.45, 0.06, 0.32), Vector3(-0.38, 0.9, 0), P.mat(Color("#dc2626")), 0.01)
	P.cyl(n, 0.07, 0.18, Vector3(0.5, 0.91, -0.1), Color("#f59e0b"))
	if key == "social":
		P.cyl(n, 0.05, 0.25, Vector3(0.2, 0.95, 0.1), Color("#78350f"))
		P.sphere(n, 0.2, Vector3(0.2, 1.25, 0.1), Color("#3b82f6"), 14)
	P.solid(self, Vector3(1.9, 0.9, 0.9), n.position + Vector3(0, 0.45, 0))
	P.blob(n, 1.3, Vector3.ZERO, 0.25)

func _desk(pos: Vector3, col: Color, lab: bool) -> void:
	var n := Node3D.new()
	n.position = pos
	add_child(n)
	var top: Material = P.mat(Color("#f8fafc"), 0.4) if lab else Mats.wood(Color("#c8915a"))
	var metal := P.mat(Color("#374151"), 0.45)
	P.bbox(n, Vector3(1.3, 0.06, 0.65), Vector3(0, 0.72, 0), top, 0.02)
	for x in [-0.58, 0.58]:
		for z in [-0.26, 0.26]:
			P.bbox(n, Vector3(0.05, 0.7, 0.05), Vector3(x, 0.36, z), metal, 0.01)
	var chair_col := col.lerp(Color.WHITE, 0.2)
	for x in [-0.32, 0.32]:
		P.bbox(n, Vector3(0.42, 0.05, 0.4), Vector3(x, 0.44, 0.62), P.mat(chair_col, 0.6), 0.02)
		P.bbox(n, Vector3(0.42, 0.38, 0.05), Vector3(x, 0.68, 0.84), P.mat(chair_col, 0.6), 0.02)
		for lx in [-0.18, 0.18]:
			for lz in [0.45, 0.8]:
				P.bbox(n, Vector3(0.035, 0.44, 0.035), Vector3(x + lx, 0.22, lz), metal, 0.01)
	P.bbox(n, Vector3(0.28, 0.02, 0.2), Vector3(-0.3, 0.76, 0.05), P.mat(Color.WHITE), 0.005)
	P.solid(self, Vector3(1.3, 0.8, 1.4), pos + Vector3(0, 0.4, 0.3))
	P.blob(n, 1.0, Vector3(0, 0, 0.3), 0.22)

func _desks(col: Color, lab: bool) -> void:
	for r in 3:
		for x in [-4.8, -2.1, 2.5, 5.2]:
			_desk(Vector3(x, 0, -1.2 + r * 2.15), col, lab)

func _science_props() -> void:
	var bench := Node3D.new()
	bench.position = Vector3(5.6, 0, -D / 2.0 + 1.0)
	add_child(bench)
	P.bbox(bench, Vector3(2.6, 0.9, 0.8), Vector3(0, 0.45, 0), P.mat(Color("#e2e8f0"), 0.5), 0.03)
	P.solid(self, Vector3(2.6, 0.9, 0.8), bench.position + Vector3(0, 0.45, 0))
	for i in 5:
		var flask := P.cyl(bench, 0.09, 0.28, Vector3(-1.0 + i * 0.5, 1.05, 0), Color.from_hsv(0.3 + i * 0.12, 0.6, 1.0, 0.75), false, 0.04)
		flask.material_override = P.mat(Color.from_hsv(0.3 + i * 0.12, 0.6, 1.0, 0.7), 0.1, 0.4)
	P.cyl(bench, 0.08, 0.35, Vector3(1.1, 1.08, 0.2), Color("#334155"))
	var skel := P.sphere(bench, 0.16, Vector3(1.1, 1.3, 0.2), Color("#1e293b"), 10)
	skel.name = "Microscope"

func _library() -> void:
	for i in 4:
		var shelf := Node3D.new()
		shelf.position = Vector3(-6.4 + (i % 2) * 12.8, 0, -2.5 + int(i / 2) * 3.6)
		shelf.rotation.y = PI / 2 * (1 if i % 2 == 0 else -1)
		add_child(shelf)
		P.bbox(shelf, Vector3(3.0, 2.4, 0.5), Vector3(0, 1.2, 0), Mats.wood(Color("#7a4a2a")), 0.03)
		for r in 4:
			for b in 9:
				var hgt := 0.38 + ((b * 7 + r) % 3) * 0.05
				P.bbox(shelf, Vector3(0.24, hgt, 0.34), Vector3(-1.2 + b * 0.3, 0.32 + r * 0.56 + hgt / 2.0 - 0.2, 0.06), P.mat(Color.from_hsv(fmod((i * 9 + b + r * 3) * 0.11, 1.0), 0.55, 0.82), 0.7), 0.02)
		P.solid(self, Vector3(0.6, 2.4, 3.0), shelf.position + Vector3(0, 1.2, 0))
	for c in 3:
		var tp := Vector3(-3.0 + c * 3.0, 0, 1.2)
		P.cyl(self, 0.75, 0.06, tp + Vector3(0, 0.74, 0), Color("#c8915a"), true)
		P.cyl(self, 0.08, 0.72, tp + Vector3(0, 0.36, 0), Color("#374151"))
		var scr := P.bbox(self, Vector3(0.6, 0.38, 0.04), tp + Vector3(0, 1.0, -0.2), P.mat(Color("#38bdf8"), 0.2, 0.8), 0.01)
		scr.rotation.x = -0.15
	var rug := P.cyl(self, 2.2, 0.02, Vector3(0, 0.01, 3.4), Color("#f59e0b"), false, -1, 32)
	rug.material_override = P.mat(Color("#fbbf24"), 0.95)

func _hall(col: Color) -> void:
	P.bbox(self, Vector3(8.0, 0.4, 2.2), Vector3(0.6, 0.2, -D / 2.0 + 1.4), Mats.wood(Color("#8b5a2b")), 0.04, true)
	for s in [-1, 1]:
		var curtain := P.bbox(self, Vector3(1.4, H - 0.2, 0.15), Vector3(0.6 + 4.2 * s, H / 2.0, -D / 2.0 + 0.4), P.mat(Color("#b91c1c"), 0.9), 0.05)
		curtain.name = "Curtain"
	for i in 8:
		var a := PI * (0.12 + 0.76 * i / 7.0)
		var p := Vector3(cos(a) * 6.0, 0, -sin(a) * 3.6 + 2.6)
		P.cyl(self, 0.42, 1.0, p + Vector3(0, 0.5, 0), Color("#f8fafc"), true)
		var ped := Node3D.new()
		ped.name = "Trophy_%d" % i
		ped.position = p + Vector3(0, 1.0, 0)
		add_child(ped)

func _posters(k: String, col: Color) -> void:
	var specs := {
		"math": [["Tabel Perkalian", "2×2=4  3×3=9\n4×4=16  5×5=25\n6×6=36  7×7=49"], ["Bangun Datar", "▲ segitiga\n■ persegi\n● lingkaran"], ["Pecahan", "½  ⅓  ¼\nbagian dari\nkeseluruhan"]],
		"science": [["Daur Air", "penguapan →\nkondensasi →\npresipitasi"], ["Bagian Tumbuhan", "akar · batang\ndaun · bunga"], ["Aman di Lab", "pakai kacamata\ncuci tangan"]],
		"language": [["Huruf Kapital", "Awal kalimat\nNama orang\nNama kota"], ["Tanda Baca", ".  ,  ?  !"], ["English Corner", "Good morning!\nThank you!"]],
		"social": [["Pancasila", "1. Ketuhanan\n2. Kemanusiaan\n3. Persatuan\n4. Kerakyatan\n5. Keadilan"], ["Peta Indonesia", "Sabang sampai\nMerauke"], ["Gotong Royong", "Bekerja sama\nmembantu sesama"]],
		"library": [["Aturan Perpustakaan", "Tenang · Rapi\nKembalikan buku"], ["Rak Buku", "Fiksi · Sains\nSejarah · Agama"], ["Ayo Membaca", "15 menit\nsetiap hari"]],
		"hall": [["Prestasi", "Usaha + Tekun\n= Berhasil"], ["Paspor Belajar", "Kumpulkan stempel\npelajaran"], ["Lencana", "Raih semua\nlencana"]],
	}
	var list: Array = specs.get(k, [])
	for i in list.size():
		var z := -3.4 + i * 3.4
		var n := Node3D.new()
		n.position = Vector3(-W / 2.0 + 0.16, 2.3, z) if i != 1 else Vector3(-W / 2.0 + 0.16, 2.3, 0.0)
		n.rotation.y = PI / 2
		if i == 2 and k != "library":
			n.position = Vector3(-5.2, 2.2, -D / 2.0 + 0.15)
			n.rotation.y = 0
		add_child(n)
		var pc: Color = Observe.PALETTE[(i * 3 + k.length()) % 8]
		P.bbox(n, Vector3(1.5, 1.1, 0.04), Vector3.ZERO, P.mat(pc, 0.8), 0.02)
		P.bbox(n, Vector3(1.38, 0.98, 0.045), Vector3(0, 0, 0.005), P.mat(Color("#fffdf6"), 0.9), 0.01)
		P.label(n, str(list[i][0]), Vector3(0, 0.36, 0.035), 30, pc.darkened(0.45), Color(1, 1, 1, 0))
		P.label(n, str(list[i][1]), Vector3(0, -0.08, 0.035), 22, Color("#1f2937"), Color(1, 1, 1, 0), false, 260)

func _plants() -> void:
	for p in [Vector3(-W / 2.0 + 0.6, 0, D / 2.0 - 0.7), Vector3(W / 2.0 - 0.6, 0, D / 2.0 - 0.7), Vector3(W / 2.0 - 0.6, 0, -D / 2.0 + 0.7)]:
		P.cyl(self, 0.26, 0.45, p + Vector3(0, 0.22, 0), Color("#c2410c"), true, 0.2)
		var leaves := MeshInstance3D.new()
		leaves.mesh = P.blobby_sphere(0.45, 9, 10, 0.3)
		leaves.position = p + Vector3(0, 0.85, 0)
		leaves.material_override = Mats.foliage(Color("#5cb85c"), Color("#2d6a2f"), 0.02, 1.0)
		add_child(leaves)

func _clock(pos: Vector3) -> void:
	var c := P.cyl(self, 0.32, 0.06, pos, Color("#ffffff"), false, -1, 28)
	c.rotation.x = PI / 2
	var rim := P.cyl(self, 0.35, 0.05, pos + Vector3(0, 0, -0.01), Color("#1f2937"), false, -1, 28)
	rim.rotation.x = PI / 2
	for i in 12:
		var a := TAU * i / 12.0
		P.bbox(self, Vector3(0.02, 0.05, 0.01), pos + Vector3(sin(a) * 0.26, cos(a) * 0.26, 0.04), P.mat(Color("#111827")), 0.004)
	for spec in [[0.16, 0.03], [0.24, 0.018]]:
		var pivot := Node3D.new()
		pivot.position = pos + Vector3(0, 0, 0.05)
		add_child(pivot)
		P.bbox(pivot, Vector3(spec[1], spec[0], 0.01), Vector3(0, spec[0] / 2.0, 0), P.mat(Color("#111827")), 0.003)
		clock_hands.append(pivot)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	for f in fans:
		(f as Node3D).rotation.y += delta * 4.0
	if clock_hands.size() == 2:
		var tm := Time.get_time_dict_from_system()
		(clock_hands[0] as Node3D).rotation.z = -TAU * (float(tm["hour"] % 12) + tm["minute"] / 60.0) / 12.0
		(clock_hands[1] as Node3D).rotation.z = -TAU * float(tm["minute"]) / 60.0
