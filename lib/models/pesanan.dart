import '../logic/tanggal_util.dart';

/// Pesanan pelanggan dengan tanggal ambil.
/// Nama, kategori, dan harga produk disalin saat pesanan dibuat,
/// supaya pesanan lama tidak ikut berubah jika produk diedit atau dihapus.
class Pesanan {
  final int? id;
  final String namaPelanggan;
  final int produkId;
  final String namaProduk;
  final String kategoriProduk;
  final int hargaSatuan;
  final int jumlah;
  final DateTime tanggalAmbil;
  final String catatan;

  Pesanan({
    this.id,
    required this.namaPelanggan,
    required this.produkId,
    required this.namaProduk,
    required this.kategoriProduk,
    required this.hargaSatuan,
    required this.jumlah,
    required DateTime tanggalAmbil,
    this.catatan = '',
  }) : tanggalAmbil = hanyaTanggal(tanggalAmbil);

  /// Total harga dihitung otomatis: harga satuan x jumlah.
  int get totalHarga => hargaSatuan * jumlah;

  factory Pesanan.fromMap(Map<String, dynamic> map) {
    return Pesanan(
      id: map['id'] as int?,
      namaPelanggan: map['nama_pelanggan'] as String,
      produkId: map['produk_id'] as int,
      namaProduk: map['nama_produk'] as String,
      kategoriProduk: map['kategori_produk'] as String,
      hargaSatuan: map['harga_satuan'] as int,
      jumlah: map['jumlah'] as int,
      tanggalAmbil: teksKeTanggal(map['tanggal_ambil'] as String),
      catatan: (map['catatan'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama_pelanggan': namaPelanggan,
      'produk_id': produkId,
      'nama_produk': namaProduk,
      'kategori_produk': kategoriProduk,
      'harga_satuan': hargaSatuan,
      'jumlah': jumlah,
      'total_harga': totalHarga,
      'tanggal_ambil': tanggalKeTeks(tanggalAmbil),
      'catatan': catatan,
    };
  }

  Pesanan copyWith({int? id}) => Pesanan(
    id: id ?? this.id,
    namaPelanggan: namaPelanggan,
    produkId: produkId,
    namaProduk: namaProduk,
    kategoriProduk: kategoriProduk,
    hargaSatuan: hargaSatuan,
    jumlah: jumlah,
    tanggalAmbil: tanggalAmbil,
    catatan: catatan,
  );
}
