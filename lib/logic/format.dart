// Format tampilan Rupiah dan tanggal Indonesia (Dart murni + intl).
import 'package:intl/intl.dart';

final NumberFormat _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

/// Contoh: 15000 -> "Rp 15.000"
String formatRupiah(int nilai) => _rupiah.format(nilai);

/// Contoh: "Jumat, 1 Januari 2027"
String formatTanggalPanjang(DateTime t) =>
    DateFormat('EEEE, d MMMM y', 'id_ID').format(t);

/// Contoh: "1 Jan 2027"
String formatTanggalPendek(DateTime t) =>
    DateFormat('d MMM y', 'id_ID').format(t);

/// Contoh: "Jum, 1 Jan"
String formatHariPendek(DateTime t) =>
    DateFormat('EEE, d MMM', 'id_ID').format(t);
