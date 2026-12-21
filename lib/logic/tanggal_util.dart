// Fungsi bantu tanggal (Dart murni, tanpa Flutter).
// Semua perbandingan tanggal di aplikasi hanya memakai tahun-bulan-hari,
// jam dan menit selalu dibuang.

/// Membuang jam/menit/detik dari sebuah tanggal.
DateTime hanyaTanggal(DateTime t) => DateTime(t.year, t.month, t.day);

/// Apakah dua tanggal jatuh di hari yang sama.
bool hariSama(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Selisih hari dari [dari] ke [ke]. Hasil negatif jika [ke] sebelum [dari].
/// Memakai UTC supaya tidak terpengaruh pergantian jam (daylight saving).
int selisihHari(DateTime dari, DateTime ke) {
  final a = DateTime.utc(dari.year, dari.month, dari.day);
  final b = DateTime.utc(ke.year, ke.month, ke.day);
  return b.difference(a).inDays;
}

/// Mengubah tanggal menjadi teks "yyyy-MM-dd" untuk disimpan di database.
String tanggalKeTeks(DateTime t) {
  final y = t.year.toString().padLeft(4, '0');
  final m = t.month.toString().padLeft(2, '0');
  final d = t.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Mengubah teks "yyyy-MM-dd" dari database menjadi tanggal.
DateTime teksKeTanggal(String teks) => hanyaTanggal(DateTime.parse(teks));
