# Batasan yang diketahui

1. **Belum diuji di HP fisik.** Semua uji berjalan di desktop (Godot headless/OpenGL) dan emulator Android CI. Sentuhan, panas, baterai, dan FPS nyata belum terverifikasi.
2. **Rendering di emulator CI tidak representatif.** Penerjemah GLES emulator (SwiftShader) menghitung isi uniform buffer Godot (256 vec4 global uniform, nilai tetap di Godot 4.4) ke dalam batas 261 vektor uniform fragmen, sehingga shader scene/sky/canvas gagal di-link dan layar dunia tampil abu-abu/putih. Driver GPU HP asli menghitung uniform buffer terpisah. Logika dunia tetap terbukti berjalan di emulator (masuk dunia, pelajaran, 9 jawaban, selesai, tanpa crash). Renderer ANGLE (`swangle`) tidak bisa menyalakan emulator CI. Angka FPS emulator tidak dipakai sebagai angka performa.
3. **Ukuran.** Sejak 1.1.0 mesin Godot dibangun ramping: ±48 MB (arm64, tidak terkompresi; sebelumnya 69 MB).
4. **GPU minimum** OpenGL ES 3.0. HP tanpa GLES3 tidak bisa membuka Dunia 3D; bagian aplikasi lain tetap jalan.
5. **Peraga 3D khusus** ada untuk pecahan, bangun ruang, waktu/jam, bilangan bulat, tata surya, daur air, dan sudut. Topik lain memakai peraga umum (kartu/papan).
6. **Aset prosedural.** Bangunan, karakter, dan suara dibuat dari kode, bukan model/rekaman buatan seniman.
7. **Suara guru** memakai TTS bawaan HP; kualitas dan ketersediaan suara Indonesia tergantung HP.
8. **Satu pemain.** Tidak ada mode bersama/online (sengaja, demi keamanan anak).
9. **Pindah data otomatis** butuh BOBO Belajar 1.10.3 terpasang di HP yang sama; versi lama memakai cadangan manual.
10. **Uji performa** mengukur di HP itu sendiri; hasilnya tergantung suhu dan baterai HP saat diuji.
