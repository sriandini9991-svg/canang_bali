import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../models/penjualan_harian.dart';
import '../providers/hari_suci_provider.dart';
import '../providers/penjualan_provider.dart';
import '../widgets/animasi.dart';
import '../widgets/dialog_util.dart';
import '../widgets/ornamen_bali.dart';
import '../widgets/state_views.dart';
import '../widgets/tema.dart';
import 'penjualan_form_screen.dart';

/// Daftar catatan penjualan canang per hari.
/// Data ini dipakai menghitung rata-rata penjualan harian biasa.
class PenjualanListScreen extends StatelessWidget {
  const PenjualanListScreen({super.key});

  void _bukaForm(BuildContext context, [PenjualanHarian? data]) {
    bukaHalaman(context, PenjualanFormScreen(penjualan: data));
  }

  Future<void> _hapus(
    BuildContext context,
    PenjualanHarian p, {
    bool sudahDikonfirmasi = false,
  }) async {
    final provider = context.read<PenjualanProvider>();
    if (!sudahDikonfirmasi &&
        !await konfirmasiHapus(
          context,
          'Penjualan ${formatTanggalPendek(p.tanggal)}',
        )) {
      return;
    }
    final error = await provider.hapus(p.id!);
    if (!context.mounted) return;
    tampilkanPesan(
      context,
      error ?? 'Data penjualan dihapus',
      error: error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PenjualanProvider>();
    final kalender = context.watch<HariSuciProvider>().kalender;
    return Scaffold(
      appBar: appBarBali('Penjualan Harian'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: TampilanData(
        isLoading: provider.isLoading,
        error: provider.error,
        isEmpty: provider.isEmpty,
        onCobaLagi: provider.muat,
        onRefresh: () => provider.muat(diam: true),
        kosong: const EmptyState(
          ikon: Icons.point_of_sale_outlined,
          judul: 'Belum ada data penjualan',
          pesan:
              'Catat jumlah canang yang terjual setiap hari. '
              'Data hari biasa dipakai untuk menghitung rekomendasi produksi.',
        ),
        isi: () => ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 96),
          itemCount: provider.items.length,
          itemBuilder: (_, i) {
            final p = provider.items[i];
            final label = kalender.labelHariSuci(p.tanggal);
            final dihitung = kalender.faktorHari(p.tanggal) == 1;
            // Muncul bertahap + geser ke kiri untuk menghapus
            return MunculBertahap(
              index: i,
              child: Dismissible(
                key: ValueKey('penjualan-${p.id}'),
                direction: DismissDirection.endToStart,
                background: const LatarHapus(),
                confirmDismiss: (_) => konfirmasiHapus(
                  context,
                  'Penjualan ${formatTanggalPendek(p.tanggal)}',
                ),
                onDismissed: (_) => _hapus(context, p, sudahDikonfirmasi: true),
                child: Card(
                  child: ListTile(
                    title: Text(formatTanggalPanjang(p.tanggal)),
                    // Hanya hari berfaktor 1 yang masuk perhitungan rata-rata
                    subtitle: Wrap(
                      children: [
                        for (final l in label) LabelHariSuci(l),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            dihitung
                                ? 'Faktor 1 · dihitung dalam rata-rata'
                                : 'Faktor ${kalender.faktorHari(p.tanggal)} · tidak dihitung',
                          ),
                        ),
                      ],
                    ),
                    onTap: () => _bukaForm(context, p),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${p.jumlahCanangTerjual}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _hapus(context, p),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
