class_name HijaiyahGames
extends RefCounted

static func tap_card(main: Node, card: Card3D) -> void:
	var key := str(card.get_meta("key", ""))
	var l := Hijaiyah.by_key(key)
	if l.is_empty():
		return
	Hijaiyah.play(main, key)
	var info: Dictionary = main.campus.interiors["mengaji"]
	(info["board"] as Label3D).text = "%s\n%s\n%s" % [l[1], l[2], l[3]]
	main.hud.toast("%s  %s · %s" % [l[1], l[2], l[3]], Color("#15803d"))
	var seen: Array = Game.profile.get("hijaiyah_seen", [])
	if not seen.has(key):
		seen.append(key)
		Game.profile["hijaiyah_seen"] = seen
		Game.mark_profile()
		if seen.size() == Hijaiyah.LETTERS.size():
			main.hud.toast("Masya Allah! Kamu sudah mendengar ke-29 huruf hijaiyah.", Color("#b45309"))
			Bridge.send("hijaiyah", {"mode": "dinding", "score": seen.size(), "total": Hijaiyah.LETTERS.size()})

static func menu(main: Node, npc: Npc) -> void:
	var t: Dictionary = Game.building("mengaji").get("teacher", {})
	var greet := str(t.get("greeting", ""))
	Bridge.speak(greet, "f")
	main.hud.show_dialog(npc.display_name, greet + "\n\nMau main apa?", ["Tebak bunyi huruf", "Huruf berikutnya", "Ketuk huruf di dinding", "Nanti saja"], func(i): _menu_pick(main, i))

static func _menu_pick(main: Node, i: int) -> void:
	if i == 0:
		sound_quiz(main, 8)
	elif i == 1:
		order_quiz(main, 6)
	elif i == 2:
		main.hud.toast("Ketuk kartu huruf di dinding depan untuk mendengar bunyinya.", Color("#15803d"))

static func _glyph_button(l: Array, cb: Callable) -> Button:
	var b := UI.button("%s   %s" % [l[1], l[2]], Color(0.93, 0.98, 0.94), UI.INK, 36, 90)
	b.custom_minimum_size.x = 220
	b.pressed.connect(cb)
	return b

static func sound_quiz(main: Node, rounds: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var state := {"i": 0, "score": 0, "last": "", "first": true}
	var box: VBoxContainer = main.hud.open_modal("🔊 Tebak bunyi huruf")
	_sound_round(main, box, rng, state, rounds)

static func _sound_round(main: Node, box: VBoxContainer, rng: RandomNumberGenerator, state: Dictionary, rounds: int) -> void:
	UI.clear(box)
	if int(state["i"]) >= rounds:
		_finish(main, box, "tebak_bunyi", int(state["score"]), rounds)
		return
	var q := Hijaiyah.quiz_round(rng, str(state["last"]))
	var ans: Array = q["answer"]
	state["last"] = ans[0]
	state["first"] = true
	box.add_child(UI.label("Soal %d dari %d · Dengarkan, lalu pilih hurufnya." % [int(state["i"]) + 1, rounds], 22, Color(0.35, 0.37, 0.45)))
	var again := UI.button("🔊 Dengar lagi", Color("#15803d"), Color.WHITE, 24, 64)
	again.pressed.connect(func(): Hijaiyah.play(main, ans[0]))
	box.add_child(again)
	var feedback := UI.label("", 24, UI.GOOD, true)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	box.add_child(grid)
	box.add_child(feedback)
	for o in q["options"]:
		var opt: Array = o
		var b := _glyph_button(opt, func():
			if opt[0] == ans[0]:
				if state["first"]:
					state["score"] = int(state["score"]) + 1
				Game.record("correct", {"first_try": state["first"]})
				feedback.text = "Benar! Itu huruf %s." % ans[2]
				feedback.add_theme_color_override("font_color", UI.GOOD)
				state["i"] = int(state["i"]) + 1
				main.get_tree().create_timer(0.9).timeout.connect(func():
					if main.hud.modal.visible:
						_sound_round(main, box, rng, state, rounds))
			else:
				state["first"] = false
				feedback.text = "Belum tepat. Dengar lagi, ya."
				feedback.add_theme_color_override("font_color", UI.BAD)
				Hijaiyah.play(main, ans[0]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(b)
	Hijaiyah.play(main, ans[0])

static func order_quiz(main: Node, rounds: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var state := {"i": 0, "score": 0, "first": true}
	var box: VBoxContainer = main.hud.open_modal("🔤 Huruf berikutnya")
	_order_round(main, box, rng, state, rounds)

static func _order_round(main: Node, box: VBoxContainer, rng: RandomNumberGenerator, state: Dictionary, rounds: int) -> void:
	UI.clear(box)
	if int(state["i"]) >= rounds:
		_finish(main, box, "urutan", int(state["score"]), rounds)
		return
	var q := Hijaiyah.order_round(rng)
	var prev: Array = q["prev"]
	var ans: Array = q["answer"]
	state["first"] = true
	box.add_child(UI.label("Soal %d dari %d" % [int(state["i"]) + 1, rounds], 22, Color(0.35, 0.37, 0.45)))
	var l := UI.label("Setelah huruf  %s  (%s), huruf apa?" % [prev[1], prev[2]], 30, UI.INK, true)
	box.add_child(l)
	var feedback := UI.label("", 24, UI.GOOD, true)
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 12)
	box.add_child(row)
	box.add_child(feedback)
	for o in q["options"]:
		var opt: Array = o
		row.add_child(_glyph_button(opt, func():
			Hijaiyah.play(main, opt[0])
			if opt[0] == ans[0]:
				if state["first"]:
					state["score"] = int(state["score"]) + 1
				Game.record("correct", {"first_try": state["first"]})
				feedback.text = "Benar! %s lalu %s." % [prev[2], ans[2]]
				feedback.add_theme_color_override("font_color", UI.GOOD)
				state["i"] = int(state["i"]) + 1
				main.get_tree().create_timer(1.0).timeout.connect(func():
					if main.hud.modal.visible:
						_order_round(main, box, rng, state, rounds))
			else:
				state["first"] = false
				feedback.text = "Coba lagi. Ingat urutan alif, ba, ta, tsa…"
				feedback.add_theme_color_override("font_color", UI.BAD)))

static func _finish(main: Node, box: VBoxContainer, mode: String, score: int, total: int) -> void:
	var stars := "⭐".repeat(clampi(int(round(3.0 * score / maxf(1.0, total))), 1, 3))
	box.add_child(UI.label("%s\nSkor %d dari %d" % [stars, score, total], 34, UI.PRIMARY, true))
	box.add_child(UI.label("Terus berlatih bersama ayah, bunda, atau ustaz di rumah, ya.", 22, Color(0.35, 0.37, 0.45)))
	Bridge.send("hijaiyah", {"mode": mode, "score": score, "total": total})
	var again := UI.button("Main lagi", UI.PRIMARY, Color.WHITE, 22, 58)
	again.pressed.connect(func():
		if mode == "urutan":
			order_quiz(main, total)
		else:
			sound_quiz(main, total))
	box.add_child(again)
	var close := UI.button("Selesai", Color(0.55, 0.57, 0.65), Color.WHITE, 22, 58)
	close.pressed.connect(main.hud.close_modal)
	box.add_child(close)
