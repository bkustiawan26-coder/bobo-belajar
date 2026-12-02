# Laporan uji — BOBO Belajar 3D 1.1.0

Build rilis: commit `078ff19` (branch `3d/main`), CI run 46801928930, 2 Desember 2026, memakai godot-lib ramping `f9d701dedae9`.

| Suite | Lingkungan | Hasil |
|---|---|---|
| Godot headless (`tests/test_main.tscn`) | Linux, Godot 4.4.1 | 107/107 lulus (30 uji baru: menu, notifikasi, panel kecil, 6 peraga, tutorial, Ruang Mengaji, Pojok Saya, mini-game, cerita, batas FPS) |
| Flutter `flutter test` | CI | 71 lulus (termasuk 5 uji pindah data dan 1 uji laporan orang tua baru) |
| Flutter `flutter analyze` | CI | 0 error, 0 warning |
| Backend `pytest` | CI | 46 lulus |
| Autotest dunia di emulator (lib ramping) | API 31 x86_64, Pixel 3a | lulus: sesi, kelas, pelajaran 6 tahap, 9 jawaban, `lesson_completed`, 0 SCRIPT ERROR, 0 FATAL |
| BOBO Belajar 1.10.3 (main) | CI run 46788484703 | 61 lulus, analyze 0 warning |
| Tanda tangan | androguard + jarsigner | APK v2 valid, AAB `jar verified`, satu penanda tangan CN=BOBO Belajar (SHA-256 C0:FF:BE:AC:…:CD:18:96), untuk 3D 1.1.0 dan BOBO Belajar 1.10.3 |
| Tangkapan layar | desktop OpenGL 2400×1062 | 18 tampilan fitur baru (`screenshots/fitur`) |

Temuan penting selama uji: build lib ramping pertama memakai `deprecated=no` dan gagal di emulator (skrip memakai `Image.create`). Profil diperbaiki; build final lulus.

## Belum diuji
- Alur pindah data di HP fisik (BOBO Belajar 1.10.3 + 3D 1.1.0 terpasang bersama).
- FPS nyata di HP (gunakan Menu → Uji performa).
- Suara hijaiyah dan TTS di HP fisik.
