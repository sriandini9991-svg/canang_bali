import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../providers/hari_suci_provider.dart';
import '../providers/penjualan_provider.dart';
import '../providers/pesanan_provider.dart';
import '../providers/rekomendasi_provider.dart';
import '../widgets/animasi.dart';
import '../widgets/ornamen_bali.dart';
import '../widgets/state_views.dart';
import '../widgets/tema.dart';

/// Rekomendasi jumlah produksi canang untuk 14 hari mulai hari ini.
/// Rumus: bulatkan(rata-rata hari biasa x faktor) + pesanan canang tanggal itu.
class RekomendasiScreen extends StatelessWidget {
  const RekomendasiScreen({super.key});

  void _muatUlang(BuildContext context) {
    context.read<PesananProvider>().muat();
    context.read<PenjualanProvider>().muat();
    context.read<HariSuciProvider>().muat();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<RekomendasiProvider>();
    // Nilai terbesar, untuk panjang batang animasi
    final maks = data.baris.fold<int>(
      1,
      (m, b) => b.rekomendasi > m ? b.rekomendasi : m,
    );
    final acuanBelumDiatur =
        context.watch<HariSuciProvider>().acuanKajengKliwon == null;

    return Scaffold(
      appBar: appBarBali('Rekomendasi Produksi'),
      body: TampilanData(
        isLoading: data.isLoading,
        error: data.error,
        isEmpty: data.baris.isEmpty,
        onCobaLagi: () => _muatUlang(context),
        onRefresh: () async {
          await Future.wait([
            context.read<PesananProvider>().muat(diam: true),
            context.read<PenjualanProvider>().muat(diam: true),
            context.read<HariSuciProvider>().muat(diam: true),
          ]);
        },
        kosong: const EmptyState(
          ikon: Icons.insights_outlined,
          judul: 'Belum ada rekomendasi',
          pesan: 'Data belum tersedia.',
        ),
        isi: () => ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            Card(
              color: WarnaBali.gold,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rata-rata penjualan harian biasa'),
                    Text(
                      '${data.rataRataHariBiasa.toStringAsFixed(1)} canang',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Rekomendasi = rata-rata × faktor + pesanan canang\n'
                      'Faktor: hari biasa 1 · Kajeng Kliwon 2 · Purnama/Tilem 2 · '
                      'Kajeng Kliwon bersamaan Purnama/Tilem 3.\n'
                      'Hari suci lain (Galungan, Tumpek, Nyepi, dll.) '
                      'ditampilkan sebagai informasi, faktornya tetap 1.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            if (data.belumAdaDataPenjualan)
              const _Peringatan(
                'Belum ada data penjualan di hari biasa, jadi rata-rata = 0. '
                'Isi data di menu Penjualan Harian.',
              ),
            if (acuanBelumDiatur)
              const _Peringatan(
                'Tanggal acuan Kajeng Kliwon belum diatur. '
                'Atur di menu Hari Suci.',
              ),
            for (final (i, b) in data.baris.indexed)
              MunculBertahap(
                index: i,
                child: Card(
                  child: ListTile(
                    title: Text(formatTanggalPanjang(b.tanggal)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (b.labelHariSuci.isNotEmpty)
                          Wrap(
                            children: [
                              for (final l in b.labelHariSuci) LabelHariSuci(l),
                            ],
                          ),
                        Text(
                          'Faktor ${b.faktor} · Pesanan canang ${b.pesananCanang}',
                        ),
                        const SizedBox(height: 6),
                        BatangAnimasi(
                          nilai: b.rekomendasi / maks,
                          warna: b.faktor > 1
                              ? WarnaBali.maroon
                              : WarnaBali.hijau,
                        ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AngkaBerjalan(
                          b.rekomendasi,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: WarnaBali.maroon,
                          ),
                        ),
                        const Text('canang', style: TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Peringatan extends StatelessWidget {
  final String pesan;
  const _Peringatan(this.pesan);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFFFF3CD),
      child: ListTile(
        leading: const Icon(Icons.info_outline, color: Colors.orange),
        title: Text(pesan, style: const TextStyle(fontSize: 13)),
      ),
    );
  }
}
