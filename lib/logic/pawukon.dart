// Hari suci berdasarkan kalender Pawukon Bali (siklus 210 hari).
// Dart murni. Tanggal dihitung otomatis dari satu tanggal acuan Galungan,
// karena Pawukon selalu berulang tepat setiap 210 hari.
// Acuan Galungan bisa diubah pengguna jika ternyata salah.

import 'tanggal_util.dart';

class Pawukon {
  /// Acuan bawaan: Hari Raya Galungan, Rabu (Buda Kliwon) Dungulan, 19 Nov 2025.
  static final DateTime acuanBawaan = DateTime(2025, 11, 19);

  static const int siklus = 210;

  /// Jarak hari setiap rerainan dari Galungan di dalam siklus 210 hari.
  static const Map<String, int> jarakDariGalungan = {
    'Galungan': 0, // Buda Kliwon Dungulan
    'Kuningan': 10, // Saniscara Kliwon Kuningan (10 hari setelah Galungan)
    'Tumpek Klurut': 45, // Saniscara Kliwon Krulut
    'Tumpek Kandang': 80, // Saniscara Kliwon Uye
    'Tumpek Wayang': 115, // Saniscara Kliwon Wayang
    'Saraswati': 136, // Saniscara Umanis Watugunung
    'Banyu Pinaruh': 137, // Redite Paing Sinta (sehari setelah Saraswati)
    'Pagerwesi': 140, // Buda Kliwon Sinta
    'Tumpek Landep': 150, // Saniscara Kliwon Landep
    'Tumpek Uduh': 185, // Saniscara Kliwon Wariga
  };

  /// Tanggal acuan Galungan yang dipakai (bawaan atau hasil ubahan pengguna).
  final DateTime acuanGalungan;

  Pawukon({DateTime? acuanGalungan})
    : acuanGalungan = hanyaTanggal(acuanGalungan ?? acuanBawaan);

  /// Posisi tanggal di dalam siklus 210 hari (0 = Galungan).
  /// Modulo dibuat selalu positif agar tanggal sebelum acuan tetap benar.
  int posisiDalamSiklus(DateTime tanggal) {
    final selisih = selisihHari(acuanGalungan, tanggal);
    return ((selisih % siklus) + siklus) % siklus;
  }

  /// Nama rerainan Pawukon pada tanggal itu (kosong jika tidak ada).
  List<String> rerainanPada(DateTime tanggal) {
    final posisi = posisiDalamSiklus(tanggal);
    return [
      for (final e in jarakDariGalungan.entries)
        if (e.value == posisi) e.key,
    ];
  }

  /// Tanggal berikutnya (mulai [dari], termasuk hari itu) untuk rerainan [nama].
  DateTime berikutnya(String nama, DateTime dari) {
    final target = jarakDariGalungan[nama]!;
    final awal = hanyaTanggal(dari);
    final maju =
        ((target - posisiDalamSiklus(awal)) % siklus + siklus) % siklus;
    return DateTime(awal.year, awal.month, awal.day + maju);
  }
}
