# Perbaikan `flutter analyze` — Wonka Store 1.3.1+5

## Error yang terlihat pada tangkapan layar

- `lib/screens/shop_pages.dart:134:76` — `const_eval_method_invocation`. Penyebabnya adalah `TextStyle` dibuat `const` padahal `color` berasal dari `Theme.of(context)`. `const` pada `Expanded` dihapus; gaya teks tetap menggunakan warna tema yang aktif.

## Lint yang terlihat pada tangkapan layar

- `Color.withOpacity` diganti menjadi `Color.withValues(alpha: ...)` di `auth_screen.dart`, `shop_pages.dart`, dan `store_shell.dart`.
- `DropdownButtonFormField.value` diganti menjadi `initialValue` pada dua field checkout.
- Konstruktor `SliverGridDelegateWithMaxCrossAxisExtent` dan `Positioned`/`SoftBadge` yang seluruh argumennya konstan ditandai `const`.
- Parameter callback `errorBuilder` yang tidak digunakan memakai wildcard `_`.
- Elemen `trailing` pada list menggunakan elemen nullable `?trailing`.

## Validasi

Flutter SDK tidak tersedia pada lingkungan pengemasan ini, sehingga `flutter analyze`, `flutter test`, dan build tidak dapat dieksekusi ulang di sini. Perubahan di atas didasarkan pada lokasi dan pesan yang terbaca di screenshot. Screenshot hanya menampilkan sebagian output meskipun ringkasannya menyebut 52 temuan; karena itu dokumen ini tidak mengklaim bahwa seluruh 52 temuan telah hilang.

Setelah mengekstrak project, jalankan:

```bash
flutter pub get
flutter analyze
flutter test
```

Bila masih ada temuan, kirimkan output teks lengkap (salin dari terminal, bukan hanya screenshot) agar setiap baris dapat ditangani berdasarkan file, baris, kolom, dan nama lint.
