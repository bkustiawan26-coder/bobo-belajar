class_name Player
extends CharacterBody3D

const WALK := 3.0
const RUN := 6.0
const JUMP := 5.2
const GRAVITY := 14.0

var avatar: Avatar
var yaw: Node3D
var pitch: Node3D
var arm: SpringArm3D
var camera: Camera3D
var mode := "third"
var zoom := 4.2
var move_input := Vector2.ZERO
var run_toggle := false
var frozen := false
var nearest: Node = null
var _jump_queued := false

func _ready() -> void:
	add_to_group("player")
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.3
	cs.shape = shape
	cs.position.y = 0.65
	add_child(cs)
	avatar = Avatar.new()
	add_child(avatar)
	avatar.setup(Game.profile.get("avatar", Game.default_avatar()))
	yaw = Node3D.new()
	yaw.position.y = 1.15
	add_child(yaw)
	pitch = Node3D.new()
	pitch.rotation.x = deg_to_rad(-14)
	yaw.add_child(pitch)
	arm = SpringArm3D.new()
	arm.spring_length = zoom
	arm.margin = 0.2
	var probe := SphereShape3D.new()
	probe.radius = 0.25
	arm.shape = probe
	arm.add_excluded_object(get_rid())
	pitch.add_child(arm)
	camera = Camera3D.new()
	camera.fov = 70.0
	camera.far = 160.0
	camera.current = true
	arm.add_child(camera)
	set_camera_mode(str(Game.settings.get("camera", "third")))

func set_camera_mode(m: String) -> void:
	mode = m
	if mode == "first":
		arm.spring_length = 0.0
		yaw.position.y = 1.32
		avatar.visible = false
		pitch.rotation.x = clamp(pitch.rotation.x, deg_to_rad(-60), deg_to_rad(60))
	else:
		arm.spring_length = zoom
		yaw.position.y = 1.15
		avatar.visible = true

func toggle_camera() -> String:
	set_camera_mode("first" if mode == "third" else "third")
	Game.set_setting("camera", mode)
	return mode

func set_zoom(z: float) -> void:
	zoom = clamp(z, 2.0, 8.0)
	if mode == "third":
		arm.spring_length = zoom

func look(delta_px: Vector2) -> void:
	var sens := 0.0045 * float(Game.settings.get("sensitivity", 1.0))
	var inv := -1.0 if Game.settings.get("invert_y", false) else 1.0
	yaw.rotation.y -= delta_px.x * sens
	pitch.rotation.x = clamp(pitch.rotation.x - delta_px.y * sens * inv, deg_to_rad(-65 if mode == "first" else -55), deg_to_rad(55 if mode == "first" else 20))

func jump() -> void:
	_jump_queued = true

func teleport(pos: Vector3, facing_yaw: float = 0.0) -> void:
	global_position = pos
	velocity = Vector3.ZERO
	rotation.y = 0.0
	yaw.rotation.y = facing_yaw
	avatar.rotation.y = facing_yaw + PI

func face(target: Vector3) -> void:
	var d := target - global_position
	d.y = 0
	if d.length() > 0.01:
		var ang := atan2(d.x, d.z)
		avatar.rotation.y = ang
		yaw.rotation.y = ang + PI

func _physics_process(delta: float) -> void:
	var input := move_input
	var kb := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if kb.length() > 0.1:
		input = kb
	if frozen:
		input = Vector2.ZERO
	var cam_basis := Basis(Vector3.UP, yaw.rotation.y)
	var dir := cam_basis * Vector3(input.x, 0, input.y)
	dir.y = 0
	var strength: float = min(input.length(), 1.0)
	var spd := (RUN if (run_toggle or strength > 0.92) else WALK) * strength
	if dir.length() > 0.01:
		dir = dir.normalized()
		velocity.x = lerp(velocity.x, dir.x * spd, 0.25)
		velocity.z = lerp(velocity.z, dir.z * spd, 0.25)
		var target := atan2(dir.x, dir.z)
		avatar.rotation.y = lerp_angle(avatar.rotation.y, target, 0.22)
	else:
		velocity.x = lerp(velocity.x, 0.0, 0.3)
		velocity.z = lerp(velocity.z, 0.0, 0.3)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	elif _jump_queued and not frozen:
		velocity.y = JUMP
		avatar.play("jump")
	_jump_queued = false
	move_and_slide()
	var hv := Vector2(velocity.x, velocity.z).length()
	avatar.speed = hv
	if is_on_floor() and avatar.state == "jump":
		avatar.state = "idle"
	if global_position.y < -20.0:
		teleport(Vector3(0, 1, 12))
	_find_nearest()

func _find_nearest() -> void:
	var best: Node = null
	var best_d := 999.0
	for n in get_tree().get_nodes_in_group("interactable"):
		if not (n is Node3D) or not n.is_visible_in_tree():
			continue
		var d: float = n.global_position.distance_to(global_position)
		var r := float(n.get("interact_range") if n.get("interact_range") != null else 2.5)
		if d < r and d < best_d:
			best = n
			best_d = d
	nearest = best

func interact() -> bool:
	if nearest == null or frozen:
		return false
	avatar.play("interact")
	nearest.interact(self)
	return true
