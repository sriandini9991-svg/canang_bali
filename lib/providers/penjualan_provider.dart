import '../logic/tanggal_util.dart';
import '../models/penjualan_harian.dart';
import '../services/database_service.dart';
import 'daftar_provider.dart';

/// State management data Penjualan Harian (CRUD).
class PenjualanProvider extends DaftarProvider<PenjualanHarian> {
  final DatabaseService _db;
  PenjualanProvider([DatabaseService? db])
    : _db = db ?? DatabaseService.instance;

  @override
  Future<List<PenjualanHarian>> ambilDariDatabase() =>
      _db.ambilSemuaPenjualan();

  /// Validasi: satu tanggal hanya boleh punya satu catatan penjualan.
  bool tanggalSudahAda(DateTime tanggal, {int? kecualiId}) =>
      items.any((p) => hariSama(p.tanggal, tanggal) && p.id != kecualiId);

  Future<String?> tambah(PenjualanHarian p) =>
      jalankan(() => _db.tambahPenjualan(p));
  Future<String?> ubah(PenjualanHarian p) =>
      jalankan(() => _db.ubahPenjualan(p));
  Future<String?> hapus(int id) =>
      jalankan(() => _db.hapusPenjualan(id), hapusDulu: (p) => p.id == id);
}
