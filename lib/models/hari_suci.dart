import '../logic/tanggal_util.dart';

/// Jenis hari suci yang tanggalnya diisi pengguna (berdasarkan kalender sasih,
/// sehingga tidak bisa dihitung otomatis seperti Pawukon).
/// Kajeng Kliwon dihitung dari tanggal acuan, rerainan Pawukon dihitung otomatis.
class JenisHariSuci {
  static const purnama = 'Purnama';
  static const tilem = 'Tilem';
  static const nyepi = 'Nyepi';
  static const siwaratri = 'Siwaratri';

  static const semua = [purnama, tilem, nyepi, siwaratri];

  /// Hanya Purnama dan Tilem yang memengaruhi faktor produksi (aturan dosen).
  static const penentuFaktor = [purnama, tilem];
}

/// Tanggal hari suci yang dimasukkan pengguna (Purnama, Tilem, Nyepi, Siwaratri).
class HariSuci {
  final int? id;
  final DateTime tanggal;
  final String jenis;

  HariSuci({this.id, required DateTime tanggal, required this.jenis})
    : tanggal = hanyaTanggal(tanggal);

  factory HariSuci.fromMap(Map<String, dynamic> map) {
    return HariSuci(
      id: map['id'] as int?,
      tanggal: teksKeTanggal(map['tanggal'] as String),
      jenis: map['jenis'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'tanggal': tanggalKeTeks(tanggal),
      'jenis': jenis,
    };
  }

  HariSuci copyWith({int? id}) =>
      HariSuci(id: id ?? this.id, tanggal: tanggal, jenis: jenis);
}
