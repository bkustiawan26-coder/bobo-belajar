# Saran fitur dan optimasi — BOBO Belajar 3D

Status: semua saran dikerjakan di 1.1.0 (lihat RELEASE_NOTES.md). Catatan: skala render Hemat sudah 0,7 sejak 1.0.0.

Urutan = prioritas (dampak ke anak ÷ usaha).

## UI/UX lanjutan
1. **Panel pelajaran bisa dikecilkan** (tombol ⌄) supaya anak bisa melihat peraga 3D penuh, terutama di tablet yang panelnya menutup separuh layar.
2. **Notifikasi bergiliran**: setelah pelajaran muncul 3 kotak sekaligus di tengah layar; tampilkan satu per satu di pojok atas.
3. **Bar atas lebih ringkas**: 7 tombol berdempet; sisakan Misi, Peta, Avatar, lalu sisanya di menu ☰.
4. **Tutorial interaktif pertama kali**: latihan joystick, geser kamera, ketuk bola cahaya, dengan tangan penunjuk animasi.
5. **Tombol 🔁 ulangi suara guru** di panel pelajaran, dan peringatan sekali bila HP belum punya suara TTS Bahasa Indonesia.

## Fitur baru
1. **Peraga 3D per topik**: bangun ruang (kubus/balok bisa diputar dan dibuka jadi jaring-jaring), jam analog, garis bilangan, tata surya, siklus air.
2. **Ruang Mengaji**: gedung baru yang memakai materi hijaiyah dan audio dari 1.10.1 (huruf melayang 3D, tebak bunyi).
3. **Kamar/kelas pribadi**: hiasan dari XP (poster, tanaman, karpet). Hadiah tetap terpisah dari nilai.
4. **Mini-game halaman sekolah**: lompat sambil berhitung, cari huruf tersembunyi, susun pecahan; 2–3 menit, cocok untuk jeda.
5. **Laporan orang tua dunia 3D**: waktu per gedung, topik yang sering salah, saran topik berikutnya dari `world_results`.
6. **Pojok cerita di Perpustakaan Digital**: buku bergambar yang dibacakan BOBO, offline.

## Optimasi
1. **Ukur FPS di HP** (Atur → Tampilkan FPS) di 3 profil, lalu kalibrasi ambang turun otomatis (sekarang < 27 FPS).
2. **Batasi 30 FPS saat pelajaran/jendela terbuka dan di profil Hemat**: hemat baterai dan HP tidak panas; gerak bebas tetap 60.
3. **Pemanasan shader di layar muat**: render semua material sekali di awal agar tidak patah-patah saat pertama melihat gedung baru.
4. **Simpan tekstur prosedural ke cache** (`user://`) setelah dibuat pertama kali, agar buka dunia berikutnya lebih cepat.
5. **Skala render 0,75 di profil Hemat** (resolusi 3D lebih rendah, UI tetap tajam).
6. **Template Godot ramping** (buang modul yang tidak dipakai: XR, WebRTC, navigasi, dll.): `libgodot` ±69 MB → perkiraan 35–45 MB, APK turun ±10–15 MB. Perlu build engine sendiri di CI.
