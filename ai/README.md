# 🤖 AI Engine & Prompt Engineering (`ai/`)

**Penanggung Jawab (Role):** **Hacker (Fakhrulrijal) & Hustler (Roni)**

Folder ini berisi implementasi layanan kecerdasan buatan (**Google Gemini AI SDK** + *Smart Empirical Heuristic Fallback*), prompt engineering, serta skema output JSON AI.

## Struktur Isi
- `gemini_service.py` — Layanan utama AI untuk:
  - **MOD-05:** Sintesis *Executive Summary* laporan kerusakan per gedung/kategori/periode.
  - **MOD-06:** Kalkulasi **Skor Urgensi (0–100)** menggunakan formula komposit **40% Keparahan + 30% Frekuensi + 30% Dampak KBM** serta perangkingan prioritas tiket.
- `prompts/category-suggestion-prompt.md` — Template prompt terstruktur untuk analisis AI Vision.
- `schemas/category-suggestion-schema.json` — Kontrak skema JSON keluaran AI.
- `eval/` — Ruang evaluasi akurasi dan pengujian AI.
