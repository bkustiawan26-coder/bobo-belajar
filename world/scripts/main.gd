extends Node3D

var campus: Campus
var player: Player
var hud: Hud
var lesson_ui: LessonUI
var tutorial: Tutorial
var warmed := false
var room: Room
var arena: MiniGames
var npcs: Dictionary = {}
var guide: Npc
var current_building := ""
var visited_msg := {}

func _ready() -> void:
	add_to_group("main")
	get_viewport().physics_object_picking = true
	get_tree().set_auto_accept_quit(false)
	get_tree().set_quit_on_go_back(false)
	campus = Campus.new()
	campus.name = "Campus"
	add_child(campus)
	campus.quality = Game.quality
	campus.build()
	campus.entered_area.connect(_on_area)
	var amb := Ambience.new()
	amb.name = "Ambience"
	add_child(amb)
	amb.setup(campus)
	for k in campus.interiors:
		(campus.interiors[k]["node"] as Node3D).visible = false
	player = Player.new()
	player.name = "Player"
	add_child(player)
	player.teleport(campus.spawn, 0.0)
	_spawn_npcs()
	for card in campus.interiors["mengaji"]["cards"]:
		var c: Card3D = card
		c.tapped.connect(func(): HijaiyahGames.tap_card(self, c))
	hud = Hud.new()
	add_child(hud)
	hud.build(self, player)
	lesson_ui = LessonUI.new()
	hud.root.add_child(lesson_ui)
	hud.root.move_child(lesson_ui, hud.dialog.get_index())
	lesson_ui.build(self, hud)
	tutorial = Tutorial.new()
	hud.root.add_child(tutorial)
	hud.root.move_child(tutorial, hud.dialog.get_index())
	tutorial.build(self, hud)
	Bridge.voice_warned = bool(Game.settings.get("voice_warned", false))
	Bridge.voice_missing.connect(_on_voice_missing)
	Game.quality_changed.connect(_apply_quality)
	_apply_quality(Game.quality)
	Game.record("enter")
	Game.record("visit", {"area": "plaza"})
	Bridge.send("session_start", {"quality": Game.quality, "renderer": RenderingServer.get_current_rendering_method()})
	call_deferred("_route_start")

func _spawn_npcs() -> void:
	for b in Game.BUILDINGS:
		var key: String = b["key"]
		if key == "plaza":
			continue
		var info: Dictionary = campus.interiors[key]
		var npc := Npc.new()
		add_child(npc)
		var base: Vector3 = info["teacher_pos"]
		npc.setup(key, b["teacher"], base, [base, base + Vector3(6.4, 0, 0), base + Vector3(6.4, 0, 1.4), base + Vector3(0, 0, 1.4)])
		npcs[key] = npc
	guide = Npc.new()
	add_child(guide)
	guide.setup("guide", {"name": "BOBO", "gender": "m"}, Vector3(4, 0, 7), [Vector3(4, 0, 7), Vector3(-4, 0, 7), Vector3(-6, 0, -4), Vector3(6, 0, -4)])

func _apply_quality(q: String) -> void:
	campus.set_quality(q)
	var vp := get_viewport()
	vp.msaa_3d = Viewport.MSAA_4X if q == "high" else (Viewport.MSAA_2X if q == "balanced" else Viewport.MSAA_DISABLED)
	vp.scaling_3d_scale = 1.0 if q == "high" else (0.85 if q == "balanced" else 0.7)
	player.camera.far = {"low": 70.0, "balanced": 110.0, "high": 160.0}.get(q, 110.0)

func lesson_active() -> bool:
	return lesson_ui != null and lesson_ui.active

func _on_area(key: String) -> void:
	Game.record("visit", {"area": key})
	if current_building == "":
		hud.show_area(str(Game.building(key).get("title", "")))

func _process(_delta: float) -> void:
	var c := lesson_active() or (hud != null and (hud.overlay_open() or hud.menu.visible))
	if c != Game.calm:
		Game.calm = c

func warm_up() -> void:
	var cover := ColorRect.new()
	cover.color = Color("#13234a")
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.root.add_child(cover)
	var lbl := UI.label("Menyiapkan sekolah…", 30, Color.WHITE, true)
	lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.grow_horizontal = Control.GROW_DIRECTION_BOTH
	cover.add_child(lbl)
	var cam := Camera3D.new()
	cam.far = 400.0
	add_child(cam)
	cam.current = true
	cam.global_position = Vector3(0, 60, 70)
	cam.look_at(Vector3.ZERO)
	await get_tree().process_frame
	await get_tree().process_frame
	for k in campus.interiors:
		var node: Node3D = campus.interiors[k]["node"]
		node.visible = true
		cam.global_position = node.global_position + Vector3(0, 3.5, 9)
		cam.look_at(node.global_position + Vector3(0, 1.2, -4))
		await get_tree().process_frame
		await get_tree().process_frame
		node.visible = false
	player.camera.current = true
	cam.queue_free()
	var tw := create_tween()
	tw.tween_property(cover, "modulate:a", 0.0, 0.4)
	tw.tween_callback(cover.queue_free)
	warmed = true
	Bridge.send("warmup", {"tex_cache_hits": Mats.tex_cache_hits})

func _route_start() -> void:
	if bool(Game.context.get("autotest", false)):
		await warm_up()
		_autotest()
		return
	await warm_up()
	var st := Game.start_target()
	var tid := int(st.get("topic_id", 0))
	if tid > 0:
		var t := Game.topic_by_id(tid)
		if not t.is_empty():
			enter_building(str(t.get("building", "library")))
			start_lesson(t, str(t.get("building", "library")))
			return
	var b := str(st.get("building", ""))
	if b != "" and campus.doors.has(b):
		var door: Dictionary = campus.doors[b]
		player.teleport(door["pos"] + Vector3(0, 0.3, 0), door["yaw"] + PI)
		return
	if OS.get_environment("BOBO_WORLD_TOUR") == "":
		guide_intro()

func _fps_window(seconds: float) -> Dictionary:
	var samples: Array = []
	var t := 0.0
	while t < seconds:
		await get_tree().create_timer(0.5).timeout
		t += 0.5
		samples.append(Engine.get_frames_per_second())
	var total := 0.0
	var lo := 1000.0
	for f in samples:
		total += float(f)
		lo = minf(lo, float(f))
	return {"avg": snappedf(total / maxf(1.0, samples.size()), 0.1), "min": lo, "samples": samples.size()}

func _autotest() -> void:
	Bridge.send("autotest", {"stage": "start", "quality": Game.quality, "screen": [get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y]})
	await get_tree().create_timer(3.0).timeout
	player.move_input = Vector2(0, -1)
	var walk := await _fps_window(6.0)
	player.move_input = Vector2(0.6, -0.8)
	var walk2 := await _fps_window(6.0)
	player.move_input = Vector2.ZERO
	Bridge.send("autotest", {"stage": "outdoor", "fps_avg": (float(walk["avg"]) + float(walk2["avg"])) / 2.0, "fps_min": minf(float(walk["min"]), float(walk2["min"])), "quality": Game.quality, "static_memory": OS.get_static_memory_usage()})
	player.toggle_camera()
	await get_tree().create_timer(1.0).timeout
	player.toggle_camera()
	var topic := {}
	for s in Game.subjects_in("math"):
		for tp in s.get("topics", []):
			if typeof(tp.get("unit")) == TYPE_DICTIONARY and not (tp["unit"] as Dictionary).is_empty():
				if topic.is_empty() or Teaching.is_fraction_topic(tp):
					topic = tp
		if not topic.is_empty():
			break
	if not topic.is_empty():
		enter_building("math")
		var room := await _fps_window(6.0)
		Bridge.send("autotest", {"stage": "classroom", "fps_avg": room["avg"], "fps_min": room["min"], "quality": Game.quality})
		lesson_ui.auto = true
		lesson_ui.auto_delay = float(Game.context.get("autotest_delay", 0.0))
		start_lesson(topic, "math")
		var lesson_samples: Array = []
		var acc := 0.0
		while lesson_active():
			await get_tree().process_frame
			acc += get_process_delta_time()
			if acc >= 0.5:
				acc = 0.0
				lesson_samples.append(Engine.get_frames_per_second())
		var lt := 0.0
		var lmin := 1000.0
		for f in lesson_samples:
			lt += float(f)
			lmin = minf(lmin, float(f))
		Bridge.send("autotest", {"stage": "lesson", "fps_avg": snappedf(lt / maxf(1.0, lesson_samples.size()), 0.1), "fps_min": lmin if lesson_samples.size() > 0 else 0.0, "samples": lesson_samples.size(), "quality": Game.quality})
	Bridge.send("autotest", {"stage": "done", "quality": Game.quality, "fps": Engine.get_frames_per_second(), "static_memory": OS.get_static_memory_usage(), "video_memory": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)})
	Game.flush_profile()
	await get_tree().create_timer(2.0).timeout
	Bridge.finish("autotest")

func guide_intro() -> void:
	var d: Dictionary = Game.profile.get("daily", {})
	var missions := []
	for m in d.get("missions", []):
		missions.append(("✅ " if d.get("done", []).has(m["key"]) else "• ") + str(m["title"]))
	hud.show_dialog("BOBO", "Hai %s, selamat datang di Sekolah BOBO Belajar! Jalan dengan joystick kiri, geser layar kanan untuk melihat sekeliling. Masuk ke gedung dan bicara dengan guru untuk belajar.\n\nMisi hari ini:\n%s" % [Game.nickname(), "\n".join(missions)], ["Ayo mulai!", "Buka peta"], func(i):
		if i == 1:
			open_panel("map")
		elif not Game.settings.get("tutorial_done", false) and not Game.context.get("autotest", false):
			start_tutorial(false))

func start_tutorial(_force: bool) -> void:
	if lesson_active():
		return
	hud.close_modal()
	hud.hide_dialog()
	tutorial.start()

func _on_voice_missing() -> void:
	Game.set_setting("voice_warned", true)
	hud.toast("Suara guru belum terpasang di HP ini. Pasang lewat Setelan HP → Bahasa → Text-to-speech → Indonesia. Teks tetap tampil di layar.", Color(0.4, 0.45, 0.65))

func enter_building(key: String) -> void:
	if not campus.interiors.has(key):
		return
	var info: Dictionary = campus.interiors[key]
	current_building = key
	player.teleport(info["spawn"], 0.0)
	Game.record("visit", {"area": key})
	Bridge.send("enter", {"building": key})
	hud.show_area(str(Game.building(key).get("title", "")))
	campus.show_outdoor(false)
	player.set_zoom(3.0)
	player.pitch.rotation.x = deg_to_rad(-12)
	for k in campus.interiors:
		(campus.interiors[k]["node"] as Node3D).visible = k == key
	if key == "hall":
		_fill_trophies()

func exit_building(key: String) -> void:
	if lesson_active():
		return
	if arena and arena.active:
		arena.finish(true)
	current_building = ""
	Bridge.send("exit", {"building": key})
	campus.show_outdoor(true)
	player.set_zoom(4.2)
	for k in campus.interiors:
		(campus.interiors[k]["node"] as Node3D).visible = false
	var door: Dictionary = campus.doors.get(key, {"pos": campus.spawn, "yaw": 0.0})
	player.teleport(door["pos"] + Vector3(0, 0.3, 0), door["yaw"] + PI)

func talk_to(npc: Npc) -> void:
	if npc.key == "guide":
		guide_intro()
		return
	var b := Game.building(npc.key)
	var teacher: Dictionary = b.get("teacher", {})
	if npc.key == "mengaji":
		HijaiyahGames.menu(self, npc)
		return
	if npc.key == "library" and not Game.subjects_in("library").is_empty():
		hud.show_dialog(npc.display_name, str(teacher.get("greeting", "")) + "\n\nMau belajar atau membaca cerita?", ["Belajar pelajaran", "Pojok cerita", "Nanti saja"], func(i):
			if i == 0:
				_library_lessons(npc)
			elif i == 1:
				Stories.panel(self))
		Bridge.speak(str(teacher.get("greeting", "")), npc.gender)
		return
	if npc.key == "hall":
		hud.show_dialog(npc.display_name, str(teacher.get("greeting", "")), ["Lihat paspor belajar", "Lihat lencana", "Nanti saja"], func(i):
			if i == 0:
				open_panel("passport")
			elif i == 1:
				open_panel("badges"))
		Bridge.speak(str(teacher.get("greeting", "")), npc.gender)
		return
	_lessons_dialog(npc, true)

func _library_lessons(npc: Npc) -> void:
	_lessons_dialog(npc, false)

func _lessons_dialog(npc: Npc, greet: bool) -> void:
	var teacher: Dictionary = Game.building(npc.key).get("teacher", {})
	var subjects := Game.subjects_in(npc.key)
	if subjects.is_empty():
		var opts := ["Baik"]
		if npc.key == "library":
			opts = ["Baca cerita", "Baik"]
		hud.show_dialog(npc.display_name, "Untuk kelasmu belum ada pelajaran di gedung ini. Coba gedung lain, ya.", opts, func(i):
			if npc.key == "library" and i == 0:
				Stories.panel(self))
		return
	if greet:
		Bridge.speak(str(teacher.get("greeting", "")), npc.gender)
	if subjects.size() == 1:
		choose_topic(npc, subjects[0])
		return
	var names := []
	for s in subjects:
		names.append(str(s.get("name", "")))
	names.append("Nanti saja")
	hud.show_dialog(npc.display_name, str(teacher.get("greeting", "")) + "\n\nMau belajar apa hari ini?", names, func(i):
		if i < subjects.size():
			choose_topic(npc, subjects[i]))

func choose_topic(npc: Npc, subject: Dictionary) -> void:
	var box := hud.open_modal("%s · pilih pelajaran" % subject.get("name", ""))
	var topics: Array = subject.get("topics", [])
	var sem := 0
	for t in topics:
		var ts := int(t.get("semester", 1))
		if ts != sem:
			sem = ts
			box.add_child(UI.label("Semester %d" % sem, 24, UI.ACCENT, true))
		var has_unit := typeof(t.get("unit")) == TYPE_DICTIONARY and not (t["unit"] as Dictionary).is_empty()
		var mark := "✅ " if bool(t.get("completed", false)) else ("⭐ " if float(t.get("mastery", 0.0)) >= 0.8 else "")
		var b := UI.button("%s%s" % [mark, t.get("title", "")], Color(0.93, 0.95, 1.0) if has_unit else Color(0.9, 0.9, 0.9), UI.INK, 22, 60)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = not has_unit
		var topic: Dictionary = t
		topic["subject"] = subject.get("name", "")
		topic["building"] = npc.key
		b.pressed.connect(func():
			hud.close_modal()
			start_lesson(topic, npc.key))
		box.add_child(b)

func start_lesson(t: Dictionary, key: String) -> void:
	if not campus.interiors.has(key):
		key = "library"
	if current_building != key:
		enter_building(key)
	hud.close_modal()
	hud.hide_dialog()
	lesson_ui.start(t, campus.interiors[key], npcs[key], key)

func next_topic(t: Dictionary, key: String) -> Dictionary:
	for s in Game.subjects_in(key):
		var topics: Array = s.get("topics", [])
		for i in topics.size():
			if int(topics[i].get("id", 0)) == int(t.get("id", 0)):
				for j in range(i + 1, topics.size()):
					var cand: Dictionary = topics[j]
					if typeof(cand.get("unit")) == TYPE_DICTIONARY and not (cand["unit"] as Dictionary).is_empty():
						cand["subject"] = s.get("name", "")
						cand["building"] = key
						return cand
	return {}

func _fill_trophies() -> void:
	var room: Node3D = campus.interiors["hall"]["node"]
	var badges: Array = Game.profile.get("badges", [])
	for i in Quests.ACHIEVEMENTS.size():
		var ped := room.get_node_or_null("Trophy_%d" % i)
		if ped == null:
			continue
		for c in ped.get_children():
			c.queue_free()
		var a: Dictionary = Quests.ACHIEVEMENTS[i]
		var got := badges.has(a["key"])
		var s := P.sphere(ped, 0.32, Vector3(0, 0.45, 0), Color(1.0, 0.8, 0.2) if got else Color(0.7, 0.7, 0.75), 16, 0.3)
		if got:
			s.material_override = P.mat(Color(1.0, 0.8, 0.2), 0.3, 0.5)
		P.label(ped, str(a["icon"]) if got else "🔒", Vector3(0, 1.05, 0), 80, Color.WHITE, Color(0, 0, 0, 0), true)
		P.label(ped, str(a["title"]), Vector3(0, 0.0, 0.5), 28, Color(0.15, 0.18, 0.3), Color.WHITE, true)

func open_panel(key: String) -> void:
	match key:
		"missions":
			_panel_missions()
		"map":
			_panel_map()
		"passport":
			_panel_passport()
		"badges":
			_panel_badges()
		"avatar":
			_panel_avatar()
		"settings":
			_panel_settings()
		"benchmark":
			_panel_benchmark()
		"room":
			go_room()
		"games":
			_panel_games()
		"stories":
			_panel_stories()

func _extra_room(key: String, node: Node3D, spawn: Vector3, door_z: float) -> void:
	var exit := Door.new()
	exit.key = key
	exit.mode = "exit"
	exit.prompt = "Keluar ke halaman sekolah"
	exit.position = node.position + Vector3(0, 1.2, door_z)
	campus.add_child(exit)
	campus.interiors[key] = {"node": node, "spawn": spawn, "board": null, "stage": node, "teacher_pos": spawn}
	node.visible = false

func go_room() -> void:
	if room == null:
		room = Room.new()
		campus.indoor.add_child(room)
		room.build(Campus.INTERIOR_ORIGIN + Vector3(8 * 60.0, 0, 0))
		room.hias.tapped.connect(func(): Room.panel(self))
		_extra_room("room", room, room.spawn, Room.D / 2.0 - 0.6)
	else:
		room.refresh()
	if current_building != "" and current_building != "room":
		exit_building(current_building)
	enter_building("room")
	hud.show_area("Pojok %s" % Game.nickname())
	hud.toast("Ketuk kotak 🎨 Hias Pojok untuk menghias kamarmu.", Color("#db2777"))

func go_arena(game_key: String) -> void:
	if arena == null:
		arena = MiniGames.new()
		campus.indoor.add_child(arena)
		arena.build(self, Campus.INTERIOR_ORIGIN + Vector3(9 * 60.0, 0, 0))
		arena.ended.connect(_on_minigame_end)
		_extra_room("arena", arena, arena.spawn, MiniGames.SIZE.y / 2.0 - 0.6)
	if current_building != "" and current_building != "arena":
		exit_building(current_building)
	enter_building("arena")
	hud.show_area("Lapangan Mini-game")
	arena.start(game_key)

func _on_minigame_end(res: Dictionary) -> void:
	if res.get("stopped", false):
		return
	var title := ""
	for g in MiniGames.GAMES:
		if g["key"] == res["game"]:
			title = g["title"]
	var stars := "⭐".repeat(clampi(int(round(3.0 * float(res["score"]) / maxf(1.0, float(res["total"])))), 1, 3))
	var box := hud.open_modal("🎮 %s selesai" % title)
	box.add_child(UI.label("%s\nSkor %d dari %d · %d detik" % [stars, int(res["score"]), int(res["total"]), int(res["seconds"])], 32, UI.PRIMARY, true))
	box.add_child(UI.label("+%d XP. Mini-game untuk bersenang-senang; nilai pelajaran tetap dari asesmen." % Quests.XP_MINIGAME, 21, Color(0.35, 0.37, 0.45)))
	var again := UI.button("Main lagi", UI.PRIMARY, Color.WHITE, 22, 58)
	again.pressed.connect(func():
		hud.close_modal()
		arena.start(str(res["game"])))
	box.add_child(again)
	var other := UI.button("Pilih mini-game lain", Color(0.4, 0.45, 0.65), Color.WHITE, 22, 58)
	other.pressed.connect(_panel_games)
	box.add_child(other)
	var out := UI.button("Kembali ke halaman sekolah", Color(0.55, 0.57, 0.65), Color.WHITE, 22, 58)
	out.pressed.connect(func():
		hud.close_modal()
		exit_building("arena"))
	box.add_child(out)

func _panel_games() -> void:
	var box := hud.open_modal("🎮 Mini-game")
	box.add_child(UI.label("Permainan singkat 2–3 menit. Jalan ke kotak atau huruf yang benar dengan joystick.", 21, Color(0.35, 0.37, 0.45)))
	for g in MiniGames.GAMES:
		var gk: String = g["key"]
		var b := UI.button("%s  %s" % [g["icon"], g["title"]], Color(0.93, 0.95, 1.0), UI.INK, 24, 66)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func():
			hud.close_modal()
			go_arena(gk))
		box.add_child(b)
		box.add_child(UI.label(g["desc"], 19, Color(0.45, 0.47, 0.55)))

func _panel_stories() -> void:
	Stories.panel(self)

func _bench_table(box: VBoxContainer, results: Array) -> void:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)
	for h in ["Profil", "Halaman (rata/min)", "Kelas (rata/min)"]:
		grid.add_child(UI.label(h, 20, UI.PRIMARY, true))
	for r in results:
		grid.add_child(UI.label(str(r["title"]), 21, UI.INK, true))
		grid.add_child(UI.label("%d / %d FPS" % [int(r["outdoor_avg"]), int(r["outdoor_min"])], 21))
		grid.add_child(UI.label("%d / %d FPS" % [int(r["room_avg"]), int(r["room_min"])], 21))

func _panel_benchmark() -> void:
	var box := hud.open_modal("⏱ Uji performa")
	box.add_child(UI.label("BOBO akan berjalan sendiri di halaman dan kelas dengan 3 profil grafis (±40 detik), lalu menyarankan profil terbaik untuk HP ini. Jangan sentuh layar selama uji.", 21, Color(0.35, 0.37, 0.45)))
	var last: Array = Game.settings.get("bench_last", [])
	if not last.is_empty():
		box.add_child(UI.label("Hasil terakhir", 22, UI.PRIMARY, true))
		_bench_table(box, last)
	var go := UI.button("▶ Mulai uji performa", UI.PRIMARY, Color.WHITE, 22, 60)
	go.pressed.connect(func():
		hud.close_modal()
		_run_benchmark())
	box.add_child(go)

func _run_benchmark() -> void:
	var results: Array = await Benchmark.run(self)
	Game.set_setting("bench_last", results)
	var rec := Benchmark.recommend(results)
	var title := ""
	for r in results:
		if r["profile"] == rec:
			title = r["title"]
	var box := hud.open_modal("⏱ Hasil uji performa")
	_bench_table(box, results)
	box.add_child(UI.label("Saran untuk HP ini: profil %s." % title, 23, UI.GOOD, true))
	var use := UI.button("Pakai profil %s" % title, UI.GOOD, Color.WHITE, 22, 58)
	use.pressed.connect(func():
		Game.set_setting("quality", rec)
		hud.close_modal()
		hud.toast("Profil grafis: %s" % title))
	box.add_child(use)
	var auto := UI.button("Tetap Otomatis", Color(0.55, 0.57, 0.65), Color.WHITE, 20, 54)
	auto.pressed.connect(func():
		Game.set_setting("quality", "auto")
		hud.close_modal())
	box.add_child(auto)

func _panel_missions() -> void:
	var box := hud.open_modal("🎯 Misi belajar")
	var d: Dictionary = Game.profile.get("daily", {})
	box.add_child(UI.label("Misi hari ini (%s)" % d.get("date", Game.today()), 26, UI.PRIMARY, true))
	for m in d.get("missions", []):
		var done: bool = d.get("done", []).has(m["key"])
		var prog := int(d.get("progress", {}).get(m["key"], 0))
		var row := UI.panel(Color(0.9, 0.97, 0.92) if done else Color(0.95, 0.96, 1.0), 18, 14)
		var v := UI.vbox(6)
		row.add_child(v)
		v.add_child(UI.label(("✅ " if done else "🎯 ") + str(m["title"]) + "  (+%d XP)" % int(m["xp"]), 24, UI.INK, true))
		v.add_child(UI.progress(1.0 if done else float(prog) / float(max(1, int(m["target"]))), UI.GOOD))
		box.add_child(row)
	box.add_child(UI.label("Misi per gedung: selesaikan 3 pelajaran di satu gedung untuk mendapat piala gedung.", 22, Color(0.4, 0.4, 0.5)))
	var sm: Dictionary = Game.profile.get("subject_missions", {})
	for b in Game.lesson_buildings():
		var n := int(sm.get(b["key"], 0))
		var row := UI.hbox(10)
		var l := UI.label("%s: %d/3 pelajaran" % [b["title"], min(n, 3)], 22, UI.INK)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var pb := UI.progress(min(1.0, n / 3.0), b["color"])
		pb.custom_minimum_size = Vector2(240, 18)
		row.add_child(pb)
		box.add_child(row)
	box.add_child(UI.label("XP hanya didapat dari kegiatan belajar dan tidak mengubah nilai rapor atau asesmen.", 20, Color(0.45, 0.45, 0.55)))

func _panel_map() -> void:
	var box := hud.open_modal("🗺 Peta Sekolah")
	var map := CampusMap.new()
	map.custom_minimum_size = Vector2(0, 430)
	map.setup(campus, player)
	box.add_child(map)
	box.add_child(UI.label("Ketuk gedung di peta untuk langsung pergi ke pintunya.", 22, Color(0.4, 0.4, 0.5)))
	map.travel.connect(func(key):
		hud.close_modal()
		if current_building != "":
			exit_building(current_building)
		if key == "plaza":
			player.teleport(campus.spawn, 0.0)
		else:
			var door: Dictionary = campus.doors[key]
			player.teleport(door["pos"] + Vector3(0, 0.3, 0), door["yaw"] + PI))

func _panel_passport() -> void:
	var box := hud.open_modal("📘 Paspor Belajar %s" % Game.nickname())
	box.add_child(UI.label("Kelas %d · Level %d · %d XP" % [Game.grade(), Game.level(), Game.xp()], 26, UI.PRIMARY, true))
	var st: Dictionary = Game.profile.get("stats", {})
	box.add_child(UI.label("Pelajaran tuntas di dunia 3D: %d · Jawaban benar: %d · Hari belajar: %d" % [int(st.get("lessons", 0)), int(st.get("correct", 0)), (st.get("days", []) as Array).size()], 22, UI.INK))
	for s in Game.context.get("subjects", []):
		var topics: Array = s.get("topics", [])
		var done := 0
		var mastered := 0
		for t in topics:
			if bool(t.get("completed", false)) or (st.get("lessons_done", []) as Array).has(int((t.get("unit", {}) as Dictionary).get("lesson", {}).get("id", -1))):
				done += 1
			if float(t.get("mastery", 0.0)) >= 0.8:
				mastered += 1
		var row := UI.panel(Color(0.96, 0.97, 1.0), 18, 12)
		var v := UI.vbox(4)
		row.add_child(v)
		var b: Dictionary = Game.building(str(s.get("building", "library")))
		v.add_child(UI.label("%s · %s" % [s.get("name", ""), b.get("title", "")], 24, UI.INK, true))
		v.add_child(UI.label("Stempel pelajaran: %d/%d · Dikuasai: %d" % [done, topics.size(), mastered], 20, Color(0.35, 0.35, 0.45)))
		var stamps := HFlowContainer.new()
		for t in topics:
			var ok := bool(t.get("completed", false)) or (st.get("lessons_done", []) as Array).has(int((t.get("unit", {}) as Dictionary).get("lesson", {}).get("id", -1)))
			var chip := UI.label("🟢" if ok else "⚪", 22)
			chip.tooltip_text = str(t.get("title", ""))
			stamps.add_child(chip)
		v.add_child(stamps)
		box.add_child(row)

func _panel_badges() -> void:
	var box := hud.open_modal("🏅 Lencana")
	var badges: Array = Game.profile.get("badges", [])
	for a in Quests.ACHIEVEMENTS:
		var got := badges.has(a["key"])
		var row := UI.panel(Color(1, 0.97, 0.85) if got else Color(0.94, 0.94, 0.96), 18, 12)
		row.add_child(UI.label("%s  %s — %s" % [a["icon"] if got else "🔒", a["title"], a["desc"]], 24, UI.INK if got else Color(0.5, 0.5, 0.55), got))
		box.add_child(row)
	var inv: Array = Game.profile.get("inventory", [])
	if not inv.is_empty():
		box.add_child(UI.label("Koleksi piala: %s" % ", ".join(inv), 22, UI.INK))

func _panel_avatar() -> void:
	var box := hud.open_modal("👕 Ubah avatar")
	var cfg: Dictionary = Game.profile["avatar"]
	var preview_vp := SubViewportContainer.new()
	preview_vp.custom_minimum_size = Vector2(0, 300)
	preview_vp.stretch = true
	var sv := SubViewport.new()
	sv.own_world_3d = true
	sv.transparent_bg = true
	preview_vp.add_child(sv)
	var stage := Node3D.new()
	sv.add_child(stage)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.95, 2.0)
	cam.fov = 40.0
	cam.look_at_from_position(cam.position, Vector3(0, 0.8, 0))
	stage.add_child(cam)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, 30, 0)
	stage.add_child(light)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color(0.8, 0.8, 0.85)
	stage.add_child(we)
	var av := Avatar.new()
	stage.add_child(av)
	av.setup(cfg)
	box.add_child(preview_vp)
	var refresh := func():
		av.setup(cfg)
		player.avatar.setup(cfg)
		Bridge.send("avatar", {"avatar": cfg.duplicate()})
		Game.mark_profile()
	_option_row(box, "Warna kulit", ["Terang", "Sedang", "Sawo", "Gelap"], int(cfg.get("skin", 1)), func(i):
		cfg["skin"] = i
		refresh.call())
	_option_row(box, "Wajah", ["Bulat", "Sipit ceria", "Mata besar"], int(cfg.get("face", 0)), func(i):
		cfg["face"] = i
		refresh.call())
	var hairs := ["short", "long", "ponytail", "curly", "hijab"]
	_option_row(box, "Rambut", ["Pendek", "Panjang", "Kuncir", "Keriting", "Hijab"], max(0, hairs.find(str(cfg.get("hair", "short")))), func(i):
		cfg["hair"] = hairs[i]
		refresh.call())
	var hair_cols := ["#2b1d14", "#5c3a21", "#a0522d", "#e8c07d", "#ffffff", "#1d4ed8", "#16a34a", "#db2777"]
	_option_row(box, "Warna rambut / hijab", ["Hitam", "Cokelat", "Merah bata", "Pirang", "Putih", "Biru", "Hijau", "Merah muda"], max(0, hair_cols.find(str(cfg.get("hair_color", "#2b1d14")))), func(i):
		cfg["hair_color"] = hair_cols[i]
		refresh.call())
	var unis := ["sd", "smp", "pramuka", "olahraga", "casual"]
	_option_row(box, "Pakaian", ["Seragam SD", "Seragam SMP", "Pramuka", "Olahraga", "Bebas"], max(0, unis.find(str(cfg.get("uniform", "sd")))), func(i):
		cfg["uniform"] = unis[i]
		refresh.call())
	var shirts := ["#4dabf7", "#ff6b6b", "#ffd43b", "#69db7c", "#b197fc", "#ffa94d"]
	_option_row(box, "Warna baju bebas", ["Biru", "Merah", "Kuning", "Hijau", "Ungu", "Jingga"], max(0, shirts.find(str(cfg.get("shirt", "#4dabf7")))), func(i):
		cfg["shirt"] = shirts[i]
		refresh.call())
	var accs := ["none", "glasses", "cap", "backpack"]
	_option_row(box, "Aksesori", ["Tanpa", "Kacamata", "Topi", "Ransel"], max(0, accs.find(str(cfg.get("accessory", "none")))), func(i):
		cfg["accessory"] = accs[i]
		refresh.call())
	_option_row(box, "Model tubuh", ["Laki-laki", "Perempuan"], 1 if str(cfg.get("gender", "m")) == "f" else 0, func(i):
		cfg["gender"] = "f" if i == 1 else "m"
		refresh.call())

func _option_row(box: VBoxContainer, title: String, options: Array, selected: int, cb: Callable) -> void:
	box.add_child(UI.label(title, 22, UI.PRIMARY, true))
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	box.add_child(flow)
	var buttons := []
	for i in options.size():
		var b := UI.button(str(options[i]), UI.PRIMARY if i == selected else Color(0.9, 0.92, 0.97), Color.WHITE if i == selected else UI.INK, 20, 52)
		b.custom_minimum_size.x = maxf(130.0, b.custom_minimum_size.x)
		buttons.append(b)
		flow.add_child(b)
		var idx := i
		b.pressed.connect(func():
			for k in buttons.size():
				var on: bool = k == idx
				var bb: Button = buttons[k]
				bb.add_theme_stylebox_override("normal", UI.box(UI.PRIMARY if on else Color(0.9, 0.92, 0.97)))
				for st in ["font_color", "font_hover_color", "font_pressed_color"]:
					bb.add_theme_color_override(st, Color.WHITE if on else UI.INK)
			cb.call(idx))

func _panel_settings() -> void:
	var box := hud.open_modal("⚙ Pengaturan")
	var qs := ["auto", "high", "balanced", "low"]
	_option_row(box, "Kualitas grafis (sekarang: %s)" % Game.quality, ["Otomatis", "Tinggi", "Seimbang", "Hemat"], max(0, qs.find(str(Game.settings.get("quality", "auto")))), func(i): Game.set_setting("quality", qs[i]))
	_option_row(box, "Kamera", ["Orang ketiga", "Orang pertama"], 1 if player.mode == "first" else 0, func(i):
		player.set_camera_mode("first" if i == 1 else "third")
		Game.set_setting("camera", player.mode))
	box.add_child(UI.label("Kepekaan geser kamera", 22, UI.PRIMARY, true))
	var sens := HSlider.new()
	sens.min_value = 0.3
	sens.max_value = 2.5
	sens.step = 0.1
	sens.value = float(Game.settings.get("sensitivity", 1.0))
	sens.custom_minimum_size = Vector2(0, 48)
	UI.style_slider(sens)
	sens.value_changed.connect(func(v): Game.set_setting("sensitivity", v))
	box.add_child(sens)
	box.add_child(UI.label("Jarak kamera (zoom)", 22, UI.PRIMARY, true))
	var zoom := HSlider.new()
	zoom.min_value = 2.0
	zoom.max_value = 8.0
	zoom.step = 0.2
	zoom.value = player.zoom
	zoom.custom_minimum_size = Vector2(0, 48)
	UI.style_slider(zoom)
	zoom.value_changed.connect(func(v): player.set_zoom(v))
	box.add_child(zoom)
	_option_row(box, "Arah geser vertikal", ["Normal", "Dibalik"], 1 if Game.settings.get("invert_y", false) else 0, func(i): Game.set_setting("invert_y", i == 1))
	_option_row(box, "Suara guru", ["Nyala", "Mati"], 0 if Game.settings.get("voice", true) else 1, func(i): Game.set_setting("voice", i == 0))
	_option_row(box, "Tampilkan FPS", ["Tidak", "Ya"], 1 if Game.settings.get("show_fps", false) else 0, func(i): Game.set_setting("show_fps", i == 1))
	box.add_child(UI.label("Perangkat: %s · Renderer: %s" % [OS.get_model_name(), RenderingServer.get_current_rendering_method()], 18, Color(0.5, 0.5, 0.55)))

func ask_exit() -> void:
	if lesson_active():
		lesson_ui._pause_menu()
		return
	hud.show_dialog("BOBO", "Kembali ke aplikasi BOBO Belajar? Kemajuanmu sudah tersimpan.", ["Ya, kembali", "Tetap di sini"], func(i):
		if i == 0:
			Game.flush_profile()
			Bridge.finish("exit"))

func go_back() -> void:
	if hud and hud.back():
		return
	ask_exit()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		go_back()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST:
		go_back()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Game.flush_profile()
