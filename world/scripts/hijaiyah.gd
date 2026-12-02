class_name Hijaiyah
extends RefCounted

const LETTERS := [
	["alif", "ا", "Alif", "tidak bertitik, berdiri tegak"],
	["ba", "ب", "Ba", "satu titik di bawah"],
	["ta", "ت", "Ta", "dua titik di atas"],
	["tsa", "ث", "Tsa", "tiga titik di atas"],
	["jim", "ج", "Jim", "satu titik di dalam bawah"],
	["hha", "ح", "Ḥa", "tidak bertitik"],
	["kha", "خ", "Kha", "satu titik di atas"],
	["dal", "د", "Dal", "tidak bertitik"],
	["dzal", "ذ", "Dzal", "satu titik di atas"],
	["ra", "ر", "Ra", "tidak bertitik"],
	["zai", "ز", "Zai", "satu titik di atas"],
	["sin", "س", "Sin", "bergerigi tiga, tidak bertitik"],
	["syin", "ش", "Syin", "tiga titik di atas"],
	["shad", "ص", "Shad", "tidak bertitik"],
	["dhad", "ض", "Dhad", "satu titik di atas"],
	["tha", "ط", "Tha", "tidak bertitik"],
	["zha", "ظ", "Zha", "satu titik di atas"],
	["ain", "ع", "'Ain", "tidak bertitik"],
	["ghain", "غ", "Ghain", "satu titik di atas"],
	["fa", "ف", "Fa", "satu titik di atas"],
	["qaf", "ق", "Qaf", "dua titik di atas"],
	["kaf", "ك", "Kaf", "tidak bertitik"],
	["lam", "ل", "Lam", "tidak bertitik"],
	["mim", "م", "Mim", "tidak bertitik"],
	["nun", "ن", "Nun", "satu titik di atas"],
	["wau", "و", "Wau", "tidak bertitik"],
	["ha", "ه", "Ha", "tidak bertitik, bulat"],
	["hamzah", "ء", "Hamzah", "kecil seperti kepala 'ain"],
	["ya", "ي", "Ya", "dua titik di bawah"],
]

static var _player: AudioStreamPlayer

static func by_key(key: String) -> Array:
	for l in LETTERS:
		if l[0] == key:
			return l
	return []

static func play(owner: Node, key: String) -> bool:
	var path := "res://audio/hijaiyah/%s.mp3" % key
	if not ResourceLoader.exists(path):
		return false
	if _player == null or not is_instance_valid(_player):
		_player = AudioStreamPlayer.new()
		_player.bus = "Master"
		owner.get_tree().root.add_child(_player)
	Bridge.stop_speaking()
	_player.stream = load(path)
	_player.play()
	return true

static func quiz_round(rng: RandomNumberGenerator, avoid: String = "") -> Dictionary:
	var pool := LETTERS.duplicate()
	var answer: Array = pool[rng.randi_range(0, pool.size() - 1)]
	while answer[0] == avoid:
		answer = pool[rng.randi_range(0, pool.size() - 1)]
	var options := [answer]
	while options.size() < 4:
		var o: Array = pool[rng.randi_range(0, pool.size() - 1)]
		if not options.has(o):
			options.append(o)
	for i in range(options.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = options[i]
		options[i] = options[j]
		options[j] = tmp
	return {"answer": answer, "options": options}

static func order_round(rng: RandomNumberGenerator) -> Dictionary:
	var i := rng.randi_range(0, LETTERS.size() - 2)
	var answer: Array = LETTERS[i + 1]
	var options := [answer]
	while options.size() < 3:
		var o: Array = LETTERS[rng.randi_range(0, LETTERS.size() - 1)]
		if not options.has(o) and o != LETTERS[i]:
			options.append(o)
	options.shuffle()
	return {"prev": LETTERS[i], "answer": answer, "options": options}
