import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BUILDINGS = {
    "Matematika": "math",
    "IPAS": "science",
    "IPA": "science",
    "Bahasa Indonesia": "language",
    "Bahasa Inggris": "language",
    "Bahasa Sunda": "language",
    "IPS": "social",
    "Pendidikan Pancasila": "social",
}
GRADABLE = {"mc", "tf", "fill", "multi"}


def build(grade: int, start_topic: int = 0) -> dict:
    d = json.loads((ROOT / "mobile/assets/content/bobo-content.json").read_text(encoding="utf-8"))
    chapters = {c["id"]: c for c in d["chapters"]}
    by_topic_lessons = {}
    for l in d["lessons"]:
        by_topic_lessons.setdefault(l["topic_id"], []).append(l)
    by_topic_q = {}
    for q in d["questions"]:
        if q.get("usage") == "practice" and q["type"] in GRADABLE:
            by_topic_q.setdefault(q["topic_id"], []).append(q)
    subjects = []
    for s in sorted([s for s in d["subjects"] if s["grade"] == grade], key=lambda s: (s.get("sort_order", 0), s["id"])):
        chs = sorted([c for c in d["chapters"] if c["subject_id"] == s["id"]], key=lambda c: c["number"])
        topics = []
        for c in chs:
            for t in sorted([t for t in d["topics"] if t["chapter_id"] == c["id"]], key=lambda t: (t.get("sort_order", 0), t["id"])):
                lessons = sorted(by_topic_lessons.get(t["id"], []), key=lambda l: l["id"])
                unit = {}
                if lessons:
                    l = lessons[0]
                    unit = {"lesson": {"id": l["id"], "title": l["title"], "blocks": l["blocks"]}, "questions": by_topic_q.get(t["id"], [])}
                topics.append({"id": t["id"], "title": t["title"], "chapter": c.get("title", ""), "semester": c.get("semester", 1), "mastery": 0.0, "completed": False, "unit": unit})
        subjects.append({"id": s["id"], "name": s["name"], "building": BUILDINGS.get(s["name"], "library"), "topics": topics})
    return {
        "contract": 1,
        "child": {"id": "contoh", "nickname": "Raka", "grade": grade, "gender": "m"},
        "date": "2026-12-01",
        "subjects": subjects,
        "profile": {},
        "settings": {},
        "start": {"topic_id": start_topic} if start_topic else {},
    }


if __name__ == "__main__":
    grade = int(sys.argv[1]) if len(sys.argv) > 1 else 4
    out = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT / "world/dev/sample_context.json"
    start = int(sys.argv[3]) if len(sys.argv) > 3 and sys.argv[3].isdigit() else 0
    ctx = build(grade, start)
    if "--autotest" in sys.argv:
        ctx["autotest"] = True
        ctx["autotest_delay"] = 1.5
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(ctx, ensure_ascii=False), encoding="utf-8")
    print(out, sum(len(s["topics"]) for s in ctx["subjects"]), out.stat().st_size)
