# Arsitektur yang ada (1.10.2)

```
Flutter UI (screens/child, screens/parent)
   └─ AppState ── LocalEngine (lib/local/engine.dart, REST-like router)
                    ├─ Content (bundel kurikulum, indeks per topik)
                    ├─ LocalStore (sqflite, koleksi JSON)
                    └─ Tutor lokal (retrieval dari materi)
```
Semua berjalan offline di HP. Tidak ada server wajib.
