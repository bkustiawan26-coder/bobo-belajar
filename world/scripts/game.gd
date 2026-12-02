extends Node

signal rewards_earned(rewards: Array)
signal settings_changed
signal quality_changed(level: String)

const BUILDINGS := [
	{"key": "plaza", "title": "Alun-alun BOBO", "color": Color(0.98, 0.78, 0.25), "teacher": {}},
	{"key": "math", "title": "Gedung Matematika", "color": Color(0.98, 0.55, 0.2), "teacher": {"name": "Bu Sari", "gender": "f", "skin": 1, "hair": "hijab", "hair_color": Color(0.16, 0.45, 0.78), "shirt": Color(0.95, 0.55, 0.2), "batik": true, "pants": Color(0.25, 0.25, 0.35), "glasses": true, "coat": false, "hat": "", "greeting": "Halo! Ibu Sari, guru Matematika. Yuk, kita bermain dengan angka dan bentuk!"}},
	{"key": "science", "title": "Laboratorium Sains", "color": Color(0.3, 0.75, 0.45), "teacher": {"name": "Pak Budi", "gender": "m", "skin": 2, "hair": "short", "hair_color": Color(0.1, 0.08, 0.06), "shirt": Color(0.95, 0.95, 0.97), "pants": Color(0.2, 0.3, 0.45), "glasses": true, "coat": true, "hat": "", "greeting": "Selamat datang di laboratorium! Saya Pak Budi. Mari kita amati alam bersama."}},
	{"key": "language", "title": "Pusat Bahasa", "color": Color(0.6, 0.45, 0.9), "teacher": {"name": "Bu Rina", "gender": "f", "skin": 0, "hair": "long", "hair_color": Color(0.15, 0.1, 0.08), "shirt": Color(0.55, 0.35, 0.85), "batik": true, "pants": Color(0.3, 0.25, 0.4), "glasses": false, "coat": false, "hat": "", "greeting": "Hai! Saya Bu Rina. Di sini kita belajar membaca, menulis, dan berbicara."}},
	{"key": "social", "title": "Balai IPS dan Pancasila", "color": Color(0.85, 0.3, 0.3), "teacher": {"name": "Pak Dimas", "gender": "m", "skin": 1, "hair": "short", "hair_color": Color(0.08, 0.06, 0.05), "shirt": Color(0.72, 0.42, 0.2), "batik": true, "pants": Color(0.2, 0.2, 0.2), "glasses": false, "coat": false, "hat": "peci", "greeting": "Assalamualaikum dan salam sejahtera! Saya Pak Dimas. Ayo mengenal Indonesia dan sesama."}},
	{"key": "library", "title": "Perpustakaan Digital", "color": Color(0.25, 0.55, 0.95), "teacher": {"name": "Bu Laila", "gender": "f", "skin": 2, "hair": "hijab", "hair_color": Color(0.35, 0.75, 0.55), "shirt": Color(0.3, 0.6, 0.95), "pants": Color(0.2, 0.25, 0.4), "glasses": false, "coat": false, "hat": "", "greeting": "Halo, selamat datang di perpustakaan. Saya Bu Laila. Pilih mata pelajaran yang ingin kamu pelajari."}},
	{"key": "hall", "title": "Aula Prestasi", "color": Color(0.95, 0.75, 0.2), "teacher": {"name": "Pak Yusuf", "gender": "m", "skin": 0, "hair": "short", "hair_color": Color(0.5, 0.5, 0.5), "shirt": Color(0.25, 0.35, 0.6), "pants": Color(0.2, 0.2, 0.25), "glasses": true, "coat": false, "hat": "", "greeting": "Selamat datang di Aula Prestasi. Saya Pak Yusuf, kepala sekolah. Lihat paspor belajarmu di sini."}},
	{"key": "mengaji", "title": "Ruang Mengaji", "color": Color(0.08, 0.5, 0.24), "teacher": {"name": "Bu Aisyah", "gender": "f", "skin": 1, "hair": "hijab", "hair_color": Color(0.1, 0.45, 0.28), "shirt": Color(0.92, 0.96, 0.92), "batik": false, "pants": Color(0.2, 0.3, 0.25), "glasses": false, "coat": false, "hat": "", "greeting": "Assalamualaikum! Saya Bu Aisyah. Yuk mengenal huruf hijaiyah bersama."}},
]

const DEFAULT_SETTINGS := {"quality": "auto", "sensitivity": 1.0, "invert_y": false, "camera": "third", "voice": true, "text_scale": 1.0, "left_handed": false, "show_fps": false}

var context: Dictionary = {}
var profile: Dictionary = {}
var settings: Dictionary = DEFAULT_SETTINGS.duplicate()
var quality := "balanced"
var calm := false
var benchmarking := false
var font: FontFile
var font_bold: FontFile
var _profile_dirty := false
var _save_timer := 0.0
var _fps_samples: Array = []
var _fps_timer := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.get_name() == "Android":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	context = Bridge.context
	var p = context.get("profile", {})
	profile = (p if typeof(p) == TYPE_DICTIONARY else {}).duplicate(true)
	Quests.ensure(profile)
	if not profile.has("avatar") or typeof(profile["avatar"]) != TYPE_DICTIONARY:
		profile["avatar"] = default_avatar()
	_load_settings()
	_load_fonts()
	Quests.roll_day(profile, today(), lesson_buildings())
	quality = initial_quality()

func today() -> String:
	return str(context.get("date", Time.get_date_string_from_system()))

func child() -> Dictionary:
	return context.get("child", {})

func grade() -> int:
	return int(child().get("grade", 4))

func nickname() -> String:
	return str(child().get("nickname", "Teman"))

func building(key: String) -> Dictionary:
	for b in BUILDINGS:
		if b["key"] == key:
			return b
	return {}

func subjects_in(key: String) -> Array:
	var out := []
	for s in context.get("subjects", []):
		if str(s.get("building", "")) == key:
			out.append(s)
	return out

func lesson_buildings() -> Array:
	var out := []
	for b in BUILDINGS:
		if b["key"] in ["plaza", "hall", "mengaji"]:
			continue
		if not subjects_in(b["key"]).is_empty():
			out.append(b)
	return out

func topic_by_id(id: int) -> Dictionary:
	for s in context.get("subjects", []):
		for t in s.get("topics", []):
			if int(t.get("id", 0)) == id:
				var out: Dictionary = t
				out["subject"] = s.get("name", "")
				out["building"] = s.get("building", "")
				return out
	return {}

func start_target() -> Dictionary:
	var st = context.get("start", {})
	return st if typeof(st) == TYPE_DICTIONARY else {}

func default_avatar() -> Dictionary:
	var smp := grade() >= 7
	return {"skin": 1, "face": 0, "hair": "short", "hair_color": "#2b1d14", "uniform": "smp" if smp else "sd", "shirt": "#ffffff", "pants": "#1f3a8a" if smp else "#c81e1e", "accessory": "none", "gender": "f" if str(child().get("gender", "")) == "f" else "m"}

func record(action: String, data: Dictionary = {}) -> Array:
	var rewards := Quests.record(profile, action, data)
	if not rewards.is_empty():
		for r in rewards:
			Bridge.send("reward", r)
		rewards_earned.emit(rewards)
	mark_profile()
	return rewards

func mark_profile() -> void:
	_profile_dirty = true

func flush_profile() -> void:
	if _profile_dirty:
		_profile_dirty = false
		Bridge.send("profile", {"profile": profile})

func _process(delta: float) -> void:
	_save_timer += delta
	if _save_timer > 20.0:
		_save_timer = 0.0
		flush_profile()
	var cap := 30 if (calm or str(settings.get("quality", "auto")) == "low") and not benchmarking else 0
	if Engine.max_fps != cap:
		Engine.max_fps = cap
		_fps_samples.clear()
		_fps_timer = 0.0
	if settings.get("quality", "auto") == "auto" and cap == 0 and not benchmarking:
		_auto_quality(delta)

func _auto_quality(delta: float) -> void:
	_fps_timer += delta
	if _fps_timer < 1.0:
		return
	_fps_timer = 0.0
	_fps_samples.append(Engine.get_frames_per_second())
	if _fps_samples.size() < 8:
		return
	var avg := 0.0
	for f in _fps_samples:
		avg += f
	avg /= _fps_samples.size()
	_fps_samples.clear()
	if avg < 27.0 and quality != "low":
		set_quality_level("balanced" if quality == "high" else "low")
	elif avg > 57.0 and quality == "low":
		set_quality_level("balanced")

func initial_quality() -> String:
	var q := str(settings.get("quality", "auto"))
	if q != "auto":
		return q
	if OS.has_feature("mobile"):
		var mem := OS.get_memory_info()
		var total := int(mem.get("physical", 0))
		if total > 0 and total < 3 * 1024 * 1024 * 1024:
			return "low"
		return "balanced"
	return "high"

func set_quality_level(q: String) -> void:
	quality = q
	quality_changed.emit(q)

func set_setting(key: String, value) -> void:
	settings[key] = value
	if key == "quality":
		set_quality_level(initial_quality() if value == "auto" else str(value))
	_save_settings()
	settings_changed.emit()

func _load_settings() -> void:
	var path := "user://settings.json"
	if FileAccess.file_exists(path):
		var d = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(d) == TYPE_DICTIONARY:
			for k in d:
				settings[k] = d[k]
	var ctx_settings = context.get("settings", {})
	if typeof(ctx_settings) == TYPE_DICTIONARY:
		for k in ctx_settings:
			settings[k] = ctx_settings[k]

func _save_settings() -> void:
	var f := FileAccess.open("user://settings.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(settings))
	Bridge.send("settings", {"settings": settings})

func _load_fonts() -> void:
	var emoji: FontFile = load("res://fonts/NotoColorEmoji.ttf")
	var arabic: FontFile = load("res://fonts/AmiriQuran.ttf")
	font = load("res://fonts/PlusJakartaSans-Medium.ttf")
	font_bold = load("res://fonts/PlusJakartaSans-Bold.ttf")
	for f in [font, font_bold]:
		if f:
			f.fallbacks = [emoji, arabic]
	var theme := Theme.new()
	theme.default_font = font
	theme.default_font_size = int(26 * float(settings.get("text_scale", 1.0)))
	get_tree().root.theme = theme

func color(hex: String, fallback: Color = Color.WHITE) -> Color:
	return Color.from_string(hex, fallback)

func xp() -> int:
	return int(profile.get("xp", 0))

func level() -> int:
	return Quests.level(xp())
