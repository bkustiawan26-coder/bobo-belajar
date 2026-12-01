class_name Teaching
extends RefCounted

const STAGES := ["explore", "explain", "observe", "practice", "challenge", "assessment"]
const STAGE_TITLES := {
	"explore": "Jelajahi",
	"explain": "Penjelasan",
	"observe": "Amati",
	"practice": "Latihan",
	"challenge": "Tantangan",
	"assessment": "Asesmen",
}
const GRADABLE := ["mc", "tf", "fill", "multi"]
const LEVELS := {"mudah": 0, "sedang": 1, "menantang": 2}
const PASS_SCORE := 70

var topic: Dictionary
var lesson: Dictionary
var questions: Array = []
var stage_index := 0
var used: Dictionary = {}
var level := 0
var streak := 0
var practice_log: Array = []
var assessment_items: Array = []
var assessment_answers: Dictionary = {}

func _init(t: Dictionary) -> void:
	topic = t
	var unit: Dictionary = t.get("unit", {})
	lesson = unit.get("lesson", {})
	for q in unit.get("questions", []):
		if GRADABLE.has(str(q.get("type", ""))):
			questions.append(q)

static func is_fraction_topic(t: Dictionary) -> bool:
	var title := str(t.get("title", "")).to_lower()
	return title.contains("pecahan") and not title.contains("desimal") and not title.contains("persen")

func stage() -> String:
	return STAGES[min(stage_index, STAGES.size() - 1)]

func next_stage() -> String:
	stage_index = min(stage_index + 1, STAGES.size())
	return "done" if stage_index >= STAGES.size() else stage()

func is_done() -> bool:
	return stage_index >= STAGES.size()

func blocks(kind: String) -> Array:
	var out := []
	for b in lesson.get("blocks", []):
		if str(b.get("kind", "")) == kind:
			out.append(b)
	return out

static func split_lines(text: String, limit: int = 180) -> Array:
	var out := []
	for para in text.split("\n", false):
		var p := para.strip_edges()
		if p == "":
			continue
		var cur := ""
		for sentence in _sentences(p):
			if cur != "" and (cur.length() + sentence.length()) > limit:
				out.append(cur.strip_edges())
				cur = ""
			cur += sentence + " "
		if cur.strip_edges() != "":
			out.append(cur.strip_edges())
	return out

static func _sentences(p: String) -> Array:
	var out := []
	var cur := ""
	for i in p.length():
		var ch := p[i]
		cur += ch
		if (ch == "." or ch == "!" or ch == "?") and (i + 1 >= p.length() or p[i + 1] == " "):
			out.append(cur.strip_edges())
			cur = ""
	if cur.strip_edges() != "":
		out.append(cur.strip_edges())
	return out

func explore_points() -> Array:
	var pts := []
	for b in blocks("Poin penting"):
		for p in b.get("points", []) if b.get("points") != null else []:
			pts.append(str(p))
	if pts.is_empty():
		for b in blocks("Penjelasan"):
			pts += _sentences(str(b.get("text", "")))
	return pts.slice(0, 3)

func explain_lines() -> Array:
	var out := []
	for kind in ["Penjelasan", "Contoh"]:
		for b in blocks(kind):
			for line in split_lines(str(b.get("text", ""))):
				out.append({"kind": kind, "text": line})
	for b in blocks("Ringkasan"):
		for line in split_lines(str(b.get("text", ""))):
			out.append({"kind": "Ringkasan", "text": line})
	return out

func observe_figure() -> Dictionary:
	for b in lesson.get("blocks", []):
		var f = b.get("figure")
		if typeof(f) == TYPE_DICTIONARY and f.get("type", "") != "activity":
			return f
	for b in lesson.get("blocks", []):
		var f = b.get("figure")
		if typeof(f) == TYPE_DICTIONARY and typeof(f.get("show")) == TYPE_DICTIONARY:
			return f["show"]
	var pts := explore_points()
	var items := []
	for p in pts:
		items.append({"icon": "⭐", "label": p})
	return {"type": "steps", "items": items, "caption": str(topic.get("title", ""))}

func activity() -> Dictionary:
	for b in blocks("Ayo coba"):
		var f = b.get("figure")
		if typeof(f) == TYPE_DICTIONARY and f.get("type", "") == "activity":
			return f
	return {}

func _level_of(q: Dictionary) -> int:
	return int(LEVELS.get(str(q.get("difficulty", "sedang")), 1))

func next_practice() -> Dictionary:
	var best := {}
	var best_gap := 99
	for q in questions:
		var qid := int(q.get("id", 0))
		if used.has(qid):
			continue
		var gap: int = abs(_level_of(q) - level)
		if gap < best_gap:
			best_gap = gap
			best = q
	if not best.is_empty():
		used[int(best["id"])] = true
	return best

func note_practice(q: Dictionary, correct: bool) -> void:
	practice_log.append({"id": q.get("id"), "correct": correct, "level": _level_of(q)})
	if correct:
		streak += 1
		if streak >= 2:
			level = min(level + 1, 2)
			streak = 0
	else:
		streak = 0
		level = max(level - 1, 0)

func challenge_questions(n: int = 2) -> Array:
	var out := []
	var pool := []
	for q in questions:
		if not used.has(int(q["id"])):
			pool.append(q)
	pool.sort_custom(func(a, b): return _level_of(a) > _level_of(b))
	for q in pool.slice(0, n):
		used[int(q["id"])] = true
		out.append(q)
	return out

func build_assessment(n: int = 5) -> Array:
	var pool := []
	for q in questions:
		if not used.has(int(q["id"])):
			pool.append(q)
	if pool.size() < n:
		for q in questions:
			if not pool.has(q):
				pool.append(q)
	pool.sort_custom(func(a, b): return _level_of(a) > _level_of(b) if _level_of(a) != _level_of(b) else int(a["id"]) < int(b["id"]))
	assessment_items = pool.slice(0, n)
	for q in assessment_items:
		used[int(q["id"])] = true
	return assessment_items

func answer_assessment(q: Dictionary, response: Dictionary) -> bool:
	var ok := Teaching.grade(q, response)
	assessment_answers[int(q["id"])] = ok
	return ok

func assessment_score() -> int:
	if assessment_items.is_empty():
		return 0
	var right := 0
	for q in assessment_items:
		if assessment_answers.get(int(q["id"]), false):
			right += 1
	return int(round(100.0 * right / assessment_items.size()))

func mastery() -> float:
	var total := 0.0
	var weight := 0.0
	for p in practice_log:
		total += (1.0 if p["correct"] else 0.0) * (1.0 + 0.25 * p["level"])
		weight += 1.0 + 0.25 * p["level"]
	var prac := total / weight if weight > 0 else 0.0
	var asmt := assessment_score() / 100.0
	return clamp(0.35 * prac + 0.65 * asmt, 0.0, 1.0) if not assessment_items.is_empty() else prac

static func normalize(v) -> String:
	var s := str(v if v != null else "").strip_edges().to_lower().replace(",", ".")
	var re := RegEx.new()
	re.compile("\\s+")
	return re.sub(s, "", true)

static func grade(q: Dictionary, response: Dictionary) -> bool:
	if response.is_empty():
		return false
	var ans: Dictionary = q.get("answer", {}) if typeof(q.get("answer")) == TYPE_DICTIONARY else {}
	match str(q.get("type", "")):
		"mc", "tf":
			return response.has("index") and ans.has("index") and int(response["index"]) == int(ans["index"])
		"multi":
			var got := []
			for v in response.get("indices", []):
				if not got.has(int(v)):
					got.append(int(v))
			var want := []
			for v in ans.get("indices", []):
				if not want.has(int(v)):
					want.append(int(v))
			got.sort()
			want.sort()
			return got == want
		"fill", "short":
			var target := normalize(response.get("text", ""))
			for a in ans.get("accepted", []):
				if normalize(a) == target:
					return true
			return false
	return false

static func answer_text(q: Dictionary) -> String:
	var ans: Dictionary = q.get("answer", {}) if typeof(q.get("answer")) == TYPE_DICTIONARY else {}
	match str(q.get("type", "")):
		"mc", "tf":
			for o in q.get("options", []):
				if int(o.get("index", -1)) == int(ans.get("index", -2)):
					return str(o.get("label", ""))
		"multi":
			var parts := []
			for o in q.get("options", []):
				if ans.get("indices", []).has(int(o.get("index", -1))):
					parts.append(str(o.get("label", "")))
			return ", ".join(parts)
		"fill", "short":
			var acc: Array = ans.get("accepted", [])
			return str(acc[0]) if not acc.is_empty() else ""
	return ""

static func hint(q: Dictionary, step: int) -> String:
	var sc = q.get("scaffold")
	var hints := []
	if typeof(sc) == TYPE_DICTIONARY:
		for s in sc.get("steps", []):
			hints.append(str(s))
		if str(sc.get("example", "")) != "":
			hints.append(str(sc["example"]))
	if str(q.get("mistake_hint", "")) != "" and hints.is_empty():
		hints.append(str(q["mistake_hint"]))
	if hints.is_empty():
		return "Baca soalnya pelan-pelan, lalu ingat kembali penjelasan guru tadi."
	return hints[min(step, hints.size() - 1)]
