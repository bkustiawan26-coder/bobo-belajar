class_name Tutor
extends RefCounted

const STOP := ["yang", "dan", "di", "ke", "dari", "itu", "ini", "apa", "apakah", "bagaimana", "kenapa", "mengapa", "adalah", "untuk", "dengan", "aku", "saya", "kamu", "bu", "pak", "guru", "tolong", "jelaskan", "lagi", "dong", "ya", "sih", "tidak", "bisa", "berapa", "maksudnya", "contoh", "contohnya", "beri", "kasih"]

var passages: Array = []
var provider: Callable = Callable()

func _init(topic: Dictionary) -> void:
	var unit: Dictionary = topic.get("unit", {})
	var lesson: Dictionary = unit.get("lesson", {})
	for b in lesson.get("blocks", []):
		var kind := str(b.get("kind", ""))
		var t := str(b.get("text", "")) if b.get("text") != null else ""
		for line in Teaching.split_lines(t, 220):
			passages.append({"kind": kind, "text": line})
		if b.get("points") != null:
			for p in b["points"]:
				passages.append({"kind": kind, "text": str(p)})
	for q in unit.get("questions", []):
		var ex := str(q.get("explanation", "")) if q.get("explanation") != null else ""
		if ex != "" and str(q.get("usage", "practice")) == "practice":
			passages.append({"kind": "Pembahasan", "text": "%s %s" % [str(q.get("body", "")), ex], "example": true})

static func words(text: String) -> Array:
	var re := RegEx.new()
	re.compile("[\\p{L}\\p{N}/]+")
	var out := []
	for m in re.search_all(text.to_lower()):
		var w := m.get_string()
		if w.length() > 2 and not STOP.has(w):
			out.append(w)
	return out

func search(question: String, limit: int = 2) -> Array:
	var q := words(question)
	var scored := []
	for p in passages:
		var hay := str(p["text"]).to_lower()
		var s := 0.0
		for w in q:
			if hay.contains(w):
				s += 1.0 + min(w.length(), 8) * 0.1
		if s > 0:
			scored.append({"p": p, "s": s})
	scored.sort_custom(func(a, b): return a["s"] > b["s"])
	var out := []
	for x in scored.slice(0, limit):
		out.append(x["p"])
	return out

func explain_again() -> String:
	for p in passages:
		if p["kind"] == "Ringkasan":
			return "Coba kita lihat dari sisi lain. %s" % p["text"]
	return "Coba kita ulangi pelan-pelan. %s" % (passages[0]["text"] if not passages.is_empty() else "")

func another_example(seen: int) -> String:
	var ex := []
	for p in passages:
		if p.get("example", false) or p["kind"] == "Contoh":
			ex.append(p["text"])
	if ex.is_empty():
		return "Untuk materi ini belum ada contoh tambahan. Coba ulangi penjelasan guru, ya."
	return "Contoh lain: %s" % ex[seen % ex.size()]

func why_wrong(q: Dictionary, response: Dictionary) -> String:
	var parts := []
	var right := Teaching.answer_text(q)
	if right != "":
		parts.append("Jawaban yang tepat adalah %s." % right)
	if str(q.get("mistake_hint", "")) != "" and q.get("mistake_hint") != null:
		parts.append(str(q["mistake_hint"]))
	if str(q.get("explanation", "")) != "" and q.get("explanation") != null:
		parts.append(str(q["explanation"]))
	if parts.is_empty():
		parts.append(Teaching.hint(q, 0))
	return " ".join(parts)

func answer(question: String) -> Dictionary:
	if provider.is_valid():
		var r = provider.call(question, passages)
		if typeof(r) == TYPE_STRING and str(r).strip_edges() != "":
			return {"text": str(r), "grounded": true, "source": "ai"}
	var hits := search(question)
	if hits.is_empty():
		return {"text": "Ibu/Bapak belum menemukan jawabannya di materi pelajaran ini. Coba tanyakan dengan kata lain, atau tanyakan kepada guru dan orang tuamu, ya.", "grounded": false, "source": "materi"}
	var lines := []
	for h in hits:
		lines.append(str(h["text"]))
	return {"text": "Menurut materi pelajaran: %s" % " ".join(lines), "grounded": true, "source": "materi"}
