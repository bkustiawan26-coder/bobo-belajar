# Laporan keamanan dan keselamatan anak

Diperiksa dari APK rilis (androguard), app id `id.bobo.bobo_belajar3d`, minSdk 24, targetSdk 36.

## Izin
| Izin | Asal | Catatan |
|---|---|---|
| `RECORD_AUDIO` | aplikasi | untuk latihan membaca/hijaiyah, diminta saat dipakai |
| `ACCESS_NETWORK_STATE` | godot-lib | hanya membaca status jaringan, tidak bisa mengirim data |
| `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX | internal, tidak terlihat pengguna |

Tidak ada izin `INTERNET`: aplikasi dan dunia 3D tidak bisa mengirim data ke luar HP.

## Komponen
- `WorldActivity` tidak diekspor (`exported=false`), berjalan di proses terpisah `:world`. Aplikasi lain tidak bisa membukanya.
- Hanya `MainActivity` (launcher) dan `ProfileInstallReceiver` (AndroidX) yang diekspor.
- Konteks dunia dikirim lewat file di penyimpanan internal aplikasi, bukan intent publik.

## Data anak
- Profil hanya nama panggilan dan kelas. Tidak ada nama lengkap, tanggal lahir, foto, lokasi.
- Semua data di penyimpanan internal; cadangan dibuat atas tindakan orang tua.
- Tidak ada chat bebas, tidak ada pemain lain, tidak ada iklan, tidak ada pembelian.
- Tutor menjawab hanya dari materi pelajaran; pertanyaan di luar materi dialihkan ke guru/orang tua.
- Hadiah (XP, lencana) tidak dipakai di laporan nilai orang tua.

## Kunci tanda tangan
- Keystore tidak ada di repo dan tidak di CI. Penandatanganan dilakukan manual, salinan kunci dihapus setelah selesai.
