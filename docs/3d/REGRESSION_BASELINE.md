# Baseline regresi

Titik awal: BOBO Belajar 1.10.2 (commit `862dee4`, bundle `bobo-belajar-1.10.2.bundle`).

| Suite | Isi | Hasil 1.0.0 (CI) |
|---|---|---|
| Flutter `flutter test` | mesin lokal, penilaian, adaptif, konten 1.760 materi, gambar, Tutor hijaiyah, persona, performa, endpoint dunia 3D | 65 lulus |
| Backend `pytest` | API server lama | 46 lulus |
| Godot headless | pengajaran 6 tahap, tutor, quest, bridge, sekolah, HUD, avatar, pelajaran pecahan | 69 lulus |
| Emulator API 31 | buka aplikasi, masuk dunia, pelajaran otomatis, ≥5 jawaban, tanpa crash | lulus |

Aturan: setiap perubahan di `3d/main` harus menjaga keempat suite tetap hijau. Fitur 1.10.x (materi, hijaiyah, Tutor, cadangan, Mode Orang Tua) tidak diubah perilakunya; dunia 3D hanya menambah endpoint dan koleksi.
