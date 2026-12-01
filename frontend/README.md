# 📱 Frontend Mobile & Web App (`frontend/`)

**Penanggung Jawab (Role):** **Hacker (Fakhrulrijal) & Hipster (Muhammad)**

Folder ini berisi proyek lengkap **Flutter (Dart)** yang dapat dijalankan di **Android (APK Native)**, **Web Browser**, dan **Windows**.

## Struktur Isi
- `lib/` — Source code utama aplikasi Flutter:
  - `main.dart` — Inisialisasi aplikasi, `ApiService.init()`, & `MultiProvider` state management.
  - `models/` — Representasi model data Dart (`User`, `Facility`, `Report`, `Timeline`, `Admin`, `Analytics`, `Priority`).
  - `providers/` — State management (`AuthProvider`, `ReportProvider`, `AdminProvider`, `AnalyticsProvider`, `PriorityProvider`).
  - `screens/` — Antarmuka pengguna (*Hipster & Hacker*) terbagi per modul: `auth/`, `home/`, `report/`, `tracking/`, `admin/`, `analytics/`, `profile/`.
  - `services/` — Penghubung HTTP REST API (`api_service.dart` dengan fitur **Dynamic Host IP** + `SharedPreferences`, serta service per modul).
  - `widgets/` — Komponen UI reusable (`custom_text_field.dart`, `error_dialog.dart`, `status_badge.dart`, `vertical_timeline_widget.dart`).
- `android/` — Konfigurasi native Android (`build.gradle.kts` `compileSdk 36`/`targetSdk 34`, `AndroidManifest.xml` izin kamera & HTTP lokal).
- `web/` & `windows/` — Target platform Web SPA / iOS PWA & Windows.
- `pubspec.yaml` — Daftar dependensi package Flutter (`provider`, `http`, `mobile_scanner`, `image_picker`, `shared_preferences`, dll).
