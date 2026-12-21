import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../models/produk.dart';
import '../providers/produk_provider.dart';
import '../widgets/animasi.dart';
import '../widgets/dialog_util.dart';
import '../widgets/state_views.dart';
import '../widgets/tema.dart';
import 'produk_form_screen.dart';

/// Daftar produk + tombol tambah, edit (ketuk item), dan hapus.
class ProdukListScreen extends StatelessWidget {
  const ProdukListScreen({super.key});

  void _bukaForm(BuildContext context, [Produk? produk]) {
    bukaHalaman(context, ProdukFormScreen(produk: produk));
  }

  Future<void> _hapus(
    BuildContext context,
    Produk p, {
    bool sudahDikonfirmasi = false,
  }) async {
    final provider = context.read<ProdukProvider>();
    if (!sudahDikonfirmasi && !await konfirmasiHapus(context, p.nama)) {
      return;
    }
    final error = await provider.hapus(p.id!);
    if (!context.mounted) return;
    tampilkanPesan(context, error ?? 'Produk dihapus', error: error != null);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProdukProvider>();
    return Scaffold(
      appBar: appBarBali('Produk'),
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
          ikon: Icons.local_florist_outlined,
          judul: 'Belum ada produk',
          pesan: 'Tekan tombol Tambah untuk menambahkan canang atau banten.',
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
                key: ValueKey('produk-${p.id}'),
                direction: DismissDirection.endToStart,
                background: const LatarHapus(),
                confirmDismiss: (_) => konfirmasiHapus(context, p.nama),
                onDismissed: (_) => _hapus(context, p, sudahDikonfirmasi: true),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: WarnaBali.gold,
                      foregroundColor: WarnaBali.maroon,
                      child: Text(p.kategori[0]),
                    ),
                    title: Text(p.nama),
                    subtitle: Text(
                      '${p.kategori} · ${formatRupiah(p.harga)} / ${p.satuan}',
                    ),
                    onTap: () => _bukaForm(context, p),
                    trailing: IconButton(
                      tooltip: 'Hapus',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _hapus(context, p),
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
