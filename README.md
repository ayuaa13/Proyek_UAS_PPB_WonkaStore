# Wonka Store — Flutter + Dart

Aplikasi jual-beli delapan cokelat bertema Wonka untuk mata kuliah **Pemrograman Piranti Bergerak**. Proyek dirancang untuk Android Studio dan dapat diuji terlebih dahulu di Google Chrome.

> **Catatan akademik:** aplikasi ini adalah simulasi toko untuk demonstrasi. Pilihan Transfer Bank, E-Wallet, dan COD tidak memproses pembayaran sungguhan. Data akun, stok, favorit, alamat, keranjang, dan transaksi tersimpan lokal di SQLite pada perangkat/browser yang dipakai; data tidak tersinkron otomatis antarperangkat.

## Akun demo

| Role | Email | Password |
|---|---|---|
| Admin | `admin@wonka.com` | `admin123` |
| User | `user@wonka.com` | `user123` |

Pendaftaran melalui aplikasi hanya membuat akun **user**. Akun admin demo dibuat otomatis saat database pertama kali dibuat.

## Fitur aplikasi

### User

- Login dan registrasi.
- Halaman Tentang & Tampilan untuk informasi versi, lingkungan build, pilihan mode terang/gelap/sistem, dan warna benih Material 3.
- Katalog tetap berisi delapan jenis cokelat Wonka, pencarian, kategori, dan halaman detail produk. Detail dibuka sebagai route baru dengan membawa objek `Product`, lalu kembali ke katalog melalui tombol Back.
- Favorite: simpan/hapus cokelat dengan ikon hati. Data favorit berbeda untuk setiap akun dan disimpan di SQLite.
- Keranjang dengan perubahan jumlah serta validasi stok. Setelah menambah produk muncul notifikasi jumlah seluruh barang di keranjang dan badge jumlah di navigasi.
- Voucher ditampilkan dan diklaim langsung dari Beranda. Voucher yang dipilih otomatis diterapkan pada ringkasan checkout jika minimum belanja terpenuhi; setiap voucher hanya dapat dipakai satu kali.
- Checkout berisi nomor telepon, detail alamat, pilihan provinsi, kabupaten/kota, kecamatan, kelurahan/desa, dan metode pembayaran simulasi.
- REST API Wilayah Indonesia dipanggil bertingkat: provinsi → kabupaten/kota → kecamatan → kelurahan/desa.
- Tombol GPS opsional untuk mengambil koordinat saat ini. Jika izin/lokasi tidak tersedia atau ditolak, pengguna tetap dapat mengetik alamat manual.
- Foto profil dari kamera atau galeri. Foto diperkecil lalu disimpan sebagai Base64 pada SQLite agar dapat digunakan di Android dan Chrome.
- Alamat checkout terakhir diingat untuk memudahkan pesanan berikutnya.
- Riwayat pesanan memuat nomor telepon, alamat pengiriman, metode pembayaran, dan koordinat GPS jika pengguna menyertakannya.
- Halaman Voucher khusus user dihapus; penawaran dan tombol klaim berada di Beranda.

### Admin

- Dashboard statistik penjualan.
- Menambahkan **jumlah stok saja** untuk delapan produk tetap.
- Laporan harian, mingguan, bulanan, dan tahunan.
- Melihat seluruh pesanan beserta detail kontak, alamat pengiriman, metode pembayaran, voucher, produk, dan koordinat GPS jika tersedia.
- Melihat daftar akun user yang terdaftar.
- Mengaktifkan atau menonaktifkan voucher yang tampil di Beranda user.

### UI/UX

- Material Design 3 dengan nuansa cokelat, krem, burgundy, dan emas. Skema warna dibuat dari `ColorScheme.fromSeed`.
- Mode terang, gelap, atau mengikuti sistem; pilihan mode dan warna benih disimpan dengan `shared_preferences`.
- Navigasi samping pada lebar layar ≥ 840 dp dan navigation bar pada layar yang lebih kecil.
- Grid produk, halaman detail, dan halaman checkout menyesuaikan lebar layar, termasuk HP 360 dp.

## Cara menjalankan di Android Studio (Chrome)

### 1. Persiapan

Pastikan sudah memasang Flutter SDK, Android Studio dengan plugin Flutter dan Dart, serta Google Chrome. Verifikasi melalui terminal:

```bash
flutter doctor
flutter --version
```

### 2. Buka proyek

1. Ekstrak ZIP.
2. Buka Android Studio → **Open** → pilih folder `wonka_store_project` (folder yang berisi `pubspec.yaml`).
3. Buka Terminal di folder proyek.

### 3. Pasang package

```bash
flutter pub get
```

Dependensi tambahan untuk Pertemuan 13:

- `image_picker: ^1.2.4` — pemilih kamera/galeri.
- `geolocator: ^14.1.2` — layanan lokasi dan koordinat perangkat.

### 4. Siapkan SQLite untuk Chrome

Sesuai Pertemuan 11, jalankan sekali:

```bash
dart run sqflite_common_ffi_web:setup
```

Perintah ini menyiapkan `web/sqlite3.wasm` dan `web/sqflite_sw.js`. Berkas tersebut dibuat oleh versi package yang dipasang pada komputer masing-masing.

### 5. Jalankan aplikasi

```bash
flutter run -d chrome --web-port=8080
```

Gunakan port `8080` secara konsisten agar penyimpanan browser tetap sama. Akses GPS di web memerlukan konteks aman, yaitu `localhost` atau HTTPS. Di Chrome, lokasi uji dapat ditentukan melalui **DevTools → More tools → Sensors → Location**.

## Pengaturan Android untuk GPS

Bila ingin menjalankan pada HP Android, jalankan `scripts/generate_android_platform.bat` (Windows) untuk membuat folder platform Android dan menambahkan izin lokasi. Jika membuat folder Android secara manual, tambahkan dua izin berikut di `android/app/src/main/AndroidManifest.xml`, tepat di atas tag `<application>`:

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

Untuk proyek Android hasil generate baru, pastikan `minSdk` di `android/app/build.gradle.kts` adalah `24` atau lebih tinggi. **Jangan menambahkan izin `CAMERA` hanya untuk `image_picker`**: plugin menggunakan aplikasi kamera bawaan, sebagaimana dijelaskan pada modul Pertemuan 13. Izin lokasi diminta saat tombol GPS ditekan, bukan saat aplikasi baru dibuka.

## REST API wilayah Indonesia (Pertemuan 10)

Halaman checkout tidak melakukan HTTP langsung. Struktur pemanggilannya:

```text
CheckoutPage
    ↓
CheckoutViewModel
    ↓
GetProvinces / GetRegencies / GetDistricts / GetVillages
    ↓
RegionRepository (kontrak domain)
    ↓
RegionRepositoryImpl
    ↓
RegionApiService (HTTP + JSON)
    ↓
API JSON statis Emsifa (utama)
    ↓ jika gagal
API KodeWilayah (fallback)
```

Sumber utama menggunakan API JSON statis Emsifa:

| Data | Endpoint |
|---|---|
| Provinsi | `GET /provinces.json` |
| Kabupaten/kota | `GET /regencies/{provinceId}.json` |
| Kecamatan | `GET /districts/{regencyId}.json` |
| Kelurahan/desa | `GET /villages/{districtId}.json` |

Base URL utama: `https://www.emsifa.com/api-wilayah-indonesia/v2`.
Fallback: `https://api.kodewilayah.web.id`.

Data wilayah yang berhasil dimuat disimpan pada tabel `api_cache` di SQLite. Ketika request berikutnya gagal karena koneksi luring atau server tidak tersedia, repository mencoba memakai cache untuk kode wilayah yang sama. Cache ini dapat berisi data lama; ketika online, hasil REST terbaru menggantikan cache.

API Emsifa mengembalikan objek JSON dengan array `data` dan field identitas `id` serta `name`; API KodeWilayah menggunakan `code` dan `name`. ID Emsifa berbentuk bertingkat dengan titik. Service menghilangkan titik saat meneruskan kode ke API fallback, serta dapat menyusun kembali kode bertitik bila request berikutnya kembali memakai Emsifa. `RegionApiModel` menerima kedua bentuk kode tersebut. Sumber utama berupa file JSON statis dan dokumentasinya menyebut penggunaan langsung dari frontend melalui `fetch` tanpa API key. Internet digunakan untuk memperbarui pilihan wilayah; jika kedua sumber gagal, aplikasi menggunakan cache lokal yang tersedia, atau menampilkan pesan dan tombol coba lagi jika cache belum pernah dibuat.

Pesan Chrome `ClientException: Failed to fetch` tidak menunjukkan kode HTTP seperti 404. Pada aplikasi web, pesan seperti ini dapat disebabkan oleh CORS, koneksi internet, DNS, atau sertifikat; satu tangkapan layar saja tidak cukup untuk memastikan penyebab spesifiknya. Karena itu sumber utama diganti dan fallback ditambahkan. Koordinat GPS tidak mengubah nama alamat secara otomatis, sehingga detail jalan/patokan tetap perlu diperiksa dan diketik pengguna.

Dokumentasi:
- Emsifa: <https://github.com/emsifa/api-wilayah-indonesia>
- KodeWilayah: <https://kodewilayah.web.id/>

## Arsitektur dan materi perkuliahan

Implementasi mengikuti pola MVVM dan pemisahan lapisan secara bertahap, memakai kontrak domain khusus untuk REST wilayah dan layanan perangkat:

| Pertemuan | Penerapan |
|---|---|
| P7 — Material 3 & Responsif | Theme Material 3, `ColorScheme.fromSeed`, `LayoutBuilder`, mode terang/gelap, breakpoint 840 dp, adaptasi layar HP/laptop |
| P9 — State & MVVM | Provider dan `ChangeNotifier`; ViewModel fitur Home, Cart, Checkout, Favorites, Orders, Profile, dan Theme |
| P10 — REST API | `http`, service, model JSON, repository, use case untuk empat tingkat wilayah |
| P11 — Penyimpanan Lokal | SQLite `sqflite` versi skema 3, migrasi database, `whereArgs`, cache REST luring, dan SharedPreferences untuk sesi/tampilan |
| P12 — Clean Architecture | Domain entity, kontrak repository, use case, `Result`/`Failure`, implementasi data, dan Dependency Container |
| P13 — Fitur Perangkat | `geolocator`, `image_picker`, izin saat fitur dipakai, dan fallback manual saat izin ditolak |
| P14 — Pengujian | Unit test model produk, perhitungan voucher, pemetaan wilayah, repository palsu, cache luring, format alamat, tema, dan GitHub Actions |

### Struktur folder utama

```text
lib/
  config/
    dependency_container.dart       # Composition root / Dependency Injection
  core/
    errors/failure.dart
    result.dart
  config/
    app_config.dart                  # APP_VERSION / APP_ENV dari --dart-define
  domain/
    entities/                       # Region, DeviceLocation
    repositories/                   # Kontrak toko, wilayah, dan layanan perangkat
    usecases/                       # GetProvinces, GetRegencies, ...
  data/
    datasources/                    # RegionApiService (HTTP), RegionCacheDataSource (SQLite)
    models/                         # RegionApiModel (JSON -> Entity)
    repositories/                   # Implementasi repository & plugin perangkat
    app_database.dart               # SQLite, skema versi 3 dan migrasi
    catalog_api_service.dart
  presentation/
    viewmodels/                     # Home, Cart, Checkout, Favorites, Orders, Profile, Theme
  models/                           # Model data Wonka Store
  repositories/                    # Repository data lokal toko
  viewmodels/store_view_model.dart # State sesi/katalog/admin toko
  screens/                          # View/halaman Flutter, AboutPage, ProductDetailPage
  widgets/
assets/
  data/products.json
  images/                            # Delapan ilustrasi produk
web/
test/
```

**Pembagian tanggung jawab:** View hanya menampilkan UI dan meneruskan aksi. ViewModel mengelola state fitur. Domain berisi entitas, kontrak seluruh repositori toko/wilayah, dan use case. Data berisi komunikasi HTTP, parsing JSON, plugin perangkat, dan implementasi SQLite. `StoreViewModel` menerima `StoreRepositoryContract`, sehingga dapat diuji menggunakan implementasi palsu tanpa membuka SQLite. Dependency Container menyusun implementasi yang dibutuhkan aplikasi.

## Alur uji fitur tambahan

1. Login sebagai user: `user@wonka.com` / `user123`.
2. Buka **Belanja**, tekan ikon hati pada beberapa cokelat, lalu buka **Favorit**.
3. Tambahkan beberapa cokelat ke keranjang. Perhatikan notifikasi jumlah barang dan badge Keranjang.
4. Kembali ke **Beranda**, klaim salah satu voucher dan pastikan statusnya menjadi terpilih. Tambahkan cokelat ke Keranjang, lalu tekan **Checkout**.
5. Isi nomor telepon dan detail jalan. Pilih wilayah mulai dari provinsi sampai kelurahan.
6. Tekan **Gunakan GPS**. Izinkan lokasi pada browser atau pilih simulasi lokasi di Chrome DevTools. Bila ditolak, lanjutkan dengan mengisi alamat secara manual.
7. Pilih metode pembayaran simulasi, lalu tekan **Buat pesanan**.
8. Buka **Akun** untuk memeriksa riwayat dan detail pengiriman. Ketuk foto profil untuk memilih kamera atau galeri.
9. Logout dan login admin. Buka menu **Pesanan** untuk memeriksa nomor telepon, alamat lengkap, metode pembayaran, rincian produk, dan koordinat GPS; menu **Laporan** menampilkan ringkasan penjualan.

## Pengujian

Jalankan dari root folder proyek:

```bash
flutter pub get
flutter analyze
flutter test
```

Tes mencakup parsing model JSON, perhitungan voucher, format alamat, API wilayah, pemetaan `Result`/`Failure`, repository palsu, fallback cache luring, dan konfigurasi tema Material 3. GitHub Actions juga menjalankan `flutter analyze` dan `flutter test --coverage` untuk push dan pull request ke branch `main`/`master`.

Fitur GPS dan foto perlu diuji manual pada Chrome (localhost) atau HP Android. Izin dapat ditolak pengguna, sehingga alamat tetap harus bisa disimpan melalui pengisian manual.

## Build Android, versi, dan rilis GitHub

ZIP sumber ini tidak menyertakan folder `android/` agar berkas platform hasil generate tidak mengotori paket sumber. Buat platform Android dan tambahkan izin lokasi dengan salah satu perintah berikut:

```bash
# Linux/macOS
bash scripts/prepare_android.sh

# Windows
scripts\generate_android_platform.bat
```

Setelah itu jalankan:

```bash
flutter pub get
flutter build apk --release --dart-define=APP_ENV=production --dart-define=APP_VERSION=1.3.1+5
```

Versi paket saat ini `1.3.1+5` dan versi skema SQLite `3`. `APP_ENV`, `APP_VERSION`, dan `WONKA_CATALOG_API` dapat diberikan melalui `--dart-define`. Bila tidak mengisi `WONKA_CATALOG_API`, katalog delapan produk berasal dari JSON asset; REST API wilayah tetap diakses melalui internet ketika pengguna membuka checkout.

Workflow `.github/workflows/release.yml` aktif ketika tag `v*` di-push. Workflow membuat APK Android dan paket web, lalu melampirkannya pada GitHub Release. Untuk APK yang ditandatangani dengan upload key tim, isi repository secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, dan `ANDROID_KEY_PASSWORD` sesuai panduan `CONTRIBUTING.md`. Tanpa secrets tersebut, APK memakai debug signing dan hanya untuk pengujian.

Contoh membuat rilis setelah perubahan digabungkan ke `main`:

```bash
git tag -a v1.3.1 -m "Wonka Store 1.3.1"
git push origin v1.3.1
```

Setelah workflow selesai, unduh `app-release.apk` dari tab **Releases** repository GitHub untuk dipasang pada HP penguji. `wonka-store-web.zip` juga tersedia sebagai paket web.

## Git dan kontribusi anggota

Gunakan satu akun Git per anggota agar setiap commit tercatat atas nama pembuat sebenarnya. Panduan pesan commit, pemeriksaan sebelum merge, dan penyiapan upload key tersedia pada `CONTRIBUTING.md`.

**Catatan riwayat:** ZIP yang diterima tidak berisi direktori `.git`, sehingga riwayat commit lama, remote, tag lama, dan kontribusi per anggota tidak dapat dipulihkan dari berkas ini. Setelah project dibuka kembali dari repository asli, pertahankan `.git` dan riwayat yang sudah ada. Bila repository asli memang hilang, inisialisasi repository baru dan minta setiap anggota membuat commit menggunakan identitas Git masing-masing; jangan membuat commit atas nama anggota lain.

## Batasan prototipe

- Database SQLite bersifat lokal. Browser Chrome dengan port berbeda atau perangkat berbeda memiliki penyimpanan terpisah.
- REST API wilayah hanya digunakan untuk membaca nama dan kode administratif. Akun, foto profil, stok, favorit, voucher, alamat checkout, dan transaksi tetap disimpan di SQLite lokal.
- GPS menyimpan lintang/bujur sebagai titik pengiriman. Pengguna tetap memilih wilayah administrasi dan mengisi detail jalan secara manual agar tidak terjadi alamat yang keliru.
- Metode pembayaran bersifat simulasi, bukan integrasi payment gateway.
- Delapan gambar produk adalah ilustrasi lokal untuk prototipe dan bukan foto resmi film.

## Referensi

- Materi kuliah: <https://github.com/antonprafanto/mobile2026>
- API Wilayah Indonesia Emsifa: <https://github.com/emsifa/api-wilayah-indonesia>
- API KodeWilayah fallback: <https://kodewilayah.web.id/>
- `image_picker`: <https://pub.dev/packages/image_picker>
- `geolocator`: <https://pub.dev/packages/geolocator>
