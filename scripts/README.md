# 🛠️ Scripts, DevOps & Generators (`scripts/`)

**Penanggung Jawab (Role):** **Hacker (Fakhrulrijal)**

Folder ini berisi skrip utilitas untuk menjalankan server lokal, mengompilasi & menandatangani APK Android, serta menghasilkan dokumen laporan/mockup secara otomatis.

## Struktur Isi
- `run_backend.bat` — Menjalankan backend FastAPI (`backend.main:app`) di port `8000`.
- `run_frontend_web.bat` — Menjalankan Flutter Web di Google Chrome port `3000`.
- `web_server.py` — HTTP server multi-threaded di port `3000` untuk distribusi web SPA, APK, dan file `.docx` ke HP Android.
- `build_and_sign_apk.bat` — Mengompilasi Release APK Flutter dan menandatanganinya dengan skema ganda V1 + V2 + V3.
- `build_apk.bat` & `setup_android_and_build_apk.py` — Setup Android SDK/JDK & build debug APK.
- `generators/` — Skrip Python pembuat dokumen `.docx`, `.pdf`, dan mockup UI secara terprogram.
