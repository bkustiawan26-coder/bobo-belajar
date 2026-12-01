# Audit Proyek — basis BOBO Belajar 1.10.2

| Bagian | Temuan |
|---|---|
| Kerangka Android | Flutter (Dart 3.5+). Folder `android/` dibuat ulang di CI dengan `flutter create` lalu ditambal `mobile/tool/prepare_android.py` |
| App ID asli | `id.bobo.bobo_belajar` (tetap dipakai BOBO Belajar 1.10.x) |
| App ID 3D | `id.bobo.bobo_belajar3d` (project terpisah sesuai permintaan, bisa dipasang berdampingan) |
| Signing | upload key di `F:\BOBOCUAN2026\BOBO Belajar\release-signing\` (di luar git, tidak diubah) |
| Penyimpanan | `LocalStore` berbasis sqflite, dokumen JSON per koleksi (`children`, `attempts`, `progress`, `reviews`, `sessions`, `activity`, `recs`, `tutor`) |
| Kurikulum | Bundel `mobile/assets/content/bobo-content.json`: 1.760 materi, 42.080 soal, SD 1–SMP 9 |
| Mesin belajar | `mobile/lib/local/engine.dart` (latihan, review berjarak, asesmen SAS, tutor berbasis materi, dashboard orang tua) |
| Cadangan | `GET /parent/export` → JSON `backup_format: 1`; pulihkan via `POST /parent/import` |
| Izin | tanpa INTERNET; RECORD_AUDIO untuk rekam suara orang tua |
| Uji | backend pytest 46, Flutter test (engine, widget, figur, performa) |
| Rilis | CI `main` → APK/AAB debug-signed, ditandatangani manual dengan upload key |

Backup terverifikasi: `bobo-belajar-1.10.2.bundle` (git bundle, clone + fsck + tree identik) dan cabang `baseline/1.10.2` di GitHub.
