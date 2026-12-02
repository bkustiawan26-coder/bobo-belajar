# BOBO Belajar 3D 1.1.0

## Baru untuk anak
- **Ruang Mengaji**: gedung baru (di peta, jalan dari alun-alun). Dinding 29 huruf hijaiyah yang bisa diketuk untuk mendengar bunyinya, permainan *Tebak bunyi huruf* dan *Huruf berikutnya* bersama Bu Aisyah.
- **Pojok Saya**: kamar pribadi yang bisa dihias (poster, karpet, tanaman, lampu, rak buku, bola dunia, lemari piala, bintang langit-langit). Hiasan terbuka saat level naik dan tidak memengaruhi nilai.
- **Mini-game** (2–3 menit): Lompat Berhitung, Pecahan Senilai, Cari Huruf.
- **Pojok Cerita**: 5 buku bergambar yang dibacakan BOBO, offline. Bisa dari Menu atau lewat Bu Laila di Perpustakaan.
- **Peraga 3D baru**: kubus/balok yang bisa dibuka jadi jaring-jaring, jam analog, garis bilangan dengan katak, tata surya, daur air, dan jenis sudut. Muncul otomatis di tahap *Amati* untuk topik yang cocok.
- **Tutorial interaktif** saat pertama masuk (joystick, geser kamera, lompat, menu), bisa diulang dari Menu.

## UI/UX
- Bar atas ringkas: Misi, Peta, Avatar, dan **☰ Menu** untuk sisanya.
- Panel pelajaran bisa **dikecilkan** (tombol ⌄) agar peraga terlihat penuh, dan ada tombol **🔁 ulangi suara guru**.
- Notifikasi muncul **satu per satu** di pojok kanan atas.
- Peringatan sekali bila HP belum punya suara TTS Bahasa Indonesia.
- Emoji di teks biasa kini tampil (sebelumnya sebagian jadi kotak).

## Orang tua
- **Pindah data otomatis** dari BOBO Belajar (perlu BOBO Belajar 1.10.3) di HP yang sama.
- Laporan Dunia 3D: waktu per gedung, topik yang sering salah, saran topik berikutnya, Ruang Mengaji, mini-game, cerita yang selesai dibaca, dan hasil uji performa HP.

## Performa
- **Uji performa** di Menu: BOBO berjalan sendiri dengan 3 profil grafis lalu menyarankan profil terbaik untuk HP.
- Dibatasi 30 FPS saat pelajaran/jendela terbuka dan di profil Hemat (hemat baterai, HP tidak panas).
- Pemanasan shader di layar "Menyiapkan sekolah…" agar tidak patah-patah saat pertama melihat gedung.
- Tekstur prosedural disimpan di cache setelah dibuat pertama kali.
- Mesin Godot ramping (tanpa modul yang tidak dipakai) bila build template ramping tersedia; lihat PERFORMANCE_REPORT.md.

# BOBO Belajar 3D 1.0.1

Perbaikan UI dari uji di HP: jendela tidak lagi bertumpuk dengan panel pelajaran, semua jendela bisa ditutup (×, ketuk luar, tombol Kembali), tombol tidak menyempit, jendela Tanya guru ditata ulang, kamera pelajaran pas di tablet. Detail: BOBO_CHANGELOG.md.

# BOBO Belajar 3D 1.0.0

Aplikasi terpisah dari BOBO Belajar 1.10.x (app id `id.bobo.bobo_belajar3d`). Keduanya bisa terpasang bersamaan di satu HP.

## Baru
- Dunia Belajar 3D (Godot 4.4.1): alun-alun, 6 gedung beridentitas (Matematika, Sains, Bahasa, IPS & Pancasila, Perpustakaan Digital, Aula Prestasi), kelas detail.
- Guru NPC per gedung (Bu Sari, Pak Budi, Bu Rina, Pak Dimas, Bu Laila, Pak Yusuf) dan pemandu BOBO.
- Unit belajar 6 tahap: Jelajahi, Penjelasan, Amati peraga 3D, Latihan adaptif, Tantangan, Penilaian. Peraga pecahan 3D sebagai contoh utuh.
- Tutor offline yang menjawab hanya dari materi pelajaran; tanpa AI cloud.
- Misi harian, XP, level, 8 lencana, Paspor Belajar, kustomisasi avatar.
- Kamera orang ketiga/pertama, joystick, mode kidal, ukuran teks, profil grafis Otomatis/Tinggi/Seimbang/Hemat.
- Dashboard orang tua: ringkasan sesi dan hasil Dunia 3D, terpisah dari hadiah.
- Semua fitur 1.10.2 tetap ada (materi Kelas 1–9, hijaiyah, Tutor, cadangan/pulihkan).

## Teknis
- Jawaban di dunia 3D dinilai ulang oleh mesin penilaian yang sama dengan aplikasi (sumber `dunia3d`).
- Data dunia disimpan di koleksi baru `world_events`, `world_profiles`, `world_results`, ikut dicadangkan.
- APK per arsitektur (arm64-v8a, armeabi-v7a); AAB untuk Play Store.
