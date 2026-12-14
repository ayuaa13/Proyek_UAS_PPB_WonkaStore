# Audit 15 Kriteria UAS — Wonka Store

Audit ini dibuat setelah memeriksa ZIP sumber yang diberikan dan mengubah bagian yang belum tersedia. Status `Siap di kode` berarti implementasi sudah ada pada source; status tersebut bukan klaim bahwa seluruh alur sudah diuji pada perangkat fisik.

| No. | Kriteria | Status setelah perbaikan | Bukti / catatan |
|---:|---|---|---|
| 1 | Minimal tiga halaman, navigasi membawa data, dan kembali | **Siap di kode** | Aplikasi memiliki halaman utama berbasis tab. Katalog membuka `ProductDetailPage` melalui route dengan membawa objek `Product`; tombol Back mengembalikan pengguna ke katalog. |
| 2 | Material 3, responsif 360 dp dan ≥840 dp, terang/gelap | **Siap di kode; QA layar perlu dilakukan** | `useMaterial3`, `LayoutBuilder`, navigation bar untuk layar kecil, sidebar mulai 840 dp, mode system/light/dark, dan pemilih seed color. Uji visual tetap perlu pada emulator 360 dp dan layar ≥840 dp. |
| 3 | REST API dan data lokal yang tetap tersimpan | **Siap di kode** | Checkout memuat data wilayah melalui REST. Data akun, katalog, keranjang, favorit, voucher, profil, dan pesanan disimpan lokal; hasil wilayah juga dicache di SQLite. |
| 4 | MVVM / Clean Architecture dan pemisahan View, ViewModel, Repository | **Siap di kode** | Ditambahkan `StoreRepositoryContract` pada domain. `StoreViewModel` kini bergantung pada kontrak tersebut; implementasi SQLite tetap berada di `lib/repositories/store_repository.dart`. View dan ViewModel terpisah. |
| 5 | Minimal tiga unit test yang lulus | **Belum terverifikasi di lingkungan ini** | Terdapat 16 test case pada empat file test. Perintah `flutter test` tidak dapat dijalankan pada mesin pemeriksaan karena Flutter SDK tidak terpasang; jangan menyebutnya hijau sebelum menjalankannya di mesin Flutter atau GitHub Actions. |
| 6 | Git rapi, README, commit setiap anggota, tag | **Sebagian; perlu tindakan tim** | README dan `CONTRIBUTING.md` tersedia. ZIP sumber tidak menyertakan `.git`, jadi riwayat commit, remote, tag terdahulu, dan identitas kontribusi anggota tidak bisa dipulihkan. Setiap anggota perlu membuat commit dengan identitas Git masing-masing di repository tim. |
| 7 | APK dari GitHub Release dan/atau web yang dapat dibuka | **Workflow tersedia; rilis belum diterbitkan** | Workflow release membuat APK Android dan paket web saat tag `v*` didorong. Belum ada APK hasil build atau GitHub Release pada ZIP ini; repository harus dipush, tag dibuat, dan workflow diselesaikan. |
| 8 | StatefulWidget/lifecycle, form & validasi, navigation data, seed theme, dark, responsive | **Siap di kode; QA manual perlu dilakukan** | Form checkout/login memiliki validasi, aplikasi memakai stateful UI dan `ChangeNotifier`, detail produk menerima data route, serta tema seed dan mode gelap tersedia. Uji interaksi tetap perlu pada perangkat. |
| 9 | Status lokal/aplikasi, ChangeNotifier, watch/read, View–ViewModel–Repository | **Siap di kode** | Provider/`ChangeNotifier` digunakan dan View memakai `watch`/`read` atau `Consumer`; kontrak Store Repository sekarang dipisahkan dari implementasi. |
| 10 | API → JSON → model → layar, error jaringan, async/await | **Siap di kode** | `RegionApiService` menangani HTTP, fallback sumber API, parsing `RegionApiModel`, repository memetakan `Result`/`Failure`, dan ViewModel mengelola status pemuatan/error. |
| 11 | SharedPreferences/SQLite, whereArgs, migrasi, cache luring | **Siap di kode** | SQLite versi skema 3, migrasi membuat `api_cache`, query menggunakan `whereArgs`, sesi dan tema memakai SharedPreferences, dan repository memakai cache ketika REST gagal. |
| 12 | Layer independen, kontrak, DI, Result/Failure, data palsu | **Siap di kode** | Domain contracts, `DependencyContainer`, `Result`/`Failure`, fake RegionRepository, dan fake RegionCache tersedia. StoreViewModel juga menerima kontrak untuk memudahkan fake repository. |
| 13 | Izin, izin ditolak, privasi | **Siap di kode; QA izin perlu dilakukan** | GPS bersifat opsional, izin diminta saat fitur dipakai, penolakan atau kegagalan tetap memungkinkan input alamat manual. Halaman Tentang menjelaskan penyimpanan lokal dan pembayaran simulasi. |
| 14 | Isi tes, boundary, fake repo, pesan error, GitHub Actions | **Siap sebagai source; hasil run belum terverifikasi** | Test memeriksa parsing, batas diskon/minimum, API, repository fake, cache/offline, pesan gagal, dan tema. Workflow CI menjalankan `flutter analyze` serta `flutter test --coverage` pada push/PR. |
| 15 | Versi, release mode, --dart-define, About, upload key, tag/release | **Workflow tersedia; perlu konfigurasi tim** | Versi `1.3.1+5`, `APP_VERSION`, `APP_ENV`, `WONKA_CATALOG_API`, halaman Tentang, script signing, dokumentasi upload key, dan release workflow tersedia. Tim perlu menambahkan GitHub secrets upload key dan membuat tag. |

## Pemeriksaan yang dilakukan

- Sumber Dart, YAML workflow, skrip shell/Python, dan dokumentasi diperiksa secara statis.
- `python3 -m py_compile scripts/configure_android_signing.py` berhasil.
- `bash -n scripts/prepare_android.sh` berhasil.
- `flutter test` **tidak dapat dijalankan**: perintah `flutter` tidak tersedia pada lingkungan pemeriksaan (exit 127). `flutter analyze`, build Android, dan build web juga belum dapat diverifikasi di lingkungan ini.

## Perintah verifikasi sebelum demo UAS

Jalankan pada komputer yang sudah memiliki Flutter SDK dan Android Studio:

```bash
flutter pub get
flutter analyze
flutter test
bash scripts/prepare_android.sh   # Linux/macOS; di Windows gunakan scripts\\generate_android_platform.bat
flutter build apk --release --dart-define=APP_ENV=production --dart-define=APP_VERSION=1.3.1+5
```

Untuk rilis GitHub: push project ke repository tim, tambahkan GitHub Actions secrets sesuai `CONTRIBUTING.md`, lalu push annotated tag `v1.3.1`. Pastikan workflow selesai dan APK terpasang serta diuji pada HP penguji. Jangan menganggap poin 5, 6, 7, atau 15 selesai secara administratif sebelum langkah eksternal tersebut dilakukan.
