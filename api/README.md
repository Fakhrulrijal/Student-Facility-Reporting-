# 🌐 API Layer (`api/`)

**Penanggung Jawab (Role):** **Hacker (Fakhrulrijal)**

Folder ini berisi seluruh antarmuka **REST API** (endpoint FastAPI) dan kontrak skema data request/response (**Pydantic Schemas**).

## Struktur Isi
- `routers/` — Endpoint REST API per modul:
  - `auth.py` — `/api/v1/auth/*` (MOD-01: Register, Login, Profile)
  - `facilities.py` — `/api/v1/fasilitas/*` (MOD-02: Lookup aset & QR Code)
  - `reports.py` — `/api/v1/laporan/*` (MOD-02 & MOD-03: Buat laporan, upload foto, riwayat & timeline)
  - `admin.py` — `/api/v1/admin/*` (MOD-04: Summary dashboard, terima/tolak/update status tiket)
  - `analytics.py` — `/api/v1/analytics/*` (MOD-05: Generate & riwayat rangkuman eksekutif AI)
  - `priorities.py` — `/api/v1/ai/*` (MOD-06: Perhitungan skor urgensi & daftar prioritas tiket)
- `schemas/` — Validasi input & format output JSON (`auth.py`, `report.py`, `analytics.py`, `priority.py`)
