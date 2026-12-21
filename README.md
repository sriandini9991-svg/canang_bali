# Canang Bali: Pesanan Canang dan Banten

| | |
|---|---|
| **Nama** | Ni Komang Sri Andini |
| **NIM** | 2401010054 |
| **Mata kuliah** | Pemrograman Mobile (SI23P0704) |
| **Dosen** | Ida Bagus Kresna Sudiatmika, S.Kom., M.T. |

Aplikasi Android untuk penjual canang dan banten: mencatat produk dan pesanan pelanggan, menyimpan data hari suci Bali, dan memberi rekomendasi jumlah produksi canang untuk 14 hari ke depan.

## Teknologi

- Flutter (stable 3.50) dan Dart 3, dengan `material_ui`
- State management: `provider`
- Database lokal: `sqflite` + `path` (data tetap ada setelah aplikasi ditutup)
- `intl` untuk format Rupiah dan tanggal Bahasa Indonesia
- `table_calendar` untuk kalender hari suci (bonus)
- Navigasi: `Navigator`

## Fitur

1. **Produk**: tambah, lihat, ubah, hapus produk (canang, banten, lainnya) beserta harga dan satuan.
2. **Pesanan**: catat pesanan pelanggan dengan tanggal ambil. Total harga dihitung otomatis.
3. **Penjualan Harian**: catat jumlah canang terjual per hari, sebagai dasar rata-rata penjualan.
4. **Hari Suci**:
   - Kajeng Kliwon: dihitung dari tanggal acuan yang diatur pengguna (setiap 15 hari).
   - Purnama, Tilem, Nyepi, Siwaratri: tanggal diisi pengguna (tambah, ubah, hapus).
   - Galungan, Kuningan, Saraswati, Banyu Pinaruh, Pagerwesi, Tumpek Landep, Tumpek Uduh, Tumpek Kandang, Tumpek Klurut, Tumpek Wayang: dihitung otomatis dari siklus Pawukon 210 hari. Jika ada tanggal yang salah, acuan Galungan bisa diubah (semua ikut bergeser) atau tiap rerainan bisa dikoreksi satu per satu.
5. **Rekomendasi Produksi**: jumlah produksi canang untuk 14 hari mulai hari ini.
6. **Rekap Pesanan**: pesanan dikelompokkan per tanggal ambil, dengan filter tanggal.
7. **Kalender (bonus)**: tanda warna berbeda untuk setiap jenis hari suci.

Setiap layar memiliki tampilan sedang memuat, data kosong, dan error. Setiap form memiliki validasi.

## Aturan bisnis

- Kajeng Kliwon berulang setiap 15 hari dari tanggal acuan.
- Faktor hari: hari biasa 1; Kajeng Kliwon 2; Purnama atau Tilem 2; Kajeng Kliwon bersamaan dengan Purnama/Tilem 3.
- Rekomendasi = rata-rata penjualan harian biasa × faktor + jumlah pesanan canang pada tanggal itu.
- Rata-rata penjualan harian biasa hanya dihitung dari hari dengan faktor 1.
- Hari suci lain (Galungan, Kuningan, Tumpek, Nyepi, Siwaratri, dll.) hanya ditampilkan sebagai informasi, faktornya tetap 1 sesuai aturan bisnis.

Aturan ini ditulis sebagai kelas Dart biasa di `lib/logic/aturan_produksi.dart` dan diuji di `test/aturan_bisnis_test.dart` (16 unit test, termasuk semua contoh uji dari dosen).

## Struktur folder

```
lib/
  main.dart
  models/      Produk, Pesanan, PenjualanHarian, HariSuci (fromMap/toMap)
  services/    database_service.dart (SQLite)
  logic/       aturan bisnis & format (Dart murni)
  providers/   state management (Provider)
  screens/     semua layar
  widgets/     tema, tampilan loading/kosong/error, ornamen
test/
  aturan_bisnis_test.dart
```

## Cara menjalankan

1. Pasang Flutter SDK (stable) dan Android Studio, lalu pastikan `flutter doctor` tidak ada masalah untuk Android.
2. Clone repository ini, lalu masuk ke foldernya:
   ```
   git clone <link-repository>
   cd canang_bali
   ```
3. Ambil package:
   ```
   flutter pub get
   ```
4. Sambungkan HP Android (USB debugging aktif) atau nyalakan emulator, lalu jalankan:
   ```
   flutter run
   ```
5. Menjalankan unit test dan analisis kode:
   ```
   flutter test
   flutter analyze
   ```
6. Membuat APK release:
   ```
   flutter build apk --release
   ```
   Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

## Screenshot

| Beranda | Produk | Pesanan | Penjualan Harian |
|---|---|---|---|
| <img src="screenshots/Beranda.jpeg" width="200"> | <img src="screenshots/produk.jpeg" width="200"> | <img src="screenshots/Pesanan.jpeg" width="200"> | <img src="screenshots/pejualan.jpeg" width="200"> |

| Hari Suci | Rekomendasi Produksi | Rekap Pesanan | Kalender Hari Suci |
|---|---|---|---|
| <img src="screenshots/hari%20suci.jpeg" width="200"> | <img src="screenshots/rekomendasi.jpeg" width="200"> | <img src="screenshots/rekap.jpeg" width="200"> | <img src="screenshots/kalender.jpeg" width="200"> |
