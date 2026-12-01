# Audit visual

Perbandingan: `visual/sebelum_sesudah.jpg` (sebelum = commit `6414e96`, sesudah = 1.0.0). Semua 17 tangkapan layar ada di folder rilis `screenshots/sebelum` dan `screenshots/sesudah` (render desktop OpenGL 1280×720), tangkapan layar Android emulator di `screenshots/android`.

| Area | Sebelum | Sesudah |
|---|---|---|
| Pencahayaan | putih pucat, tanpa kontras | matahari hangat, bayangan, langit bergradasi, kabut jarak |
| Material | warna polos | tekstur noise untuk paving, rumput, plester, kayu |
| Sekolah | kotak warna polos, tanpa identitas | 6 gedung beda bentuk dan aksen, gerbang "SEKOLAH BOBO BELAJAR", air mancur, tiang bendera, papan "PETA SEKOLAH" |
| Lingkungan | pohon sedikit, statis | pohon dan semak bergoyang angin, awan, bendera berkibar, siswa NPC, suara air dan burung |
| Kelas | meja dan papan dasar | lantai kayu, meja-kursi lengkap, papan tulis dengan ilustrasi materi, poster, jendela |
| Karakter | balok sederhana | proporsi anak, rambut, seragam merah-putih, animasi jalan/lari/idle berbaur; guru berhijab/peci/batik/jas lab |
| HUD | bar tombol teks di atas | ikon bulat berlabel, kartu profil + misi, joystick dan tombol aksi rapi, area aman layar, mode imersif |

Fungsi yang dipertahankan: semua 69 uji headless lulus dan uji emulator (masuk dunia, pelajaran, 9 jawaban, selesai) lulus setelah perombakan.
