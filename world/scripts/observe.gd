class_name Observe
extends Node3D

const PALETTE := [Color("#ff8787"), Color("#ffd43b"), Color("#69db7c"), Color("#4dabf7"), Color("#b197fc"), Color("#ffa94d"), Color("#63e6be"), Color("#f783ac")]

var figure: Dictionary
var kind := ""
var spin: Node3D
var t := 0.0
var cards: Array = []

func setup(f: Dictionary) -> void:
	figure = f
	kind = str(f.get("type", ""))
	spin = Node3D.new()
	add_child(spin)
	match kind:
		"frac", "pie":
			_pies()
		"cycle":
			_cycle()
		"steps", "flow", "time", "layers", "pyramid":
			_steps()
		"compare", "venn":
			_compare()
		"table":
			_table()
		"bars":
			_bars()
		"count", "array", "icons":
			_icons()
		_:
			_generic()
	var cap := str(f.get("caption", ""))
	if cap != "":
		P.label(self, cap, Vector3(0, -0.15, 1.2), 36, Color(0.15, 0.2, 0.35), Color.WHITE, false, 1400)

static func items_of(f: Dictionary) -> Array:
	var out := []
	for key in ["items", "terms", "rows", "groups", "lines"]:
		var v = f.get(key)
		if typeof(v) != TYPE_ARRAY:
			continue
		for it in v:
			out.append(item_text(it))
		if not out.is_empty():
			return out
	return out

static func item_text(it) -> Dictionary:
	if typeof(it) == TYPE_DICTIONARY:
		if it.has("title") and typeof(it["title"]) == TYPE_DICTIONARY:
			return {"icon": str(it["title"].get("icon", "")), "label": str(it["title"].get("label", ""))}
		var icon := str(it.get("icon", "")) if it.get("icon") != null else ""
		var lab := ""
		for k in ["label", "text", "name", "value"]:
			if it.get(k) != null:
				lab = str(it[k])
				break
		if lab == "" and it.has("n"):
			lab = "%s%s" % [str(it.get("n")), ("/" + str(it.get("d"))) if it.has("d") else ""]
		return {"icon": icon, "label": lab}
	if typeof(it) == TYPE_ARRAY:
		var parts := []
		for x in it:
			parts.append(str(x))
		return {"icon": "", "label": " | ".join(parts)}
	return {"icon": "", "label": str(it)}

func card(parent: Node3D, it: Dictionary, pos: Vector3, c: Color, w: float = 1.6) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	P.box(n, Vector3(w, 1.0, 0.1), Vector3.ZERO, c)
	P.box(n, Vector3(w - 0.12, 0.88, 0.11), Vector3(0, 0, 0.005), Color(1, 1, 1, 0.92))
	if str(it.get("icon", "")) != "":
		P.label(n, str(it["icon"]), Vector3(0, 0.18, 0.08), 90, Color.WHITE, Color(0, 0, 0, 0))
	P.label(n, str(it.get("label", "")), Vector3(0, -0.24 if str(it.get("icon", "")) != "" else 0.0, 0.08), 30, Color(0.15, 0.18, 0.3), Color.WHITE, false, w * 190.0)
	cards.append(n)
	return n

func _cycle() -> void:
	var items := items_of(figure)
	var n: int = max(1, items.size())
	var r: float = 1.4 + n * 0.12
	for i in n:
		var a := TAU * i / n
		var c := card(spin, items[i], Vector3(sin(a) * r, 1.4, cos(a) * r), PALETTE[i % PALETTE.size()], 1.3)
		c.rotation.y = a
		var arrow := P.label(spin, "➜", Vector3(sin(a + PI / n) * r, 1.4, cos(a + PI / n) * r), 80, Color(1, 0.6, 0.1), Color.WHITE)
		arrow.rotation.y = a + PI / n + PI / 2

func _steps() -> void:
	var items := items_of(figure)
	var n := items.size()
	var w := 1.5
	var gap := 0.35
	var total := n * w + (n - 1) * gap
	for i in n:
		var x := -total / 2.0 + w / 2.0 + i * (w + gap)
		var y := 1.4 if kind != "pyramid" and kind != "layers" else 0.6 + (n - i) * 0.55
		if kind in ["pyramid", "layers"]:
			card(spin, items[i], Vector3(0, y, 0), PALETTE[i % PALETTE.size()], 1.2 + (n - i) * 0.5 if kind == "pyramid" else 3.6)
		else:
			card(spin, items[i], Vector3(x, y, 0), PALETTE[i % PALETTE.size()], w)
			if i < n - 1:
				P.label(spin, "➜", Vector3(x + w / 2.0 + gap / 2.0, y, 0.1), 70, Color(1, 0.6, 0.1), Color.WHITE)

func _compare() -> void:
	var groups: Array = figure.get("groups", figure.get("sets", []))
	var n: int = max(1, groups.size())
	for gi in n:
		var g = groups[gi]
		var x := (gi - (n - 1) / 2.0) * 2.6
		var title := item_text(g)
		P.cyl(spin, 1.0, 0.3, Vector3(x, 0.15, 0), PALETTE[gi % PALETTE.size()], false)
		P.label(spin, "%s %s" % [title["icon"], title["label"]], Vector3(x, 2.9, 0), 44, Color.WHITE, Color(0.15, 0.2, 0.35))
		var its: Array = g.get("items", []) if typeof(g) == TYPE_DICTIONARY else []
		for k in its.size():
			var it := item_text(its[k])
			P.label(spin, "%s %s" % [it["icon"], it["label"]], Vector3(x, 0.6 + k * 0.42, 0.3), 32, Color(0.15, 0.18, 0.3), Color.WHITE, false, 400)

func _table() -> void:
	var head: Array = figure.get("head", [])
	var rows: Array = figure.get("rows", [])
	var cols: int = max(head.size(), rows[0].size() if not rows.is_empty() and typeof(rows[0]) == TYPE_ARRAY else 1)
	var cw: float = min(2.6, 7.0 / max(1, cols))
	var all := [head] + rows
	for r in all.size():
		var row = all[r]
		if typeof(row) != TYPE_ARRAY:
			continue
		for c in row.size():
			var x = (c - (cols - 1) / 2.0) * cw
			var y := 2.6 - r * 0.62
			var bg := Color("#4dabf7") if r == 0 else (Color(1, 1, 1, 0.95) if r % 2 == 1 else Color(0.92, 0.95, 1, 0.95))
			P.box(spin, Vector3(cw - 0.06, 0.56, 0.06), Vector3(x, y, 0), bg)
			P.label(spin, str(row[c]), Vector3(x, y, 0.05), 28, Color.WHITE if r == 0 else Color(0.15, 0.18, 0.3), Color(0, 0, 0, 0.3) if r == 0 else Color.WHITE, false, cw * 180.0)

func _bars() -> void:
	var items: Array = figure.get("items", figure.get("bars", []))
	var n := items.size()
	var mx := 1.0
	for it in items:
		if typeof(it) == TYPE_DICTIONARY:
			mx = max(mx, float(it.get("value", it.get("n", 1))))
	for i in n:
		var it = items[i]
		var v := float(it.get("value", it.get("n", 1))) if typeof(it) == TYPE_DICTIONARY else 1.0
		var h := 2.4 * v / mx
		var x := (i - (n - 1) / 2.0) * 1.2
		P.box(spin, Vector3(0.8, h, 0.8), Vector3(x, h / 2.0 + 0.1, 0), PALETTE[i % PALETTE.size()])
		var tx := item_text(it)
		P.label(spin, "%s %s" % [tx["icon"], tx["label"]], Vector3(x, h + 0.4, 0), 28, Color(0.15, 0.18, 0.3), Color.WHITE)

func _icons() -> void:
	var terms: Array = figure.get("terms", figure.get("items", []))
	var x := -3.0
	for t_i in terms.size():
		var it = terms[t_i]
		var n := int(it.get("n", 1)) if typeof(it) == TYPE_DICTIONARY else 1
		var icon := str(it.get("icon", "⭐")) if typeof(it) == TYPE_DICTIONARY else "⭐"
		for k in min(n, 20):
			P.label(spin, icon, Vector3(x + (k % 10) * 0.6, 2.2 - int(k / 10) * 0.7 - t_i * 1.5, 0), 80, Color.WHITE, Color(0, 0, 0, 0))
		x = -3.0
	if terms.is_empty():
		_generic()

func _generic() -> void:
	var items := items_of(figure)
	if items.is_empty():
		items = [{"icon": "💡", "label": str(figure.get("caption", "Amati baik-baik."))}]
	var n: int = min(items.size(), 8)
	for i in n:
		var col := i % 4
		var row := int(i / 4)
		card(spin, items[i], Vector3((col - (min(n, 4) - 1) / 2.0) * 1.9, 2.2 - row * 1.2, 0), PALETTE[i % PALETTE.size()], 1.7)

func _pies() -> void:
	var items: Array = figure.get("items", [])
	var n := items.size()
	for i in n:
		var it: Dictionary = items[i]
		var x := (i - (n - 1) / 2.0) * 2.6
		var pie := FractionPie.new()
		pie.position = Vector3(x, 1.0, 0)
		spin.add_child(pie)
		pie.setup(int(it.get("d", 2)), 0.9)
		pie.fill(int(it.get("n", 1)))
		pie.rotation.x = deg_to_rad(55)
		P.label(spin, "%d/%d" % [int(it.get("n", 1)), int(it.get("d", 2))], Vector3(x, 2.3, 0), 72, Color(0.95, 0.4, 0.1), Color.WHITE)

func _process(delta: float) -> void:
	t += delta
	if kind == "cycle":
		spin.rotation.y += delta * 0.35
	for i in cards.size():
		var c: Node3D = cards[i]
		if is_instance_valid(c):
			c.position.y += sin(t * 2.0 + i) * 0.0015
