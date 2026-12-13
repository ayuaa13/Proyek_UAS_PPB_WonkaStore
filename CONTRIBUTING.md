# Kontribusi dan riwayat Git

## Aturan commit tim

Setiap anggota menggunakan identitas Git miliknya sendiri, lalu membuat commit untuk pekerjaan yang benar-benar ia kerjakan. Jangan mengubah `user.name` atau `user.email` menjadi identitas anggota lain.

```bash
git config user.name "Nama Anggota"
git config user.email "email-anggota@example.com"
git add .
git commit -m "feat: ringkasan perubahan yang dikerjakan"
```

Gunakan awalan pesan commit yang konsisten: `feat`, `fix`, `test`, `docs`, `refactor`, atau `build`. Push commit anggota ke branch masing-masing atau ke branch kerja tim sesuai kesepakatan.

## Pemeriksaan sebelum merge

```bash
flutter pub get
flutter analyze
flutter test
```

Pull request ke `main` atau `master` akan menjalankan GitHub Actions untuk analisis dan unit test.

## Membuat tag dan rilis

Setelah versi siap diuji:

```bash
git tag -a v1.3.1 -m "Wonka Store 1.3.1"
git push origin v1.3.1
```

Workflow `Build and publish Wonka Store` akan membuat APK release dan paket web lalu mengunggah keduanya ke GitHub Releases.

## Kunci upload Android

Untuk APK yang ditandatangani dengan upload key milik tim, buat keystore di komputer aman dan jangan commit file keystore atau `key.properties`.

Tambahkan GitHub Actions repository secrets berikut:

- `ANDROID_KEYSTORE_BASE64`: isi file keystore dalam Base64.
- `ANDROID_KEYSTORE_PASSWORD`: password keystore.
- `ANDROID_KEY_ALIAS`: alias key.
- `ANDROID_KEY_PASSWORD`: password key.

Contoh membuat nilai Base64 di Linux/macOS:

```bash
base64 -w 0 upload-keystore.jks
```

Jika secrets upload key tidak tersedia, workflow tetap dapat menghasilkan APK dengan debug signing untuk pengujian saja. Jangan gunakan artefak debug-signed sebagai rilis produksi.
