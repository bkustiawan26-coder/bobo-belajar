class_name LessonUI
extends Control

signal closed(result: Dictionary)

var main: Node
var hud: Hud
var teacher: Npc
var room: Dictionary
var topic: Dictionary
var teach: Teaching
var tutor: Tutor
var peraga: Peraga
var replay_btn: Button
var restore_btn: Button
var minimized := false
var last_said := ""
var building := ""
var stage_node: Node3D
var board_title: Label3D
var board_text: Label3D
var panel: PanelContainer
var body: VBoxContainer
var header: Label
var steps_bar: HBoxContainer
var steps_label: Label
var steps_progress: ProgressBar
var lesson_cam: Camera3D
var current_q: Dictionary = {}
var q_tries := 0
var hint_step := 0
var practice_left := 0
var queue: Array = []
var explain_lines: Array = []
var explain_i := 0
var explore_left := 0
var activity: Activity3D
var examples_seen := 0
var active := false
var auto := false
var auto_delay := 0.0
var result: Dictionary = {}
var input_field: LineEdit
var multi_sel: Dictionary = {}

func build(m: Node, h: Hud) -> void:
	main = m
	hud = h
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	panel = UI.panel(Color(1, 1, 1, 0.97), 28, 20)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.985
	panel.anchor_top = 0.16
	panel.anchor_bottom = 0.97
	add_child(panel)
	var v := UI.vbox(10)
	panel.add_child(v)
	steps_bar = UI.hbox(8)
	v.add_child(steps_bar)
	steps_label = UI.label("", 18, Color(0.4, 0.42, 0.55), true)
	steps_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	steps_bar.add_child(steps_label)
	steps_progress = UI.progress(0.0, UI.GOOD, 14)
	steps_progress.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	steps_progress.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	steps_bar.add_child(steps_progress)
	replay_btn = _round_icon("replay", "Ulangi suara guru")
	replay_btn.pressed.connect(replay_voice)
	steps_bar.add_child(replay_btn)
	var min_btn := _round_icon("down", "Kecilkan panel")
	min_btn.pressed.connect(func(): set_minimized(true))
	steps_bar.add_child(min_btn)
	header = UI.label("", 24, UI.PRIMARY, true)
	v.add_child(header)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	body = UI.vbox(10)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	restore_btn = UI.button("▲  Buka panel pelajaran", UI.PRIMARY, Color.WHITE, 21, 58)
	restore_btn.anchor_left = 1
	restore_btn.anchor_right = 1
	restore_btn.anchor_top = 1
	restore_btn.anchor_bottom = 1
	restore_btn.offset_left = -330
	restore_btn.offset_right = -24
	restore_btn.offset_top = -82
	restore_btn.offset_bottom = -24
	restore_btn.visible = false
	restore_btn.pressed.connect(func(): set_minimized(false))
	add_child(restore_btn)

func _fit_lesson_cam() -> void:
	var vs := get_viewport_rect().size
	var aspect := vs.x / maxf(1.0, vs.y)
	if aspect < 16.0 / 9.0:
		lesson_cam.keep_aspect = Camera3D.KEEP_WIDTH
		lesson_cam.fov = 93.8
	else:
		lesson_cam.keep_aspect = Camera3D.KEEP_HEIGHT
		lesson_cam.fov = 62.0

func _round_icon(kind: String, tip: String) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = tip
	b.custom_minimum_size = Vector2(46, 46)
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, UI.box(Color(0.9, 0.93, 0.99) if st != "pressed" else Color(0.8, 0.86, 0.97), 23, Color(0, 0, 0, 0), 0, 0))
	var ic := Icon.new(kind, UI.PRIMARY)
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ic.offset_left = 9
	ic.offset_top = 9
	ic.offset_right = -9
	ic.offset_bottom = -9
	b.add_child(ic)
	return b

func replay_voice() -> void:
	if last_said != "":
		Bridge.speak(last_said, teacher.gender if teacher else "f")
		if not Bridge.has_voice():
			hud.toast("Suara guru belum tersedia di HP ini. Baca teks di panel, ya.", Color(0.4, 0.45, 0.65))

func set_minimized(m: bool) -> void:
	minimized = m
	panel.visible = not m and not hud.overlay_open()
	restore_btn.visible = m and active and not hud.overlay_open()

func set_covered(c: bool) -> void:
	panel.visible = not c and not minimized
	restore_btn.visible = minimized and active and not c

func blocks(pos: Vector2) -> bool:
	if not visible:
		return false
	if panel.visible and panel.get_global_rect().has_point(pos):
		return true
	return restore_btn.visible and restore_btn.get_global_rect().has_point(pos)

func start(t: Dictionary, r: Dictionary, npc: Npc, b: String) -> void:
	topic = t
	room = r
	teacher = npc
	building = b
	teach = Teaching.new(t)
	tutor = Tutor.new(t)
	stage_node = r["stage"]
	board_title = r["board"].get_node("Title")
	board_text = r["board"].get_node("Text")
	board_title.text = str(t.get("title", ""))
	_board(str(t.get("subject", "")))
	active = true
	visible = true
	minimized = false
	restore_btn.visible = false
	panel.visible = not hud.overlay_open()
	result = {}
	hud.set_controls(false)
	main.player.frozen = true
	_clear_stage()
	teacher.busy = true
	teacher.global_position = room["teacher_pos"]
	main.player.teleport(room["node"].position + Vector3(0.2, 0.2, 2.4), 0.0)
	main.player.face(room["node"].position + Vector3(0, 1.5, -6.5))
	if lesson_cam == null:
		lesson_cam = Camera3D.new()
		lesson_cam.fov = 62.0
		main.add_child(lesson_cam)
	var rp: Vector3 = room["node"].position
	_fit_lesson_cam()
	lesson_cam.global_position = rp + Vector3(3.4, 2.6, 4.2)
	lesson_cam.look_at(rp + Vector3(3.4, 1.7, -4.0))
	lesson_cam.current = true
	main.player.avatar.visible = false
	Bridge.send("unit_start", {"topic_id": int(t.get("id", 0)), "lesson_id": int(teach.lesson.get("id", 0)), "building": building})
	_stage_bar()
	_explore()

func _board(text) -> void:
	var t := str(text)
	board_text.text = t if t.length() <= 200 else t.substr(0, 197) + "…"

func _clear_stage() -> void:
	for c in stage_node.get_children():
		c.queue_free()
	activity = null
	peraga = null

func _stage_bar() -> void:
	var i: int = min(teach.stage_index, Teaching.STAGES.size() - 1)
	steps_label.text = "Tahap %d/6 · %s" % [i + 1, Teaching.STAGE_TITLES[Teaching.STAGES[i]]]
	steps_progress.value = float(teach.stage_index) / Teaching.STAGES.size()

func _set_header(text: String) -> void:
	header.text = text
	_stage_bar()

func _teacher_say(text: String) -> void:
	last_said = text
	teacher.say("", 0.1)
	if teacher.avatar:
		teacher.avatar.play("talk")
	Bridge.speak(text, teacher.gender)

func _btn(text: String, cb: Callable, bg: Color = UI.PRIMARY) -> Button:
	var b := UI.button(text, bg, Color.WHITE, 24, 62)
	b.pressed.connect(cb)
	body.add_child(b)
	return b

func _text(t: String, size: int = 25, color: Color = UI.INK, bold: bool = false) -> Label:
	var l := UI.label(t, size, color, bold)
	body.add_child(l)
	return l

func _ask_row() -> void:
	var row := UI.hbox(8)
	body.add_child(row)
	var a := UI.button("🙋 Tanya guru", Color(0.4, 0.45, 0.65), Color.WHITE, 20, 54)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a.pressed.connect(_open_ask)
	row.add_child(a)
	var x := UI.button("⏸ Jeda", Color(0.55, 0.55, 0.6), Color.WHITE, 20, 54)
	x.pressed.connect(_pause_menu)
	row.add_child(x)

func _explore() -> void:
	UI.clear(body)
	_set_header("1. Jelajahi · %s" % topic.get("title", ""))
	var pts := teach.explore_points()
	var intro := "Halo %s! Hari ini kita belajar %s. Ketuk bola cahaya di depan kelas untuk menemukan hal penting." % [Game.nickname(), topic.get("title", "")]
	_teacher_say(intro)
	_text(intro)
	if pts.is_empty():
		_btn("Lanjut →", _advance)
		if auto:
			_auto_go(_advance)
		return
	explore_left = pts.size()
	for i in pts.size():
		var orb := Card3D.new()
		orb.position = Vector3((i - (pts.size() - 1) / 2.0) * 2.4, 1.4, 0.6)
		stage_node.add_child(orb)
		orb.setup("?", "✨", Observe.PALETTE[i % 8], 1.6, 1.0)
		var text: String = pts[i]
		orb.tapped.connect(func(): _orb(orb, text))
	_text("Temukan %d hal penting." % pts.size(), 22, UI.ACCENT, true)
	_ask_row()
	if auto:
		for orb in stage_node.get_children():
			if orb is Card3D:
				orb.press()
		_auto_go(_advance)

func _orb(orb: Card3D, text: String) -> void:
	if orb.locked:
		return
	orb.locked = true
	orb.mark(true)
	orb.set_text(text)
	orb.set_text_size(22)
	_text("✨ " + text, 24, UI.GOOD)
	_teacher_say(text)
	explore_left -= 1
	if explore_left <= 0:
		_btn("Bagus! Lanjut ke penjelasan →", _advance)

func _advance() -> void:
	var st := teach.next_stage()
	match st:
		"explain":
			_explain()
		"observe":
			_observe()
		"practice":
			_practice()
		"challenge":
			_challenge()
		"assessment":
			_assessment()
		_:
			_finish()

func _explain() -> void:
	_clear_stage()
	explain_lines = teach.explain_lines()
	explain_i = 0
	_explain_step()

func _explain_step() -> void:
	UI.clear(body)
	_set_header("2. Penjelasan · %d/%d" % [min(explain_i + 1, explain_lines.size()), max(1, explain_lines.size())])
	if explain_lines.is_empty():
		_advance()
		return
	if auto:
		explain_i = explain_lines.size()
		_auto_go(_advance)
		return
	var line: Dictionary = explain_lines[explain_i]
	_text(str(line["kind"]), 20, UI.ACCENT, true)
	_text(str(line["text"]), 27)
	_board(str(line["text"]))
	_teacher_say(str(line["text"]))
	var row := UI.hbox(8)
	body.add_child(row)
	if explain_i > 0:
		var back := UI.button("⬅ Sebelumnya", Color(0.55, 0.55, 0.65), Color.WHITE, 20, 58)
		back.pressed.connect(func():
			explain_i -= 1
			_explain_step())
		row.add_child(back)
	var nxt := UI.button("Lanjut →" if explain_i < explain_lines.size() - 1 else "Aku paham →", UI.PRIMARY, Color.WHITE, 22, 58)
	nxt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nxt.pressed.connect(func():
		explain_i += 1
		if explain_i >= explain_lines.size():
			_advance()
		else:
			_explain_step())
	row.add_child(nxt)
	var again := UI.button("🔁 Jelaskan dengan cara lain", Color(0.4, 0.45, 0.65), Color.WHITE, 20, 54)
	again.pressed.connect(func():
		var t := tutor.explain_again()
		_text("👩‍🏫 " + t, 23, UI.PRIMARY)
		_teacher_say(t)
		Game.record("ask"))
	body.add_child(again)
	_ask_row()

func _observe() -> void:
	_clear_stage()
	UI.clear(body)
	_set_header("3. Amati peraga 3D")
	var fig := teach.observe_figure()
	var cap := str(fig.get("caption", ""))
	var pk := Peraga.kind_for(topic)
	if pk != "":
		peraga = Peraga.new()
		peraga.position = Vector3(-0.2, 0, 1.3)
		stage_node.add_child(peraga)
		peraga.setup(pk)
		var say2 := "Ayo mainkan peraga di depan kelas. Ketuk tombol di bawah dan perhatikan perubahannya."
		_text(say2)
		_teacher_say(say2)
		_board(cap if cap != "" else str(topic.get("title", "")))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		body.add_child(flow)
		for c in peraga.controls():
			var cb: Callable = c[1]
			var b := UI.button(str(c[0]), Color(0.4, 0.45, 0.65), Color.WHITE, 20, 54)
			b.pressed.connect(func():
				cb.call()
				Game.record("peraga")
				_teacher_say(peraga.info.text))
			flow.add_child(b)
		if cap != "":
			_text(cap, 21, Color(0.35, 0.37, 0.45))
		Bridge.send("peraga", {"topic_id": int(topic.get("id", 0)), "kind": pk})
	else:
		var ob := Observe.new()
		ob.position = Vector3(0, 0, 0.3)
		stage_node.add_child(ob)
		ob.setup(fig)
		var say := "Perhatikan peraga di depan kelas. " + (cap if cap != "" else "Amati bagian-bagiannya satu per satu.")
		_text(say)
		_teacher_say(say)
		_board(cap)
		_text("Geser layar untuk melihat dari sudut lain.", 20, Color(0.45, 0.45, 0.55))
	_btn("Sudah kuamati →", func():
		Game.record("observe")
		Bridge.send("stage", {"topic_id": int(topic.get("id", 0)), "stage": "observe"})
		_advance())
	_ask_row()
	if auto:
		Game.record("observe")
		_auto_go(_advance)

func _practice() -> void:
	_clear_stage()
	practice_left = min(4, teach.questions.size())
	if practice_left == 0:
		_advance()
		return
	_next_practice()

func _next_practice() -> void:
	if practice_left <= 0:
		_advance()
		return
	var q := teach.next_practice()
	if q.is_empty():
		_advance()
		return
	practice_left -= 1
	_show_question(q, "practice", "4. Latihan · sisa %d soal" % practice_left)

func _challenge() -> void:
	_clear_stage()
	UI.clear(body)
	var frac := Teaching.is_fraction_topic(topic)
	var spec := teach.activity()
	if spec.is_empty() and not frac:
		queue = teach.challenge_questions(2).duplicate()
		if queue.is_empty():
			_advance()
			return
		_next_challenge_q()
		return
	_set_header("5. Tantangan interaktif")
	activity = Activity3D.new()
	activity.position = Vector3(0, 0, 0.2)
	stage_node.add_child(activity)
	activity.setup(spec, frac, Game.grade())
	var ask_l := _text(activity.ask(), 26, UI.INK, true)
	var msg := _text("", 23, UI.GOOD)
	_teacher_say(activity.ask())
	activity.message.connect(func(t, good):
		msg.text = t
		msg.add_theme_color_override("font_color", UI.GOOD if good else UI.BAD)
		ask_l.text = activity.ask()
		if good:
			teacher.celebrate()
		Bridge.speak(t, teacher.gender))
	activity.finished.connect(func(ok, tries): _challenge_done(ok, tries))
	if activity.needs_check():
		_btn("✔ Periksa", func(): activity.check(), UI.GOOD)
	var skip := _btn("Lewati tantangan", func(): _challenge_done(false, activity.tries), Color(0.6, 0.6, 0.65))
	skip.visible = false
	activity.message.connect(func(_t, _g): skip.visible = activity.tries >= 3)
	_text("Ketuk benda di depan kelas untuk menjawab.", 20, Color(0.45, 0.45, 0.55))
	_ask_row()
	if auto:
		_auto_go(activity.auto_solve)

func _challenge_done(ok: bool, tries: int) -> void:
	if not active:
		return
	Bridge.send("challenge", {"topic_id": int(topic.get("id", 0)), "success": ok, "tries": tries, "mode": activity.mode if activity else "questions"})
	if ok:
		Game.record("challenge")
		teacher.celebrate()
		main.player.avatar.play("celebrate")
	UI.clear(body)
	_set_header("5. Tantangan")
	_text("🎉 Hebat, tantangan selesai!" if ok else "Tidak apa-apa. Kita lanjut, nanti bisa dicoba lagi.", 28, UI.GOOD if ok else UI.INK, true)
	_teacher_say("Hebat! Kamu berhasil." if ok else "Tidak apa-apa, kita lanjut ya.")
	_btn("Lanjut ke asesmen →", _advance)
	if auto:
		_auto_go(_advance)

func _next_challenge_q() -> void:
	if queue.is_empty():
		Game.record("challenge")
		_advance()
		return
	var q: Dictionary = queue.pop_front()
	_show_question(q, "challenge", "5. Tantangan · soal sulit")

func _assessment() -> void:
	_clear_stage()
	queue = teach.build_assessment(min(5, teach.questions.size())).duplicate()
	if queue.is_empty():
		_finish()
		return
	UI.clear(body)
	_set_header("6. Asesmen")
	var t := "Sekarang asesmen singkat %d soal, tanpa petunjuk. Kerjakan sendiri dengan tenang, ya." % queue.size()
	_text(t)
	_teacher_say(t)
	_btn("Mulai asesmen →", _next_assessment)
	if auto:
		_auto_go(_next_assessment)

func _next_assessment() -> void:
	if queue.is_empty():
		_finish()
		return
	var q: Dictionary = queue.pop_front()
	_show_question(q, "assessment", "6. Asesmen · soal %d dari %d" % [teach.assessment_items.size() - queue.size(), teach.assessment_items.size()])

func _show_question(q: Dictionary, stage: String, title: String) -> void:
	current_q = q
	q_tries = 0
	hint_step = 0
	multi_sel = {}
	UI.clear(body)
	_set_header(title)
	_text(str(q.get("body", "")), 28, UI.INK, true)
	_board(str(q.get("body", "")))
	_teacher_say(str(q.get("body", "")))
	var type := str(q.get("type", ""))
	if type in ["mc", "tf", "multi"]:
		var grid := GridContainer.new()
		grid.columns = 2 if (q.get("options", []) as Array).size() > 2 else 2
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 10)
		body.add_child(grid)
		for o in q.get("options", []):
			var b := UI.button(str(o.get("label", "")), Color(0.93, 0.95, 1.0), UI.INK, 24, 70)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var idx := int(o.get("index", 0))
			if type == "multi":
				b.toggle_mode = true
				b.toggled.connect(func(on): multi_sel[idx] = on)
			else:
				b.pressed.connect(func(): _answer(stage, {"index": idx}))
			grid.add_child(b)
		if type == "multi":
			_btn("Kirim jawaban", func():
				var picked := []
				for k in multi_sel:
					if multi_sel[k]:
						picked.append(k)
				_answer(stage, {"indices": picked}), UI.GOOD)
	else:
		input_field = LineEdit.new()
		input_field.placeholder_text = "Ketik jawabanmu"
		input_field.custom_minimum_size = Vector2(0, 68)
		UI.style_line_edit(input_field, 28)
		input_field.virtual_keyboard_enabled = true
		body.add_child(input_field)
		input_field.text_submitted.connect(func(t): _answer(stage, {"text": t}))
		_btn("Kirim jawaban", func(): _answer(stage, {"text": input_field.text}), UI.GOOD)
	if stage != "assessment":
		var hb := UI.button("💡 Petunjuk", Color(0.98, 0.75, 0.25), UI.INK, 22, 56)
		hb.pressed.connect(func():
			var h := Teaching.hint(q, hint_step)
			hint_step += 1
			_text("💡 " + h, 23, Color(0.6, 0.4, 0.0))
			_teacher_say(h))
		body.add_child(hb)
		_ask_row()
	if auto:
		_auto_go(_answer.bind(stage, _auto_response(q)))

func _auto_go(c: Callable) -> void:
	if auto_delay <= 0.0:
		c.call_deferred()
		return
	await get_tree().create_timer(auto_delay).timeout
	if is_instance_valid(self) and c.is_valid():
		c.call()

func _auto_response(q: Dictionary) -> Dictionary:
	var ans: Dictionary = q.get("answer", {})
	match str(q.get("type", "")):
		"mc", "tf":
			return {"index": int(ans.get("index", 0))}
		"multi":
			return {"indices": ans.get("indices", [])}
	var acc: Array = ans.get("accepted", [""])
	return {"text": str(acc[0]) if not acc.is_empty() else ""}

func _answer(stage: String, response: Dictionary) -> void:
	var q := current_q
	if q.is_empty():
		return
	var ok := Teaching.grade(q, response)
	if q_tries == 0:
		Bridge.send("answer", {"question_id": int(q.get("id", 0)), "topic_id": int(topic.get("id", 0)), "response": response, "stage": stage, "correct": ok})
	match stage:
		"assessment":
			teach.answer_assessment(q, response)
			_feedback(ok, q, response, false)
			_after_feedback(_next_assessment)
		"practice", "challenge":
			if q_tries == 0:
				teach.note_practice(q, ok)
			if ok:
				Game.record("correct", {"first_try": q_tries == 0})
				_feedback(true, q, response, false)
				_after_feedback(_next_practice if stage == "practice" else _next_challenge_q)
			elif q_tries == 0:
				q_tries += 1
				_feedback(false, q, response, true)
			else:
				_feedback(false, q, response, false)
				_after_feedback(_next_practice if stage == "practice" else _next_challenge_q)

func _feedback(ok: bool, q: Dictionary, response: Dictionary, retry: bool) -> void:
	var t := ""
	if ok:
		t = ["Benar! Hebat!", "Tepat sekali!", "Bagus, jawabanmu benar!"][randi() % 3]
		if str(q.get("explanation", "")) != "" and q.get("explanation") != null:
			t += " " + str(q["explanation"])
		teacher.celebrate()
		main.player.avatar.set_expression("happy")
	elif retry:
		t = "Hampir! Coba sekali lagi. " + Teaching.hint(q, 0)
		main.player.avatar.set_expression("thinking")
	else:
		t = tutor.why_wrong(q, response)
		main.player.avatar.set_expression("neutral")
	var l := _text(("✅ " if ok else ("🤔 " if retry else "📘 ")) + t, 24, UI.GOOD if ok else (Color(0.7, 0.45, 0.0) if retry else UI.BAD), true)
	l.name = "Feedback"
	_teacher_say(t)

func _after_feedback(next: Callable) -> void:
	_btn("Lanjut →", next)
	if auto:
		_auto_go(next)

func _finish() -> void:
	_clear_stage()
	var score := teach.assessment_score()
	var mastery := teach.mastery()
	var passed := score >= Teaching.PASS_SCORE
	var lesson_id := int(teach.lesson.get("id", 0))
	result = {"topic_id": int(topic.get("id", 0)), "lesson_id": lesson_id, "score": score, "mastery": mastery, "passed": passed}
	Bridge.send("unit_result", result.duplicate())
	if passed and lesson_id > 0:
		Bridge.send("lesson_completed", {"lesson_id": lesson_id, "topic_id": int(topic.get("id", 0)), "score": score})
	var before := Game.xp()
	if passed:
		Game.record("lesson", {"lesson_id": lesson_id, "building": building, "score": score})
	Game.flush_profile()
	UI.clear(body)
	_set_header("Hasil pelajaran")
	_text("Nilai asesmen: %d" % score, 40, UI.GOOD if passed else UI.BAD, true)
	_text("Penguasaan materi: %d%%" % int(round(mastery * 100)), 26)
	var gained := Game.xp() - before
	if gained > 0:
		_text("+%d XP belajar" % gained, 26, UI.ACCENT, true)
	var msg := "Luar biasa! Kamu menuntaskan pelajaran %s." % topic.get("title", "") if passed else "Nilaimu belum mencapai 70. Yuk ulangi penjelasannya lalu coba lagi, kamu pasti bisa."
	_text(msg)
	_teacher_say(msg)
	if passed:
		teacher.celebrate()
		main.player.avatar.play("celebrate")
	_btn("Kembali ke kelas", func(): close())
	if not passed:
		_btn("🔁 Ulangi pelajaran", func():
			var t := topic
			close()
			main.start_lesson(t, building), Color(0.4, 0.45, 0.65))
	else:
		var nxt: Dictionary = main.next_topic(topic, building)
		if not nxt.is_empty():
			_btn("Pelajaran berikutnya: %s →" % nxt.get("title", ""), func():
				close()
				main.start_lesson(nxt, building), UI.GOOD)
	if auto:
		_auto_go(close)

func close() -> void:
	if not active:
		return
	active = false
	visible = false
	_clear_stage()
	teacher.busy = false
	Bridge.stop_speaking()
	_board("Ayo belajar bersama!")
	main.player.frozen = false
	if lesson_cam:
		lesson_cam.current = false
	main.player.camera.current = true
	main.player.avatar.visible = main.player.mode != "first"
	hud.set_controls(true)
	main.player.avatar.set_expression("happy")
	closed.emit(result)

func _open_ask() -> void:
	var box := hud.open_modal("🙋 Tanya %s" % teacher.display_name)
	box.add_child(UI.label("Tanya apa saja tentang %s. Jawaban diambil dari materi pelajaran." % topic.get("title", ""), 21, Color(0.4, 0.4, 0.5)))
	var row := UI.hbox(10)
	box.add_child(row)
	var field := LineEdit.new()
	field.placeholder_text = "Ketik pertanyaanmu…"
	field.custom_minimum_size = Vector2(0, 62)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UI.style_line_edit(field)
	field.virtual_keyboard_enabled = true
	row.add_child(field)
	var send := UI.button("Tanyakan", UI.PRIMARY, Color.WHITE, 22, 62)
	row.add_child(send)
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 10)
	chips.add_theme_constant_override("v_separation", 10)
	box.add_child(chips)
	var bubble := UI.panel(Color(0.93, 0.96, 1.0), 20, 18)
	bubble.visible = false
	box.add_child(bubble)
	var bv := UI.vbox(6)
	bubble.add_child(bv)
	bv.add_child(UI.label(teacher.display_name, 19, UI.PRIMARY, true))
	var answer := UI.label("", 24, UI.INK)
	bv.add_child(answer)
	var show_answer := func(t: String):
		answer.text = t
		bubble.visible = true
		_teacher_say(t)
		Game.record("ask")
	for c in ["Jelaskan lagi", "Beri contoh lain", "Apa poin pentingnya?"]:
		var b := UI.button(c, Color(0.4, 0.45, 0.65), Color.WHITE, 20, 54)
		var label: String = c
		b.pressed.connect(func():
			var t := ""
			if label == "Jelaskan lagi":
				t = tutor.explain_again()
			elif label == "Beri contoh lain":
				t = tutor.another_example(examples_seen)
				examples_seen += 1
			else:
				t = "Poin penting: " + "; ".join(teach.explore_points())
			show_answer.call(t))
		chips.add_child(b)
	var back := UI.button("Kembali ke pelajaran", Color(0.55, 0.57, 0.65), Color.WHITE, 20, 54)
	back.pressed.connect(hud.close_modal)
	box.add_child(back)
	var ask := func(text: String):
		if text.strip_edges() == "":
			return
		var r := tutor.answer(text)
		show_answer.call(str(r["text"]))
		field.release_focus()
		Bridge.send("ask", {"topic_id": int(topic.get("id", 0)), "grounded": r["grounded"]})
	send.pressed.connect(func(): ask.call(field.text))
	field.text_submitted.connect(func(t): ask.call(t))

func _pause_menu() -> void:
	hud.show_dialog(teacher.display_name, "Mau istirahat sebentar? Kemajuanmu di tahap ini akan diulang dari awal pelajaran jika keluar.", ["Lanjut belajar", "Keluar dari pelajaran"], func(i):
		if i == 1:
			Bridge.send("unit_abandon", {"topic_id": int(topic.get("id", 0)), "stage": teach.stage()})
			close()
		else:
			hud.set_controls(false)
			main.player.frozen = true)
