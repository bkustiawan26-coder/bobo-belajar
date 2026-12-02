# Laporan performa

## 1.1.0
| Berkas | 1.0.1 | 1.1.0 |
|---|---|---|
| `libgodot_android.so` arm64 | 69,1 MB | 48,2 MB (template ramping) |
| `libgodot_android.so` armv7 | — | 55,5 MB |
| APK arm64-v8a | 58,3 MB | 51,7 MB (sudah termasuk fitur baru dan audio hijaiyah) |
| APK armeabi-v7a | 60,7 MB | 54,3 MB |
| AAB | 230,9 MB | 182,1 MB |

Emulator CI (lib ramping): buka aplikasi 6.035 ms, buka Dunia 3D 2.353 ms (TotalTime `am start -W`). FPS emulator tetap tidak representatif (GPU software).

Optimasi runtime baru: batas 30 FPS saat pelajaran/jendela terbuka dan di profil Hemat; pemanasan shader saat "Menyiapkan sekolah…"; cache tekstur prosedural di `user://texcache`; Uji performa di Menu untuk mengukur FPS di HP sendiri.

## 1.0.0

Hanya angka yang benar-benar diukur. FPS di HP fisik **belum diukur**.

## Ukuran (rilis 1.0.0)
| Berkas | Ukuran |
|---|---|
| APK arm64-v8a | 58,3 MB |
| APK armeabi-v7a | 60,7 MB |
| AAB | 230,9 MB (berisi semua ABI + simbol debug; unduhan Play per perangkat jauh lebih kecil) |
| Paket dunia `world.pck` | 12,0 MB |
| Mesin Godot `libgodot_android.so` arm64 | 69,1 MB terurai, ±21,8 MB terkompresi |

Sebelum dipecah per ABI, APK universal 308,6 MB.

## Emulator CI (Pixel 3a 1080×2220, API 31, x86_64, GPU software SwiftShader)
| Ukuran | Hasil |
|---|---|
| Waktu buka aplikasi (`am start -W`, TotalTime) | 3.469 ms |
| Waktu buka Dunia 3D (`am start -W`, TotalTime) | 3.205 ms |
| Autotest (jalan, masuk kelas, pelajaran 6 tahap) | selesai, 9 jawaban, 0 crash |
| Memori video Godot di akhir autotest | 101,8 MB |
| Profil kualitas otomatis | turun ke Hemat (FPS rendah di GPU software) |

FPS emulator (7–9) **tidak mewakili HP**: rendering memakai CPU dan sebagian shader gagal di-link karena batas penerjemah emulator (lihat KNOWN_LIMITATIONS no. 2).

## Cara mengukur di HP
Di Dunia 3D: Atur → Tampilkan FPS → Ya. Catat FPS di alun-alun, di dalam kelas, dan saat pelajaran untuk profil Tinggi, Seimbang, dan Hemat. Mode Otomatis turun satu tingkat bila FPS rata-rata 8 detik < 27.
