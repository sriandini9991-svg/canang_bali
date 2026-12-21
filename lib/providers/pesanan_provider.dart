import '../logic/tanggal_util.dart';
import '../models/pesanan.dart';
import '../services/database_service.dart';
import 'daftar_provider.dart';

/// State management data Pesanan (CRUD) + rekap per tanggal ambil.
class PesananProvider extends DaftarProvider<Pesanan> {
  final DatabaseService _db;
  PesananProvider([DatabaseService? db]) : _db = db ?? DatabaseService.instance;

  @override
  Future<List<Pesanan>> ambilDariDatabase() => _db.ambilSemuaPesanan();

  Future<String?> tambah(Pesanan p) => jalankan(() => _db.tambahPesanan(p));
  Future<String?> ubah(Pesanan p) => jalankan(() => _db.ubahPesanan(p));
  Future<String?> hapus(int id) =>
      jalankan(() => _db.hapusPesanan(id), hapusDulu: (p) => p.id == id);

  /// Pesanan yang diambil pada tanggal tertentu.
  List<Pesanan> padaTanggal(DateTime tanggal) =>
      items.where((p) => hariSama(p.tanggalAmbil, tanggal)).toList();

  /// Rekap: pesanan dikelompokkan per tanggal ambil (urut dari yang terdekat).
  Map<DateTime, List<Pesanan>> get rekapPerTanggal {
    final hasil = <DateTime, List<Pesanan>>{};
    final urut = [...items]
      ..sort((a, b) => a.tanggalAmbil.compareTo(b.tanggalAmbil));
    for (final p in urut) {
      hasil.putIfAbsent(p.tanggalAmbil, () => []).add(p);
    }
    return hasil;
  }
}
