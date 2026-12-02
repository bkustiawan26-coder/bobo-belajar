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
