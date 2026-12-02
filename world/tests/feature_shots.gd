extends "res://tests/shots.gd"

func _topic_with_title(title: String) -> Dictionary:
	for s in Game.subjects_in("math"):
		for tp in s.get("topics", []):
			if typeof(tp.get("unit")) == TYPE_DICTIONARY and not (tp["unit"] as Dictionary).is_empty():
				var t: Dictionary = (tp as Dictionary).duplicate(true)
				t["title"] = title
				t["subject"] = s.get("name", "")
				t["building"] = "math"
				return t
	return {}

func _ready() -> void:
	out_dir = "res://shots/fitur"
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await wait(10)
	while not main.warmed:
		await wait(1)
	await wait(20)
	main.hud.hide_dialog()
	main.start_tutorial(true)
	await wait(20)
	await snap("f01_tutorial")
	main.tutorial.finish()
	main.hud.open_menu()
	await wait(5)
	await snap("f02_menu")
	main.hud.close_menu()
	for i in 3:
		main.hud.toast("Notifikasi %d bergiliran" % (i + 1))
	await wait(8)
	await snap("f03_toast")
	var p: Player = main.player
	var door: Dictionary = main.campus.doors["mengaji"]
	p.teleport(door["pos"] + Vector3(0, 0.3, 0) + (door["pos"] as Vector3).normalized() * -12.0, door["yaw"])
	p.pitch.rotation.x = deg_to_rad(2)
	await wait(25)
	await snap("f04_ruang_mengaji_luar")
	main.enter_building("mengaji")
	p.teleport(main.campus.interiors["mengaji"]["spawn"], 0.0)
	await wait(20)
	await snap("f05_ruang_mengaji_dalam")
	HijaiyahGames.sound_quiz(main, 8)
	await wait(8)
	await snap("f06_tebak_bunyi")
	main.hud.close_modal()
	main.exit_building("mengaji")
	main.go_room()
	await wait(20)
	for sl in Room.SLOTS:
		Room.set_choice(sl["slot"], sl["options"][sl["options"].size() - 1][0])
	main.room.refresh()
	await wait(10)
	await snap("f07_pojok_saya")
	Room.panel(main)
	await wait(5)
	await snap("f08_hias_pojok")
	main.hud.close_modal()
	main.exit_building("room")
	main.go_arena("hitung")
	await wait(20)
	await snap("f09_lompat_berhitung")
	main.arena.finish(true)
	main.go_arena("huruf")
	await wait(20)
	await snap("f10_cari_huruf")
	main.arena.finish(true)
	main.exit_building("arena")
	Stories.open_book(main, Stories.BOOKS[2], 2)
	await wait(5)
	await snap("f11_pojok_cerita")
	main.hud.close_modal()
	var k := 12
	for spec in [["Kubus dan balok", "solid"], ["Waktu dan lama kegiatan", "clock"], ["Bilangan bulat", "numberline"], ["Sistem tata surya", "solar"], ["Daur air", "water"], ["Jenis-jenis sudut", "angle"]]:
		var t := _topic_with_title(spec[0])
		main.start_lesson(t, "math")
		await wait(5)
		var lu: LessonUI = main.lesson_ui
		lu.teach.stage_index = 2
		lu._observe()
		await wait(20)
		if spec[1] == "solid":
			lu.peraga.unfold_target = 1.0
			await wait(90)
		elif spec[1] == "water":
			lu.peraga.next_water()
			lu.peraga.next_water()
			await wait(10)
		await snap("f%d_peraga_%s" % [k, spec[1]])
		k += 1
		lu.close()
		await wait(3)
	var t2 := _topic_with_title("Mengenal pecahan")
	main.start_lesson(t2, "math")
	await wait(10)
	main.lesson_ui.set_minimized(true)
	await wait(5)
	await snap("f18_panel_kecil")
	main.lesson_ui.close()
	get_tree().quit()
