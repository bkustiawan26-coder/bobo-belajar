class_name Avatar
extends Node3D

const SKINS := [Color("#f6d3b3"), Color("#e2ae82"), Color("#bd855a"), Color("#8b5a3c")]
const HAIRS := ["short", "long", "ponytail", "curly", "hijab"]
const UNIFORMS := {
	"sd": [Color("#fbfbfb"), Color("#c81e1e"), Color("#c81e1e")],
	"smp": [Color("#fbfbfb"), Color("#1f3a8a"), Color("#1f3a8a")],
	"pramuka": [Color("#c9a36b"), Color("#5b3a1e"), Color("#1f2937")],
	"olahraga": [Color("#2f9e44"), Color("#1c3d2a"), Color("#facc15")],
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
var phase := 0.0
var walk_amp := 0.0
var jump_w := 0.0
var blink := 0.0
var next_blink := 2.5

var hips: Node3D
var torso: Node3D
var head: Node3D
var arm_l: Node3D
var arm_r: Node3D
var fore_l: Node3D
var fore_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var mouth: MeshInstance3D
var brow_l: MeshInstance3D
var brow_r: MeshInstance3D
var eye_l: Node3D
var eye_r: Node3D
var lid_l: MeshInstance3D
var lid_r: MeshInstance3D
var parts: Node3D
var shadow_blob: MeshInstance3D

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
	var shirt := _col("shirt", Color("#4dabf7"))
	return [shirt, _col("pants", Color("#334155")), shirt.darkened(0.3)]

func _m(c: Color, rough: float = 0.75) -> StandardMaterial3D:
	return P.mat(c, rough)

func _build() -> void:
	var skin := skin_color()
	var skin_m := _m(skin, 0.6)
	var cl := clothes()
	var shirt: Color = cl[0]
	var pants: Color = cl[1]
	var tie: Color = cl[2]
	var hair_col := _col("hair_color", Color("#2b1d14"))
	var hair := str(config.get("hair", "short"))
	var girl := str(config.get("gender", "m")) == "f"
	var uniform := str(config.get("uniform", "casual"))
	var school: bool = uniform in ["sd", "smp", "pramuka"] and not adult
	var coat := bool(config.get("coat", false))
	var shirt_m: Material = _m(shirt, 0.8)
	if bool(config.get("batik", false)):
		shirt_m = Mats.batik(shirt, shirt.darkened(0.45))
	if coat:
		shirt_m = _m(Color("#f8fafc"), 0.7)
	var pants_m := _m(pants, 0.85)
	shadow_blob = P.blob(parts, 0.45, Vector3.ZERO, 0.35)
	hips = Node3D.new()
	hips.position.y = 0.6
	parts.add_child(hips)
	for side in [-1, 1]:
		var leg := Node3D.new()
		leg.position = Vector3(0.095 * side, -0.02, 0.0)
		hips.add_child(leg)
		var skirt: bool = girl and school
		if not skirt:
			P.bbox(leg, Vector3(0.15, 0.26, 0.16), Vector3(0, -0.11, 0), pants_m, 0.05)
		var shin := P.capsule(leg, 0.058, 0.36, Vector3(0, -0.36, 0), skin)
		shin.material_override = skin_m if (skirt or uniform in ["sd", "olahraga"]) else pants_m
		P.cyl(leg, 0.062, 0.12, Vector3(0, -0.47, 0), Color("#f8fafc"))
		var shoe := P.bbox(leg, Vector3(0.13, 0.09, 0.24), Vector3(0, -0.56, 0.04), _m(Color("#1f2937"), 0.5), 0.04)
		P.bbox(shoe, Vector3(0.135, 0.025, 0.25), Vector3(0, -0.04, 0), _m(Color("#e5e7eb"), 0.6), 0.01)
		if side < 0:
			leg_l = leg
		else:
			leg_r = leg
	torso = Node3D.new()
	hips.add_child(torso)
	if girl and school:
		var sk := P.cyl(torso, 0.25, 0.28, Vector3(0, -0.08, 0), pants, false, 0.18, 16)
		sk.material_override = pants_m
	else:
		P.bbox(torso, Vector3(0.38, 0.14, 0.24), Vector3(0, -0.01, 0), pants_m, 0.06)
	P.bbox(torso, Vector3(0.38, 0.42, 0.23), Vector3(0, 0.25, 0), shirt_m, 0.09)
	P.bbox(torso, Vector3(0.39, 0.03, 0.24), Vector3(0, 0.05, 0), _m(Color("#1f2937"), 0.5), 0.01)
	for s in [-1, 1]:
		var collar := P.bbox(torso, Vector3(0.12, 0.05, 0.04), Vector3(0.06 * s, 0.44, 0.115), _m(Color("#ffffff") if not coat else Color("#e2e8f0")), 0.015)
		collar.rotation.z = -0.4 * s
	if school or uniform == "olahraga":
		if uniform != "olahraga":
			P.bbox(torso, Vector3(0.05, 0.2, 0.02), Vector3(0, 0.33, 0.12), _m(tie, 0.6), 0.012)
		P.bbox(torso, Vector3(0.07, 0.07, 0.01), Vector3(-0.1, 0.36, 0.12), _m(Color("#fbbf24"), 0.4), 0.01)
	if coat:
		for s in [-1, 1]:
			P.bbox(torso, Vector3(0.02, 0.4, 0.02), Vector3(0.04 * s, 0.25, 0.12), _m(Color("#cbd5e1")), 0.005)
		P.bbox(torso, Vector3(0.06, 0.08, 0.01), Vector3(0.11, 0.36, 0.12), _m(shirt), 0.01)
	if adult:
		P.bbox(torso, Vector3(0.09, 0.05, 0.01), Vector3(-0.1, 0.36, 0.125), _m(Color("#ffffff")), 0.01)
	if str(config.get("accessory", "")) == "backpack":
		var bag := P.bbox(torso, Vector3(0.3, 0.34, 0.14), Vector3(0, 0.26, -0.18), _m(Color("#f59f00"), 0.7), 0.06)
		P.bbox(bag, Vector3(0.2, 0.12, 0.04), Vector3(0, -0.06, -0.08), _m(Color("#d97706"), 0.7), 0.02)
	for side in [-1, 1]:
		var arm := Node3D.new()
		arm.position = Vector3(0.235 * side, 0.41, 0)
		torso.add_child(arm)
		P.sphere(arm, 0.075, Vector3.ZERO, shirt, 10).material_override = shirt_m
		var sleeve := P.capsule(arm, 0.066, 0.24, Vector3(0, -0.1, 0), shirt)
		sleeve.material_override = shirt_m
		var fore := Node3D.new()
		fore.position = Vector3(0, -0.22, 0)
		arm.add_child(fore)
		var fa := P.capsule(fore, 0.054, 0.22, Vector3(0, -0.09, 0), skin)
		fa.material_override = shirt_m if (adult and coat) else skin_m
		var hand := P.sphere(fore, 0.062, Vector3(0, -0.22, 0.01), skin, 10)
		hand.material_override = skin_m
		hand.scale = Vector3(0.9, 1.05, 0.8)
		if side < 0:
			arm_l = arm
			fore_l = fore
		else:
			arm_r = arm
			fore_r = fore
	head = Node3D.new()
	head.position.y = 0.48
	torso.add_child(head)
	var neck := P.cyl(head, 0.06, 0.1, Vector3(0, -0.01, 0), skin)
	neck.material_override = skin_m
	var skull := P.sphere(head, 0.235, Vector3(0, 0.22, 0), skin, 24, 0.55)
	skull.material_override = skin_m
	skull.scale = Vector3(1.0, 0.96, 0.95)
	for s in [-1, 1]:
		var ear := P.sphere(head, 0.045, Vector3(0.225 * s, 0.21, -0.01), skin, 8)
		ear.material_override = skin_m
		ear.scale = Vector3(0.6, 1.0, 0.8)
	var nose := P.sphere(head, 0.025, Vector3(0, 0.18, 0.225), skin.darkened(0.08), 8)
	nose.scale = Vector3(1.0, 0.8, 0.8)
	var face := int(config.get("face", 0))
	var eye_size: float = [0.042, 0.036, 0.05][clamp(face, 0, 2)]
	var eyes := []
	for s in [-1, 1]:
		var e := Node3D.new()
		e.position = Vector3(0.082 * s, 0.235, 0.195)
		head.add_child(e)
		var white := P.sphere(e, eye_size, Vector3.ZERO, Color("#ffffff"), 12, 0.3)
		white.scale = Vector3(0.85, 1.0, 0.55)
		var iris := P.sphere(e, eye_size * 0.66, Vector3(0, -0.003, eye_size * 0.32), Color("#3b2414"), 12, 0.25)
		iris.scale = Vector3(1.0, 1.0, 0.5)
		P.sphere(e, eye_size * 0.36, Vector3(0, -0.003, eye_size * 0.48), Color("#0b0b0b"), 8, 0.2).scale = Vector3(1, 1, 0.4)
		P.sphere(e, eye_size * 0.2, Vector3(eye_size * 0.25, eye_size * 0.3, eye_size * 0.56), Color.WHITE, 6, 0.1).material_override = P.mat(Color.WHITE, 0.1, 0.6)
		var lid := P.sphere(e, eye_size * 1.08, Vector3(0, eye_size * 0.2, 0.002), skin, 12)
		lid.material_override = skin_m
		lid.scale = Vector3(0.9, 0.05, 0.62)
		eyes.append([e, lid])
	eye_l = eyes[0][0]
	eye_r = eyes[1][0]
	lid_l = eyes[0][1]
	lid_r = eyes[1][1]
	var brow_c := hair_col.darkened(0.15) if hair != "hijab" else Color("#3b2414")
	brow_l = P.bbox(head, Vector3(0.07, 0.016, 0.014), Vector3(-0.082, 0.3, 0.205), _m(brow_c), 0.006)
	brow_r = P.bbox(head, Vector3(0.07, 0.016, 0.014), Vector3(0.082, 0.3, 0.205), _m(brow_c), 0.006)
	mouth = P.bbox(head, Vector3(0.07, 0.016, 0.012), Vector3(0, 0.125, 0.21), _m(Color("#9b2c2c"), 0.5), 0.006)
	for s in [-1, 1]:
		var cheek := P.sphere(head, 0.032, Vector3(0.13 * s, 0.16, 0.18), Color(1, 0.55, 0.55, 0.5), 8)
		cheek.scale = Vector3(1.0, 0.7, 0.5)
	var hm := _m(hair_col, 0.65)
	match hair:
		"hijab":
			var h := P.sphere(head, 0.262, Vector3(0, 0.235, -0.06), hair_col, 22)
			h.material_override = hm
			h.scale = Vector3(1.02, 1.03, 1.0)
			var drape := P.cyl(head, 0.24, 0.26, Vector3(0, 0.0, -0.02), hair_col, false, 0.16, 18)
			drape.material_override = hm
			var band := TorusMesh.new()
			band.inner_radius = 0.17
			band.outer_radius = 0.205
			band.rings = 20
			band.ring_segments = 8
			var bm := P.mesh(head, band, Vector3(0, 0.215, 0.115), hair_col)
			bm.material_override = hm
			bm.rotation.x = PI / 2
			bm.scale = Vector3(1.0, 0.6, 1.25)
		"long":
			var cap := P.sphere(head, 0.25, Vector3(0, 0.27, -0.02), hair_col, 20)
			cap.material_override = hm
			cap.scale = Vector3(1.02, 0.84, 1.02)
			P.bbox(head, Vector3(0.44, 0.44, 0.12), Vector3(0, 0.1, -0.14), hm, 0.06)
			var fringe := P.bbox(head, Vector3(0.36, 0.08, 0.08), Vector3(0, 0.36, 0.17), hm, 0.035)
			fringe.rotation.x = 0.3
		"ponytail":
			var cap2 := P.sphere(head, 0.248, Vector3(0, 0.27, -0.02), hair_col, 20)
			cap2.material_override = hm
			cap2.scale = Vector3(1.02, 0.84, 1.02)
			P.sphere(head, 0.07, Vector3(0, 0.3, -0.25), Color("#ef4444"), 8)
			var tail := P.capsule(head, 0.07, 0.32, Vector3(0, 0.14, -0.29), hair_col)
			tail.material_override = hm
			tail.rotation.x = 0.25
		"curly":
			for i in 14:
				var a := TAU * i / 14.0
				var cs := P.sphere(head, 0.085, Vector3(cos(a) * 0.19, 0.32 + sin(a * 3.0) * 0.03, sin(a) * 0.17 - 0.03), hair_col, 8)
				cs.material_override = hm
			P.sphere(head, 0.15, Vector3(0, 0.42, -0.02), hair_col, 12).material_override = hm
		_:
			var cap3 := P.sphere(head, 0.248, Vector3(0, 0.275, -0.03), hair_col, 20)
			cap3.material_override = hm
			cap3.scale = Vector3(1.02, 0.78, 1.0)
			var fr := P.bbox(head, Vector3(0.34, 0.07, 0.07), Vector3(0.03, 0.37, 0.17), hm, 0.03)
			fr.rotation = Vector3(0.35, 0, -0.12)
	if bool(config.get("glasses", false)) or str(config.get("accessory", "")) == "glasses":
		var gm := _m(Color("#1f2937"), 0.3)
		for s in [-1, 1]:
			var g := TorusMesh.new()
			g.inner_radius = 0.042
			g.outer_radius = 0.052
			g.rings = 16
			g.ring_segments = 6
			var gi := P.mesh(head, g, Vector3(0.082 * s, 0.235, 0.232), Color.WHITE)
			gi.material_override = gm
			gi.rotation.x = PI / 2
		P.bbox(head, Vector3(0.06, 0.012, 0.012), Vector3(0, 0.24, 0.235), gm, 0.004)
	var hat := str(config.get("hat", ""))
	if str(config.get("accessory", "")) == "cap":
		hat = "cap"
	if hat == "cap":
		var c := P.sphere(head, 0.255, Vector3(0, 0.31, -0.01), Color("#e03131"), 18)
		c.scale = Vector3(1, 0.62, 1)
		var brim := P.bbox(head, Vector3(0.26, 0.025, 0.18), Vector3(0, 0.34, 0.22), _m(Color("#c92a2a")), 0.01)
		brim.rotation.x = -0.12
	elif hat == "peci":
		P.cyl(head, 0.215, 0.13, Vector3(0, 0.42, -0.01), Color("#111111"), false, 0.205, 20)
	scale = Vector3.ONE * (1.32 if adult else 1.0)
	set_expression(expression)

func set_expression(e: String) -> void:
	expression = e
	if mouth == null:
		return
	mouth.scale = Vector3.ONE
	mouth.rotation = Vector3.ZERO
	brow_l.rotation = Vector3.ZERO
	brow_r.rotation = Vector3.ZERO
	brow_l.position.y = 0.3
	brow_r.position.y = 0.3
	eye_l.scale = Vector3.ONE
	eye_r.scale = Vector3.ONE
	match e:
		"happy":
			mouth.scale = Vector3(1.35, 1.7, 1)
			brow_l.position.y = 0.305
			brow_r.position.y = 0.305
		"surprised":
			mouth.scale = Vector3(0.6, 3.6, 1)
			eye_l.scale = Vector3.ONE * 1.18
			eye_r.scale = Vector3.ONE * 1.18
			brow_l.position.y = 0.318
			brow_r.position.y = 0.318
		"thinking":
			mouth.scale = Vector3(0.7, 1, 1)
			mouth.rotation.z = 0.25
			brow_l.rotation.z = 0.25
			brow_l.position.y = 0.31
		"sad":
			brow_l.rotation.z = -0.3
			brow_r.rotation.z = 0.3

func play(action: String) -> void:
	state = action
	action_time = 0.0

func _lerp_rot(n: Node3D, target: Vector3, k: float) -> void:
	n.rotation = n.rotation.lerp(target, k)

func _process(delta: float) -> void:
	if hips == null:
		return
	t += delta
	action_time += delta
	var k: float = clamp(delta * 12.0, 0.0, 1.0)
	var s := state
	var limits := {"interact": 1.2, "celebrate": 2.2, "talk": 2.4, "listen": 3.0}
	if limits.has(s) and action_time > float(limits[s]):
		state = "idle"
		s = "idle"
	var target_amp := 0.0
	var freq := 1.0
	if speed > 3.2:
		target_amp = 0.95
		freq = 11.5
	elif speed > 0.15:
		target_amp = 0.55
		freq = 7.5 + speed
	walk_amp = lerp(walk_amp, target_amp, clamp(delta * 8.0, 0.0, 1.0))
	if target_amp > 0.0:
		phase += delta * freq
	jump_w = lerp(jump_w, 1.0 if s == "jump" else 0.0, clamp(delta * 10.0, 0.0, 1.0))
	var sw := sin(phase)
	var leg_target := sw * walk_amp
	var arm_target := -sw * walk_amp * 0.85
	var lean := walk_amp * 0.18
	var bob := absf(cos(phase)) * walk_amp * 0.06
	var idle_w = 1.0 - clamp(walk_amp * 2.0, 0.0, 1.0)
	_lerp_rot(leg_l, Vector3(leg_target + jump_w * 0.6, 0, 0), k)
	_lerp_rot(leg_r, Vector3(-leg_target - jump_w * 0.25, 0, 0), k)
	var al := Vector3(arm_target, 0, -0.1 - jump_w * 2.2)
	var ar := Vector3(-arm_target, 0, 0.1 + jump_w * 2.2)
	var fl := Vector3(-0.25 - walk_amp * 0.5, 0, 0)
	var fr := Vector3(-0.25 - walk_amp * 0.5, 0, 0)
	var head_t := Vector3(0, sin(t * 0.6) * 0.18 * idle_w, 0)
	var hip_y = 0.6 + bob + sin(t * 2.2) * 0.008 * idle_w
	match s:
		"interact":
			ar = Vector3(0, 0, 2.5 + sin(action_time * 14.0) * 0.3)
			fr = Vector3(-0.3, 0, 0)
		"talk":
			ar = Vector3(-0.7 + sin(action_time * 4.5) * 0.25, 0, 0.25)
			fr = Vector3(-0.9 + sin(action_time * 5.0) * 0.2, 0, 0)
			al = Vector3(-0.2, 0, -0.15 - sin(action_time * 3.0) * 0.1)
			head_t = Vector3(sin(action_time * 6.0) * 0.06, sin(action_time * 1.4) * 0.15, 0)
			mouth.scale.y = 1.0 + absf(sin(action_time * 13.0)) * 3.0
		"listen":
			head_t = Vector3(0.08 + sin(action_time * 2.5) * 0.05, 0, 0.12)
			al = Vector3(-0.3, 0, -0.2)
			fl = Vector3(-1.2, 0, 0)
		"celebrate":
			hip_y = 0.6 + absf(sin(action_time * 8.0)) * 0.22
			al = Vector3(0, 0, -2.7 + sin(action_time * 16.0) * 0.2)
			ar = Vector3(0, 0, 2.7 - sin(action_time * 16.0) * 0.2)
			rotation.y += delta * 3.0
	_lerp_rot(arm_l, al, k)
	_lerp_rot(arm_r, ar, k)
	_lerp_rot(fore_l, fl, k)
	_lerp_rot(fore_r, fr, k)
	_lerp_rot(head, head_t, k * 0.6)
	torso.rotation.x = lerp(torso.rotation.x, lean - jump_w * 0.05, k)
	torso.rotation.y = lerp(torso.rotation.y, sw * walk_amp * 0.12, k)
	hips.position.y = lerp(hips.position.y, hip_y, k)
	shadow_blob.scale = Vector3.ONE * clamp(1.0 - (hips.position.y - 0.6) * 0.8, 0.5, 1.0)
	next_blink -= delta
	if next_blink <= 0.0:
		blink = 0.14
		next_blink = randf_range(2.0, 4.5)
	if blink > 0.0:
		blink -= delta
	var lid_scale := 1.0 if blink > 0.0 else 0.05
	lid_l.scale.y = lerp(lid_l.scale.y, lid_scale, 0.6)
	lid_r.scale.y = lerp(lid_r.scale.y, lid_scale, 0.6)
	if s != "talk" and mouth:
		var base := {"happy": 1.7, "surprised": 3.6}
		mouth.scale.y = lerp(mouth.scale.y, float(base.get(expression, 1.0)), 0.3)
