# Cadangan dan pemulihan

## Data aplikasi
- Format cadangan tetap `backup_format: 1` (sama dengan 1.10.x).
- Koleksi yang dicadangkan: `children`, `attempts`, `progress`, `reviews`, `sessions`, `activity`, `recs`, `tutor`, serta koleksi baru `world_events`, `world_profiles`, `world_results`.
- Cadangan dari 1.10.x bisa dipulihkan ke BOBO Belajar 3D; koleksi dunia 3D dimulai kosong.
- Cadangan dari BOBO Belajar 3D bisa dipulihkan ke 1.10.x; koleksi dunia 3D diabaikan.

Cara: Mode Orang Tua → Data & privasi → **Buat cadangan** / **Pulihkan dari cadangan**.

## Data dunia 3D di HP
- Event dunia ditulis ke `files/world/events.jsonl` dan diimpor saat aplikasi utama dibuka lagi. Event ber-ID unik, jadi impor ulang tidak menggandakan data.
- Pengaturan dunia (kualitas, kamera, suara) ada di `user://settings.json` milik proses dunia; tidak perlu dicadangkan.

## Kode sumber
- Repo GitHub, branch `3d/main` (1.10.x tetap di `main`).
- Bundle git sebelum pekerjaan 3D: `backup/bobo-belajar-1.10.2.bundle`. Pulihkan dengan `git clone bobo-belajar-1.10.2.bundle`.
