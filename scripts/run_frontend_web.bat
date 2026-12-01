@echo off
title Frontend Flutter Web - Student Facility Reporting
cd /d "%~dp0\..\frontend"
echo ============================================================
echo Menjalankan Flutter Web pada Chrome (Port 3000)
echo ============================================================
flutter run -d chrome --web-port 3000
pause
