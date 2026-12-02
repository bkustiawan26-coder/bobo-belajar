# Status uji

| Area | Status | Bukti |
|---|---|---|
| Logika belajar + UI + fitur 1.1 (Godot) | ✅ 107/107 | `world/tests/test_runner.gd` |
| Aplikasi Flutter | ✅ 71 lulus, analyze bersih | CI android |
| Backend | ✅ 46 lulus | CI backend |
| Alur dunia di Android (emulator) | ✅ | release `emulator-3d-results`, `metrics.txt` |
| Tanda tangan rilis | ✅ upload key yang sama dengan 1.10.x | TEST_REPORT |
| Visual dunia di Android | ✅ tergambar di HP user (emulator tetap tidak bisa) | tangkapan layar user 2 Des 2026 |
| HP fisik | 🟡 render dan UI dicoba user; FPS belum dicatat | tindakan eksternal |
| Play Console | ⏳ belum | tindakan eksternal |

Detail: TEST_REPORT.md.
| Pindah data 1.10.3 → 3D | 🟡 uji unit lulus, belum di HP fisik | data_migrate_test, data_export_test |
| Godot lib ramping | ✅ emulator autotest lulus | CI run 46801928930 |
