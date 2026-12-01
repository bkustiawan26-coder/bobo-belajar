class_name Avatar
extends Node3D

const SKINS := [Color("#f6d3b3"), Color("#e0ac7e"), Color("#b98257"), Color("#8b5a3c")]
const HAIRS := ["short", "long", "ponytail", "curly", "hijab"]
const UNIFORMS := {
	"sd": [Color("#ffffff"), Color("#c81e1e")],
	"smp": [Color("#ffffff"), Color("#1f3a8a")],
	"pramuka": [Color("#c9a36b"), Color("#5b3a1e")],
	"olahraga": [Color("#2f9e44"), Color("#1c3d2a")],
}
const ACCESSORIES := ["none", "glasses", "cap", "backpack"]
const EXPRESSIONS := ["neutral", "happy", "surprised", "thinking", "sad"]

var config: Dictionary = {}
var state := "idle"
var speed := 0.0
var expression := "happy"
var adult := false
var t := 0.0
var action_time := 0.0

var hips: Node3D
var torso: Node3D
var head: Node3D
var arm_l: Node3D
var arm_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var mouth: MeshInstance3D
var brow_l: MeshInstance3D
var brow_r: MeshInstance3D
var eye_l: MeshInstance3D
var eye_r: MeshInstance3D
var parts: Node3D

func setup(cfg: Dictionary, is_adult: bool = false) -> void:
	config = cfg.duplicate(true)
	adult = is_adult
	if parts:
		parts.queue_free()
	parts = Node3D.new()
	add_child(parts)
	_build()

func _col(key: String, fallback: Color) -> Color:
	var v = config.get(key)
	if typeof(v) == TYPE_COLOR:
		return v
	if typeof(v) == TYPE_STRING:
		return Color.from_string(v, fallback)
	return fallback

func skin_color() -> Color:
	return SKINS[clamp(int(config.get("skin", 1)), 0, SKINS.size() - 1)]

func clothes() -> Array:
	var u := str(config.get("uniform", "casual"))
	if UNIFORMS.has(u):
		return UNIFORMS[u]
	return [_col("shirt", Color("#4dabf7")), _col("pants", Color("#334155"))]

func _build() -> void:
	var skin := skin_color()
	var cl := clothes()
	var shirt: Color = cl[0]
	var pants: Color = cl[1]
	var hair_col := _col("hair_color", Color("#2b1d14"))
	var hair := str(config.get("hair", "short"))
	var girl := str(config.get("gender", "m")) == "f"
	hips = Node3D.new()
	hips.position.y = 0.62
	parts.add_child(hips)
	for side in [-1, 1]:
		var leg := Node3D.new()
		leg.position = Vector3(0.1 * side, 0.0, 0.0)
		hips.add_child(leg)
		var skirt: bool = girl and str(config.get("uniform", "")) in ["sd", "smp", "pramuka"] and not adult
		P.capsule(leg, 0.075, 0.5, Vector3(0, -0.27, 0), skin if skirt else pants)
		P.box(leg, Vector3(0.13, 0.08, 0.22), Vector3(0, -0.57, 0.04), Color("#1f2937"))
		if side < 0:
			leg_l = leg
		else:
			leg_r = leg
	torso = Node3D.new()
	hips.add_child(torso)
	var coat := bool(config.get("coat", false))
	P.box(torso, Vector3(0.4, 0.46, 0.24), Vector3(0, 0.24, 0), Color.WHITE if coat else shirt)
	if girl and str(config.get("uniform", "")) in ["sd", "smp", "pramuka"] and not adult:
		P.cyl(torso, 0.24, 0.24, Vector3(0, -0.05, 0), pants, false, 0.19)
	else:
		P.box(torso, Vector3(0.41, 0.14, 0.25), Vector3(0, -0.02, 0), pants)
	if str(config.get("uniform", "")) in ["sd", "smp"]:
		P.box(torso, Vector3(0.05, 0.22, 0.02), Vector3(0, 0.3, 0.125), pants)
	if coat:
		P.box(torso, Vector3(0.12, 0.4, 0.02), Vector3(0, 0.25, 0.125), shirt)
	if str(config.get("accessory", "")) == "backpack":
		P.box(torso, Vector3(0.32, 0.36, 0.14), Vector3(0, 0.26, -0.18), Color("#f59f00"))
	for side in [-1, 1]:
		var arm := Node3D.new()
		arm.position = Vector3(0.26 * side, 0.43, 0)
		torso.add_child(arm)
		P.capsule(arm, 0.065, 0.42, Vector3(0, -0.2, 0), Color.WHITE if coat else shirt)
		P.sphere(arm, 0.07, Vector3(0, -0.43, 0), skin, 10)
		if side < 0:
			arm_l = arm
		else:
			arm_r = arm
	head = Node3D.new()
	head.position.y = 0.52
	torso.add_child(head)
	P.cyl(head, 0.07, 0.1, Vector3(0, -0.02, 0), skin)
	P.sphere(head, 0.21, Vector3(0, 0.2, 0), skin, 20)
	var face := int(config.get("face", 0))
	var eye_r_size: float = [0.032, 0.026, 0.04][clamp(face, 0, 2)]
	eye_l = P.sphere(head, eye_r_size, Vector3(-0.075, 0.23, 0.185), Color("#1b1b1b"), 8)
	eye_r = P.sphere(head, eye_r_size, Vector3(0.075, 0.23, 0.185), Color("#1b1b1b"), 8)
	P.sphere(head, eye_r_size * 0.35, Vector3(-0.068, 0.24, 0.212), Color.WHITE, 6)
	P.sphere(head, eye_r_size * 0.35, Vector3(0.082, 0.24, 0.212), Color.WHITE, 6)
	brow_l = P.box(head, Vector3(0.06, 0.012, 0.01), Vector3(-0.075, 0.29, 0.19), hair_col.darkened(0.2))
	brow_r = P.box(head, Vector3(0.06, 0.012, 0.01), Vector3(0.075, 0.29, 0.19), hair_col.darkened(0.2))
	mouth = P.box(head, Vector3(0.08, 0.018, 0.012), Vector3(0, 0.13, 0.2), Color("#9b2c2c"))
	P.sphere(head, 0.03, Vector3(-0.12, 0.17, 0.16), Color(1, 0.6, 0.6, 0.45), 6)
	P.sphere(head, 0.03, Vector3(0.12, 0.17, 0.16), Color(1, 0.6, 0.6, 0.45), 6)
	match hair:
		"hijab":
			var h := P.sphere(head, 0.235, Vector3(0, 0.215, -0.07), hair_col, 20)
			h.scale = Vector3(1.02, 1.06, 1)
			P.cyl(head, 0.21, 0.24, Vector3(0, -0.02, -0.03), hair_col, false, 0.15)
		"long":
			P.sphere(head, 0.225, Vector3(0, 0.25, -0.02), hair_col, 18).scale = Vector3(1, 0.85, 1)
			P.box(head, Vector3(0.4, 0.42, 0.12), Vector3(0, 0.08, -0.12), hair_col)
		"ponytail":
			P.sphere(head, 0.222, Vector3(0, 0.25, -0.02), hair_col, 18).scale = Vector3(1, 0.85, 1)
			P.sphere(head, 0.09, Vector3(0, 0.25, -0.24), hair_col, 10)
			P.capsule(head, 0.06, 0.26, Vector3(0, 0.1, -0.27), hair_col)
		"curly":
			for i in 10:
				var a := TAU * i / 10.0
				P.sphere(head, 0.09, Vector3(cos(a) * 0.17, 0.3 + sin(a * 2.0) * 0.03, sin(a) * 0.15 - 0.03), hair_col, 8)
			P.sphere(head, 0.12, Vector3(0, 0.38, -0.02), hair_col, 10)
		_:
			P.sphere(head, 0.222, Vector3(0, 0.255, -0.025), hair_col, 18).scale = Vector3(1, 0.8, 1)
	if bool(config.get("glasses", false)) or str(config.get("accessory", "")) == "glasses":
		for side in [-1, 1]:
			var g := P.cyl(head, 0.045, 0.01, Vector3(0.075 * side, 0.23, 0.2), Color(0.1, 0.1, 0.12), false, -1, 12)
			g.rotation.x = PI / 2
		P.box(head, Vector3(0.05, 0.01, 0.01), Vector3(0, 0.235, 0.205), Color(0.1, 0.1, 0.12))
	var hat := str(config.get("hat", ""))
	if str(config.get("accessory", "")) == "cap":
		hat = "cap"
	if hat == "cap":
		P.sphere(head, 0.225, Vector3(0, 0.3, -0.01), Color("#e03131"), 16).scale = Vector3(1, 0.6, 1)
		P.box(head, Vector3(0.24, 0.02, 0.16), Vector3(0, 0.32, 0.2), Color("#e03131"))
	elif hat == "peci":
		P.cyl(head, 0.2, 0.12, Vector3(0, 0.38, -0.01), Color("#111111"), false, 0.19)
	scale = Vector3.ONE * (1.3 if adult else 1.0)
	set_expression(expression)

func set_expression(e: String) -> void:
	expression = e
	if mouth == null:
		return
	mouth.scale = Vector3.ONE
	mouth.rotation = Vector3.ZERO
	brow_l.rotation = Vector3.ZERO
	brow_r.rotation = Vector3.ZERO
	eye_l.scale = Vector3.ONE
	eye_r.scale = Vector3.ONE
	match e:
		"happy":
			mouth.scale = Vector3(1.3, 1.6, 1)
		"surprised":
			mouth.scale = Vector3(0.6, 3.5, 1)
			eye_l.scale = Vector3.ONE * 1.25
			eye_r.scale = Vector3.ONE * 1.25
			brow_l.position.y = 0.305
			brow_r.position.y = 0.305
		"thinking":
			mouth.scale = Vector3(0.7, 1, 1)
			mouth.rotation.z = 0.25
			brow_l.rotation.z = 0.25
		"sad":
			mouth.scale = Vector3(1, 1, 1)
			brow_l.rotation.z = -0.3
			brow_r.rotation.z = 0.3
		_:
			pass

func play(action: String) -> void:
	state = action
	action_time = 0.0

func _process(delta: float) -> void:
	if hips == null:
		return
	t += delta
	action_time += delta
	var s := state
	if s in ["interact", "celebrate", "talk"] and action_time > (1.2 if s == "interact" else 2.2):
		state = "idle"
		s = "idle"
	if s in ["idle", "walk", "run"]:
		if speed > 3.2:
			s = "run"
		elif speed > 0.2:
			s = "walk"
		else:
			s = "idle"
	var swing := 0.0
	var freq := 0.0
	match s:
		"walk":
			swing = 0.55
			freq = 7.0
		"run":
			swing = 0.95
			freq = 11.0
	var phase := sin(t * freq)
	if s in ["walk", "run"]:
		leg_l.rotation.x = phase * swing
		leg_r.rotation.x = -phase * swing
		arm_l.rotation.x = -phase * swing * 0.9
		arm_r.rotation.x = phase * swing * 0.9
		arm_l.rotation.z = -0.08
		arm_r.rotation.z = 0.08
		hips.position.y = 0.62 + abs(cos(t * freq)) * (0.03 if s == "walk" else 0.06)
		torso.rotation.x = 0.06 if s == "walk" else 0.18
		head.rotation = Vector3.ZERO
	elif s == "jump":
		leg_l.rotation.x = 0.5
		leg_r.rotation.x = -0.2
		arm_l.rotation.z = -2.4
		arm_r.rotation.z = 2.4
		torso.rotation.x = -0.05
	elif s == "interact":
		arm_r.rotation.z = 2.6 + sin(action_time * 14.0) * 0.35
		arm_l.rotation = Vector3(0, 0, -0.1)
		_rest_legs()
	elif s == "talk":
		_rest_legs()
		arm_r.rotation.x = -0.6 + sin(action_time * 5.0) * 0.25
		arm_r.rotation.z = 0.2
		head.rotation.x = sin(action_time * 6.0) * 0.06
		mouth.scale.y = 1.0 + abs(sin(action_time * 14.0)) * 3.0
	elif s == "celebrate":
		hips.position.y = 0.62 + abs(sin(action_time * 8.0)) * 0.25
		arm_l.rotation.z = -2.7 + sin(action_time * 16.0) * 0.2
		arm_r.rotation.z = 2.7 - sin(action_time * 16.0) * 0.2
		rotation.y += delta * 3.0
		leg_l.rotation.x = 0.2
		leg_r.rotation.x = -0.2
	else:
		_rest_legs()
		arm_l.rotation = arm_l.rotation.lerp(Vector3(0, 0, -0.06), 0.2)
		arm_r.rotation = arm_r.rotation.lerp(Vector3(0, 0, 0.06), 0.2)
		hips.position.y = 0.62 + sin(t * 2.2) * 0.008
		torso.rotation.x = 0.0
		head.rotation.y = sin(t * 0.7) * 0.15
		if expression == "happy" and fmod(t, 4.0) < 0.12:
			eye_l.scale.y = 0.15
			eye_r.scale.y = 0.15
		elif expression == "happy":
			eye_l.scale.y = 1.0
			eye_r.scale.y = 1.0
	if s != "talk" and mouth:
		var base := {"happy": 1.6, "surprised": 3.5}
		mouth.scale.y = lerp(mouth.scale.y, float(base.get(expression, 1.0)), 0.3)

func _rest_legs() -> void:
	leg_l.rotation.x = lerp(leg_l.rotation.x, 0.0, 0.25)
	leg_r.rotation.x = lerp(leg_r.rotation.x, 0.0, 0.25)
	hips.position.y = lerp(hips.position.y, 0.62, 0.25)
	torso.rotation.x = lerp(torso.rotation.x, 0.0, 0.25)
