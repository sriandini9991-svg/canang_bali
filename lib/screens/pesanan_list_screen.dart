import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../models/pesanan.dart';
import '../providers/pesanan_provider.dart';
import '../widgets/animasi.dart';
import '../widgets/dialog_util.dart';
import '../widgets/state_views.dart';
import '../widgets/tema.dart';
import 'pesanan_form_screen.dart';

/// Daftar pesanan pelanggan (terbaru di atas).
class PesananListScreen extends StatelessWidget {
  const PesananListScreen({super.key});

  void _bukaForm(BuildContext context, [Pesanan? pesanan]) {
    bukaHalaman(context, PesananFormScreen(pesanan: pesanan));
  }

  Future<void> _hapus(
    BuildContext context,
    Pesanan p, {
    bool sudahDikonfirmasi = false,
  }) async {
    final provider = context.read<PesananProvider>();
    if (!sudahDikonfirmasi &&
        !await konfirmasiHapus(context, 'Pesanan ${p.namaPelanggan}')) {
      return;
    }
    final error = await provider.hapus(p.id!);
    if (!context.mounted) return;
    tampilkanPesan(context, error ?? 'Pesanan dihapus', error: error != null);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PesananProvider>();
    return Scaffold(
      appBar: appBarBali('Pesanan'),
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
          ikon: Icons.receipt_long_outlined,
          judul: 'Belum ada pesanan',
          pesan: 'Tekan tombol Tambah untuk mencatat pesanan pelanggan.',
        ),
        isi: () => ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 96),
          itemCount: provider.items.length,
          itemBuilder: (_, i) {
            final p = provider.items[i];
            // Muncul bertahap + geser ke kiri untuk menghapus
            return MunculBertahap(
              index: i,
              child: Dismissible(
                key: ValueKey('pesanan-${p.id}'),
                direction: DismissDirection.endToStart,
                background: const LatarHapus(),
                confirmDismiss: (_) =>
                    konfirmasiHapus(context, 'Pesanan ${p.namaPelanggan}'),
                onDismissed: (_) => _hapus(context, p, sudahDikonfirmasi: true),
                child: Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: WarnaBali.gold,
                      foregroundColor: WarnaBali.maroon,
                      child: Icon(Icons.person_outline),
                    ),
                    title: Text(p.namaPelanggan),
                    subtitle: Text(
                      '${p.jumlah} × ${p.namaProduk}\n'
                      'Ambil: ${formatTanggalPanjang(p.tanggalAmbil)}',
                    ),
                    isThreeLine: true,
                    onTap: () => _bukaForm(context, p),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatRupiah(p.totalHarga),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        InkWell(
                          onTap: () => _hapus(context, p),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.delete_outline, size: 22),
                          ),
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
