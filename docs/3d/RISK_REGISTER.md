# Daftar risiko

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Godot tidak bisa diinisialisasi dua kali dalam satu proses | crash saat masuk dunia kedua kali | WorldActivity di proses terpisah `:world`, proses dimatikan saat selesai |
| Event hilang jika proses dunia mati | kemajuan tidak tercatat | setiap event ditulis langsung ke `files/world/events.jsonl`, diimpor saat aplikasi dibuka |
| Ukuran APK bertambah (Godot + font emoji) | unduhan lebih besar | AAB per-ABI, font emoji tanpa bendera |
| GPU lemah | FPS rendah | renderer GL Compatibility, profil Tinggi/Seimbang/Hemat + otomatis turun saat FPS < 27 |
| Versi `godot-lib` ≠ editor ekspor | paket tidak terbaca | dikunci ke 4.4.1 di CI untuk keduanya |
| Belum diuji di HP fisik | perilaku sentuh/termal belum terverifikasi | uji emulator otomatis di CI; uji perangkat nyata tercatat sebagai tindakan eksternal |
