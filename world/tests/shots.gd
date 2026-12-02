extends Node

var main: Node
var out_dir := "res://shots"

func snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	var ign := FileAccess.open(ProjectSettings.globalize_path(out_dir) + "/.gdignore", FileAccess.WRITE)
	if ign:
		ign.close()
	img.save_png("%s/%s.png" % [ProjectSettings.globalize_path(out_dir), name])
	print("shot ", name)

func wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await wait(10)
	while not main.warmed:
		await wait(1)
	await wait(30)
	await snap("01_sambutan")
	main.hud.hide_dialog()
	var p: Player = main.player
	p.teleport(Vector3(2.5, 0.2, 10.8), 0.2)
	p.pitch.rotation.x = deg_to_rad(-10)
	await wait(20)
	await snap("02_alun_alun")
	var door: Dictionary = main.campus.doors["math"]
	p.teleport(door["pos"] + Vector3(0, 0.3, 0) + (door["pos"] as Vector3).normalized() * -9.0, door["yaw"])
	p.pitch.rotation.x = deg_to_rad(4)
	await wait(20)
	await snap("03_gedung_matematika")
	p.set_camera_mode("first")
	await wait(10)
	await snap("04_orang_pertama")
	p.set_camera_mode("third")
	main.enter_building("math")
	await wait(20)
	await snap("05_kelas_matematika")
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
	await snap("06_jelajahi")
	var lu: LessonUI = main.lesson_ui
	lu.teach.stage_index = 1
	lu._explain()
	await wait(10)
	await snap("07_penjelasan")
	lu.teach.stage_index = 2
	lu._observe()
	await wait(20)
	await snap("08_amati_peraga")
	lu.teach.stage_index = 3
	lu._practice()
	await wait(10)
	await snap("09_latihan")
	lu.teach.stage_index = 4
	lu._challenge()
	await wait(20)
	if lu.activity and lu.activity.pie:
		lu.activity.pie.toggle(0)
	await wait(5)
	await snap("10_tantangan_pecahan")
	lu.close()
	main.open_panel("avatar")
	await wait(20)
	await snap("11_avatar")
	main.hud.close_modal()
	main.open_panel("map")
	await wait(10)
	await snap("12_peta")
	main.hud.close_modal()
	main.open_panel("missions")
	await wait(5)
	await snap("13_misi")
	main.hud.close_modal()
	main.open_panel("passport")
	await wait(5)
	await snap("14_paspor")
	main.hud.close_modal()
	main.exit_building("math")
	main.enter_building("hall")
	await wait(20)
	await snap("15_aula_prestasi")
	main.exit_building("hall")
	main.enter_building("library")
	await wait(20)
	await snap("16_perpustakaan")
	main.exit_building("library")
	p.teleport(Vector3(0, 0.2, 6), 0.0)
	p.yaw.rotation.y = 0.0
	p.pitch.rotation.x = deg_to_rad(-26)
	p.set_zoom(8.0)
	p.arm.spring_length = 22.0
	await wait(20)
	await snap("17_sekolah_atas")
	get_tree().quit()
