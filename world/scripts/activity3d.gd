class_name Activity3D
extends Node3D

signal finished(success: bool, tries: int)
signal message(text: String, good: bool)

var spec: Dictionary
var mode := ""
var tries := 0
var done := false
var cards: Array = []
var state: Dictionary = {}
var pie: FractionPie
var rounds: Array = []
var round_i := 0
var rng := RandomNumberGenerator.new()

func setup(s: Dictionary, fraction_lab: bool = false, grade: int = 4) -> void:
	spec = s
	rng.seed = hash(JSON.stringify(s))
	mode = "fraction" if fraction_lab else str(s.get("mode", "explore"))
	match mode:
		"pick":
			_pick()
		"find", "letter":
			_find()
		"order":
			_order()
		"sort":
			_sort()
		"match":
			_match()
		"color":
			_color(int(s.get("n", 1)), int(s.get("d", 2)))
		"build":
			_build_number()
		"point":
			_point()
		"fraction":
			_fraction_lab(grade)
		_:
			_explore()

func ask() -> String:
	if mode == "fraction":
		var r: Dictionary = rounds[round_i]
		return "Warnai %d/%d bagian kue. Ketuk potongan kue, lalu tekan Periksa." % [r["n"], r["d"]]
	if mode in ["find", "letter"] and state.has("target"):
		return "%s  →  %s" % [str(spec.get("ask", "")), str(state["target"].get("label", state["target"].get("name", "")))]
	return str(spec.get("ask", "Ayo selesaikan tantangannya."))

func needs_check() -> bool:
	return mode in ["color", "build", "point", "fraction"]

func spoken_target() -> String:
	if state.has("target"):
		return str(state["target"].get("label", state["target"].get("name", "")))
	return ""

func make_card(text: String, icon: String, pos: Vector3, c: Color, w: float = 1.4, h: float = 0.9) -> Card3D:
	var cd := Card3D.new()
	cd.position = pos
	add_child(cd)
	cd.setup(text, icon, c, w, h)
	cards.append(cd)
	return cd

func _shuffled(arr: Array) -> Array:
	var out := arr.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = out[i]
		out[i] = out[j]
		out[j] = tmp
	return out

func _row_x(i: int, n: int, w: float) -> float:
	return (i - (n - 1) / 2.0) * (w + 0.3)

func _pick() -> void:
	var show = spec.get("show")
	if typeof(show) == TYPE_DICTIONARY:
		var ob := Observe.new()
		ob.position = Vector3(0, 0.9, -0.6)
		ob.scale = Vector3.ONE * 0.55
		add_child(ob)
		ob.setup(show)
	var opts: Array = spec.get("options", [])
	for i in opts.size():
		var c := make_card(str(opts[i]), "", Vector3(_row_x(i, opts.size(), 1.4), 0.9, 1.0), Observe.PALETTE[i % 8])
		var idx := i
		c.tapped.connect(func(): _pick_tap(idx, c))

func _pick_tap(i: int, c: Card3D) -> void:
	if done:
		return
	if i == int(spec.get("answer", 0)):
		c.mark(true)
		_finish(true)
	else:
		tries += 1
		c.mark(false)
		message.emit("Belum tepat. Coba lagi, ya!", false)

func _find() -> void:
	var items: Array = spec.get("items", [])
	var n: int = min(items.size(), 8)
	var pool := _shuffled(items).slice(0, n)
	state["pool"] = pool
	state["targets"] = _shuffled(pool).slice(0, min(3, n))
	state["hit"] = 0
	for i in n:
		var it: Dictionary = pool[i]
		var row := int(i / 4)
		var col := i % 4
		var label := str(it.get("glyph", it.get("label", "")))
		var c := make_card("" if mode == "find" else label, str(it.get("icon", "")) if mode == "find" else "", Vector3(_row_x(col, min(n, 4), 1.3), 1.5 - row * 1.1, 0.8), Observe.PALETTE[i % 8], 1.3, 0.95)
		if mode == "letter":
			c.set_text_size(90)
		var item := it
		c.tapped.connect(func(): _find_tap(item, c))
	state["target"] = state["targets"][0]

func _find_tap(it: Dictionary, c: Card3D) -> void:
	if done:
		return
	if it == state["target"]:
		c.mark(true)
		state["hit"] = int(state["hit"]) + 1
		if int(state["hit"]) >= state["targets"].size():
			_finish(true)
		else:
			state["target"] = state["targets"][state["hit"]]
			message.emit("Benar! Sekarang cari: %s" % spoken_target(), true)
	else:
		tries += 1
		c.mark(false)
		message.emit("Itu bukan %s. Coba lagi." % spoken_target(), false)

func _order() -> void:
	var items: Array = spec.get("items", [])
	state["items"] = items
	state["next"] = 0
	var sh := _shuffled(range(items.size()))
	if sh == range(items.size()) and items.size() > 1:
		sh.reverse()
	for k in sh.size():
		var i: int = sh[k]
		var it: Dictionary = items[i]
		var c := make_card(str(it.get("label", "")), str(it.get("icon", "")), Vector3(_row_x(k, sh.size(), 1.3), 0.7, 1.2), Observe.PALETTE[i % 8], 1.3)
		var idx := i
		c.tapped.connect(func(): _order_tap(idx, c))

func _order_tap(i: int, c: Card3D) -> void:
	if done or c.locked:
		return
	var nxt := int(state["next"])
	var items: Array = state["items"]
	if i == nxt:
		c.locked = true
		c.mark(true)
		var tw := create_tween()
		tw.tween_property(c, "position", Vector3(_row_x(nxt, items.size(), 1.3), 2.0, 0.6), 0.35)
		state["next"] = nxt + 1
		if nxt + 1 >= items.size():
			_finish(true)
	else:
		tries += 1
		c.mark(false)
		message.emit("Urutannya belum tepat. Pikirkan mana yang lebih dulu.", false)

func _sort() -> void:
	var groups: Array = spec.get("groups", [])
	var list: Array = spec.get("cards", [])
	state["selected"] = null
	state["left"] = list.size()
	for g in groups.size():
		var gd: Dictionary = groups[g]
		var bin := make_card(str(gd.get("label", "")), str(gd.get("icon", "")), Vector3(_row_x(g, groups.size(), 1.8), 2.1, 0.4), Color(0.85, 0.88, 0.95), 1.8, 1.0)
		var gi := g
		bin.tapped.connect(func(): _sort_bin(gi, bin))
	var sh := _shuffled(list)
	for k in sh.size():
		var cd: Dictionary = sh[k]
		var row := int(k / 5)
		var col := k % 5
		var c := make_card(str(cd.get("label", "")), str(cd.get("icon", "")), Vector3(_row_x(col, min(sh.size() - row * 5, 5), 1.2), 0.9 - row * 0.95, 1.2), Observe.PALETTE[k % 8], 1.2, 0.85)
		var data := cd
		c.tapped.connect(func(): _sort_card(data, c))

func _sort_card(data: Dictionary, c: Card3D) -> void:
	if done or c.locked:
		return
	if state["selected"] != null:
		(state["selected"]["card"] as Card3D).highlight(false)
	state["selected"] = {"data": data, "card": c}
	c.highlight(true)

func _sort_bin(g: int, bin: Card3D) -> void:
	if done or state["selected"] == null:
		message.emit("Ketuk kartu dulu, lalu ketuk kelompoknya.", false)
		return
	var sel: Dictionary = state["selected"]
	var c: Card3D = sel["card"]
	if int(sel["data"].get("group", -1)) == g:
		c.locked = true
		c.mark(true)
		c.highlight(false)
		var tw := create_tween()
		tw.tween_property(c, "position", bin.position + Vector3(rng.randf_range(-0.5, 0.5), -0.55, 0.2), 0.35)
		tw.parallel().tween_property(c, "scale", Vector3.ONE * 0.5, 0.35)
		state["left"] = int(state["left"]) - 1
		state["selected"] = null
		if int(state["left"]) <= 0:
			_finish(true)
	else:
		tries += 1
		c.mark(false)
		message.emit("Belum cocok. Coba kelompok lain.", false)

func _match() -> void:
	var pairs: Array = spec.get("pairs", [])
	state["pairs"] = pairs
	state["left_sel"] = -1
	state["matched"] = 0
	var right_order := _shuffled(range(pairs.size()))
	for i in pairs.size():
		var c := make_card(str(pairs[i][0]), "", Vector3(-1.6, 2.1 - i * 0.85, 0.8), Color("#4dabf7"), 2.6, 0.7)
		var li := i
		c.tapped.connect(func(): _match_left(li, c))
		state["lc%d" % i] = c
	for k in right_order.size():
		var i: int = right_order[k]
		var c := make_card(str(pairs[i][1]), "", Vector3(1.6, 2.1 - k * 0.85, 0.8), Color("#ffa94d"), 2.6, 0.7)
		var ri := i
		c.tapped.connect(func(): _match_right(ri, c))

func _match_left(i: int, c: Card3D) -> void:
	if done or c.locked:
		return
	if int(state["left_sel"]) >= 0:
		(state["lc%d" % state["left_sel"]] as Card3D).highlight(false)
	state["left_sel"] = i
	c.highlight(true)

func _match_right(i: int, c: Card3D) -> void:
	if done or c.locked:
		return
	var li := int(state["left_sel"])
	if li < 0:
		message.emit("Ketuk kartu di kiri dulu, lalu pasangannya di kanan.", false)
		return
	var lc: Card3D = state["lc%d" % li]
	if li == i:
		lc.locked = true
		c.locked = true
		lc.mark(true)
		c.mark(true)
		lc.highlight(false)
		state["left_sel"] = -1
		state["matched"] = int(state["matched"]) + 1
		if int(state["matched"]) >= state["pairs"].size():
			_finish(true)
	else:
		tries += 1
		c.mark(false)
		message.emit("Pasangan belum tepat. Coba lagi.", false)

func _color(n: int, d: int) -> void:
	state["n"] = n
	state["d"] = d
	state["on"] = []
	var cols: int = min(d, 6)
	for i in d:
		var row := int(i / cols)
		var col := i % cols
		var c := make_card("", "", Vector3(_row_x(col, min(cols, d - row * cols), 0.9), 1.8 - row * 1.0, 0.8), Color(0.95, 0.95, 0.9), 0.9, 0.9)
		var idx := i
		c.tapped.connect(func(): _color_tap(idx, c))
		state["on"].append(false)

func _color_tap(i: int, c: Card3D) -> void:
	if done:
		return
	state["on"][i] = not state["on"][i]
	c.paint(Color("#ff922b") if state["on"][i] else Color(0.95, 0.95, 0.9))

func _build_number() -> void:
	var value := int(str(spec.get("value", "0")))
	state["target"] = {"label": str(value)}
	state["value"] = value
	state["tens"] = 0
	state["ones"] = 0
	state["vis"] = Node3D.new()
	add_child(state["vis"])
	for spec_btn in [["+10", 10, -2.6], ["−10", -10, -1.4], ["+1", 1, 1.4], ["−1", -1, 2.6]]:
		var c := make_card(spec_btn[0], "", Vector3(spec_btn[2], 0.6, 1.2), Color("#4dabf7") if abs(int(spec_btn[1])) == 10 else Color("#69db7c"), 1.0, 0.7)
		var delta: int = spec_btn[1]
		c.tapped.connect(func(): _build_step(delta))
	_build_draw()

func _build_step(delta: int) -> void:
	if done:
		return
	if abs(delta) == 10:
		state["tens"] = clamp(int(state["tens"]) + sign(delta), 0, 9)
	else:
		state["ones"] = clamp(int(state["ones"]) + sign(delta), 0, 9)
	_build_draw()

func _build_draw() -> void:
	var vis: Node3D = state["vis"]
	for c in vis.get_children():
		c.queue_free()
	for i in int(state["tens"]):
		P.box(vis, Vector3(0.14, 1.4, 0.14), Vector3(-2.4 + i * 0.22, 1.9, 0.8), Color("#4dabf7"))
	for i in int(state["ones"]):
		P.box(vis, Vector3(0.14, 0.14, 0.14), Vector3(0.6 + (i % 5) * 0.22, 1.3 + int(i / 5) * 0.22, 0.8), Color("#69db7c"))
	P.label(vis, "%d puluhan + %d satuan = %d" % [state["tens"], state["ones"], int(state["tens"]) * 10 + int(state["ones"])], Vector3(0, 2.9, 0.8), 40, Color(0.15, 0.18, 0.3), Color.WHITE)

func _point() -> void:
	var a := float(spec.get("from", 0))
	var b := float(spec.get("to", 10))
	var step := float(spec.get("step", 1))
	var n := int(round((b - a) / step))
	state["target_v"] = float(spec.get("target", a))
	state["sel"] = null
	P.box(self, Vector3(7.4, 0.06, 0.06), Vector3(0, 1.4, 0.8), Color(0.2, 0.2, 0.3))
	for i in n + 1:
		var v := a + i * step
		var x = -3.6 + 7.2 * i / max(1, n)
		var major: bool = i % max(1, int(n / 10)) == 0
		var c := make_card(str(snapped(v, 0.01)) if major or n <= 20 else "", "", Vector3(x, 1.0, 0.8), Color(0.9, 0.92, 1.0), 0.32, 0.5)
		c.set_text_size(22)
		var vv := v
		c.tapped.connect(func(): _point_tap(vv, c))

func _point_tap(v: float, c: Card3D) -> void:
	if done:
		return
	if state["sel"] != null:
		(state["sel"]["card"] as Card3D).highlight(false)
	state["sel"] = {"v": v, "card": c}
	c.highlight(true)

func _fraction_lab(grade: int) -> void:
	var options := [[1, 2], [1, 4], [3, 4], [2, 3], [3, 8], [5, 6], [2, 5]] if grade >= 4 else [[1, 2], [1, 4], [2, 4], [1, 3]]
	var sh := _shuffled(options)
	for k in 3:
		rounds.append({"n": sh[k][0], "d": sh[k][1]})
	_fraction_round()

func _fraction_round() -> void:
	if pie:
		pie.queue_free()
	var r: Dictionary = rounds[round_i]
	pie = FractionPie.new()
	pie.position = Vector3(0, 1.0, 0.9)
	pie.rotation.x = deg_to_rad(50)
	add_child(pie)
	pie.setup(int(r["d"]), 1.1, true)

func _explore() -> void:
	var items: Array = spec.get("items", [])
	if items.is_empty() and typeof(spec.get("show")) == TYPE_DICTIONARY:
		var ob := Observe.new()
		ob.position = Vector3(0, 0.8, -0.4)
		ob.scale = Vector3.ONE * 0.6
		add_child(ob)
		ob.setup(spec["show"])
		items = [{"icon": "👀", "label": "Ketuk untuk melihat jawaban"}]
	state["seen"] = {}
	state["count"] = min(items.size(), 8)
	for i in state["count"]:
		var it: Dictionary = items[i]
		var row := int(i / 4)
		var col = i % 4
		var c := make_card(str(it.get("label", "")), str(it.get("icon", "")), Vector3(_row_x(col, min(state["count"] - row * 4, 4), 1.4), 1.5 - row * 1.05, 0.9), Observe.PALETTE[i % 8], 1.4)
		var idx = i
		var label := str(it.get("label", ""))
		c.tapped.connect(func(): _explore_tap(idx, c, label))

func _explore_tap(i: int, c: Card3D, label: String) -> void:
	if done:
		return
	c.mark(true)
	var text := label
	if mode == "reveal":
		text = str(spec.get("answer", label))
		c.set_text(text)
	message.emit(text, true)
	state["seen"][i] = true
	if state["seen"].size() >= int(state["count"]):
		_finish(true)

func check() -> void:
	if done:
		return
	match mode:
		"color":
			var c := 0
			for on in state["on"]:
				if on:
					c += 1
			if c == int(state["n"]):
				_finish(true)
			else:
				tries += 1
				message.emit("Kamu mewarnai %d kotak. Yang diminta %d dari %d." % [c, state["n"], state["d"]], false)
		"build":
			var v := int(state["tens"]) * 10 + int(state["ones"])
			if v == int(state["value"]):
				_finish(true)
			else:
				tries += 1
				message.emit("Bilanganmu %d. Ingat: puluhan di depan, satuan di belakang." % v, false)
		"point":
			if state["sel"] == null:
				message.emit("Ketuk dulu salah satu titik di garis bilangan.", false)
			elif is_equal_approx(float(state["sel"]["v"]), float(state["target_v"])):
				(state["sel"]["card"] as Card3D).mark(true)
				_finish(true)
			else:
				tries += 1
				message.emit("Itu %s. Hitung lagi lompatannya dari angka terdekat." % str(snapped(float(state["sel"]["v"]), 0.01)), false)
		"fraction":
			var r: Dictionary = rounds[round_i]
			if pie.count() == int(r["n"]):
				message.emit("Tepat! %d dari %d bagian = %d/%d." % [r["n"], r["d"], r["n"], r["d"]], true)
				round_i += 1
				if round_i >= rounds.size():
					_finish(true)
				else:
					_fraction_round()
			else:
				tries += 1
				message.emit("Kamu mewarnai %d bagian. Pembilang %d artinya %d bagian yang diwarnai." % [pie.count(), r["n"], r["n"]], false)

func _finish(ok: bool) -> void:
	if done:
		return
	done = true
	finished.emit(ok, tries)

func auto_solve() -> void:
	match mode:
		"pick":
			_finish(true)
		"color":
			for i in state["on"].size():
				state["on"][i] = i < int(state["n"])
			check()
		"build":
			state["tens"] = int(state["value"]) / 10
			state["ones"] = int(state["value"]) % 10
			check()
		"fraction":
			while not done:
				pie.fill(int(rounds[round_i]["n"]))
				check()
		_:
			_finish(true)
