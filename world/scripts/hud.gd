class_name Hud
extends CanvasLayer

signal modal_closed

const NAVY := Color(0.06, 0.11, 0.24, 0.78)
const NAVY_SOLID := Color("#13234a")
const GOLD := Color("#fbbf24")

var main: Node
var player: Player
var root: Control
var hud_layer: Control
var joystick: Joystick
var btn_jump: Button
var btn_interact: Button
var btn_camera: Button
var btn_run: Button
var prompt: Label
var prompt_box: PanelContainer
var top: Control
var top_right: HBoxContainer
var xp_label: Label
var lv_label: Label
var xp_bar: ProgressBar
var mission_label: Label
var area_label: Label
var area_box: PanelContainer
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
var toast_queue: Array = []
var toast_busy := false
var menu: Control
var blockers: Array = []
var immersive := false
var show_btn: Button
var look_touch := -1
var look_last := Vector2.ZERO
var pinch: Dictionary = {}
var margin := Vector2(18, 14)

func build(m: Node, p: Player) -> void:
	main = m
	player = p
	layer = 5
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_safe_area()
	hud_layer = Control.new()
	hud_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hud_layer)
	joystick = Joystick.new()
	joystick.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	joystick.anchor_right = 0.45
	joystick.offset_right = 0
	joystick.radius = 92.0
	joystick.knob = 40.0
	root.add_child(joystick)
	joystick.moved.connect(func(v): player.move_input = v)
	_controls()
	_profile_chip()
	_top_buttons()
	_area_banner()
	fps_label = UI.label("", 18, Color.WHITE)
	fps_label.position = Vector2(margin.x, 150)
	fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(fps_label)
	toasts = UI.vbox(8)
	toasts.anchor_left = 1
	toasts.anchor_right = 1
	toasts.offset_left = -440 - margin.x
	toasts.offset_right = -margin.x
	toasts.offset_top = margin.y + 92
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(toasts)
	_dialog()
	_modal()
	show_btn = _icon_button("eye", "Tampilkan", NAVY)
	show_btn.anchor_left = 1
	show_btn.anchor_right = 1
	show_btn.offset_left = -90 - margin.x
	show_btn.offset_right = -margin.x
	show_btn.offset_top = margin.y
	show_btn.offset_bottom = margin.y + 78
	show_btn.visible = false
	show_btn.pressed.connect(func(): set_immersive(false))
	root.add_child(show_btn)
	blockers = [btn_jump, btn_interact, btn_camera, btn_run, top, top_right, dialog, modal, show_btn, menu]
	root.move_child(menu, root.get_child_count() - 1)
	root.move_child(toasts, root.get_child_count() - 1)
	Game.rewards_earned.connect(_on_rewards)
	refresh_xp()

func _safe_area() -> void:
	var safe := DisplayServer.get_display_safe_area()
	var screen := DisplayServer.screen_get_size()
	var vp := root.get_viewport_rect().size if root.is_inside_tree() else Vector2(1280, 720)
	if screen.x > 0 and safe.size.x > 0 and safe.size.x < screen.x:
		var k := vp.x / float(screen.x)
		margin.x = max(margin.x, float(safe.position.x) * k + 8.0)

func _circle_style(bg: Color, border: Color = Color(1, 1, 1, 0.35), bw: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(999)
	s.border_color = border
	s.set_border_width_all(bw)
	s.shadow_color = Color(0, 0, 0, 0.25)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 3)
	return s

func _round_control(kind: String, diameter: int, bg: Color, icon_color: Color = Color.WHITE) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(diameter, diameter)
	b.size = Vector2(diameter, diameter)
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, _circle_style(bg))
	b.add_theme_stylebox_override("pressed", _circle_style(bg.lightened(0.2), Color(1, 1, 1, 0.8), 3))
	var ic := Icon.new(kind, icon_color)
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad := diameter * 0.26
	ic.offset_left = pad
	ic.offset_top = pad
	ic.offset_right = -pad
	ic.offset_bottom = -pad
	b.add_child(ic)
	return b

func _controls() -> void:
	var right := Control.new()
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.anchor_left = 1
	right.anchor_top = 1
	right.anchor_right = 1
	right.anchor_bottom = 1
	right.offset_left = -330 - margin.x
	right.offset_top = -300
	right.offset_right = -margin.x
	right.offset_bottom = -margin.y
	root.add_child(right)
	btn_interact = _round_control("hand", 108, Color(0.98, 0.72, 0.15, 0.92), NAVY_SOLID)
	btn_interact.position = Vector2(110, 160)
	btn_interact.pressed.connect(_on_interact)
	right.add_child(btn_interact)
	btn_jump = _round_control("jump", 84, NAVY)
	btn_jump.position = Vector2(236, 196)
	btn_jump.pressed.connect(func(): player.jump())
	right.add_child(btn_jump)
	btn_camera = _round_control("eye", 62, NAVY)
	btn_camera.position = Vector2(258, 110)
	btn_camera.pressed.connect(_on_camera)
	right.add_child(btn_camera)
	btn_run = _round_control("run", 62, NAVY)
	btn_run.position = Vector2(40, 116)
	btn_run.toggle_mode = true
	btn_run.toggled.connect(_on_run)
	right.add_child(btn_run)
	prompt_box = PanelContainer.new()
	prompt_box.add_theme_stylebox_override("panel", UI.box(Color(0.06, 0.11, 0.24, 0.86), 22, Color(1, 1, 1, 0.25), 1, 12))
	prompt_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_box.anchor_left = 1
	prompt_box.anchor_right = 1
	prompt_box.anchor_top = 1
	prompt_box.anchor_bottom = 1
	prompt_box.offset_left = -560 - margin.x
	prompt_box.offset_right = -230 - margin.x
	prompt_box.offset_top = -196
	prompt_box.offset_bottom = -150
	prompt_box.visible = false
	root.add_child(prompt_box)
	prompt = UI.label("", 21, Color.WHITE, true)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	prompt.autowrap_mode = TextServer.AUTOWRAP_OFF
	prompt.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	prompt_box.add_child(prompt)

func _on_run(on: bool) -> void:
	player.run_toggle = on
	btn_run.add_theme_stylebox_override("normal", _circle_style(Color(0.13, 0.55, 0.32, 0.92) if on else NAVY))

func _profile_chip() -> void:
	var chip := PanelContainer.new()
	chip.add_theme_stylebox_override("panel", UI.box(NAVY, 26, Color(1, 1, 1, 0.18), 1, 12))
	chip.position = margin
	chip.custom_minimum_size = Vector2(330, 0)
	hud_layer.add_child(chip)
	top = chip
	var v := UI.vbox(6)
	chip.add_child(v)
	var row := UI.hbox(10)
	v.add_child(row)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", _circle_style(Color("#3b82f6"), GOLD, 3))
	badge.custom_minimum_size = Vector2(48, 48)
	var initial := UI.label(Game.nickname().substr(0, 1).to_upper(), 24, Color.WHITE, true)
	initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(initial)
	row.add_child(badge)
	var names := UI.vbox(4)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(names)
	xp_label = UI.label(Game.nickname(), 21, Color.WHITE, true)
	xp_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	names.add_child(xp_label)
	xp_bar = UI.progress(0.0, GOLD, 10)
	names.add_child(xp_bar)
	var lv := PanelContainer.new()
	lv.add_theme_stylebox_override("panel", UI.box(GOLD, 14, Color(0, 0, 0, 0), 0, 8))
	lv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lv_label = UI.label("Lv 1", 18, NAVY_SOLID, true)
	lv_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	lv.add_child(lv_label)
	row.add_child(lv)
	var mrow := UI.hbox(8)
	v.add_child(mrow)
	var mi := Icon.new("target", GOLD)
	mi.custom_minimum_size = Vector2(22, 22)
	mrow.add_child(mi)
	mission_label = UI.label("", 17, Color(0.86, 0.9, 1.0))
	mission_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	mission_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	mission_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mission_label.custom_minimum_size = Vector2(260, 0)
	mrow.add_child(mission_label)

func _icon_button(kind: String, text: String, bg: Color) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(74, 78)
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, empty)
	var v := UI.vbox(2)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(v)
	var circle := PanelContainer.new()
	circle.add_theme_stylebox_override("panel", _circle_style(bg))
	circle.custom_minimum_size = Vector2(52, 52)
	circle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(circle)
	var ic := Icon.new(kind, Color.WHITE)
	ic.custom_minimum_size = Vector2(26, 26)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	circle.add_child(ic)
	var l := UI.label(text, 15, Color.WHITE, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.18))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	return b

func _top_buttons() -> void:
	top_right = UI.hbox(4)
	top_right.anchor_left = 1
	top_right.anchor_right = 1
	top_right.offset_left = -330 - margin.x
	top_right.offset_right = -margin.x
	top_right.offset_top = margin.y
	top_right.offset_bottom = margin.y + 80
	top_right.alignment = BoxContainer.ALIGNMENT_END
	hud_layer.add_child(top_right)
	for spec in [["target", "Misi", "missions"], ["map", "Peta", "map"], ["shirt", "Avatar", "avatar"], ["menu", "Menu", "menu"]]:
		var b := _icon_button(spec[0], spec[1], NAVY)
		var key: String = spec[2]
		b.pressed.connect(func(): _on_top(key))
		top_right.add_child(b)
	_menu()

func _menu() -> void:
	menu = Control.new()
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.visible = false
	root.add_child(menu)
	var catcher := ColorRect.new()
	catcher.color = Color(0, 0, 0, 0.25)
	catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	catcher.gui_input.connect(func(e):
		if (e is InputEventMouseButton and not e.pressed) or (e is InputEventScreenTouch and not e.pressed):
			close_menu())
	menu.add_child(catcher)
	var card := UI.panel(Color(1, 1, 1, 0.98), 22, 12)
	card.anchor_left = 1
	card.anchor_right = 1
	card.offset_left = -330 - margin.x
	card.offset_right = -margin.x
	card.offset_top = margin.y + 84
	menu.add_child(card)
	var v := UI.vbox(4)
	card.add_child(v)
	for spec in [["book", "Paspor Belajar", "passport"], ["medal", "Lencana", "badges"], ["home", "Pojok Saya", "room"], ["game", "Mini-game", "games"], ["story", "Pojok Cerita", "stories"], ["speed", "Uji performa", "benchmark"], ["gear", "Pengaturan", "settings"], ["hide", "Sembunyikan tombol", "immersive"], ["replay", "Ulangi tutorial", "tutorial"], ["exit", "Keluar", "exit"]]:
		var row := Button.new()
		row.focus_mode = Control.FOCUS_NONE
		row.custom_minimum_size = Vector2(0, 54)
		var bg := Color(0.95, 0.96, 0.99) if spec[2] != "exit" else Color(0.99, 0.92, 0.92)
		row.add_theme_stylebox_override("normal", UI.box(bg, 14, Color(0, 0, 0, 0), 0, 10))
		row.add_theme_stylebox_override("hover", UI.box(bg.darkened(0.04), 14, Color(0, 0, 0, 0), 0, 10))
		row.add_theme_stylebox_override("pressed", UI.box(bg.darkened(0.1), 14, Color(0, 0, 0, 0), 0, 10))
		var h := UI.hbox(12)
		h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		h.offset_left = 14
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(h)
		var ic := Icon.new(spec[0], NAVY_SOLID if spec[2] != "exit" else UI.BAD)
		ic.custom_minimum_size = Vector2(28, 28)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
		var l := UI.label(spec[1], 20, UI.INK if spec[2] != "exit" else UI.BAD, true)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(l)
		var key: String = spec[2]
		row.pressed.connect(func():
			close_menu()
			_on_top(key))
		v.add_child(row)

func open_menu() -> void:
	menu.visible = true
	_set_controls(false)

func close_menu() -> void:
	if not menu.visible:
		return
	menu.visible = false
	_set_controls(not overlay_open() and not main.lesson_active())

func _area_banner() -> void:
	area_box = PanelContainer.new()
	area_box.add_theme_stylebox_override("panel", UI.box(NAVY, 22, GOLD, 2, 14))
	area_box.anchor_left = 0.5
	area_box.anchor_right = 0.5
	area_box.offset_left = -220
	area_box.offset_right = 220
	area_box.offset_top = 104
	area_box.offset_bottom = 152
	area_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area_box.modulate.a = 0.0
	root.add_child(area_box)
	area_label = UI.label("", 24, Color.WHITE, true)
	area_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	area_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	area_box.add_child(area_label)

func _dialog() -> void:
	dialog = UI.panel(Color(1, 1, 1, 0.97), 26, 20)
	dialog.anchor_left = 0.1
	dialog.anchor_right = 0.9
	dialog.anchor_top = 1
	dialog.anchor_bottom = 1
	dialog.offset_top = -300
	dialog.offset_bottom = -margin.y
	dialog.visible = false
	root.add_child(dialog)
	var v := UI.vbox(10)
	dialog.add_child(v)
	var head := UI.hbox(10)
	v.add_child(head)
	var name_box := PanelContainer.new()
	name_box.add_theme_stylebox_override("panel", UI.box(NAVY_SOLID, 14, Color(0, 0, 0, 0), 0, 10))
	head.add_child(name_box)
	dialog_name = UI.label("", 21, GOLD, true)
	dialog_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_box.add_child(dialog_name)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 110)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	dialog_text = UI.label("", 24, UI.INK)
	dialog_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(dialog_text)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 10)
	v.add_child(flow)
	dialog_choices = flow

func _modal() -> void:
	modal = Control.new()
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.visible = false
	root.add_child(modal)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.06, 0.14, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(_on_dim_input)
	modal.add_child(dim)
	var card := UI.panel(Color(1, 1, 1, 0.98), 28, 0)
	card.anchor_left = 0.08
	card.anchor_right = 0.92
	card.anchor_top = 0.06
	card.anchor_bottom = 0.94
	modal.add_child(card)
	var outer := UI.vbox(0)
	card.add_child(outer)
	var header := PanelContainer.new()
	var hs := UI.box(NAVY_SOLID, 28, Color(0, 0, 0, 0), 0, 18)
	hs.corner_radius_bottom_left = 0
	hs.corner_radius_bottom_right = 0
	header.add_theme_stylebox_override("panel", hs)
	outer.add_child(header)
	var head := UI.hbox(10)
	header.add_child(head)
	modal_title = UI.label("", 26, Color.WHITE, true)
	modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(modal_title)
	var close := _round_control("close", 48, Color(1, 1, 1, 0.15))
	close.pressed.connect(close_modal)
	head.add_child(close)
	var pad := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 20)
	pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(pad)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pad.add_child(scroll)
	modal_body = UI.vbox(12)
	modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(modal_body)

func _on_dim_input(event: InputEvent) -> void:
	var tap := false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		tap = true
	elif event is InputEventScreenTouch and not event.pressed:
		tap = true
	if tap:
		close_modal()

func open_modal(title: String) -> VBoxContainer:
	modal_title.text = title
	UI.clear(modal_body)
	modal.visible = true
	player.frozen = true
	_set_controls(false)
	_overlay_changed()
	return modal_body

func close_modal() -> void:
	if not modal.visible:
		return
	modal.visible = false
	Bridge.stop_speaking()
	player.frozen = dialog.visible or main.lesson_active()
	_set_controls(not dialog.visible and not main.lesson_active())
	_overlay_changed()
	modal_closed.emit()

func overlay_open() -> bool:
	return modal.visible or dialog.visible

func _overlay_changed() -> void:
	if main and main.lesson_ui:
		main.lesson_ui.set_covered(overlay_open())

func back() -> bool:
	if menu.visible:
		close_menu()
		return true
	if modal.visible:
		close_modal()
		return true
	if dialog.visible:
		hide_dialog()
		return true
	return false

func show_dialog(speaker: String, text: String, choices: Array = ["Lanjut"], cb: Callable = Callable()) -> void:
	dialog_name.text = speaker
	dialog_text.text = text
	dialog_cb = cb
	UI.clear(dialog_choices)
	for i in choices.size():
		var b := UI.button(str(choices[i]), UI.PRIMARY if i == 0 else Color(0.36, 0.42, 0.58), Color.WHITE, 21, 56)
		b.custom_minimum_size.x = maxf(190.0, b.custom_minimum_size.x)
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		var idx := i
		b.pressed.connect(func(): _choose(idx))
		dialog_choices.add_child(b)
	dialog.visible = true
	player.frozen = true
	_set_controls(false)
	_overlay_changed()

func _choose(i: int) -> void:
	var cb := dialog_cb
	hide_dialog()
	if cb.is_valid():
		cb.call(i)

func hide_dialog() -> void:
	dialog.visible = false
	Bridge.stop_speaking()
	player.frozen = modal.visible or main.lesson_active()
	_set_controls(not main.lesson_active() and not modal.visible)
	_overlay_changed()

func _set_controls(on: bool) -> void:
	for c in [btn_jump, btn_interact, btn_camera, btn_run]:
		c.visible = on
	joystick.visible = on
	if not on:
		prompt_box.visible = false
		player.move_input = Vector2.ZERO
		joystick.touch = -1

func set_controls(on: bool) -> void:
	_set_controls(on)

func set_immersive(on: bool) -> void:
	immersive = on
	hud_layer.visible = not on
	show_btn.visible = on

func toast(text: String, color: Color = UI.GOOD) -> void:
	toast_queue.append([text, color])
	if not toast_busy:
		_next_toast()

func _next_toast() -> void:
	if toast_queue.is_empty():
		toast_busy = false
		return
	toast_busy = true
	var item: Array = toast_queue.pop_front()
	var color: Color = item[1]
	var p := UI.panel(Color(color.r, color.g, color.b, 0.95), 18, 12)
	var l := UI.label(str(item[0]), 20, Color.WHITE, true)
	p.add_child(l)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toasts.add_child(p)
	p.modulate.a = 0.0
	p.position.x = 40.0
	var tw := create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.25)
	tw.parallel().tween_property(p, "position:x", 0.0, 0.25)
	tw.tween_interval(2.4 if toast_queue.is_empty() else 1.8)
	tw.tween_property(p, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func():
		p.queue_free()
		_next_toast())

func show_area(text: String) -> void:
	area_label.text = text
	area_box.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.5)
	tw.tween_property(area_box, "modulate:a", 0.0, 0.8)

func refresh_xp() -> void:
	var xp := Game.xp()
	var lv := Game.level()
	var lo := Quests.xp_for_level(lv)
	var hi := Quests.xp_for_level(lv + 1)
	xp_label.text = "%s · %d XP" % [Game.nickname(), xp]
	lv_label.text = "Lv %d" % lv
	xp_bar.value = float(xp - lo) / float(max(1, hi - lo))
	var d: Dictionary = Game.profile.get("daily", {})
	var shown := "Semua misi hari ini selesai!"
	for mm in d.get("missions", []):
		if not d.get("done", []).has(mm["key"]):
			shown = "%s (%d/%d)" % [mm["title"], int(d.get("progress", {}).get(mm["key"], 0)), int(mm["target"])]
			break
	mission_label.text = shown

func _on_rewards(rewards: Array) -> void:
	for r in rewards:
		match r["kind"]:
			"quest":
				toast("Misi selesai: %s (+%d XP)" % [r["title"], r["xp"]])
			"badge":
				toast("%s Lencana baru: %s" % [r["icon"], r["title"]], Color("#b45309"))
			"item":
				toast("Kamu mendapat %s" % r["title"], Color("#b45309"))
	refresh_xp()

func _on_interact() -> void:
	if not player.interact():
		toast("Dekati pintu, guru, atau benda yang bercahaya.", Color(0.25, 0.3, 0.45))

func _on_camera() -> void:
	var m := player.toggle_camera()
	toast("Kamera orang pertama" if m == "first" else "Kamera orang ketiga", Color(0.25, 0.3, 0.45))

func _on_top(key: String) -> void:
	match key:
		"menu":
			open_menu()
		"exit":
			main.ask_exit()
		"immersive":
			set_immersive(true)
		"tutorial":
			main.start_tutorial(true)
		_:
			main.open_panel(key)

func _process(_delta: float) -> void:
	if player == null:
		return
	var n := player.nearest
	var show = n != null and not dialog.visible and not modal.visible and not main.lesson_active() and btn_interact.visible
	prompt_box.visible = show
	btn_interact.pivot_offset = btn_interact.size / 2.0
	if show:
		prompt.text = str(n.get("prompt"))
		btn_interact.modulate = Color(1, 1, 1, 1)
		btn_interact.scale = Vector2.ONE * (1.0 + 0.04 * sin(Time.get_ticks_msec() / 160.0))
	else:
		btn_interact.modulate = Color(1, 1, 1, 0.55)
		btn_interact.scale = Vector2.ONE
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
