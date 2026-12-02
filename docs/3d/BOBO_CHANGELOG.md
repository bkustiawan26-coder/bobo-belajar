# Changelog — BOBO Belajar 3D

## 1.1.0 — 2 Desember 2026
- Ruang Mengaji (gedung ke-7): 29 kartu huruf hijaiyah bersuara, Tebak bunyi huruf, Huruf berikutnya, guru Bu Aisyah.
- Pojok Saya (8 slot hiasan berdasarkan level), 3 mini-game (Lompat Berhitung, Pecahan Senilai, Cari Huruf), Pojok Cerita (5 buku dibacakan).
- 6 peraga 3D per topik: bangun ruang + jaring-jaring, jam, garis bilangan, tata surya, daur air, sudut.
- UI: menu ☰, notifikasi bergiliran, panel pelajaran bisa dikecilkan, ulangi suara guru, tutorial interaktif, peringatan TTS, emoji di teks biasa diperbaiki.
- Pindah data otomatis dari BOBO Belajar 1.10.3; laporan orang tua per gedung, topik sering salah, saran topik, kegiatan lain, uji performa.
- Performa: Uji performa, batas 30 FPS saat tenang, pemanasan shader, cache tekstur, mesin Godot ramping (arm64 69 → 48 MB).

## 1.0.1 — 2 Desember 2026
- Perbaikan tumpukan UI: panel pelajaran tidak lagi menimpa jendela "Tanya guru", dialog Jeda, atau panel lain. Panel pelajaran disembunyikan sementara saat jendela lain terbuka.
- Jendela selalu bisa ditutup: tombol ×, ketuk area gelap di luar jendela, tombol Kembali Android, Esc di desktop.
- Tombol tidak lagi menyempit jadi batang (Tanya guru, Jeda, pilihan Tanya guru, tombol Pengaturan).
- Jendela Tanya guru ditata ulang: kolom tanya di atas (tidak tertutup keyboard), jawaban guru dalam balon, tombol "Kembali ke pelajaran".
- Kolom isian bergaya terang; slider Pengaturan lebih besar untuk jari anak.
- Kamera pelajaran menyesuaikan layar 4:3 (tablet) agar semua bola cahaya terlihat.
- Peta sekolah tidak terpotong di layar pendek.
- 7 uji UI baru (total 76 uji Godot).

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
