# Panduan build

Branch: `3d/main`. Build resmi berjalan di GitHub Actions (`.github/workflows/ci.yml`).

## Alur CI
1. `world`: uji headless Godot (`res://tests/test_main.tscn`), ekspor `world.pck` dengan Godot 4.4.1, artefak `world-pack`.
2. `android`: `flutter create` + `tool/prepare_android.py` (memasang `world.pck`, `WorldActivity`, `BoboBridge`, `godot-lib 4.4.1`), analyze, test, lalu
   `flutter build apk --release --split-per-abi --target-platform android-arm64,android-arm` dan `flutter build appbundle --release`.
   Hasil diunggah ke release `android-3d-latest` (APK bertanda tangan debug, AAB belum ditandatangani).
3. `emulator`: API 31 x86_64, menjalankan `tool/emulator_world_test.sh` (autotest dunia 3D). Hasil di release `emulator-3d-results`.

## Template Godot ramping
Workflow `.github/workflows/godot-slim.yml` membangun `libgodot_android.so` (arm64, armv7, x86_64) dengan profil `tools/godot-slim/profile.txt` (tanpa Vulkan, OpenXR, WebRTC, navigasi, GLTF, CSG, dll.) plus Swappy, lalu merakit `godot-lib` AAR ke release `godot-lib-slim` dengan nama berisi hash profil. Job Android otomatis memakai AAR itu bila hash cocok; bila tidak ada, kembali ke `org.godotengine:godot` dari Maven. Jalankan manual: Actions → Godot slim template → Run workflow (isi `so_run_id` untuk memakai `.so` dari run sebelumnya).

Catatan: jangan menambah `deprecated=no` — skrip dunia masih memakai API lama dan gagal diparse.

## Lokal
```
cd world
godot --headless --import
godot --headless res://tests/test_main.tscn
godot --headless --export-pack "Android" build/world.pck
cd ../mobile
flutter create --platforms=android --org id.bobo --project-name bobo_belajar .
WORLD_PCK=../world/build/world.pck python3 tool/prepare_android.py
flutter build appbundle --release
```

## Tanda tangan rilis
Kunci hanya di `F:\BOBOCUAN2026\BOBO Belajar\release-signing\` (`upload-keystore.jks`, `key.properties`). Jangan di-commit.
- AAB: buang dulu tanda tangan debug (`zip -d app.aab META-INF/ANDROIDD.SF META-INF/ANDROIDD.RSA META-INF/MANIFEST.MF`), lalu `jarsigner -keystore upload-keystore.jks app.aab <alias>`. Cek `keytool -printcert -jarfile` hanya menampilkan satu penanda tangan.
- APK: `zipalign -p 4` lalu tanda tangan v2 (`apk_sign_v2.py` atau `apksigner`).
- Hapus salinan kunci setelah selesai, lalu buat `SHA256SUMS.txt`.
