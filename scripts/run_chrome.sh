#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome --web-port=8080
