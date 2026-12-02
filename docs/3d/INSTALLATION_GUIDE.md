# Panduan instalasi

## Pilih APK
- HP Android 64-bit (hampir semua HP sejak 2019): `BOBO-Belajar-3D-1.0.0-arm64-v8a.apk`
- HP Android 32-bit lama: `BOBO-Belajar-3D-1.0.0-armeabi-v7a.apk`
- Play Store: unggah `BOBO-Belajar-3D-1.0.0.aab` di Play Console.

Syarat: Android 7.0 (API 24) atau lebih baru, GPU OpenGL ES 3.0, ruang kosong ±300 MB.

## Pasang
1. Salin APK ke HP, buka, izinkan "Instal aplikasi tidak dikenal" untuk pengelola file.
2. Aplikasi muncul dengan nama **BOBO Belajar 3D**. BOBO Belajar 1.10.x tetap terpasang dan tidak terganggu.
3. Buka aplikasi, buat profil anak, lalu ketuk kartu **Dunia Belajar 3D**.

## Pindah data otomatis dari BOBO Belajar (HP yang sama)
1. Perbarui BOBO Belajar ke **1.10.3** (pasang di atas versi lama; data tetap ada).
2. Pasang dan buka BOBO Belajar 3D. Di layar Selamat datang muncul kartu **Lanjutkan data dari BOBO Belajar?** → ketuk **Ambil data dari BOBO Belajar**.
3. BOBO Belajar terbuka dan menampilkan konfirmasi berisi jumlah dan nama profil anak → **Izinkan**. Data disalin, BOBO Belajar menutup sendiri, lalu lanjutkan membuat PIN di BOBO Belajar 3D.
4. Setelah PIN dibuat pun bisa diulang: Mode Orang Tua → Data & privasi → **Ambil data dari BOBO Belajar** (mengganti data di 3D, PIN tetap).

Catatan:
- Data di BOBO Belajar tidak dihapus; ini salinan.
- BOBO Belajar hanya melayani permintaan dari aplikasi `id.bobo.bobo_belajar3d`. Bila tanda tangan kedua aplikasi sama, cukup ketuk Izinkan; bila berbeda, wajib PIN orang tua BOBO Belajar.
- Play Store: agar cek tanda tangan lolos, kedua aplikasi harus memakai **kunci tanda tangan aplikasi yang sama** (Play App Signing: unggah kunci sendiri yang sama untuk keduanya). Jika berbeda, pemindahan tetap bisa dengan PIN orang tua.
- BOBO Belajar versi lama (≤ 1.10.2) belum punya fitur ini; aplikasi 3D akan meminta pembaruan atau memakai cara manual di bawah.

## Pindah data manual (cadangan)
Di aplikasi lama: Mode Orang Tua → Data & privasi → **Buat cadangan**. Di BOBO Belajar 3D: Mode Orang Tua → Data & privasi → **Pulihkan dari cadangan**, pilih file tadi.

## Cek file
Bandingkan hash dengan `SHA256SUMS.txt`:
```
certutil -hashfile BOBO-Belajar-3D-1.0.0-arm64-v8a.apk SHA256
```
