# Skema data

Penyimpanan tetap `LocalStore` (dokumen JSON per koleksi). Perubahan hanya **aditif**:

| Koleksi baru | Kunci | Isi |
|---|---|---|
| `world_events` | id event (UUID dari Godot) | log audit lokal: tipe, waktu, child_id, ringkasan (idempotensi impor) |
| `world_profiles` | child_id | profil game: XP, lencana, inventori, misi, avatar, pengaturan, waktu belajar per hari |
| `world_results` | `child_id\|topic_id` | hasil asesmen unit 3D: skor terakhir/terbaik, lulus, jumlah percobaan |

Jawaban di dunia 3D disimpan ke koleksi `attempts` yang sama (source `dunia3d`) lewat endpoint latihan yang sudah ada, dan pelajaran tuntas ke `progress` yang sama, jadi satu sumber kebenaran dengan Mode Klasik. XP/lencana tidak pernah menyentuh `attempts`, `progress`, atau `sessions`.

Format cadangan tetap `backup_format: 1`. Cadangan dari 1.10.2 (tanpa koleksi dunia) bisa dipulihkan; diuji di `test/world_engine_test.dart`.
