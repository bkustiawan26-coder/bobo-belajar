# Arsitektur BOBO Belajar 3D

```
Aplikasi Flutter (proses utama)                         Proses :world (Godot 4.4.1)
┌──────────────────────────────┐   Intent + file        ┌──────────────────────────────┐
│ UI Klasik + Kartu Dunia 3D    │ ─ context.json ──────▶ │ WorldActivity (GodotActivity) │
│ WorldBridge (MethodChannel)   │                        │ BoboBridge (GodotPlugin)      │
│ LocalEngine                   │ ◀─ events.jsonl ─────  │ Bridge.gd → Game.gd           │
│  ├ GET  world/context         │   (append per event)   │ Campus · Player · NPC · HUD   │
│  ├ POST world/events (idempot)│                        │ Teaching · Tutor · Quests     │
│  └ GET  children/*/world      │ ◀─ setResult(summary)  │ LessonUI · Activity3D         │
│ LocalStore (sqflite)          │                        └──────────────────────────────┘
└──────────────────────────────┘
```

Modul: Aplikasi BOBO (Flutter), Learning World (`world/`), Godot World Engine (`world.pck` + godot-lib 4.4.1), Android Integration Gateway (`MainActivity`, `WorldActivity`, `BoboBridge`, `WorldFiles`), Teacher Intelligence (`npc.gd`, `tutor.gd`), Learning Engine (`teaching.gd`), Quest & Achievement (`quests.gd`), Shared Progress Repository (`LocalEngine.importWorldEvents`), Local Persistence (`LocalStore`).

Kontrak data v1: konteks `{contract, child, date, subjects[{id,name,building,topics[{id,title,semester,mastery,completed,unit{lesson,questions}}]}], profile, settings, start}`; event `{id, contract, type, at, child_id, ...}` dengan tipe `answer`, `lesson_completed`, `unit_result`, `profile`, `avatar`, `settings`, `session`, `reward`, `ask`, `stage`, `challenge`, `unit_start`, `enter`, `pause`, `session_start`, `autotest`. Godot tidak pernah menulis ke database; semua lewat `POST world/events` yang memvalidasi soal, kelas, dan kontrak.
