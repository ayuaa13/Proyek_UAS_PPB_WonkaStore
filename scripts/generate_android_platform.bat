@echo off
setlocal
cd /d "%~dp0\.."
flutter create --platforms=android .
if errorlevel 1 (
  echo Gagal membuat platform Android. Periksa instalasi Flutter.
  pause
  exit /b 1
)

REM Tambahkan izin lokasi sesuai Pertemuan 13 (tanpa izin kamera karena image_picker memakai aplikasi kamera sistem).
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p='android/app/src/main/AndroidManifest.xml'; $c=Get-Content $p -Raw; if($c -notmatch 'ACCESS_COARSE_LOCATION'){ $perm='    <uses-permission android:name='+[char]34+'android.permission.ACCESS_COARSE_LOCATION'+[char]34+' />'+[Environment]::NewLine+'    <uses-permission android:name='+[char]34+'android.permission.ACCESS_FINE_LOCATION'+[char]34+' />'+[Environment]::NewLine; $c=$c -replace '(?=    <application)', $perm; Set-Content -Path $p -Value $c -Encoding UTF8 }"

REM image_picker 1.2.x mendukung Android SDK 24 ke atas.
if exist android\app\build.gradle.kts (
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$p='android/app/build.gradle.kts'; $c=Get-Content $p -Raw; $c=$c -replace 'minSdk = flutter.minSdkVersion','minSdk = 24'; Set-Content -Path $p -Value $c -Encoding UTF8"
)
if exist android\app\build.gradle (
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$p='android/app/build.gradle'; $c=Get-Content $p -Raw; $c=$c -replace 'minSdkVersion flutter.minSdkVersion','minSdkVersion 24'; Set-Content -Path $p -Value $c -Encoding UTF8"
)

python scripts\configure_android_signing.py

echo Platform Android dan izin lokasi berhasil disiapkan.
echo Buka kembali proyek di Android Studio, lalu lakukan flutter pub get.
pause
