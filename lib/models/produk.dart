/// Kategori produk yang tersedia.
class KategoriProduk {
  static const canang = 'Canang';
  static const banten = 'Banten';
  static const lainnya = 'Lainnya';
  static const semua = [canang, banten, lainnya];
}

/// Data produk (canang, banten, dan lainnya) beserta harganya.
class Produk {
  final int? id;
  final String nama;
  final String kategori;
  final int harga; // dalam Rupiah
  final String satuan; // contoh: pcs, tanding, set

  const Produk({
    this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.satuan,
  });

  /// Membuat objek Produk dari baris tabel SQLite.
  factory Produk.fromMap(Map<String, dynamic> map) {
    return Produk(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      kategori: map['kategori'] as String,
      harga: map['harga'] as int,
      satuan: map['satuan'] as String,
    );
  }

  /// Mengubah Produk menjadi Map untuk disimpan ke tabel SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'kategori': kategori,
      'harga': harga,
      'satuan': satuan,
    };
  }

  Produk copyWith({int? id}) => Produk(
    id: id ?? this.id,
    nama: nama,
    kategori: kategori,
    harga: harga,
    satuan: satuan,
  );
}
