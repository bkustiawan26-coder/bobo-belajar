class_name MiniGames
extends Node3D

signal ended(result: Dictionary)

const GAMES := [
	{"key": "hitung", "title": "Lompat Berhitung", "icon": "🔢", "desc": "Jawab soal hitungan dengan berjalan ke kotak angka yang benar."},
	{"key": "pecahan", "title": "Pecahan Senilai", "icon": "🍕", "desc": "Cari kotak berisi pecahan yang nilainya sama dengan pecahan di papan."},
	{"key": "huruf", "title": "Cari Huruf", "icon": "🔤", "desc": "Kumpulkan huruf sesuai urutan untuk menyusun kata."},
]
const WORDS := ["BUKU", "SEKOLAH", "PENSIL", "GURU", "TEMAN", "BELAJAR", "PELANGI", "MATAHARI"]
const SIZE := Vector2(30, 24)

var main: Node
var player: Player
var spawn := Vector3.ZERO
var pads: Array = []
var letters: Array = []
var game := ""
var rounds := 8
var round_i := 0
var score := 0
var first := true
var answer := ""
var word := ""
var word_i := 0
var words_done := 0
var cooldown := 0.0
var elapsed := 0.0
var active := false
var banner: PanelContainer
var banner_label: Label
var rng := RandomNumberGenerator.new()

func build(m: Node, origin: Vector3) -> void:
	main = m
	player = m.player
	name = "Interior_arena"
	position = origin
	rng.randomize()
	P.bbox(self, Vector3(SIZE.x, 0.2, SIZE.y), Vector3(0, -0.1, 0), Mats.floor_tiles(Color("#93c5fd")), 0.02, true)
	var court := P.box(self, Vector3(SIZE.x - 4, 0.02, SIZE.y - 4), Vector3(0, 0.01, 0), Color("#60a5fa"))
	court.material_override = P.mat(Color("#60a5fa"), 0.6)
	for side in [[Vector3(SIZE.x, 6, 0.4), Vector3(0, 3, -SIZE.y / 2.0)], [Vector3(SIZE.x, 6, 0.4), Vector3(0, 3, SIZE.y / 2.0)], [Vector3(0.4, 6, SIZE.y), Vector3(-SIZE.x / 2.0, 3, 0)], [Vector3(0.4, 6, SIZE.y), Vector3(SIZE.x / 2.0, 3, 0)]]:
		P.bbox(self, side[0], side[1], Mats.plaster(Color("#fef9c3")), 0.04, true)
	P.bbox(self, Vector3(SIZE.x, 0.3, SIZE.y), Vector3(0, 6, 0), P.mat(Color("#f8fafc"), 0.9), 0.02)
	for x in [-8, 0, 8]:
		var l := OmniLight3D.new()
		l.position = Vector3(x, 5.2, 0)
		l.omni_range = 14.0
		l.light_energy = 1.1
		add_child(l)
	P.label(self, "Lapangan Mini-game", Vector3(0, 4.8, -SIZE.y / 2.0 + 0.25), 80, Color("#1e3a8a"), Color.WHITE)
	P.bbox(self, Vector3(2.2, 3.0, 0.2), Vector3(0, 1.5, SIZE.y / 2.0 - 0.25), Mats.wood(Color("#8b5a2b")), 0.04)
	spawn = origin + Vector3(0, 0.2, SIZE.y / 2.0 - 3.0)
	var cols := [Color("#ef4444"), Color("#f59e0b"), Color("#22c55e"), Color("#a855f7")]
	for i in 4:
		var pad := Node3D.new()
		pad.position = Vector3(-9.0 + i * 6.0, 0, 1.0)
		add_child(pad)
		var disc := P.cyl(pad, 1.7, 0.18, Vector3(0, 0.09, 0), cols[i], false, -1.0, 32)
		disc.name = "Disc"
		var lbl := P.label(pad, "", Vector3(0, 1.8, 0), 260, Color.WHITE, cols[i].darkened(0.4), true)
		lbl.name = "Text"
		pads.append({"node": pad, "disc": disc, "label": lbl, "color": cols[i], "value": ""})
	visible = false

func start(key: String) -> void:
	game = key
	round_i = 0
	score = 0
	words_done = 0
	elapsed = 0.0
	active = true
	visible = true
	_banner()
	for p in pads:
		(p["node"] as Node3D).visible = key != "huruf"
	if key == "huruf":
		rounds = 3
		_new_word()
	else:
		rounds = 8
		_new_round()
	Bridge.send("minigame_start", {"game": key})

func _banner() -> void:
	if banner and is_instance_valid(banner):
		banner.queue_free()
	banner = UI.panel(Color(0.06, 0.11, 0.24, 0.92), 20, 14)
	banner.anchor_left = 0.25
	banner.anchor_right = 0.75
	banner.offset_top = 110
	main.hud.root.add_child(banner)
	main.hud.root.move_child(banner, main.hud.dialog.get_index())
	var h := UI.hbox(12)
	banner.add_child(h)
	banner_label = UI.label("", 26, Color.WHITE, true)
	banner_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_child(banner_label)
	var stop := UI.button("✖ Berhenti", Color(0.75, 0.2, 0.2), Color.WHITE, 19, 50)
	stop.pressed.connect(func(): finish(true))
	h.add_child(stop)

func _grade() -> int:
	return Game.grade()

func _new_round() -> void:
	first = true
	cooldown = 0.6
	var values: Array = []
	var prompt := ""
	if game == "hitung":
		var g := _grade()
		var lim := 10 if g <= 1 else (20 if g == 2 else (100 if g <= 4 else 1000))
		var a := rng.randi_range(1, lim)
		var b := rng.randi_range(1, lim)
		var op := rng.randi_range(0, 2 if g >= 3 else 1)
		var res := 0
		if op == 0:
			res = a + b
			prompt = "%d + %d = ?" % [a, b]
		elif op == 1:
			if b > a:
				var t := a
				a = b
				b = t
			res = a - b
			prompt = "%d − %d = ?" % [a, b]
		else:
			a = rng.randi_range(2, 10)
			b = rng.randi_range(2, 10)
			res = a * b
			prompt = "%d × %d = ?" % [a, b]
		answer = str(res)
		values.append(answer)
		while values.size() < 4:
			var w := str(maxi(0, res + rng.randi_range(-10, 10)))
			if not values.has(w):
				values.append(w)
	else:
		var bases := [[1, 2], [1, 3], [2, 3], [1, 4], [3, 4], [2, 5]]
		var bs: Array = bases[rng.randi_range(0, bases.size() - 1)]
		var k := rng.randi_range(2, 4)
		answer = "%d/%d" % [bs[0] * k, bs[1] * k]
		prompt = "Cari pecahan yang senilai dengan %d/%d" % [bs[0], bs[1]]
		values.append(answer)
		while values.size() < 4:
			var n := rng.randi_range(1, 9)
			var d := rng.randi_range(2, 12)
			var v := "%d/%d" % [n, d]
			if n * bs[1] != d * bs[0] and not values.has(v) and n < d:
				values.append(v)
	values.shuffle()
	for i in 4:
		pads[i]["value"] = values[i]
		(pads[i]["label"] as Label3D).text = values[i]
		(pads[i]["disc"] as MeshInstance3D).material_override = P.mat(pads[i]["color"])
	banner_label.text = "%s   ·   %d/%d   ·   ⭐ %d" % [prompt, round_i + 1, rounds, score]
	Bridge.speak(prompt.replace("?", "berapa"), "m")

func _new_word() -> void:
	for l in letters:
		(l["node"] as Node3D).queue_free()
	letters.clear()
	word = WORDS[rng.randi_range(0, WORDS.size() - 1)]
	word_i = 0
	var used: Array = []
	for i in word.length():
		var pos := Vector3.ZERO
		var tries := 0
		while tries < 40:
			tries += 1
			pos = Vector3(rng.randf_range(-12, 12), 0, rng.randf_range(-9, 6))
			var ok := pos.distance_to(Vector3(0, 0, SIZE.y / 2.0 - 3.0)) > 4.0
			for u in used:
				if pos.distance_to(u) < 3.2:
					ok = false
			if ok:
				break
		used.append(pos)
		var n := Node3D.new()
		n.position = pos
		add_child(n)
		var orb := P.sphere(n, 0.45, Vector3(0, 0.9, 0), Color("#fde047"), 16, 0.3)
		orb.material_override = P.mat(Color("#fde047"), 0.3, 0.6)
		P.label(n, word[i], Vector3(0, 2.1, 0), 240, Color("#1e3a8a"), Color.WHITE, true)
		letters.append({"node": n, "char": word[i], "taken": false})
	_word_banner()
	Bridge.speak("Kumpulkan huruf untuk menyusun kata %s" % word.to_lower(), "m")

func _word_banner() -> void:
	var shown := ""
	for i in word.length():
		shown += (word[i] if i < word_i else "_") + " "
	banner_label.text = "Susun kata: %s  ·  cari huruf %s  ·  %d/%d" % [shown.strip_edges(), word[word_i] if word_i < word.length() else "", words_done + 1, rounds]

func _process(delta: float) -> void:
	if not active:
		return
	elapsed += delta
	cooldown = maxf(0.0, cooldown - delta)
	var pp := player.global_position
	if game == "huruf":
		for l in letters:
			if l["taken"]:
				continue
			var n: Node3D = l["node"]
			n.rotation.y += delta * 1.5
			if Vector2(pp.x - n.global_position.x, pp.z - n.global_position.z).length() < 1.3:
				if l["char"] == word[word_i]:
					l["taken"] = true
					n.visible = false
					word_i += 1
					Game.record("minigame_step")
					if word_i >= word.length():
						score += 1
						words_done += 1
						main.hud.toast("Hebat! Kata %s tersusun." % word, UI.GOOD)
						if words_done >= rounds:
							finish(false)
							return
						_new_word()
					else:
						_word_banner()
				elif cooldown <= 0.0:
					cooldown = 1.2
					main.hud.toast("Itu huruf %s. Cari huruf %s dulu, ya." % [l["char"], word[word_i]], Color(0.4, 0.45, 0.65))
		return
	if cooldown > 0.0:
		return
	for p in pads:
		var n: Node3D = p["node"]
		if Vector2(pp.x - n.global_position.x, pp.z - n.global_position.z).length() < 1.6:
			if str(p["value"]) == answer:
				if first:
					score += 1
				(p["disc"] as MeshInstance3D).material_override = P.mat(UI.GOOD, 0.4, 0.8)
				main.hud.toast("Benar! %s" % answer, UI.GOOD)
				round_i += 1
				cooldown = 99.0
				get_tree().create_timer(0.8).timeout.connect(func():
					if not active:
						return
					player.teleport(spawn, 0.0)
					if round_i >= rounds:
						finish(false)
					else:
						_new_round())
			else:
				first = false
				cooldown = 1.0
				(p["disc"] as MeshInstance3D).material_override = P.mat(UI.BAD, 0.4, 0.6)
				main.hud.toast("Belum tepat, coba kotak lain.", UI.BAD)
			return

func finish(stopped: bool) -> void:
	if not active:
		return
	active = false
	if banner and is_instance_valid(banner):
		banner.queue_free()
	for l in letters:
		(l["node"] as Node3D).queue_free()
	letters.clear()
	var total := rounds
	var res := {"game": game, "score": score, "total": total, "seconds": int(elapsed), "stopped": stopped}
	Bridge.send("minigame", res)
	if not stopped and score > 0:
		Game.record("minigame", res)
	ended.emit(res)
