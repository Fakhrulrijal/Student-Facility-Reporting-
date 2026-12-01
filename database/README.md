# 🗄️ Database & Media Storage (`database/`)

**Penanggung Jawab (Role):** **Hacker (Fakhrulrijal)**

Folder ini menyimpan seluruh **mesin akses database**, **file database relasional JSON**, dan **media foto bukti kerusakan** yang diunggah oleh pelapor.

## Struktur Isi
- `json_db.py` — Engine CRUD thread-safe yang mengelola seluruh operasi baca/tulis pada 7 entitas relasional:
  1. `PENGGUNA`
  2. `DETAIL_AKUN`
  3. `FASILITAS`
  4. `LAPORAN`
  5. `STATUS_TIKET`
  6. `TINDAKAN_PENANGANAN`
  7. `ANALISIS_AI`
- `data/database.json` — Penyimpanan data persisten (user mahasiswa/admin, daftar aset QR, tiket laporan, riwayat status, dan hasil analisis AI).
- `uploads/` — Penyimpanan file gambar (`.jpg`/`.png`) bukti laporan kerusakan fasilitas.
