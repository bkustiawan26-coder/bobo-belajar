class_name Hud
extends CanvasLayer

signal exit_requested

var main: Node
var player: Player
var root: Control
var joystick: Joystick
var btn_jump: Button
var btn_interact: Button
var btn_camera: Button
var btn_run: Button
var prompt: Label
var top: HBoxContainer
var xp_label: Label
var xp_bar: ProgressBar
var area_label: Label
var fps_label: Label
var dialog: PanelContainer
var dialog_name: Label
var dialog_text: Label
var dialog_choices: Container
var dialog_cb: Callable
var modal: Control
var modal_body: VBoxContainer
var modal_title: Label
var toasts: VBoxContainer
var blockers: Array = []
var look_touch := -1
var look_last := Vector2.ZERO
var pinch: Dictionary = {}

func build(m: Node, p: Player) -> void:
	main = m
	player = p
	layer = 5
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	joystick = Joystick.new()
	joystick.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	joystick.anchor_right = 0.45
	root.add_child(joystick)
	joystick.moved.connect(func(v): player.move_input = v)
	var right := Control.new()
	right.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.position = Vector2(-380, -380)
	right.size = Vector2(380, 380)
	right.anchor_left = 1
	right.anchor_top = 1
	right.offset_left = -380
	right.offset_top = -380
	right.offset_right = 0
	right.offset_bottom = 0
	root.add_child(right)
	btn_jump = UI.round_button("⤒", UI.PRIMARY, 124, 54)
	btn_jump.position = Vector2(230, 220)
	btn_jump.pressed.connect(func(): player.jump())
	right.add_child(btn_jump)
	btn_interact = UI.round_button("✋", UI.ACCENT, 124, 50)
	btn_interact.position = Vector2(80, 230)
	btn_interact.pressed.connect(_on_interact)
	right.add_child(btn_interact)
	btn_camera = UI.round_button("👁", Color(0.35, 0.35, 0.5), 92, 36)
	btn_camera.position = Vector2(262, 100)
	btn_camera.pressed.connect(_on_camera)
	right.add_child(btn_camera)
	btn_run = UI.round_button("🏃", Color(0.3, 0.6, 0.4), 92, 36)
	btn_run.position = Vector2(140, 110)
	btn_run.toggle_mode = true
	btn_run.toggled.connect(func(on): player.run_toggle = on)
	right.add_child(btn_run)
	prompt = UI.label("", 26, Color.WHITE, true)
	prompt.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.2))
	prompt.add_theme_constant_override("outline_size", 8)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.anchor_left = 0.3
	prompt.anchor_right = 0.7
	prompt.offset_top = -210
	prompt.offset_bottom = -160
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(prompt)
	_top_bar()
	area_label = UI.label("", 30, Color.WHITE, true)
	area_label.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.2))
	area_label.add_theme_constant_override("outline_size", 10)
	area_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	area_label.anchor_left = 0.25
	area_label.anchor_right = 0.75
	area_label.offset_top = 96
	area_label.offset_bottom = 140
	area_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(area_label)
	fps_label = UI.label("", 20, Color.WHITE)
	fps_label.position = Vector2(14, 92)
	fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fps_label)
	toasts = UI.vbox(8)
	toasts.anchor_left = 0.3
	toasts.anchor_right = 0.7
	toasts.offset_top = 150
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(toasts)
	_dialog()
	_modal()
	blockers = [btn_jump, btn_interact, btn_camera, btn_run, top, dialog, modal]
	Game.rewards_earned.connect(_on_rewards)
	refresh_xp()

func _top_bar() -> void:
	var bar := UI.panel(Color(1, 1, 1, 0.88), 24, 10)
	bar.anchor_left = 0
	bar.anchor_right = 1
	bar.offset_left = 12
	bar.offset_right = -12
	bar.offset_top = 10
	bar.offset_bottom = 84
	root.add_child(bar)
	top = UI.hbox(10)
	bar.add_child(top)
	var who := UI.vbox(2)
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	xp_label = UI.label("", 22, UI.INK, true)
	who.add_child(xp_label)
	xp_bar = UI.progress(0.0, UI.ACCENT, 14)
	who.add_child(xp_bar)
	top.add_child(who)
	for spec in [["🎯 Misi", "missions"], ["🗺 Peta", "map"], ["📘 Paspor", "passport"], ["👕 Avatar", "avatar"], ["⚙", "settings"], ["🚪 Keluar", "exit"]]:
		var b := UI.button(spec[0], UI.PRIMARY if spec[1] != "exit" else UI.BAD, Color.WHITE, 20, 56)
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		b.custom_minimum_size.x = 128 if spec[1] != "settings" else 64
		var key: String = spec[1]
		b.pressed.connect(func(): _on_top(key))
		top.add_child(b)

func _dialog() -> void:
	dialog = UI.panel(Color(1, 1, 1, 0.97), 28, 22)
	dialog.anchor_left = 0.08
	dialog.anchor_right = 0.92
	dialog.anchor_top = 1
	dialog.anchor_bottom = 1
	dialog.offset_top = -330
	dialog.offset_bottom = -16
	dialog.visible = false
	root.add_child(dialog)
	var v := UI.vbox(10)
	dialog.add_child(v)
	dialog_name = UI.label("", 26, UI.PRIMARY, true)
	v.add_child(dialog_name)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 120)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	dialog_text = UI.label("", 27, UI.INK)
	dialog_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(dialog_text)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 10)
	v.add_child(flow)
	dialog_choices = flow

func _modal() -> void:
	modal = Control.new()
	modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.visible = false
	root.add_child(modal)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.08, 0.15, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.add_child(dim)
	var card := UI.panel(Color(1, 1, 1, 0.98), 30, 24)
	card.anchor_left = 0.06
	card.anchor_right = 0.94
	card.anchor_top = 0.05
	card.anchor_bottom = 0.95
	modal.add_child(card)
	var v := UI.vbox(12)
	card.add_child(v)
	var head := UI.hbox(10)
	v.add_child(head)
	modal_title = UI.label("", 32, UI.INK, true)
	modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(modal_title)
	var close := UI.button("✕ Tutup", Color(0.45, 0.45, 0.55), Color.WHITE, 22, 56)
	close.pressed.connect(close_modal)
	head.add_child(close)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	modal_body = UI.vbox(12)
	modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(modal_body)

func open_modal(title: String) -> VBoxContainer:
	modal_title.text = title
	UI.clear(modal_body)
	modal.visible = true
	player.frozen = true
	return modal_body

func close_modal() -> void:
	modal.visible = false
	player.frozen = dialog.visible or main.lesson_active()

func show_dialog(speaker: String, text: String, choices: Array = ["Lanjut"], cb: Callable = Callable()) -> void:
	dialog_name.text = speaker
	dialog_text.text = text
	dialog_cb = cb
	UI.clear(dialog_choices)
	for i in choices.size():
		var c = choices[i]
		var b := UI.button(str(c), UI.PRIMARY if i == 0 else Color(0.4, 0.45, 0.6), Color.WHITE, 24, 60)
		b.custom_minimum_size.x = 200
		var idx := i
		b.pressed.connect(func(): _choose(idx))
		dialog_choices.add_child(b)
	dialog.visible = true
	player.frozen = true
	_set_controls(false)

func _choose(i: int) -> void:
	var cb := dialog_cb
	hide_dialog()
	if cb.is_valid():
		cb.call(i)

func hide_dialog() -> void:
	dialog.visible = false
	Bridge.stop_speaking()
	player.frozen = modal.visible or main.lesson_active()
	_set_controls(not main.lesson_active())

func _set_controls(on: bool) -> void:
	for c in [btn_jump, btn_interact, btn_camera, btn_run]:
		c.visible = on
	joystick.visible = on
	if not on:
		player.move_input = Vector2.ZERO
		joystick.touch = -1

func set_controls(on: bool) -> void:
	_set_controls(on)

func toast(text: String, color: Color = UI.GOOD) -> void:
	var p := UI.panel(color, 20, 14)
	var l := UI.label(text, 24, Color.WHITE, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toasts.add_child(p)
	var tw := create_tween()
	tw.tween_interval(3.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.6)
	tw.tween_callback(p.queue_free)

func show_area(text: String) -> void:
	area_label.text = text
	area_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.5)
	tw.tween_property(area_label, "modulate:a", 0.0, 0.8)

func refresh_xp() -> void:
	var xp := Game.xp()
	var lv := Game.level()
	var lo := Quests.xp_for_level(lv)
	var hi := Quests.xp_for_level(lv + 1)
	xp_label.text = "%s · Level %d · %d XP" % [Game.nickname(), lv, xp]
	xp_bar.value = float(xp - lo) / float(max(1, hi - lo))

func _on_rewards(rewards: Array) -> void:
	for r in rewards:
		match r["kind"]:
			"quest":
				toast("🎯 Misi selesai: %s (+%d XP)" % [r["title"], r["xp"]])
			"badge":
				toast("%s Lencana baru: %s" % [r["icon"], r["title"]], UI.ACCENT)
			"item":
				toast("🏆 Kamu mendapat %s" % r["title"], UI.ACCENT)
	refresh_xp()

func _on_interact() -> void:
	if not player.interact():
		toast("Dekati pintu, guru, atau benda yang bercahaya.", Color(0.4, 0.45, 0.6))

func _on_camera() -> void:
	var m := player.toggle_camera()
	toast("Kamera orang pertama" if m == "first" else "Kamera orang ketiga", Color(0.35, 0.35, 0.5))

func _on_top(key: String) -> void:
	match key:
		"exit":
			main.ask_exit()
		_:
			main.open_panel(key)

func _process(_delta: float) -> void:
	if player == null:
		return
	var n := player.nearest
	if n != null and not dialog.visible and not modal.visible and not main.lesson_active():
		prompt.text = str(n.get("prompt"))
		btn_interact.modulate = Color(1, 1, 1, 1)
	else:
		prompt.text = ""
		btn_interact.modulate = Color(1, 1, 1, 0.55)
	fps_label.visible = bool(Game.settings.get("show_fps", false))
	if fps_label.visible:
		fps_label.text = "%d FPS · %s" % [Engine.get_frames_per_second(), Game.quality]

func _blocked(pos: Vector2) -> bool:
	for c in blockers:
		if c is Control and c.is_visible_in_tree() and c.get_global_rect().has_point(pos):
			return true
	if main.lesson_active() and main.lesson_ui and main.lesson_ui.blocks(pos):
		return true
	return false

func _unhandled_input(event: InputEvent) -> void:
	if player == null:
		return
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		if event is InputEventScreenTouch and event.pressed and _blocked(event.position):
			return
		if joystick.visible and joystick.handle(event):
			get_viewport().set_input_as_handled()
			return
		_look(event)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		player.look(event.relative)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			player.set_zoom(player.zoom - 0.4)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			player.set_zoom(player.zoom + 0.4)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				player.jump()
			KEY_E:
				_on_interact()
			KEY_C:
				_on_camera()

func _look(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			pinch[event.index] = event.position
			if look_touch == -1:
				look_touch = event.index
				look_last = event.position
		else:
			pinch.erase(event.index)
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag:
		if pinch.size() == 2 and pinch.has(event.index):
			var keys := pinch.keys()
			var before: float = (pinch[keys[0]] as Vector2).distance_to(pinch[keys[1]])
			pinch[event.index] = event.position
			var after: float = (pinch[keys[0]] as Vector2).distance_to(pinch[keys[1]])
			player.set_zoom(player.zoom - (after - before) * 0.01)
			return
		if event.index == look_touch:
			player.look(event.position - look_last)
			look_last = event.position
