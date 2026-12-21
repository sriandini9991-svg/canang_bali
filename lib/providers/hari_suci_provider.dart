import '../logic/aturan_produksi.dart';
import '../logic/tanggal_util.dart';
import '../models/hari_suci.dart';
import '../models/koreksi_hari_suci.dart';
import '../services/database_service.dart';
import 'daftar_provider.dart';

/// State management hari suci:
/// - acuan Kajeng Kliwon
/// - daftar Purnama, Tilem, Nyepi, Siwaratri (CRUD)
/// - acuan Galungan & koreksi tanggal rerainan Pawukon (bisa diedit)
class HariSuciProvider extends DaftarProvider<HariSuci> {
  final DatabaseService _db;
  HariSuciProvider([DatabaseService? db])
    : _db = db ?? DatabaseService.instance;

  DateTime? _acuanKajengKliwon;
  DateTime? get acuanKajengKliwon => _acuanKajengKliwon;

  DateTime? _acuanGalungan; // null = pakai acuan bawaan
  DateTime? get acuanGalunganDiubah => _acuanGalungan;

  List<KoreksiHariSuci> _koreksi = [];
  List<KoreksiHariSuci> get daftarKoreksi => List.unmodifiable(_koreksi);

  @override
  Future<List<HariSuci>> ambilDariDatabase() async {
    _acuanKajengKliwon = await _db.ambilAcuanKajengKliwon();
    _acuanGalungan = await _db.ambilAcuanGalungan();
    _koreksi = await _db.ambilSemuaKoreksi();
    return _db.ambilSemuaHariSuci();
  }

  /// Objek logika untuk mengenali hari suci (dipakai rekomendasi & kalender).
  KalenderHariSuci get kalender => KalenderHariSuci(
    acuanKajengKliwon: _acuanKajengKliwon,
    daftarHariSuci: items,
    acuanGalungan: _acuanGalungan,
    daftarKoreksi: _koreksi,
  );

  /// Validasi: satu tanggal hanya boleh berisi satu hari suci yang diisi pengguna.
  bool tanggalSudahAda(DateTime tanggal, {int? kecualiId}) =>
      items.any((h) => hariSama(h.tanggal, tanggal) && h.id != kecualiId);

  // ---- Kajeng Kliwon ----
  Future<String?> simpanAcuan(DateTime tanggal) =>
      jalankan(() => _db.simpanAcuanKajengKliwon(tanggal));

  // ---- Purnama / Tilem / Nyepi / Siwaratri ----
  Future<String?> tambah(HariSuci h) => jalankan(() => _db.tambahHariSuci(h));
  Future<String?> ubah(HariSuci h) => jalankan(() => _db.ubahHariSuci(h));
  Future<String?> hapus(int id) =>
      jalankan(() => _db.hapusHariSuci(id), hapusDulu: (h) => h.id == id);

  // ---- Pawukon: acuan Galungan ----
  /// Mengubah acuan Galungan. Semua rerainan Pawukon ikut bergeser,
  /// jadi koreksi per tanggal yang lama dihapus agar tidak membingungkan.
  Future<String?> simpanAcuanGalungan(DateTime tanggal) => jalankan(() async {
    await _db.simpanAcuanGalungan(tanggal);
    await _hapusSemuaKoreksi();
  });

  /// Kembali ke acuan Galungan bawaan (19 November 2025).
  Future<String?> kembalikanAcuanGalungan() => jalankan(() async {
    await _db.hapusAcuanGalungan();
    await _hapusSemuaKoreksi();
  });

  Future<void> _hapusSemuaKoreksi() async {
    for (final k in _koreksi) {
      await _db.hapusKoreksi(k.id!);
    }
  }

  // ---- Pawukon: koreksi satu rerainan ----
  Future<String?> koreksiTanggal(
    String nama,
    DateTime tanggalAsli,
    DateTime tanggalBaru,
  ) => jalankan(
    () => _db.simpanKoreksi(
      KoreksiHariSuci(
        nama: nama,
        tanggalAsli: tanggalAsli,
        tanggalBaru: tanggalBaru,
      ),
    ),
  );

  Future<String?> hapusKoreksi(int id) => jalankan(() => _db.hapusKoreksi(id));
}
