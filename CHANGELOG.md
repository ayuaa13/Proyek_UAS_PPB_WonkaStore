# Changelog

## 1.3.1+5

- Memperbaiki error analisis konstanta pada judul penawaran voucher.
- Mengganti pemanggilan `Color.withOpacity` yang deprecated menjadi `withValues(alpha: ...)`.
- Mengganti `DropdownButtonFormField.value` deprecated menjadi `initialValue`.
- Merapikan lint konstruktor `const`, callback dengan parameter tak terpakai, dan elemen koleksi nullable.

## 1.3.0+4

- Menambahkan tema Material 3 mode terang, gelap, dan sistem dengan warna benih yang dapat dipilih serta disimpan pada perangkat.
- Mengubah detail produk menjadi halaman navigasi yang menerima objek produk dan dapat kembali ke katalog.
- Menambahkan cache SQLite untuk data wilayah REST agar pilihan wilayah terakhir tetap dapat digunakan saat luring.
- Menaikkan versi skema database ke 3 dengan migrasi tabel `api_cache`.
- Menambahkan halaman Tentang & Tampilan, informasi versi build, workflow CI, dan workflow rilis APK/web.
- Menambahkan tes repository palsu, pemulihan cache luring, kegagalan jaringan, dan tema Material 3.

## 1.2.0+3

- Merapikan header halaman checkout agar tidak membesar berlebihan pada layar kecil dan browser dengan text scaling tinggi.
- Mengganti sumber utama data wilayah ke API JSON statis Emsifa dan menambahkan fallback KodeWilayah.
- Mengubah kode wilayah Emsifa bertitik menjadi kode ringkas saat fallback ke KodeWilayah.
- Menyediakan retry yang mengulang tingkat wilayah yang sedang gagal.
- Memindahkan klaim voucher ke Beranda; halaman Voucher khusus user dihapus. Voucher yang dipilih otomatis dihitung pada ringkasan checkout jika minimum belanja terpenuhi.
- Menambahkan halaman Pesanan Admin dengan nomor telepon, alamat, metode pembayaran, voucher, rincian item, dan koordinat GPS jika tersedia.
