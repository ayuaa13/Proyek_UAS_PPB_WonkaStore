#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter SDK belum ditemukan pada PATH." >&2
  exit 1
fi

# ZIP sumber tidak menyertakan folder platform hasil generate; buat platform Android.
flutter create --platforms=android .

python3 - <<'PY'
from pathlib import Path
import re

manifest = Path('android/app/src/main/AndroidManifest.xml')
if not manifest.exists():
    raise SystemExit('AndroidManifest.xml tidak ditemukan setelah flutter create.')
text = manifest.read_text(encoding='utf-8')
permissions = [
    '    <uses-permission android:name="android.permission.INTERNET" />',
    '    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />',
    '    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />',
    '    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />',
]
for permission in permissions:
    name = permission.split('android.permission.', 1)[1].split('"', 1)[0]
    if name not in text:
        text = text.replace('    <application', permission + '\n    <application', 1)
manifest.write_text(text, encoding='utf-8')

gradle_kts = Path('android/app/build.gradle.kts')
gradle_groovy = Path('android/app/build.gradle')
gradle = gradle_kts if gradle_kts.exists() else gradle_groovy
if gradle.exists():
    text = gradle.read_text(encoding='utf-8')
    if gradle.suffix == '.kts':
        text = re.sub(r'minSdk\s*=\s*flutter\.minSdkVersion', 'minSdk = 24', text)
    else:
        text = re.sub(r'minSdkVersion\s+flutter\.minSdkVersion', 'minSdkVersion 24', text)
    gradle.write_text(text, encoding='utf-8')
PY

python3 scripts/configure_android_signing.py

echo "Platform Android siap. Izin lokasi dan minSdk 24 telah disiapkan."
