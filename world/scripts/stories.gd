class_name Stories
extends RefCounted

const BOOKS := [
	{"key": "jujur", "title": "Dompet di Taman", "icon": "👛", "color": Color("#0ea5e9"), "pages": [
		["🌳", "Sore itu Dito bermain di taman dekat rumah. Daunnya hijau, anginnya sejuk."],
		["👛", "Di bawah bangku, Dito melihat dompet cokelat. Isinya uang dan kartu bergambar seorang kakek."],
		["🤔", "\"Uangnya banyak sekali,\" pikir Dito. \"Tapi ini bukan milikku.\""],
		["👮", "Dito membawa dompet itu ke pos satpam taman bersama ibunya."],
		["👴", "Tak lama, seorang kakek datang tergesa-gesa. \"Itu dompet Kakek! Ada obat yang harus Kakek beli.\""],
		["😊", "Kakek tersenyum lega. Dito merasa hatinya hangat. Jujur itu membuat orang lain bahagia, dan diri sendiri juga."],
	]},
	{"key": "bersih", "title": "Kelas Kinclong", "icon": "🧹", "color": Color("#22c55e"), "pages": [
		["🏫", "Hari Senin, kelas 2 terlihat berantakan. Ada kertas di lantai dan kursi tidak rapi."],
		["😟", "\"Kalau kotor, kita jadi malas belajar,\" kata Bu Guru."],
		["🧹", "Sari mengambil sapu. Budi memungut sampah. Rina merapikan buku di rak."],
		["🗑️", "Mereka memisahkan sampah: kertas di tempat biru, sisa makanan di tempat hijau."],
		["✨", "Lima belas menit kemudian, kelas jadi kinclong!"],
		["📚", "Belajar terasa lebih nyaman. Mereka berjanji menjaga kelas bersih setiap hari."],
	]},
	{"key": "hitung", "title": "Kue Ulang Tahun Nina", "icon": "🎂", "color": Color("#f97316"), "pages": [
		["🎂", "Nina berulang tahun. Ibu membuat kue bulat yang besar."],
		["👧👦", "Ada 4 teman yang datang. Bersama Nina, semuanya 5 anak."],
		["🎂", "\"Kita potong jadi 5 bagian sama besar,\" kata Ibu. Setiap anak mendapat 1/5 kue."],
		["🧒", "Lalu datang lagi 3 teman. Sekarang ada 8 anak!"],
		["🍰", "Ibu memotong kue kedua menjadi 8 bagian. Setiap anak mendapat 1/8 kue kedua."],
		["🤗", "Semua kebagian. Berbagi itu menyenangkan, dan pecahan membantu kita membagi dengan adil."],
	]},
	{"key": "tolong", "title": "Payung Kuning Raka", "icon": "☂️", "color": Color("#eab308"), "pages": [
		["🌧️", "Pulang sekolah, hujan turun deras. Raka membuka payung kuningnya."],
		["🧍", "Di gerbang, Lala berdiri kebingungan. Ia lupa membawa payung."],
		["☂️", "\"Ayo sepayung denganku. Rumah kita searah,\" ajak Raka."],
		["👣", "Mereka berjalan pelan, melompati genangan air sambil tertawa."],
		["🏠", "Sampai di rumah Lala, ibunya berterima kasih dan memberi Raka pisang goreng hangat."],
		["💛", "Menolong teman membuat hari hujan terasa cerah."],
	]},
	{"key": "nabung", "title": "Celengan Ayam Bimo", "icon": "🐔", "color": Color("#a855f7"), "pages": [
		["🐔", "Bimo punya celengan berbentuk ayam. Ia ingin membeli bola baru."],
		["🪙", "Setiap hari Bimo menyisihkan Rp2.000 dari uang jajannya."],
		["📅", "Satu minggu ada 7 hari. Seminggu, tabungan Bimo bertambah Rp14.000."],
		["🍭", "Kadang Bimo ingin membeli permen. Tapi ia ingat bolanya dan tetap menabung."],
		["⚽", "Setelah 5 minggu, tabungannya Rp70.000. Cukup untuk membeli bola!"],
		["🎉", "Bimo bangga. Sabar dan rajin menabung membuat impian jadi nyata."],
	]},
]

static func panel(main: Node) -> void:
	var box: VBoxContainer = main.hud.open_modal("📚 Pojok Cerita")
	box.add_child(UI.label("Pilih buku, lalu ketuk 🔊 agar BOBO membacakannya.", 21, Color(0.35, 0.37, 0.45)))
	var read: Array = Game.profile.get("stories_read", [])
	for b in BOOKS:
		var book: Dictionary = b
		var mark := "✅ " if read.has(book["key"]) else ""
		var btn := UI.button("%s %s%s" % [book["icon"], mark, book["title"]], (book["color"] as Color).lerp(Color.WHITE, 0.8), UI.INK, 23, 66)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func(): open_book(main, book, 0))
		box.add_child(btn)

static func open_book(main: Node, book: Dictionary, page: int) -> void:
	var pages: Array = book["pages"]
	var box: VBoxContainer = main.hud.open_modal("%s %s" % [book["icon"], book["title"]])
	var card := UI.panel((book["color"] as Color).lerp(Color.WHITE, 0.85), 22, 20)
	box.add_child(card)
	var v := UI.vbox(10)
	card.add_child(v)
	var pic := UI.label(pages[page][0], 96)
	pic.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(pic)
	var txt := UI.label(pages[page][1], 27, UI.INK)
	v.add_child(txt)
	box.add_child(UI.label("Halaman %d dari %d" % [page + 1, pages.size()], 19, Color(0.45, 0.47, 0.55)))
	var row := UI.hbox(10)
	box.add_child(row)
	var prev := UI.button("◀ Sebelumnya", Color(0.55, 0.57, 0.65), Color.WHITE, 21, 58)
	prev.disabled = page == 0
	prev.pressed.connect(func(): open_book(main, book, page - 1))
	row.add_child(prev)
	var speak := UI.button("🔊 Bacakan", Color("#15803d"), Color.WHITE, 21, 58)
	speak.pressed.connect(func(): Bridge.speak(str(pages[page][1]), "m"))
	row.add_child(speak)
	if page < pages.size() - 1:
		var next := UI.button("Berikutnya ▶", UI.PRIMARY, Color.WHITE, 21, 58)
		next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		next.pressed.connect(func(): open_book(main, book, page + 1))
		row.add_child(next)
	else:
		var done := UI.button("Selesai ✔", UI.GOOD, Color.WHITE, 21, 58)
		done.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		done.pressed.connect(func():
			var read: Array = Game.profile.get("stories_read", [])
			if not read.has(book["key"]):
				read.append(book["key"])
				Game.profile["stories_read"] = read
			Game.record("story", {"key": book["key"]})
			Bridge.send("story", {"key": book["key"], "title": book["title"]})
			panel(main))
		row.add_child(done)
	if Game.settings.get("read_aloud", true):
		Bridge.speak(str(pages[page][1]), "m")
