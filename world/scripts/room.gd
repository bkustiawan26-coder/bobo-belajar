class_name Room
extends Node3D

const SLOTS := [
	{"slot": "poster", "title": "Poster dinding", "options": [["none", "Kosong", 1], ["planet", "Poster planet", 1], ["dino", "Poster dinosaurus", 2], ["peta", "Peta Indonesia", 3]]},
	{"slot": "rug", "title": "Karpet", "options": [["none", "Kosong", 1], ["biru", "Karpet biru", 1], ["pelangi", "Karpet pelangi", 3]]},
	{"slot": "plant", "title": "Tanaman", "options": [["none", "Kosong", 1], ["kaktus", "Kaktus", 2], ["monstera", "Monstera", 3]]},
	{"slot": "lamp", "title": "Lampu", "options": [["none", "Kosong", 1], ["meja", "Lampu meja", 2], ["bintang", "Lampu bintang", 4]]},
	{"slot": "shelf", "title": "Rak", "options": [["none", "Kosong", 1], ["buku", "Rak buku", 3]]},
	{"slot": "globe", "title": "Meja belajar", "options": [["none", "Kosong", 1], ["globe", "Bola dunia", 4]]},
	{"slot": "trophy", "title": "Lemari piala", "options": [["none", "Kosong", 1], ["piala", "Piala lencana", 2]]},
	{"slot": "ceiling", "title": "Langit-langit", "options": [["none", "Kosong", 1], ["bintang", "Bintang bercahaya", 5]]},
]
const W := 12.0
const D := 10.0
const H := 3.8

var decor: Node3D
var hias: Card3D
var spawn := Vector3.ZERO

func build(origin: Vector3) -> void:
	name = "Interior_room"
	position = origin
	P.bbox(self, Vector3(W, 0.2, D), Vector3(0, -0.1, 0), Mats.wood(Color("#c08a55")), 0.02, true)
	for side in [[Vector3(W, H, 0.3), Vector3(0, H / 2.0, -D / 2.0)], [Vector3(W, H, 0.3), Vector3(0, H / 2.0, D / 2.0)], [Vector3(0.3, H, D), Vector3(-W / 2.0, H / 2.0, 0)], [Vector3(0.3, H, D), Vector3(W / 2.0, H / 2.0, 0)]]:
		P.bbox(self, side[0], side[1], Mats.plaster(Color("#fde7f3")), 0.04, true)
	P.bbox(self, Vector3(W, 0.2, D), Vector3(0, H, 0), P.mat(Color("#fffbeb"), 0.9), 0.02)
	P.bbox(self, Vector3(2.6, 1.6, 0.1), Vector3(-3.0, 2.2, -D / 2.0 + 0.2), P.mat(Color("#bae6fd"), 0.2, 0.3), 0.04)
	P.bbox(self, Vector3(2.0, 0.5, 1.0), Vector3(3.4, 0.25, -D / 2.0 + 0.8), Mats.wood(Color("#7c4a1e")), 0.04, true)
	P.bbox(self, Vector3(2.0, 0.25, 1.0), Vector3(3.4, 0.62, -D / 2.0 + 0.8), P.mat(Color("#93c5fd")), 0.06)
	P.bbox(self, Vector3(1.6, 0.08, 0.8), Vector3(0.6, 0.78, -D / 2.0 + 0.7), Mats.wood(Color("#a16207")), 0.03)
	for x in [-0.1, 1.3]:
		P.bbox(self, Vector3(0.08, 0.76, 0.08), Vector3(x, 0.38, -D / 2.0 + 1.0), Mats.wood(Color("#854d0e")), 0.01)
	var light := OmniLight3D.new()
	light.position = Vector3(0, H - 0.5, 0)
	light.omni_range = 12.0
	light.light_energy = 1.2
	light.light_color = Color("#fff1dc")
	add_child(light)
	P.label(self, "Pojok %s" % Game.nickname(), Vector3(0, H - 0.5, -D / 2.0 + 0.18), 60, Color("#9d174d"), Color.WHITE)
	P.bbox(self, Vector3(2.0, 2.8, 0.2), Vector3(0, 1.4, D / 2.0 - 0.2), Mats.wood(Color("#8b5a2b")), 0.04)
	hias = Card3D.new()
	hias.position = Vector3(-W / 2.0 + 1.6, 1.3, 1.0)
	hias.rotation.y = PI / 2
	add_child(hias)
	hias.setup("Hias Pojok", "🎨", Color("#ec4899"), 1.5, 1.1)
	decor = Node3D.new()
	add_child(decor)
	spawn = origin + Vector3(0, 0.2, D / 2.0 - 2.2)
	refresh()

static func level() -> int:
	return Quests.level(int(Game.profile.get("xp", 0)))

static func choice(slot: String) -> String:
	var r: Dictionary = Game.profile.get("room", {})
	return str(r.get(slot, "none"))

static func set_choice(slot: String, item: String) -> void:
	var r: Dictionary = Game.profile.get("room", {})
	r[slot] = item
	Game.profile["room"] = r
	Game.mark_profile()

func refresh() -> void:
	for c in decor.get_children():
		c.queue_free()
	match choice("poster"):
		"planet":
			_poster("🪐  🌍  ☀️", Color("#1e1b4b"))
		"dino":
			_poster("🦕  🦖", Color("#166534"))
		"peta":
			_poster("🗺️ Indonesia", Color("#0e7490"))
	match choice("rug"):
		"biru":
			P.cyl(decor, 2.2, 0.03, Vector3(0, 0.02, 0.4), Color("#3b82f6"), false, -1.0, 32)
		"pelangi":
			for i in 5:
				P.cyl(decor, 2.4 - i * 0.42, 0.03 + i * 0.004, Vector3(0, 0.02 + i * 0.004, 0.4), [Color("#ef4444"), Color("#f59e0b"), Color("#facc15"), Color("#22c55e"), Color("#3b82f6")][i], false, -1.0, 32)
	match choice("plant"):
		"kaktus":
			P.cyl(decor, 0.28, 0.4, Vector3(W / 2.0 - 0.7, 0.2, 2.6), Color("#b45309"), true, -1.0, 12)
			P.capsule(decor, 0.18, 0.9, Vector3(W / 2.0 - 0.7, 0.85, 2.6), Color("#16a34a"))
			P.capsule(decor, 0.09, 0.4, Vector3(W / 2.0 - 0.95, 0.95, 2.6), Color("#16a34a"))
		"monstera":
			P.cyl(decor, 0.35, 0.5, Vector3(W / 2.0 - 0.8, 0.25, 2.6), Color("#e5e7eb"), true, -1.0, 12)
			for k in 6:
				var leaf := P.sphere(decor, 0.38, Vector3(W / 2.0 - 0.8 + cos(k) * 0.35, 1.0 + (k % 3) * 0.25, 2.6 + sin(k) * 0.35), Color("#15803d"), 10)
				leaf.scale = Vector3(1, 0.35, 0.7)
	match choice("lamp"):
		"meja":
			P.cyl(decor, 0.12, 0.05, Vector3(1.1, 0.83, -D / 2.0 + 0.6), Color("#334155"), false, -1.0, 12)
			P.cyl(decor, 0.02, 0.45, Vector3(1.1, 1.05, -D / 2.0 + 0.6), Color("#334155"), false, -1.0, 6)
			var shade := P.cyl(decor, 0.18, 0.2, Vector3(1.1, 1.3, -D / 2.0 + 0.6), Color("#fde68a"), false, 0.08, 12)
			shade.material_override = P.mat(Color("#fde68a"), 0.4, 1.4)
			_light(Vector3(1.1, 1.2, -D / 2.0 + 0.7), Color("#ffe8b0"), 0.9, 4.0)
		"bintang":
			var s := P.label(decor, "⭐", Vector3(-W / 2.0 + 0.4, 2.4, -2.0), 160, Color.WHITE, Color(0, 0, 0, 0))
			s.rotation.y = PI / 2
			_light(Vector3(-W / 2.0 + 0.8, 2.4, -2.0), Color("#fff3a0"), 1.0, 5.0)
	if choice("shelf") == "buku":
		P.bbox(decor, Vector3(0.4, 2.2, 1.8), Vector3(-W / 2.0 + 0.4, 1.1, -2.6), Mats.wood(Color("#92400e")), 0.03, true)
		var cols := [Color("#ef4444"), Color("#3b82f6"), Color("#22c55e"), Color("#f59e0b"), Color("#a855f7")]
		for r in 3:
			for k in 6:
				P.box(decor, Vector3(0.3, 0.42, 0.18), Vector3(-W / 2.0 + 0.45, 0.45 + r * 0.7, -3.3 + k * 0.26), cols[(r + k) % 5])
	if choice("globe") == "globe":
		P.cyl(decor, 0.1, 0.25, Vector3(0.2, 0.92, -D / 2.0 + 0.6), Color("#78350f"), false, -1.0, 10)
		var g := P.sphere(decor, 0.22, Vector3(0.2, 1.25, -D / 2.0 + 0.6), Color("#0ea5e9"), 16, 0.4)
		g.name = "Globe"
	if choice("trophy") == "piala":
		P.bbox(decor, Vector3(1.8, 1.6, 0.5), Vector3(W / 2.0 - 0.4, 0.8, -1.6), Mats.wood(Color("#78350f")), 0.03, true)
		var badges: Array = Game.profile.get("badges", [])
		for k in mini(badges.size(), 8):
			var t := P.label(decor, "🏆" if k % 2 == 0 else "🏅", Vector3(W / 2.0 - 0.7, 0.6 + (k / 4) * 0.6, -2.3 + (k % 4) * 0.45), 70, Color.WHITE, Color(0, 0, 0, 0))
			t.rotation.y = -PI / 2
		var cap := P.label(decor, "%d lencana" % badges.size(), Vector3(W / 2.0 - 0.66, 1.75, -1.6), 36, Color("#78350f"), Color.WHITE)
		cap.rotation.y = -PI / 2
	if choice("ceiling") == "bintang":
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for k in 24:
			var st := P.sphere(decor, 0.05, Vector3(rng.randf_range(-W / 2.0 + 0.5, W / 2.0 - 0.5), H - 0.08, rng.randf_range(-D / 2.0 + 0.5, D / 2.0 - 0.5)), Color("#fef08a"), 6)
			st.material_override = P.mat(Color("#fef08a"), 0.3, 2.0)

func _poster(text: String, bg: Color) -> void:
	P.bbox(decor, Vector3(2.0, 1.3, 0.05), Vector3(3.4, 2.3, -D / 2.0 + 0.18), P.mat(bg, 0.7), 0.02)
	P.label(decor, text, Vector3(3.4, 2.3, -D / 2.0 + 0.23), 70, Color.WHITE, Color(0, 0, 0, 0.0))

func _light(pos: Vector3, c: Color, e: float, r: float) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = c
	l.light_energy = e
	l.omni_range = r
	decor.add_child(l)

static func panel(main: Node) -> void:
	var box: VBoxContainer = main.hud.open_modal("🎨 Hias Pojok Saya")
	var lv := level()
	box.add_child(UI.label("Level kamu: %d. Hiasan baru terbuka saat levelmu naik. Hiasan tidak memengaruhi nilai." % lv, 21, Color(0.35, 0.37, 0.45)))
	for sl in SLOTS:
		box.add_child(UI.label(sl["title"], 22, UI.PRIMARY, true))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		box.add_child(flow)
		var slot: String = sl["slot"]
		var buttons := []
		for op in sl["options"]:
			var key: String = op[0]
			var need: int = op[2]
			var on := choice(slot) == key
			var locked := lv < need
			var b := UI.button(("🔒 Lv %d · " % need if locked else "") + str(op[1]), UI.PRIMARY if on else Color(0.92, 0.94, 0.98), Color.WHITE if on else UI.INK, 19, 50)
			b.disabled = locked
			buttons.append(b)
			flow.add_child(b)
			b.pressed.connect(func():
				set_choice(slot, key)
				for bb in buttons:
					var sel: bool = bb == b
					(bb as Button).add_theme_stylebox_override("normal", UI.box(UI.PRIMARY if sel else Color(0.92, 0.94, 0.98)))
					for st in ["font_color", "font_hover_color", "font_pressed_color"]:
						(bb as Button).add_theme_color_override(st, Color.WHITE if sel else UI.INK)
				if main.room:
					main.room.refresh()
				Bridge.send("room", {"slot": slot, "item": key}))
