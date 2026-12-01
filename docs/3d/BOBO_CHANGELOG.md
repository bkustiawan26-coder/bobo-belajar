# Changelog — BOBO Belajar 3D

## 1.0.0 — 1 Desember 2026
- Aplikasi baru terpisah dari BOBO Belajar 1.10.2: `id.bobo.bobo_belajar3d`, nama "BOBO Belajar 3D".
- Dunia Belajar 3D (Godot 4.4.1): sekolah dengan alun-alun dan 6 gedung, guru NPC, avatar, kamera orang pertama/ketiga, kontrol sentuh.
- Unit belajar 6 tahap dengan peraga pecahan 3D, tutor offline berbasis materi, misi harian, XP, lencana, Paspor Belajar.
- Perombakan visual: pencahayaan, material bertekstur, gedung beridentitas, kelas detail, karakter beranimasi, lingkungan hidup, HUD baru.
- Istilah "kampus" diganti "sekolah" di seluruh teks.
- Layar penuh imersif di Android; tiang lampu bertumbukan.
- Dashboard orang tua menampilkan hasil Dunia 3D; data dunia ikut cadangan.
- APK dipecah per ABI dengan pustaka native terkompresi (308 MB → 58 MB untuk arm64).
- CI: uji headless Godot, build Android, autotest emulator dengan metrik dan tangkapan layar.
