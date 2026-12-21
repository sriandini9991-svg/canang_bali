import '../logic/tanggal_util.dart';

/// Catatan jumlah canang yang terjual dalam satu hari.
/// Dipakai untuk menghitung rata-rata penjualan harian biasa.
class PenjualanHarian {
  final int? id;
  final DateTime tanggal;
  final int jumlahCanangTerjual;

  PenjualanHarian({
    this.id,
    required DateTime tanggal,
    required this.jumlahCanangTerjual,
  }) : tanggal = hanyaTanggal(tanggal);

  factory PenjualanHarian.fromMap(Map<String, dynamic> map) {
    return PenjualanHarian(
      id: map['id'] as int?,
      tanggal: teksKeTanggal(map['tanggal'] as String),
      jumlahCanangTerjual: map['jumlah_canang_terjual'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'tanggal': tanggalKeTeks(tanggal),
      'jumlah_canang_terjual': jumlahCanangTerjual,
    };
  }

  PenjualanHarian copyWith({int? id}) => PenjualanHarian(
    id: id ?? this.id,
    tanggal: tanggal,
    jumlahCanangTerjual: jumlahCanangTerjual,
  );
}
