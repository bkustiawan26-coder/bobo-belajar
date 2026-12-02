class_name Benchmark
extends RefCounted

const PROFILES := [["high", "Tinggi"], ["balanced", "Seimbang"], ["low", "Hemat"]]

static func sample(tree: SceneTree, seconds: float) -> Dictionary:
	var samples: Array = []
	var t := 0.0
	await tree.create_timer(1.0).timeout
	while t < seconds:
		await tree.create_timer(0.5).timeout
		t += 0.5
		samples.append(Engine.get_frames_per_second())
	var total := 0.0
	var lo := 1000.0
	for f in samples:
		total += float(f)
		lo = minf(lo, float(f))
	return {"avg": snappedf(total / maxf(1.0, samples.size()), 0.1), "min": lo if samples.size() > 0 else 0.0}

static func run(main: Node, seconds: float = 8.0) -> Array:
	var tree: SceneTree = main.get_tree()
	var hud: Hud = main.hud
	var player: Player = main.player
	var prev_setting := str(Game.settings.get("quality", "auto"))
	Game.benchmarking = true
	hud.set_controls(false)
	player.frozen = false
	var results: Array = []
	var banner := UI.panel(Color(0.06, 0.11, 0.24, 0.92), 20, 14)
	banner.anchor_left = 0.3
	banner.anchor_right = 0.7
	banner.offset_top = 120
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.root.add_child(banner)
	var lbl := UI.label("", 22, Color.WHITE, true)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_child(lbl)
	var i := 0
	for pr in PROFILES:
		i += 1
		Game.set_quality_level(pr[0])
		if main.current_building != "":
			main.exit_building(main.current_building)
		player.teleport(Vector3(0, 0.3, 14), 0.0)
		player.move_input = Vector2(0.25, -1)
		lbl.text = "Uji performa %d/3 · %s · halaman sekolah" % [i, pr[1]]
		var outdoor: Dictionary = await sample(tree, seconds)
		player.move_input = Vector2.ZERO
		main.enter_building("math")
		lbl.text = "Uji performa %d/3 · %s · ruang kelas" % [i, pr[1]]
		var room: Dictionary = await sample(tree, seconds * 0.5)
		main.exit_building("math")
		results.append({"profile": pr[0], "title": pr[1], "outdoor_avg": outdoor["avg"], "outdoor_min": outdoor["min"], "room_avg": room["avg"], "room_min": room["min"]})
	banner.queue_free()
	Game.benchmarking = false
	Game.set_setting("quality", prev_setting)
	player.teleport(Vector3(0, 0.3, 10), 0.0)
	hud.set_controls(true)
	Bridge.send("benchmark", {"results": results, "model": OS.get_model_name(), "screen": [main.get_viewport().get_visible_rect().size.x, main.get_viewport().get_visible_rect().size.y]})
	return results

static func recommend(results: Array) -> String:
	for r in results:
		if minf(float(r["outdoor_avg"]), float(r["room_avg"])) >= 50.0 and float(r["outdoor_min"]) >= 35.0:
			return r["profile"]
	for r in results:
		if minf(float(r["outdoor_avg"]), float(r["room_avg"])) >= 28.0:
			return r["profile"]
	return "low"
