class_name Mengaji
extends RefCounted

const ANGLE := 120.0
const RADIUS := 56.0
const ROOM := Vector3(16, 4.2, 14)

static func position() -> Vector3:
	var a := deg_to_rad(ANGLE)
	return Vector3(cos(a), 0, sin(a)) * RADIUS

static func build(campus: Campus, idx: int) -> void:
	var a := deg_to_rad(ANGLE)
	var dir := Vector3(cos(a), 0, sin(a))
	var side := dir.rotated(Vector3.UP, PI / 2)
	var length := RADIUS - 6.0 - 17.0
	var mid := dir * (17.0 + length / 2.0)
	var road := P.bbox(campus.outdoor, Vector3(length, 0.08, 3.6), mid + Vector3(0, 0.02, 0), Mats.path_stone(), 0.02)
	road.rotation.y = -a
	for s in [-1, 1]:
		Env.lamp(campus.outdoor, dir * 34.0 + side * 2.8 * s, campus.lamps)
	var root := Node3D.new()
	root.name = "Building_mengaji"
	root.position = dir * RADIUS
	root.rotation.y = -a - PI / 2
	campus.outdoor.add_child(root)
	var green := Color("#15803d")
	var wall: Material = Mats.plaster(Color("#f1f5e9"))
	var trim: Material = P.mat(Color("#fbf7f0"), 0.7)
	var accent: Material = P.mat(green, 0.6)
	var w := 11.0
	var d := 9.0
	var h := 5.2
	P.bbox(root, Vector3(w + 1.6, 0.5, d + 1.6), Vector3(0, 0.25, 0), Mats.plaster(Color("#d8d0c4")), 0.08)
	P.bbox(root, Vector3(w, h, d), Vector3(0, h / 2.0 + 0.5, 0), wall, 0.12)
	P.solid(campus, Vector3(w + 0.6, h, d + 0.6), root.position + Vector3(0, h / 2.0, 0), root.rotation.y)
	P.bbox(root, Vector3(w + 0.6, 0.4, d + 0.6), Vector3(0, h + 0.6, 0), accent, 0.06)
	var drum := P.cyl(root, 2.4, 1.2, Vector3(0, h + 1.4, 0), Color("#f1f5e9"), false, -1.0, 24)
	drum.material_override = trim
	var dome := P.sphere(root, 2.6, Vector3(0, h + 2.0, 0), green, 24, 0.4)
	dome.scale = Vector3(1, 0.9, 1)
	P.cyl(root, 0.08, 1.4, Vector3(0, h + 5.0, 0), Color("#facc15"), false, -1.0, 8)
	P.sphere(root, 0.22, Vector3(0, h + 5.7, 0), Color("#facc15"), 12, 0.3)
	for x in [-w / 2.0 + 0.3, w / 2.0 - 0.3]:
		P.bbox(root, Vector3(0.6, h, 0.6), Vector3(x, h / 2.0 + 0.5, d / 2.0), accent, 0.08)
	for x in [-3.6, 3.6]:
		campus._window(root, Vector3(x, 2.6, d / 2.0 + 0.02), 1.6, 2.0, trim, true)
	var frame := P.mat(green.darkened(0.3), 0.5)
	P.bbox(root, Vector3(2.6, 3.2, 0.3), Vector3(0, 2.1, d / 2.0 + 0.05), frame, 0.05)
	P.bbox(root, Vector3(2.0, 2.8, 0.32), Vector3(0, 1.9, d / 2.0 + 0.06), Mats.wood(Color("#8b5a2b")), 0.03)
	P.bbox(root, Vector3(7.0, 1.0, 0.18), Vector3(0, h - 0.2, d / 2.0 + 0.12), P.mat(Color.WHITE, 0.6), 0.08)
	P.label(root, "Ruang Mengaji", Vector3(0, h - 0.2, d / 2.0 + 0.23), 64, green.darkened(0.3), Color.WHITE)
	P.label(root, "ا ب ت", Vector3(0, h + 0.9, d / 2.0 + 0.4), 90, Color("#facc15"), green.darkened(0.4))
	var door_world := root.to_global(Vector3(0, 0, d / 2.0 + 2.4))
	campus.doors["mengaji"] = {"pos": door_world, "yaw": root.rotation.y}
	var trigger := Door.new()
	trigger.key = "mengaji"
	trigger.prompt = "Masuk Ruang Mengaji"
	trigger.mode = "enter"
	trigger.position = door_world + Vector3(0, 1.2, 0)
	trigger.rotation.y = root.rotation.y
	campus.add_child(trigger)
	var near := P.area(campus, Vector3(12, 4, 8), root.to_global(Vector3(0, 2, d / 2.0 + 4.0)))
	near.body_entered.connect(func(b): if b is Player: campus.entered_area.emit("mengaji"))
	var bush_pts := []
	for x in [-5.0, -3.6, 3.6, 5.0]:
		bush_pts.append(root.to_global(Vector3(x, 0, d / 2.0 + 0.9)))
	Env.bushes(campus.outdoor, bush_pts, campus.rng)
	_interior(campus, idx)

static func _interior(campus: Campus, idx: int) -> void:
	var room := Node3D.new()
	room.name = "Interior_mengaji"
	room.position = Campus.INTERIOR_ORIGIN + Vector3(idx * 60.0, 0, 0)
	campus.indoor.add_child(room)
	var W := ROOM.x
	var H := ROOM.y
	var D := ROOM.z
	var green := Color("#15803d")
	P.bbox(room, Vector3(W, 0.2, D), Vector3(0, -0.1, 0), Mats.floor_tiles(Color("#e7dcc8")), 0.02, true)
	P.box(room, Vector3(W - 3.0, 0.03, D - 4.0), Vector3(0, 0.02, 0.6), Color("#15803d"))
	for k in 5:
		P.box(room, Vector3(W - 3.2, 0.035, 0.06), Vector3(0, 0.025, -3.6 + k * 2.0), Color("#facc15"))
	for side in [[Vector3(W, H, 0.3), Vector3(0, H / 2.0, -D / 2.0)], [Vector3(W, H, 0.3), Vector3(0, H / 2.0, D / 2.0)], [Vector3(0.3, H, D), Vector3(-W / 2.0, H / 2.0, 0)], [Vector3(0.3, H, D), Vector3(W / 2.0, H / 2.0, 0)]]:
		P.bbox(room, side[0], side[1], Mats.plaster(Color("#ecfdf5")), 0.04, true)
	P.bbox(room, Vector3(W, 0.6, 0.32), Vector3(0, 0.3, -D / 2.0 + 0.02), P.mat(green, 0.6), 0.03)
	P.bbox(room, Vector3(W, 0.2, D), Vector3(0, H, 0), P.mat(Color("#f8fafc"), 0.9), 0.02)
	var light := OmniLight3D.new()
	light.position = Vector3(0, H - 0.6, 0)
	light.omni_range = 16.0
	light.light_energy = 1.3
	light.light_color = Color("#fff4dc")
	room.add_child(light)
	for i in 3:
		for j in 2:
			var tp := Vector3(-4.0 + i * 4.0, 0, 1.2 + j * 2.6)
			P.bbox(room, Vector3(1.4, 0.32, 0.8), tp + Vector3(0, 0.36, 0), Mats.wood(Color("#a16207")), 0.04)
			P.bbox(room, Vector3(0.12, 0.3, 0.7), tp + Vector3(-0.55, 0.15, 0), Mats.wood(Color("#854d0e")), 0.02)
			P.bbox(room, Vector3(0.12, 0.3, 0.7), tp + Vector3(0.55, 0.15, 0), Mats.wood(Color("#854d0e")), 0.02)
			P.bbox(room, Vector3(0.9, 0.06, 0.6), tp + Vector3(0, 0.55, 0), P.mat(Color("#fef3c7")), 0.02)
	var wall_node := Node3D.new()
	wall_node.name = "LetterWall"
	wall_node.position = Vector3(0, 0, -D / 2.0 + 0.35)
	room.add_child(wall_node)
	P.label(wall_node, "Huruf Hijaiyah · ketuk untuk mendengar", Vector3(0, 3.75, 0.05), 44, green.darkened(0.3), Color.WHITE)
	var cards: Array = []
	var per_row := 10
	for i in Hijaiyah.LETTERS.size():
		var l: Array = Hijaiyah.LETTERS[i]
		var row := i / per_row
		var col := i % per_row
		var card := Card3D.new()
		card.position = Vector3((per_row - 1) / 2.0 * 1.3 - col * 1.3, 3.0 - row * 1.05, 0.0)
		wall_node.add_child(card)
		card.setup(l[2], "", Color("#22c55e").lerp(Color("#0ea5e9"), float(row) / 3.0), 1.15, 0.95)
		var big := P.label(card, l[1], Vector3(0, 0.12, 0.09), 110, Color("#14532d"), Color.WHITE)
		big.name = "Glyph"
		card.text_label.position.y = -0.3
		card.text_label.font_size = 26
		card.set_meta("key", l[0])
		cards.append(card)
	var exit := Door.new()
	exit.key = "mengaji"
	exit.mode = "exit"
	exit.prompt = "Keluar ke halaman sekolah"
	exit.position = room.position + Vector3(0, 1.2, D / 2.0 - 0.6)
	campus.add_child(exit)
	P.bbox(room, Vector3(2.2, 3.0, 0.2), Vector3(0, 1.5, D / 2.0 - 0.2), Mats.wood(Color("#8b5a2b")), 0.04)
	var board := P.label(room, "", Vector3(-W / 2.0 + 0.2, 2.2, 0), 40, Color("#14532d"), Color.WHITE)
	board.rotation.y = PI / 2
	campus.interiors["mengaji"] = {"node": room, "spawn": room.position + Vector3(0.2, 0.2, D / 2.0 - 2.6), "board": board, "stage": wall_node, "teacher_pos": room.position + Vector3(-5.6, 0, -D / 2.0 + 2.4), "cards": cards}
