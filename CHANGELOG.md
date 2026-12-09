# Changelog

## 1.2.0+3

- Merapikan header halaman checkout agar tidak membesar berlebihan pada layar kecil dan browser dengan text scaling tinggi.
- Mengganti sumber utama data wilayah ke API JSON statis Emsifa dan menambahkan fallback KodeWilayah.
- Mengubah kode wilayah Emsifa bertitik menjadi kode ringkas saat fallback ke KodeWilayah.
- Menyediakan retry yang mengulang tingkat wilayah yang sedang gagal.
- Memindahkan klaim voucher ke Beranda; halaman Voucher khusus user dihapus. Voucher yang dipilih otomatis dihitung pada ringkasan checkout jika minimum belanja terpenuhi.
- Menambahkan halaman Pesanan Admin dengan nomor telepon, alamat, metode pembayaran, voucher, rincian item, dan koordinat GPS jika tersedia.
