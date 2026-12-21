import '../logic/aturan_produksi.dart';
import 'hari_suci_provider.dart';
import 'penjualan_provider.dart';
import 'pesanan_provider.dart';

/// Hasil rekomendasi produksi 14 hari.
/// Dibuat ulang otomatis (lewat ProxyProvider di main.dart) setiap kali
/// data pesanan, penjualan, atau hari suci berubah.
class RekomendasiProvider {
  final bool isLoading;
  final String? error;
  final double rataRataHariBiasa;
  final List<BarisRekomendasi> baris;

  const RekomendasiProvider({
    required this.isLoading,
    required this.error,
    required this.rataRataHariBiasa,
    required this.baris,
  });

  /// Belum ada data penjualan di hari biasa -> rata-rata 0.
  bool get belumAdaDataPenjualan => rataRataHariBiasa == 0;

  factory RekomendasiProvider.hitung({
    required PesananProvider pesanan,
    required PenjualanProvider penjualan,
    required HariSuciProvider hariSuci,
    DateTime? hariIni,
  }) {
    final kalender = hariSuci.kalender;
    return RekomendasiProvider(
      isLoading: pesanan.isLoading || penjualan.isLoading || hariSuci.isLoading,
      error: pesanan.error ?? penjualan.error ?? hariSuci.error,
      rataRataHariBiasa: RekomendasiProduksi.rataRataHariBiasa(
        penjualan.items,
        kalender,
      ),
      // 14 hari ke depan dimulai dari HARI INI
      baris: RekomendasiProduksi.untukBeberapaHari(
        mulai: hariIni ?? DateTime.now(),
        kalender: kalender,
        penjualan: penjualan.items,
        pesanan: pesanan.items,
      ),
    );
  }
}
