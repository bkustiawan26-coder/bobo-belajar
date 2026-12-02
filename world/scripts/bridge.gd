extends Node

signal voice_missing
var voice_warned := false

const CONTRACT := 1

signal event_sent(ev: Dictionary)

var context: Dictionary = {}
var events: Array = []
var native: Object = null
var started_msec := 0
var finished := false

func _ready() -> void:
	started_msec = Time.get_ticks_msec()
	if Engine.has_singleton("BoboBridge"):
		native = Engine.get_singleton("BoboBridge")
	context = _load_context()

func is_native() -> bool:
	return native != null

func _load_context() -> Dictionary:
	var raw := ""
	if native != null:
		raw = str(native.call("context"))
	else:
		var override := OS.get_environment("BOBO_WORLD_CONTEXT")
		var path := override if override != "" else "res://dev/sample_context.json"
		if FileAccess.file_exists(path):
			raw = FileAccess.get_file_as_string(path)
	var parsed = JSON.parse_string(raw) if raw != "" else null
	if typeof(parsed) != TYPE_DICTIONARY:
		return _empty_context()
	var ctx: Dictionary = parsed
	if int(ctx.get("contract", 0)) != CONTRACT:
		push_warning("contract mismatch %s" % str(ctx.get("contract")))
	return ctx

func _empty_context() -> Dictionary:
	return {"contract": CONTRACT, "child": {"id": "tamu", "nickname": "Teman", "grade": 4}, "subjects": [], "profile": {}, "date": Time.get_date_string_from_system()}

func new_id() -> String:
	var b := PackedByteArray()
	for i in 16:
		b.append(randi() % 256)
	b[6] = (b[6] & 0x0f) | 0x40
	b[8] = (b[8] & 0x3f) | 0x80
	var h := b.hex_encode()
	return "%s-%s-%s-%s-%s" % [h.substr(0, 8), h.substr(8, 4), h.substr(12, 4), h.substr(16, 4), h.substr(20, 12)]

func send(type: String, data: Dictionary = {}) -> Dictionary:
	var ev := data.duplicate(true)
	ev["id"] = new_id()
	ev["contract"] = CONTRACT
	ev["type"] = type
	ev["child_id"] = str(context.get("child", {}).get("id", ""))
	ev["at"] = Time.get_datetime_string_from_system(true) + "Z"
	events.append(ev)
	if native != null:
		native.call("event", JSON.stringify(ev))
	event_sent.emit(ev)
	return ev

func session_seconds() -> int:
	return int((Time.get_ticks_msec() - started_msec) / 1000)

func finish(reason: String = "exit") -> void:
	if finished:
		return
	finished = true
	send("session", {"seconds": session_seconds(), "reason": reason})
	if native != null:
		native.call("finish", JSON.stringify({"reason": reason, "events": events.size()}))
	else:
		get_tree().quit()

func has_voice() -> bool:
	return not DisplayServer.tts_get_voices_for_language("id").is_empty()

func speak(text: String, gender: String = "f") -> void:
	if text.strip_edges() == "" or not Game.settings.get("voice", true):
		return
	var voices := DisplayServer.tts_get_voices_for_language("id")
	if voices.is_empty():
		if not voice_warned:
			voice_warned = true
			voice_missing.emit()
		return
	var pick: String = voices[0]
	for v in DisplayServer.tts_get_voices():
		if str(v.get("language", "")).begins_with("id"):
			var n := str(v.get("name", "")).to_lower()
			var male := n.contains("male") and not n.contains("female") or n.contains("idd") or n.contains("ide")
			if (gender == "m") == male:
				pick = str(v.get("id", pick))
				break
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(_spoken(text), pick, 80, 0.85 if gender == "m" else 1.05, 0.95)

func stop_speaking() -> void:
	DisplayServer.tts_stop()

func _spoken(text: String) -> String:
	var t := text
	for pair in [["×", " kali "], ["÷", " dibagi "], ["=", " sama dengan "], ["/", " per "], ["+", " tambah "], ["−", " kurang "]]:
		t = t.replace(pair[0], pair[1])
	var re := RegEx.new()
	re.compile("[^\\p{L}\\p{N}\\s.,!?'\"()-]")
	return re.sub(t, "", true)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		pass
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		send("pause", {"seconds": session_seconds()})
