# Student Facility Reporting

Aplikasi mobile & web pelaporan kerusakan fasilitas kampus berbasis **Kecerdasan Buatan (Google Gemini AI)** untuk membantu standardisasi pelaporan, pelacakan status tiket, rangkuman eksekutif, dan perangkingan prioritas perbaikan secara objektif.

---

## 🗂️ Struktur Repository Berdasarkan Bagian & Role Tim

Repository ini disusun secara modular agar setiap komponen sistem (**Frontend, Backend, REST API, Database, AI, Desain UI/UX, Dokumentasi, dan Scripts**) terpisah rapi sesuai peran masing-masing:

| Folder Utama | Bagian Sistem | Penanggung Jawab (Role) | Isi Utama |
| :--- | :--- | :--- | :--- |
| [`frontend/`](./frontend/) | **Mobile & Web App** | **Hacker & Hipster** (Fakhrulrijal & Muhammad) | Aplikasi **Flutter (Dart)**, konfigurasi Android APK, Web SPA, Windows, screens, providers, & services |
| [`api/`](./api/) | **REST API Layer** | **Hacker** (Fakhrulrijal) | Endpoint Routers (`auth`, `facilities`, `reports`, `admin`, `analytics`, `priorities`) & Schema validasi Pydantic |
| [`backend/`](./backend/) | **Backend Server & Security** | **Hacker** (Fakhrulrijal) | Entry point server FastAPI (`main.py`), konfigurasi, keamanan **JWT + Bcrypt**, & unit test otomatis |
| [`database/`](./database/) | **Database & Media Storage** | **Hacker** (Fakhrulrijal) | Engine CRUD JSON (`json_db.py`), penyimpanan data (`database.json` 7 tabel), & folder upload foto bukti |
| [`ai/`](./ai/) | **AI Engine & Prompts** | **Hacker & Hustler** (Fakhrulrijal & Roni) | Service **Google Gemini AI (`gemini_service.py`)**, formula scoring urgensi, prompt engineering, & JSON schema |
| [`design/`](./design/) | **UI/UX Design & Mockup** | **Hipster** (Muhammad) | Gambar mockup 6 modul, presentasi `mockup_kelompok2.pptx`, & dokumentasi desain PDF |
| [`docs/`](./docs/) | **Dokumentasi & Bisnis** | **Hustler** (Roni) & Tim | PRD, Problem Statement, Backlog MoSCoW, Spesifikasi 6 Modul, ADR, & seluruh laporan Word (`.docx`) |
| [`scripts/`](./scripts/) | **DevOps & Otomasi** | **Hacker** (Fakhrulrijal) | Skrip run server backend/frontend, build & sign APK Android, serta generator dokumen Word/PDF |

---

## 👥 Anggota Tim & Pembagian Role

| Nama | Role | Fokus & Tanggung Jawab |
| :--- | :--- | :--- |
| **Fakhrulrijal** | **Hacker** | Arsitektur kode, GitHub repository, **Backend (`backend/`)**, **REST API (`api/`)**, **Database (`database/`)**, **AI Engine (`ai/`)**, & build Android APK (`frontend/`, `scripts/`) |
| **Muhammad** | **Hipster** | Riset kebutuhan pengguna, desain UI/UX, wireframe & mockup (`design/`), serta alur antarmuka Flutter (`frontend/lib/screens/`) |
| **Roni** | **Hustler** | Problem statement, Product Goal, backlog MoSCoW, hipotesis AI, naskah presentasi, & dokumentasi laporan (`docs/`) |

---

## 🧩 6 Modul Utama Sistem

1. **MOD-01 (`api/routers/auth.py`)** — Autentikasi & Manajemen Akun (NIM 8 digit, email `@kampus.ac.id`, Bcrypt, JWT, RBAC Mahasiswa & Admin)
2. **MOD-02 (`api/routers/reports.py`, `facilities.py`)** — Pelaporan Kerusakan & Scan QR Aset (Auto-fill lokasi/kategori, upload foto multipart, tiket `#TK-xxxx`)
3. **MOD-03 (`api/routers/reports.py`)** — Tracking Status & Histori Laporan (Linimasa 4 tahap & catatan petugas)
4. **MOD-04 (`api/routers/admin.py`)** — Dashboard Admin & Kelola Tiket (Kartu metrik live, terima/tolak laporan wajib alasan, catatan teknisi)
5. **MOD-05 (`api/routers/analytics.py`, `ai/gemini_service.py`)** — Subsistem Analytics & Rangkuman Eksekutif AI
6. **MOD-06 (`api/routers/priorities.py`, `ai/gemini_service.py`)** — Engine Prioritasi & Scoring Penanganan AI (Formula 40% Keparahan + 30% Frekuensi + 30% Dampak)

---

## 🚀 Cara Menjalankan Proyek

### 1. Jalankan Backend & API Server
```bash
pip install -r backend/requirements.txt
python -m uvicorn backend.main:app --host 0.0.0.0 --port 8000 --reload
```
- Swagger API Docs: `http://127.0.0.1:8000/docs`
- Atau klik dua kali [`scripts/run_backend.bat`](./scripts/run_backend.bat)

### 2. Jalankan Frontend (Web / Mobile)
```bash
cd frontend
flutter pub get
flutter run -d chrome --web-port 3000
```
- Atau build APK Android rilis resmi dengan [`scripts/build_and_sign_apk.bat`](./scripts/build_and_sign_apk.bat)

### 3. Jalankan Pengujian Otomatis Backend (6 Modul)
```bash
python backend/tests/test_all_modules.py
python backend/tests/test_mod03_tracking.py
python backend/tests/test_mod04_admin.py
python backend/tests/test_mod05_analytics.py
python backend/tests/test_mod06_scoring.py
```

---

## 🤝 Panduan Kontribusi
Lihat [`CONTRIBUTING.md`](./CONTRIBUTING.md) untuk aturan branching (`main`, `feature/*`, `docs/*`), format commit, dan Pull Request.
