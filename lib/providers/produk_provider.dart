import '../models/produk.dart';
import '../services/database_service.dart';
import 'daftar_provider.dart';

/// State management data Produk (CRUD).
class ProdukProvider extends DaftarProvider<Produk> {
  final DatabaseService _db;
  ProdukProvider([DatabaseService? db]) : _db = db ?? DatabaseService.instance;

  @override
  Future<List<Produk>> ambilDariDatabase() => _db.ambilSemuaProduk();

  Future<String?> tambah(Produk p) => jalankan(() => _db.tambahProduk(p));
  Future<String?> ubah(Produk p) => jalankan(() => _db.ubahProduk(p));
  Future<String?> hapus(int id) =>
      jalankan(() => _db.hapusProduk(id), hapusDulu: (p) => p.id == id);
}
