# ⚙️ Backend Server & Core (`backend/`)

**Penanggung Jawab (Role):** **Hacker (Fakhrulrijal)**

Folder ini berisi **aplikasi server utama FastAPI**, konfigurasi inti, modul keamanan (JWT & Bcrypt), serta seluruh pengujian otomatis unit/integration test.

## Struktur Isi
- `main.py` — Entry point aplikasi FastAPI, konfigurasi CORS, static mount `/uploads`, dan registrasi seluruh router dari `api/routers/`.
- `core/` — Konfigurasi & utilitas keamanan:
  - `config.py` — Path lokasi database (`database/data/database.json`), folder upload (`database/uploads/`), dan konfigurasi JWT.
  - `security.py` — Password hashing dengan **Bcrypt** serta pembuatan/verifikasi **JWT Bearer Token**.
- `tests/` — Pengujian otomatis backend untuk seluruh 6 modul (`test_all_modules.py`, `test_mod03_tracking.py`, `test_mod04_admin.py`, `test_mod05_analytics.py`, `test_mod06_scoring.py`).
- `requirements.txt` — Daftar pustaka Python yang dibutuhkan backend.

## Cara Menjalankan Server
```bash
python -m uvicorn backend.main:app --host 0.0.0.0 --port 8000 --reload
```
