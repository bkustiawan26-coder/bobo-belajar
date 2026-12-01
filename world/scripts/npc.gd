class_name Npc
extends CharacterBody3D

var key := ""
var display_name := ""
var gender := "f"
var prompt := ""
var interact_range := 3.0
var avatar: Avatar
var robot: Node3D
var bubble: Label3D
var home := Vector3.ZERO
var waypoints: Array = []
var wp := 0
var wait := 0.0
var greeted := false
var busy := false
var talk_time := 0.0
var t := 0.0

func setup(k: String, teacher: Dictionary, pos: Vector3, points: Array = []) -> void:
	key = k
	display_name = str(teacher.get("name", "BOBO"))
	gender = str(teacher.get("gender", "f"))
	prompt = "Bicara dengan %s" % display_name
	home = pos
	position = pos
	waypoints = points
	add_to_group("interactable")
	add_to_group("npc")
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.7
	cs.shape = shape
	cs.position.y = 0.85
	add_child(cs)
	if k == "guide":
		_robot()
	else:
		avatar = Avatar.new()
		add_child(avatar)
		var cfg := teacher.duplicate()
		cfg["uniform"] = "casual"
		avatar.setup(cfg, true)
	bubble = P.label(self, "", Vector3(0, 2.75, 0), 40, Color(0.15, 0.15, 0.25), Color.WHITE, true, 700)
	var tag := P.label(self, display_name, Vector3(0, 2.4 if avatar else 1.9, 0), 36, Color.WHITE, Color(0.15, 0.2, 0.45), true)
	tag.name = "NameTag"

func _robot() -> void:
	robot = Node3D.new()
	add_child(robot)
	P.sphere(robot, 0.55, Vector3(0, 0.9, 0), Color(0.98, 0.78, 0.25), 20, 0.35)
	P.sphere(robot, 0.42, Vector3(0, 1.5, 0), Color(0.98, 0.85, 0.4), 20, 0.35)
	P.box(robot, Vector3(0.55, 0.28, 0.1), Vector3(0, 1.52, 0.36), Color(0.15, 0.2, 0.3))
	P.sphere(robot, 0.06, Vector3(-0.12, 1.53, 0.42), Color(0.4, 0.9, 1.0), 8).material_override = P.mat(Color(0.4, 0.9, 1.0), 0.2, 1.2)
	P.sphere(robot, 0.06, Vector3(0.12, 1.53, 0.42), Color(0.4, 0.9, 1.0), 8).material_override = P.mat(Color(0.4, 0.9, 1.0), 0.2, 1.2)
	P.cyl(robot, 0.03, 0.3, Vector3(0, 2.0, 0), Color(0.3, 0.3, 0.35))
	P.sphere(robot, 0.08, Vector3(0, 2.18, 0), Color(1, 0.3, 0.35), 8, 0.3)
	for s in [-1, 1]:
		P.sphere(robot, 0.15, Vector3(0.6 * s, 0.95, 0), Color(0.95, 0.65, 0.2), 10)

func say(text: String, seconds: float = 5.0) -> void:
	bubble.text = text
	talk_time = seconds
	if avatar:
		avatar.play("talk")

func _physics_process(delta: float) -> void:
	t += delta
	if talk_time > 0:
		talk_time -= delta
		if talk_time <= 0:
			bubble.text = ""
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var near := player != null and player.global_position.distance_to(global_position) < 5.0
	if near and not greeted and not busy:
		greeted = true
		say(_greeting(), 4.0)
	if player != null and player.global_position.distance_to(global_position) > 12.0:
		greeted = false
	var vel := Vector3.ZERO
	if near or busy or waypoints.is_empty():
		if player != null and (near or busy):
			var d := player.global_position - global_position
			d.y = 0
			if d.length() > 0.1:
				_turn(atan2(d.x, d.z))
	else:
		if wait > 0:
			wait -= delta
		else:
			var target: Vector3 = waypoints[wp]
			var d := target - global_position
			d.y = 0
			if d.length() < 0.3:
				wp = (wp + 1) % waypoints.size()
				wait = 2.5
			else:
				vel = d.normalized() * 1.1
				_turn(atan2(d.x, d.z))
	velocity.x = vel.x
	velocity.z = vel.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - 14.0 * delta
	move_and_slide()
	if avatar:
		avatar.speed = vel.length()
	if robot:
		robot.position.y = 0.15 + sin(t * 2.0) * 0.08

func _turn(target: float) -> void:
	var node: Node3D = avatar if avatar else robot
	node.rotation.y = lerp_angle(node.rotation.y, target, 0.15)

func _greeting() -> String:
	if key == "guide":
		return "Hai %s! Ketuk aku untuk misi hari ini." % Game.nickname()
	return "Halo %s! Ayo masuk, kita belajar." % Game.nickname()

func interact(_player: Node) -> void:
	var main := get_tree().get_first_node_in_group("main")
	if main:
		main.talk_to(self)

func celebrate() -> void:
	if avatar:
		avatar.set_expression("happy")
		avatar.play("celebrate")
