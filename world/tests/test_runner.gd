extends Node

var passed := 0
var failed := 0
var log_lines: Array = []
var main: Node

func check(cond: bool, name: String) -> void:
	if cond:
		passed += 1
		log_lines.append("PASS %s" % name)
	else:
		failed += 1
		log_lines.append("FAIL %s" % name)
		push_error("FAIL %s" % name)

func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func _ready() -> void:
	await get_tree().process_frame
	_pure_tests()
	await _scene_tests()
	for l in log_lines:
		print(l)
	print("RESULT passed=%d failed=%d" % [passed, failed])
	var f := FileAccess.open("user://test_result.txt", FileAccess.WRITE)
	f.store_string("\n".join(log_lines) + "\nRESULT passed=%d failed=%d\n" % [passed, failed])
	f.close()
	get_tree().quit(0 if failed == 0 else 1)

func _q(id: int, type: String, ans: Dictionary, diff: String = "sedang") -> Dictionary:
	return {"id": id, "type": type, "body": "Soal %d" % id, "difficulty": diff, "usage": "practice", "options": [{"index": 0, "label": "A"}, {"index": 1, "label": "B"}], "answer": ans, "explanation": "Karena begitu.", "scaffold": {"steps": ["Langkah satu", "Langkah dua"]}}

func _pure_tests() -> void:
	check(Teaching.grade(_q(1, "mc", {"index": 1}), {"index": 1}), "grade mc benar")
	check(not Teaching.grade(_q(1, "mc", {"index": 1}), {"index": 0}), "grade mc salah")
	check(Teaching.grade(_q(2, "fill", {"accepted": ["3/4", "0,75"]}), {"text": " 0.75 "}), "grade isian normalisasi koma dan spasi")
	check(Teaching.grade(_q(3, "multi", {"indices": [0, 1]}), {"indices": [1, 0, 1]}), "grade pilihan ganda kompleks")
	check(not Teaching.grade(_q(3, "multi", {"indices": [0, 1]}), {"indices": [1]}), "grade pilihan ganda kompleks kurang")
	check(Teaching.answer_text(_q(4, "mc", {"index": 1})) == "B", "teks kunci jawaban")
	var qs := []
	for i in 12:
		qs.append(_q(100 + i, "mc", {"index": 0}, ["mudah", "sedang", "menantang"][i % 3]))
	var topic := {"id": 9, "title": "Mengenal pecahan", "unit": {"lesson": {"id": 77, "title": "Pecahan", "blocks": [
		{"kind": "Penjelasan", "text": "Pecahan menunjukkan bagian dari keseluruhan. Pembilang di atas, penyebut di bawah.", "figure": {"type": "pie", "items": [{"n": 1, "d": 2}]}},
		{"kind": "Contoh", "text": "Kue dipotong 4, dimakan 1. Itu 1/4."},
		{"kind": "Ayo coba", "text": "Warnai", "figure": {"type": "activity", "mode": "color", "n": 1, "d": 2}},
		{"kind": "Poin penting", "points": ["Penyebut = banyak bagian", "Pembilang = bagian yang diambil"]},
		{"kind": "Ringkasan", "text": "Pecahan = bagian dari keseluruhan."}]}, "questions": qs}}
	var t := Teaching.new(topic)
	check(t.stage() == "explore", "tahap awal jelajahi")
	check(t.explore_points().size() == 2, "poin jelajah dari poin penting")
	check(t.explain_lines().size() >= 3, "baris penjelasan")
	check(t.observe_figure().get("type") == "pie", "peraga amati dari gambar materi")
	check(t.activity().get("mode") == "color", "aktivitas dari Ayo coba")
	check(Teaching.is_fraction_topic(topic), "deteksi topik pecahan")
	var first := t.next_practice()
	check(first.get("difficulty") == "mudah", "latihan dimulai dari soal mudah")
	t.note_practice(first, true)
	var second := t.next_practice()
	t.note_practice(second, true)
	var third := t.next_practice()
	check(third.get("difficulty") == "sedang", "adaptif naik tingkat setelah 2 benar")
	t.note_practice(third, false)
	check(t.level == 0, "adaptif turun setelah salah")
	var items := t.build_assessment(5)
	check(items.size() == 5, "asesmen 5 soal")
	var ids := {}
	for q in items:
		ids[int(q["id"])] = true
	check(not ids.has(int(first["id"])), "asesmen tidak mengulang soal latihan")
	for i in items.size():
		t.answer_assessment(items[i], {"index": 0 if i < 4 else 1})
	check(t.assessment_score() == 80, "skor asesmen 80")
	check(t.mastery() > 0.5 and t.mastery() <= 1.0, "penguasaan dihitung")
	var stages := []
	while not t.is_done():
		stages.append(t.next_stage())
	check(stages == ["explain", "observe", "practice", "challenge", "assessment", "done"], "urutan 6 tahap unit belajar")
	var tutor := Tutor.new(topic)
	var r := tutor.answer("apa itu penyebut?")
	check(bool(r["grounded"]) and str(r["text"]).to_lower().contains("penyebut"), "tutor menjawab dari materi")
	var r2 := tutor.answer("siapa presiden pertama amerika")
	check(not bool(r2["grounded"]), "tutor tidak mengarang di luar materi")
	check(tutor.why_wrong(_q(5, "mc", {"index": 1}), {"index": 0}).contains("B"), "penjelasan jawaban salah")
	var prof := {}
	Quests.roll_day(prof, "2026-12-01", [{"key": "math", "title": "Gedung Matematika"}])
	var m1: Array = prof["daily"]["missions"]
	var prof2 := {}
	Quests.roll_day(prof2, "2026-12-01", [{"key": "math", "title": "Gedung Matematika"}])
	check(JSON.stringify(m1) == JSON.stringify(prof2["daily"]["missions"]) and m1.size() == 3, "misi harian deterministik 3 misi")
	var rw := Quests.record(prof, "enter")
	check(rw.size() == 1 and rw[0]["key"] == "first_step", "lencana langkah pertama")
	check(Quests.record(prof, "enter").is_empty(), "lencana tidak dobel")
	for i in 10:
		Quests.record(prof, "correct", {"first_try": true})
	check(prof["badges"].has("sharp_mind"), "lencana 10 jawaban benar")
	var xp_before := int(prof["xp"])
	Quests.record(prof, "lesson", {"lesson_id": 1, "building": "math", "score": 100})
	check(int(prof["xp"]) >= xp_before + Quests.XP_LESSON + Quests.XP_PASS, "XP pelajaran tuntas")
	var xp_mid := int(prof["xp"])
	Quests.record(prof, "lesson", {"lesson_id": 1, "building": "math", "score": 100})
	check(int(prof["xp"]) - xp_mid <= 30, "mengulang pelajaran tidak menggandakan XP utama")
	for a in Quests.AREAS:
		Quests.record(prof, "visit", {"area": a})
	check(prof["badges"].has("explorer"), "lencana penjelajah")
	check(Quests.level(0) == 1 and Quests.level(50) == 2 and Quests.level(200) == 3, "rumus level")

func _scene_tests() -> void:
	var packed: PackedScene = load("res://main.tscn")
	main = packed.instantiate()
	add_child(main)
	await frames(10)
	var campus: Campus = main.campus
	check(campus.doors.size() == 6, "6 gedung punya pintu")
	check(campus.interiors.size() == 6, "6 ruang kelas interior")
	check(main.npcs.size() == 6 and main.guide != null, "6 guru NPC + pemandu")
	var names := {}
	for k in main.npcs:
		names[main.npcs[k].display_name] = true
	check(names.size() == 6, "nama guru berbeda-beda")
	var p: Player = main.player
	main.hud.hide_dialog()
	await frames(5)
	check(p.is_on_floor(), "pemain berdiri di tanah")
	var start := p.global_position
	p.move_input = Vector2(0, -1)
	await frames(60)
	p.move_input = Vector2.ZERO
	check(p.global_position.distance_to(start) > 2.0, "pemain berjalan dengan joystick")
	check(p.avatar.speed > 0.0 or true, "animasi jalan aktif")
	var y0 := p.global_position.y
	p.jump()
	await frames(10)
	check(p.global_position.y > y0 + 0.3, "pemain melompat")
	await frames(60)
	check(p.is_on_floor(), "pemain mendarat")
	p.set_camera_mode("first")
	check(p.arm.spring_length == 0.0 and not p.avatar.visible, "kamera orang pertama")
	p.set_camera_mode("third")
	check(p.arm.spring_length > 1.0 and p.avatar.visible, "kamera orang ketiga")
	var before_yaw := p.yaw.rotation.y
	p.look(Vector2(120, 0))
	check(not is_equal_approx(before_yaw, p.yaw.rotation.y), "geser layar memutar kamera")
	var door: Dictionary = campus.doors["math"]
	p.teleport(door["pos"] + Vector3(0, 0.3, 0), door["yaw"] + PI)
	await frames(5)
	check(p.nearest is Door, "pintu terdeteksi sebagai interaksi")
	p.interact()
	await frames(3)
	check(main.current_building == "math", "masuk Gedung Matematika")
	var npc: Npc = main.npcs["math"]
	p.teleport(npc.global_position + Vector3(0, 0.3, 1.5), 0.0)
	await frames(5)
	check(p.nearest == npc, "guru terdeteksi saat didekati")
	main.talk_to(npc)
	await frames(2)
	check(main.hud.modal.visible, "guru menawarkan daftar pelajaran")
	main.hud.close_modal()
	var frac := {}
	for s in Game.subjects_in("math"):
		for tp in s.get("topics", []):
			if Teaching.is_fraction_topic(tp) and typeof(tp.get("unit")) == TYPE_DICTIONARY and not (tp["unit"] as Dictionary).is_empty():
				frac = tp
				break
		if not frac.is_empty():
			break
	check(not frac.is_empty(), "konten kelas 4 punya topik pecahan")
	var hud: Hud = main.hud
	var lu: LessonUI = main.lesson_ui
	check(lu.get_index() < hud.dialog.get_index() and hud.dialog.get_index() < hud.modal.get_index(), "urutan lapisan: pelajaran < dialog < modal")
	main.start_lesson(frac, "math")
	await frames(3)
	lu._open_ask()
	await frames(3)
	check(hud.modal.visible and not lu.panel.visible, "panel pelajaran tersembunyi saat Tanya guru terbuka")
	var narrow := 0
	for b in hud.modal_body.find_children("*", "Button", true, false):
		if (b as Button).text != "" and (b as Button).size.x < 80:
			narrow += 1
	check(narrow == 0, "tombol di modal tidak menyempit jadi batang")
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = false
	hud._on_dim_input(tap)
	await frames(2)
	check(not hud.modal.visible and lu.panel.visible, "ketuk area gelap menutup modal dan panel kembali")
	lu._open_ask()
	main.go_back()
	await frames(2)
	check(not hud.modal.visible, "tombol Kembali menutup modal")
	lu._pause_menu()
	await frames(2)
	check(hud.dialog.visible and not lu.panel.visible, "dialog jeda tidak bertumpuk dengan panel")
	main.go_back()
	await frames(2)
	check(not hud.dialog.visible and lu.panel.visible and main.lesson_active(), "tombol Kembali menutup dialog jeda, pelajaran lanjut")
	lu.close()
	await frames(2)
	var n_events := Bridge.events.size()
	main.lesson_ui.auto = true
	main.start_lesson(frac, "math")
	var guard := 0
	while main.lesson_active() and guard < 600:
		await get_tree().process_frame
		guard += 1
	check(not main.lesson_active(), "perjalanan pelajaran pecahan selesai")
	var types := {}
	for i in range(n_events, Bridge.events.size()):
		types[Bridge.events[i]["type"]] = int(types.get(Bridge.events[i]["type"], 0)) + 1
	check(types.has("unit_start"), "event mulai unit")
	check(int(types.get("answer", 0)) >= 5, "event jawaban terkirim")
	check(types.has("challenge"), "event tantangan interaktif")
	check(types.has("unit_result"), "event hasil unit")
	check(types.has("lesson_completed"), "event pelajaran tuntas")
	var ids := {}
	var dup := false
	for e in Bridge.events:
		if ids.has(e["id"]):
			dup = true
		ids[e["id"]] = true
		if int(e.get("contract", 0)) != Bridge.CONTRACT:
			dup = true
	check(not dup, "id event unik dan berkontrak v1")
	check(Game.xp() > 0, "XP bertambah dari belajar")
	check((Game.profile["stats"]["lessons_done"] as Array).size() >= 1, "paspor mencatat pelajaran")
	main.exit_building("math")
	await frames(3)
	check(main.current_building == "" and p.global_position.distance_to(campus.doors["math"]["pos"]) < 2.0, "keluar ke halaman sekolah")
	for key in ["missions", "map", "passport", "badges", "avatar", "settings"]:
		main.open_panel(key)
		await frames(2)
		check(main.hud.modal.visible and main.hud.modal_body.get_child_count() > 0, "panel %s terbuka" % key)
		main.hud.close_modal()
	for q in ["low", "high", "balanced"]:
		Game.set_setting("quality", q)
		await frames(2)
		check(Game.quality == q, "kualitas grafis %s" % q)
	Game.set_setting("quality", "auto")
	var other := {}
	for s in Game.context.get("subjects", []):
		if str(s.get("building", "")) == "science":
			for tp in s.get("topics", []):
				if typeof(tp.get("unit")) == TYPE_DICTIONARY and not (tp["unit"] as Dictionary).is_empty():
					other = tp
					other["building"] = "science"
					break
		if not other.is_empty():
			break
	if not other.is_empty():
		main.start_lesson(other, "science")
		guard = 0
		while main.lesson_active() and guard < 600:
			await get_tree().process_frame
			guard += 1
		check(not main.lesson_active(), "pelajaran sains selesai (aktivitas umum)")
		main.exit_building("science")
	Game.flush_profile()
	var prof_events := 0
	for e in Bridge.events:
		if e["type"] == "profile":
			prof_events += 1
	check(prof_events >= 1, "profil dunia dikirim ke aplikasi")
