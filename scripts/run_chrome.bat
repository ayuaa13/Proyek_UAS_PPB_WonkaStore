@echo off
setlocal
cd /d "%~dp0\.."
echo [1/3] Mengambil dependency Flutter...
call flutter pub get
if errorlevel 1 goto :error
echo [2/3] Menyiapkan SQLite untuk Chrome (perlu internet)...
call dart run sqflite_common_ffi_web:setup
if errorlevel 1 goto :error
echo [3/3] Menjalankan Wonka Store di Chrome pada port 8080...
call flutter run -d chrome --web-port=8080
goto :eof
:error
echo.
echo Ada perintah yang gagal. Periksa Flutter SDK dan koneksi internet.
pause
