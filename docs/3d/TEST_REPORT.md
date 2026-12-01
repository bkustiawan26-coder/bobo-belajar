# Laporan uji — BOBO Belajar 3D 1.0.0

Commit rilis: `1dff00a` (branch `3d/main`), CI run 46621297709, 1 Desember 2026.

| Suite | Lingkungan | Hasil |
|---|---|---|
| Godot headless (`tests/test_main.tscn`) | Linux, Godot 4.4.1 | 69/69 lulus |
| Flutter `flutter test` | CI ubuntu | 65 lulus |
| Flutter `flutter analyze` | CI | 0 error, 0 warning (28 info) |
| Backend `pytest` | CI | 46 lulus |
| Build APK per ABI + AAB | CI | berhasil |
| Autotest dunia di emulator | API 31 x86_64, Pixel 3a | lulus: sesi dibuka, masuk kelas, pelajaran 6 tahap, 9 jawaban, `lesson_completed`, 0 FATAL |
| Tanda tangan rilis | androguard, jarsigner | APK v2 valid, AAB `jar verified`, satu penanda tangan: CN=BOBO Belajar, SHA-256 `C0:FF:BE:AC:…:CD:18:96` (sama dengan 1.10.x) |
| Tangkapan layar visual | desktop OpenGL 1280×720 | 17 tampilan, sebelum/sesudah |

## Yang diuji di Godot headless
Pengajaran 6 tahap dan penilaian (identik dengan Dart), latihan adaptif, tutor hanya dari materi, misi harian dan XP/level/lencana, kontrak event bridge, gedung dan pintu sekolah, HUD (modal, dialog, kontrol), avatar, pelajaran pecahan otomatis.

## Belum diuji
- HP Android fisik (sentuh, FPS, panas, baterai, TTS suara Indonesia).
- Tampilan visual dunia di Android: emulator CI tidak bisa menggambar shader Godot (lihat KNOWN_LIMITATIONS no. 2). Tangkapan layar emulator hanya membuktikan aplikasi, mode layar penuh, dan alur dunia berjalan.
- Unggah ke Play Console.
