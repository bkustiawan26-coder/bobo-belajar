class_name Quests
extends RefCounted

const XP_LESSON := 30
const XP_CORRECT := 2
const XP_PASS := 20
const XP_PERFECT := 10
const XP_MINIGAME := 5

const AREAS := ["plaza", "math", "science", "language", "social", "library", "hall"]

const ACHIEVEMENTS := [
	{"key": "first_step", "title": "Langkah Pertama", "desc": "Masuk ke Dunia Belajar BOBO.", "icon": "👣"},
	{"key": "first_lesson", "title": "Pelajaran Pertama", "desc": "Menyelesaikan satu pelajaran sampai asesmen.", "icon": "📘"},
	{"key": "explorer", "title": "Penjelajah Sekolah", "desc": "Mengunjungi ketujuh area sekolah.", "icon": "🧭"},
	{"key": "sharp_mind", "title": "Pikiran Tajam", "desc": "Menjawab 10 soal dengan benar.", "icon": "💡"},
	{"key": "perfect", "title": "Nilai Sempurna", "desc": "Mendapat nilai 100 di asesmen pelajaran.", "icon": "🌟"},
	{"key": "persistent", "title": "Rajin Belajar", "desc": "Belajar di Dunia BOBO pada 3 hari berbeda.", "icon": "📅"},
	{"key": "scholar", "title": "Cendekia Muda", "desc": "Menyelesaikan pelajaran di 3 gedung berbeda.", "icon": "🎓"},
	{"key": "curious", "title": "Selalu Ingin Tahu", "desc": "Bertanya kepada guru sebanyak 5 kali.", "icon": "❓"},
]

const DAILY_POOL := [
	{"key": "lesson_any", "title": "Selesaikan 1 pelajaran", "target": 1, "xp": 30},
	{"key": "correct_5", "title": "Jawab 5 soal dengan benar", "target": 5, "xp": 20},
	{"key": "ask_teacher", "title": "Tanyakan sesuatu kepada guru", "target": 1, "xp": 10},
	{"key": "observe_1", "title": "Amati satu peraga 3D sampai selesai", "target": 1, "xp": 10},
	{"key": "challenge_1", "title": "Selesaikan satu tantangan", "target": 1, "xp": 15},
]

static func ensure(profile: Dictionary) -> Dictionary:
	if not profile.has("xp"):
		profile["xp"] = 0
	if not profile.has("badges"):
		profile["badges"] = []
	if not profile.has("inventory"):
		profile["inventory"] = []
	if not profile.has("stats"):
		profile["stats"] = {}
	var st: Dictionary = profile["stats"]
	for k in ["correct", "lessons", "asks", "observes", "challenges", "perfects"]:
		if not st.has(k):
			st[k] = 0
	for k in ["visited", "days", "buildings_done", "lessons_done"]:
		if not st.has(k):
			st[k] = []
	if not profile.has("daily"):
		profile["daily"] = {}
	if not profile.has("subject_missions"):
		profile["subject_missions"] = {}
	return profile

static func level(xp: int) -> int:
	return int(floor(sqrt(float(xp) / 50.0))) + 1

static func xp_for_level(lv: int) -> int:
	return (lv - 1) * (lv - 1) * 50

static func daily_for(date: String, buildings: Array) -> Array:
	var hseed := 0
	for c in date.to_utf8_buffer():
		hseed = (hseed * 31 + c) % 1000003
	var pool: Array = DAILY_POOL.duplicate(true)
	if not buildings.is_empty():
		var b: Dictionary = buildings[hseed % buildings.size()]
		pool.append({"key": "lesson_in:%s" % b["key"], "title": "Selesaikan 1 pelajaran di %s" % b["title"], "target": 1, "xp": 25})
	var out := []
	var idx := hseed
	while out.size() < 3 and not pool.is_empty():
		idx = (idx * 1103515245 + 12345) % 2147483647
		out.append(pool.pop_at(idx % pool.size()))
	return out

static func roll_day(profile: Dictionary, date: String, buildings: Array) -> void:
	ensure(profile)
	var d: Dictionary = profile["daily"]
	if d.get("date", "") != date:
		profile["daily"] = {"date": date, "missions": daily_for(date, buildings), "progress": {}, "done": []}
	var days: Array = profile["stats"]["days"]
	if not days.has(date):
		days.append(date)

static func _progress(profile: Dictionary, key: String, amount: int) -> Array:
	var rewards := []
	var d: Dictionary = profile["daily"]
	for m in d.get("missions", []):
		if m["key"] != key or d["done"].has(key):
			continue
		var p: int = int(d["progress"].get(key, 0)) + amount
		d["progress"][key] = p
		if p >= int(m["target"]):
			d["done"].append(key)
			profile["xp"] = int(profile["xp"]) + int(m["xp"])
			rewards.append({"kind": "quest", "key": key, "title": m["title"], "xp": int(m["xp"])})
	return rewards

static func _badge(profile: Dictionary, key: String) -> Array:
	if profile["badges"].has(key):
		return []
	profile["badges"].append(key)
	for a in ACHIEVEMENTS:
		if a["key"] == key:
			return [{"kind": "badge", "key": key, "title": a["title"], "icon": a["icon"]}]
	return []

static func record(profile: Dictionary, action: String, data: Dictionary = {}) -> Array:
	ensure(profile)
	var st: Dictionary = profile["stats"]
	var out := []
	match action:
		"enter":
			out += _badge(profile, "first_step")
		"visit":
			var area: String = data.get("area", "")
			if area != "" and not st["visited"].has(area):
				st["visited"].append(area)
			var all := true
			for a in AREAS:
				if not st["visited"].has(a):
					all = false
			if all:
				out += _badge(profile, "explorer")
		"correct":
			st["correct"] = int(st["correct"]) + 1
			if data.get("first_try", true):
				profile["xp"] = int(profile["xp"]) + XP_CORRECT
			out += _progress(profile, "correct_5", 1)
			if int(st["correct"]) >= 10:
				out += _badge(profile, "sharp_mind")
		"minigame":
			profile["xp"] = int(profile["xp"]) + XP_MINIGAME
			st["minigames"] = int(st.get("minigames", 0)) + 1
		"story":
			st["stories"] = int(st.get("stories", 0)) + 1
		"ask":
			st["asks"] = int(st["asks"]) + 1
			out += _progress(profile, "ask_teacher", 1)
			if int(st["asks"]) >= 5:
				out += _badge(profile, "curious")
		"observe":
			st["observes"] = int(st["observes"]) + 1
			out += _progress(profile, "observe_1", 1)
		"challenge":
			st["challenges"] = int(st["challenges"]) + 1
			out += _progress(profile, "challenge_1", 1)
		"lesson":
			var lid := int(data.get("lesson_id", 0))
			var building: String = data.get("building", "")
			var score := int(data.get("score", 0))
			var first: bool = not st["lessons_done"].has(lid)
			if first:
				st["lessons_done"].append(lid)
				st["lessons"] = int(st["lessons"]) + 1
				profile["xp"] = int(profile["xp"]) + XP_LESSON
			if score >= 70:
				profile["xp"] = int(profile["xp"]) + (XP_PASS if first else 0)
			if score >= 100:
				st["perfects"] = int(st["perfects"]) + 1
				if first:
					profile["xp"] = int(profile["xp"]) + XP_PERFECT
				out += _badge(profile, "perfect")
			if building != "" and not st["buildings_done"].has(building):
				st["buildings_done"].append(building)
			out += _progress(profile, "lesson_any", 1)
			out += _progress(profile, "lesson_in:%s" % building, 1)
			out += _badge(profile, "first_lesson")
			if st["buildings_done"].size() >= 3:
				out += _badge(profile, "scholar")
			var sm: Dictionary = profile["subject_missions"]
			sm[building] = int(sm.get(building, 0)) + (1 if first else 0)
			if int(sm[building]) == 3 and first:
				var item := "piala_%s" % building
				if not profile["inventory"].has(item):
					profile["inventory"].append(item)
					out.append({"kind": "item", "key": item, "title": "Piala %s" % building})
	if st["days"].size() >= 3:
		out += _badge(profile, "persistent")
	return out
