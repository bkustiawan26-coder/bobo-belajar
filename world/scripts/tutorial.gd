class_name Tutorial
extends Control

signal finished

var main: Node
var hud: Hud
var player: Player
var step := -1
var bubble: PanelContainer
var text_label: Label
var hand: Icon
var hand_tween: Tween
var start_pos := Vector3.ZERO
var start_yaw := 0.0
var jumped := false
var steps := [
	{"key": "move", "text": "Geser lingkaran di kiri bawah untuk berjalan. Coba jalan sedikit!"},
	{"key": "look", "text": "Sekarang geser layar bagian kanan untuk melihat sekeliling."},
	{"key": "jump", "text": "Ketuk tombol panah ke atas untuk melompat."},
	{"key": "menu", "text": "Tombol di kanan atas: Misi, Peta, Avatar, dan Menu untuk Paspor, Pojok Saya, Mini-game, dan Pengaturan."},
	{"key": "go", "text": "Hebat! Masuk ke gedung mana saja lewat pintunya, lalu bicara dengan guru untuk mulai belajar."},
]

func build(m: Node, h: Hud) -> void:
	main = m
	hud = h
	player = m.player
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	bubble = UI.panel(Color(1, 1, 1, 0.97), 24, 18)
	bubble.anchor_left = 0.3
	bubble.anchor_right = 0.7
	bubble.offset_top = 120
	add_child(bubble)
	var v := UI.vbox(10)
	bubble.add_child(v)
	var head := UI.hbox(10)
	v.add_child(head)
	var name_box := PanelContainer.new()
	name_box.add_theme_stylebox_override("panel", UI.box(Hud.NAVY_SOLID, 12, Color(0, 0, 0, 0), 0, 8))
	head.add_child(name_box)
	var nm := UI.label("BOBO · Tutorial", 18, Hud.GOLD, true)
	nm.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_box.add_child(nm)
	text_label = UI.label("", 23, UI.INK)
	v.add_child(text_label)
	var row := UI.hbox(10)
	row.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(row)
	var skip := UI.button("Lewati tutorial", Color(0.55, 0.57, 0.65), Color.WHITE, 19, 50)
	skip.pressed.connect(finish)
	row.add_child(skip)
	var next := UI.button("Lanjut →", UI.PRIMARY, Color.WHITE, 19, 50)
	next.pressed.connect(advance)
	row.add_child(next)
	hand = Icon.new("hand", Hud.GOLD)
	hand.custom_minimum_size = Vector2(76, 76)
	hand.size = Vector2(76, 76)
	hand.thickness = 4.0
	add_child(hand)

func start() -> void:
	visible = true
	step = -1
	advance()

func active() -> bool:
	return visible

func advance() -> void:
	step += 1
	if step >= steps.size():
		finish()
		return
	var st: Dictionary = steps[step]
	text_label.text = st["text"]
	Bridge.speak(st["text"], "m")
	start_pos = player.global_position
	start_yaw = player.yaw.rotation.y
	jumped = false
	_point(st["key"])

func _point(key: String) -> void:
	if hand_tween:
		hand_tween.kill()
	hand.visible = true
	var vs := get_viewport_rect().size
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	match key:
		"move":
			var j := hud.joystick.get_global_rect()
			a = Vector2(j.position.x + 120, vs.y - 170)
			b = a + Vector2(60, -50)
		"look":
			a = Vector2(vs.x * 0.62, vs.y * 0.5)
			b = Vector2(vs.x * 0.8, vs.y * 0.5)
		"jump":
			var r := hud.btn_jump.get_global_rect()
			a = r.get_center() + Vector2(10, 30)
			b = r.get_center() + Vector2(0, 10)
		"menu":
			var t := hud.top_right.get_global_rect()
			a = Vector2(t.end.x - 40, t.end.y + 40)
			b = Vector2(t.position.x + 30, t.end.y + 40)
		_:
			hand.visible = false
			return
	hand.position = a
	hand_tween = create_tween().set_loops()
	hand_tween.tween_property(hand, "position", b, 0.8).set_trans(Tween.TRANS_SINE)
	hand_tween.tween_property(hand, "position", a, 0.5).set_trans(Tween.TRANS_SINE)

func _process(_delta: float) -> void:
	if not visible or step < 0 or step >= steps.size():
		return
	match steps[step]["key"]:
		"move":
			if player.global_position.distance_to(start_pos) > 2.0:
				advance()
		"look":
			if absf(wrapf(player.yaw.rotation.y - start_yaw, -PI, PI)) > 0.6:
				advance()
		"jump":
			if not player.is_on_floor():
				jumped = true
			elif jumped:
				advance()

func finish() -> void:
	if hand_tween:
		hand_tween.kill()
	visible = false
	step = -1
	Bridge.stop_speaking()
	Game.set_setting("tutorial_done", true)
	Game.record("tutorial")
	finished.emit()
