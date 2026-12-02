extends "res://tests/shots.gd"

func _ready() -> void:
	out_dir = "res://shots/ui"
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await wait(10)
	while not main.warmed:
		await wait(1)
	await wait(30)
	await snap("a01_sambutan")
	main.hud.hide_dialog()
	await wait(5)
	await snap("a02_hud")
	main.open_panel("settings")
	await wait(5)
	await snap("a03_pengaturan")
	main.hud.close_modal()
	main.enter_building("math")
	await wait(20)
	main.talk_to(main.npcs["math"])
	await wait(10)
	await snap("a04_guru_dialog")
	main.hud.hide_dialog()
	var frac := {}
	for s in Game.subjects_in("math"):
		for tp in s.get("topics", []):
			if Teaching.is_fraction_topic(tp) and typeof(tp.get("unit")) == TYPE_DICTIONARY and not (tp["unit"] as Dictionary).is_empty():
				frac = tp
				break
		if not frac.is_empty():
			break
	main.start_lesson(frac, "math")
	await wait(20)
	await snap("a05_jelajahi")
	var lu: LessonUI = main.lesson_ui
	lu._open_ask()
	await wait(10)
	await snap("a06_tanya_guru")
	main.hud.close_modal()
	lu._pause_menu()
	await wait(10)
	await snap("a07_jeda")
	main.hud.hide_dialog()
	lu.teach.stage_index = 3
	lu._practice()
	await wait(10)
	await snap("a08_latihan")
	lu.teach.stage_index = 5
	lu._assessment()
	await wait(10)
	await snap("a09_asesmen")
	lu.close()
	await wait(10)
	await snap("a10_setelah_pelajaran")
	main.open_panel("avatar")
	await wait(10)
	await snap("a11_avatar")
	main.hud.close_modal()
	for k in ["map", "missions", "passport", "badges"]:
		main.open_panel(k)
		await wait(8)
		await snap("a12_" + k)
		main.hud.close_modal()
	main.ask_exit()
	await wait(5)
	await snap("a16_keluar")
	main.hud.hide_dialog()
	lu.auto = true
	main.start_lesson(frac, "math")
	var g := 0
	while main.lesson_active() and g < 600:
		await get_tree().process_frame
		g += 1
	await wait(10)
	await snap("a17_hasil_pelajaran")
	get_tree().quit()
