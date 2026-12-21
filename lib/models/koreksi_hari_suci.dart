import '../logic/tanggal_util.dart';

/// Koreksi tanggal untuk satu rerainan Pawukon yang dihitung otomatis.
/// Contoh: Kuningan yang dihitung jatuh 27 Jun 2026 dipindah pengguna ke tanggal lain.
class KoreksiHariSuci {
  final int? id;
  final String nama; // contoh: "Kuningan"
  final DateTime tanggalAsli; // tanggal hasil hitungan otomatis
  final DateTime tanggalBaru; // tanggal yang benar menurut pengguna

  KoreksiHariSuci({
    this.id,
    required this.nama,
    required DateTime tanggalAsli,
    required DateTime tanggalBaru,
  }) : tanggalAsli = hanyaTanggal(tanggalAsli),
       tanggalBaru = hanyaTanggal(tanggalBaru);

  factory KoreksiHariSuci.fromMap(Map<String, dynamic> map) {
    return KoreksiHariSuci(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      tanggalAsli: teksKeTanggal(map['tanggal_asli'] as String),
      tanggalBaru: teksKeTanggal(map['tanggal_baru'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'tanggal_asli': tanggalKeTeks(tanggalAsli),
      'tanggal_baru': tanggalKeTeks(tanggalBaru),
    };
  }
}
