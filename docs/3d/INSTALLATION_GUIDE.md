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

## Pindah data dari BOBO Belajar 1.10.x
Di aplikasi lama: Mode Orang Tua → Data & privasi → **Buat cadangan**. Di BOBO Belajar 3D: Mode Orang Tua → Data & privasi → **Pulihkan dari cadangan**, pilih file tadi.

## Cek file
Bandingkan hash dengan `SHA256SUMS.txt`:
```
certutil -hashfile BOBO-Belajar-3D-1.0.0-arm64-v8a.apk SHA256
```
