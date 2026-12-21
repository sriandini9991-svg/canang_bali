import 'package:flutter/foundation.dart';

/// Dasar untuk semua provider daftar data (produk, pesanan, dll.).
/// Menyimpan status: sedang memuat, error, dan isi data.
abstract class DaftarProvider<T> extends ChangeNotifier {
  List<T> _items = [];
  bool _isLoading = false;
  String? _error;

  List<T> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _items.isEmpty;

  /// Diisi oleh turunan: cara mengambil data dari database.
  @protected
  Future<List<T>> ambilDariDatabase();

  /// Memuat ulang data dari database.
  /// [diam] = true: tidak menampilkan layar loading (dipakai setelah simpan/hapus
  /// dan saat tarik-untuk-segarkan, supaya tampilan tidak berkedip).
  Future<void> muat({bool diam = false}) async {
    if (!diam) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }
    try {
      _items = await ambilDariDatabase();
      _error = null;
    } catch (e) {
      _error = 'Gagal memuat data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menjalankan operasi tambah/ubah/hapus lalu memuat ulang data.
  /// [hapusDulu]: item yang cocok langsung dihilangkan dari layar sebelum
  /// database selesai (efek hapus instan, dipakai juga oleh geser-untuk-hapus).
  /// Mengembalikan pesan error (null jika berhasil) untuk ditampilkan di layar.
  @protected
  Future<String?> jalankan(
    Future<void> Function() operasi, {
    bool Function(T item)? hapusDulu,
  }) async {
    if (hapusDulu != null) {
      _items = _items.where((e) => !hapusDulu(e)).toList();
      notifyListeners();
    }
    try {
      await operasi();
      await muat(diam: true);
      return null;
    } catch (e) {
      await muat(diam: true); // kembalikan data sebenarnya jika gagal
      return 'Terjadi kesalahan: $e';
    }
  }
}
