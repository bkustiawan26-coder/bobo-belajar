class_name Ambience
extends Node3D

const RATE := 22050

var rng := RandomNumberGenerator.new()
var fountain: AudioStreamPlayer3D
var bird: AudioStreamPlayer3D
var bird_streams: Array = []
var kids: Array = []
var t := 0.0
var next_bird := 3.0

static func _wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clamp(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = samples.size()
	return w

func _water() -> AudioStreamWAV:
	var n := RATE * 2
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	for i in n:
		var x := rng.randf_range(-1.0, 1.0)
		lp = lp * 0.82 + x * 0.18
		lp2 = lp2 * 0.6 + lp * 0.4
		var fade: float = min(1.0, min(i, n - i) / 800.0)
		s[i] = (lp - lp2 * 0.5) * 0.9 * (0.75 + 0.25 * sin(i * 0.0021)) * fade
	return _wav(s, true)

func _chirp(f0: float, rep: int) -> AudioStreamWAV:
	var len := 0.11
	var gap := 0.07
	var n := int(RATE * (len + gap) * rep)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	for i in n:
		var tt := float(i) / RATE
		var local := fmod(tt, len + gap)
		if local < len:
			var env := sin(PI * local / len)
			var f := f0 * (1.0 + 0.35 * local / len)
			ph += TAU * f / RATE
			s[i] = sin(ph) * env * 0.6
	return _wav(s, false)

func setup(campus: Campus) -> void:
	rng.seed = 99
	fountain = AudioStreamPlayer3D.new()
	fountain.stream = _water()
	fountain.position = Vector3(0, 1.5, 0)
	fountain.unit_size = 4.0
	fountain.max_distance = 30.0
	fountain.volume_db = -8.0
	campus.outdoor.add_child(fountain)
	fountain.play()
	for f in [2600.0, 3100.0, 3500.0]:
		bird_streams.append(_chirp(f, rng.randi_range(2, 4)))
	bird = AudioStreamPlayer3D.new()
	bird.unit_size = 10.0
	bird.max_distance = 60.0
	bird.volume_db = -12.0
	campus.outdoor.add_child(bird)
	var looks := [
		{"skin": 0, "hair": "ponytail", "hair_color": "#3b2414", "uniform": "sd", "gender": "f", "accessory": "backpack"},
		{"skin": 2, "hair": "short", "hair_color": "#1a1410", "uniform": "sd", "gender": "m", "accessory": "cap"},
		{"skin": 1, "hair": "hijab", "hair_color": "#ffffff", "uniform": "smp", "gender": "f", "accessory": "none"},
		{"skin": 3, "hair": "curly", "hair_color": "#1a1410", "uniform": "olahraga", "gender": "m", "accessory": "none"},
	]
	for i in looks.size():
		var a := Avatar.new()
		campus.outdoor.add_child(a)
		a.setup(looks[i])
		kids.append({"node": a, "r": 10.6 + (i % 2) * 1.6, "speed": (0.11 + i * 0.02) * (1 if i % 2 == 0 else -1), "phase": TAU * i / looks.size()})

func _process(delta: float) -> void:
	t += delta
	for k in kids:
		var a: Avatar = k["node"]
		if not a.is_visible_in_tree():
			continue
		var sp: float = k["speed"]
		var ang: float = float(k["phase"]) + t * sp
		var r: float = k["r"]
		a.position = Vector3(cos(ang) * r, 0, sin(ang) * r)
		var vel := Vector3(-sin(ang), 0, cos(ang)) * signf(sp)
		a.rotation.y = atan2(vel.x, vel.z)
		a.speed = absf(sp) * r
	var on: bool = Game.settings.get("voice", true)
	fountain.stream_paused = not on
	next_bird -= delta
	if next_bird <= 0.0 and on and bird.is_visible_in_tree():
		next_bird = rng.randf_range(3.0, 8.0)
		var p := get_tree().get_first_node_in_group("player") as Node3D
		if p:
			bird.global_position = p.global_position + Vector3(rng.randf_range(-15, 15), 8.0, rng.randf_range(-15, 15))
			bird.stream = bird_streams[rng.randi() % bird_streams.size()]
			bird.play()
