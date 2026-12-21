import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/aturan_produksi.dart';
import '../logic/format.dart';
import '../models/hari_suci.dart';
import '../providers/hari_suci_provider.dart';
import '../widgets/animasi.dart';
import '../widgets/dialog_util.dart';
import '../widgets/ornamen_bali.dart';
import '../widgets/state_views.dart';
import '../widgets/tema.dart';
import 'hari_suci_form_screen.dart';

/// Hari suci Bali:
/// 1. Kajeng Kliwon: dari tanggal acuan (diatur pengguna), setiap 15 hari.
/// 2. Purnama, Tilem, Nyepi, Siwaratri: tanggal diisi pengguna (CRUD).
/// 3. Rerainan Pawukon (Galungan, Kuningan, Saraswati, Tumpek, dll.):
///    dihitung otomatis dengan siklus 210 hari, tetapi tetap bisa diedit:
///    ubah acuan Galungan (semua ikut bergeser) atau koreksi satu per satu.
class HariSuciScreen extends StatelessWidget {
  const HariSuciScreen({super.key});

  void _bukaForm(BuildContext context, [HariSuci? data]) {
    bukaHalaman(context, HariSuciFormScreen(hariSuci: data));
  }

  Future<void> _aturAcuan(BuildContext context) async {
    final provider = context.read<HariSuciProvider>();
    final tanggal = await pilihTanggal(
      context,
      awal: provider.acuanKajengKliwon,
    );
    if (tanggal == null) return;
    final error = await provider.simpanAcuan(tanggal);
    if (!context.mounted) return;
    tampilkanPesan(
      context,
      error ?? 'Tanggal acuan Kajeng Kliwon disimpan',
      error: error != null,
    );
  }

  Future<void> _hapus(BuildContext context, HariSuci h) async {
    final provider = context.read<HariSuciProvider>();
    if (!await konfirmasiHapus(
      context,
      '${h.jenis} ${formatTanggalPendek(h.tanggal)}',
    )) {
      return;
    }
    final error = await provider.hapus(h.id!);
    if (!context.mounted) return;
    tampilkanPesan(context, error ?? 'Hari suci dihapus', error: error != null);
  }

  Future<void> _ubahAcuanGalungan(BuildContext context) async {
    final provider = context.read<HariSuciProvider>();
    final sekarang = provider.kalender.pawukon.acuanGalungan;
    final tanggal = await pilihTanggal(context, awal: sekarang);
    if (tanggal == null || !context.mounted) return;
    final setuju = await konfirmasi(
      context,
      judul: 'Ubah acuan Galungan?',
      pesan:
          'Semua rerainan Pawukon akan dihitung ulang dari Galungan '
          '${formatTanggalPanjang(tanggal)}. Koreksi per tanggal akan direset.',
    );
    if (!setuju) return;
    final error = await provider.simpanAcuanGalungan(tanggal);
    if (!context.mounted) return;
    tampilkanPesan(
      context,
      error ?? 'Acuan Galungan diperbarui',
      error: error != null,
    );
  }

  Future<void> _kembalikanAcuanGalungan(BuildContext context) async {
    final provider = context.read<HariSuciProvider>();
    final error = await provider.kembalikanAcuanGalungan();
    if (!context.mounted) return;
    tampilkanPesan(
      context,
      error ?? 'Acuan Galungan dikembalikan ke bawaan',
      error: error != null,
    );
  }

  /// Menu edit untuk satu rerainan Pawukon: ubah tanggal / kembalikan otomatis.
  Future<void> _editRerainan(BuildContext context, JadwalRerainan r) async {
    final provider = context.read<HariSuciProvider>();
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                r.nama,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                r.dikoreksi
                    ? 'Dikoreksi ke ${formatTanggalPanjang(r.tanggal)}\n'
                          'Hitungan otomatis: ${formatTanggalPanjang(r.tanggalAsli)}'
                    : 'Hitungan otomatis: ${formatTanggalPanjang(r.tanggalAsli)}',
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.edit_calendar_outlined),
              title: const Text('Ubah tanggal'),
              onTap: () => Navigator.pop(ctx, 'ubah'),
            ),
            if (r.dikoreksi)
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('Kembalikan ke tanggal otomatis'),
                onTap: () => Navigator.pop(ctx, 'reset'),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted || pilihan == null) return;

    String? error;
    if (pilihan == 'ubah') {
      final baru = await pilihTanggal(context, awal: r.tanggal);
      if (baru == null || !context.mounted) return;
      error = await provider.koreksiTanggal(r.nama, r.tanggalAsli, baru);
    } else {
      error = await provider.hapusKoreksi(r.koreksi!.id!);
    }
    if (!context.mounted) return;
    tampilkanPesan(
      context,
      error ?? 'Tanggal ${r.nama} diperbarui',
      error: error != null,
    );
  }

  Widget _judulBagian(String teks) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
    child: Text(
      teks,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HariSuciProvider>();
    final acuan = provider.acuanKajengKliwon;
    final hariIni = DateTime.now();
    final berikutnya = acuan == null
        ? <DateTime>[]
        : provider.kalender.kajengKliwonBerikutnya(
            hariIni.subtract(const Duration(days: 1)),
            3,
          );

    // Rerainan Pawukon berikutnya (sudah termasuk koreksi), urut terdekat
    final kalender = provider.kalender;
    final rerainan = kalender.jadwalRerainan(hariIni);
    final acuanGalungan = kalender.pawukon.acuanGalungan;

    return Scaffold(
      appBar: appBarBali('Hari Suci'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: provider.isLoading
          ? const LoadingView()
          : provider.error != null
          ? ErrorView(pesan: provider.error!, onCobaLagi: provider.muat)
          : ListView(
              padding: const EdgeInsets.only(top: 8, bottom: 96),
              children: [
                // ---- 1. Kajeng Kliwon ----
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            LabelHariSuci('Kajeng Kliwon'),
                            SizedBox(width: 6),
                            Text('berulang setiap 15 hari'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          acuan == null
                              ? 'Tanggal acuan belum diatur'
                              : 'Acuan: ${formatTanggalPanjang(acuan)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        if (berikutnya.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Berikutnya: ${berikutnya.map(formatTanggalPendek).join(', ')}',
                          ),
                        ],
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _aturAcuan(context),
                          icon: const Icon(Icons.edit_calendar_outlined),
                          label: Text(
                            acuan == null
                                ? 'Atur tanggal acuan'
                                : 'Ubah tanggal acuan',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ---- 2. Diisi pengguna ----
                _judulBagian('Purnama, Tilem, Nyepi & Siwaratri'),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Tanggalnya mengikuti kalender sasih, jadi diisi sendiri. '
                    'Ketuk item untuk mengedit tanggal.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                if (provider.isEmpty)
                  const EmptyState(
                    ikon: Icons.brightness_3_outlined,
                    judul: 'Belum ada data',
                    pesan: 'Tekan tombol Tambah untuk mengisi tanggal Purnama, Tilem, Nyepi, atau Siwaratri.',
                  )
                else
                  for (final h in provider.items)
                    Card(
                      child: ListTile(
                        leading: Icon(
                          h.jenis == JenisHariSuci.tilem
                              ? Icons.circle_outlined
                              : Icons.circle,
                          color: LabelHariSuci.warnaUntuk(h.jenis),
                        ),
                        title: Text(h.jenis),
                        subtitle: Text(formatTanggalPanjang(h.tanggal)),
                        onTap: () => _bukaForm(context, h),
                        trailing: IconButton(
                          tooltip: 'Hapus',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _hapus(context, h),
                        ),
                      ),
                    ),

                // ---- 3. Pawukon otomatis (bisa diedit) ----
                _judulBagian('Rerainan Pawukon'),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Dihitung otomatis dari siklus 210 hari. Jika ada tanggal '
                    'yang salah, ketuk untuk mengubahnya. Hanya informasi, '
                    'faktor produksi tetap 1.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.flag_outlined,
                      color: WarnaBali.rerainan,
                    ),
                    title: Text(
                      'Acuan Galungan: ${formatTanggalPanjang(acuanGalungan)}',
                    ),
                    subtitle: Text(
                      provider.acuanGalunganDiubah == null
                          ? 'Acuan bawaan'
                          : 'Diubah pengguna',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (provider.acuanGalunganDiubah != null)
                          IconButton(
                            tooltip: 'Kembalikan bawaan',
                            icon: const Icon(Icons.restore),
                            onPressed: () => _kembalikanAcuanGalungan(context),
                          ),
                        IconButton(
                          tooltip: 'Ubah acuan Galungan',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _ubahAcuanGalungan(context),
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  child: Column(
                    children: [
                      for (final r in rerainan)
                        ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.spa_outlined,
                            color: WarnaBali.rerainan,
                          ),
                          title: Text(r.nama),
                          subtitle: r.dikoreksi
                              ? const Text('Tanggal dikoreksi')
                              : null,
                          onTap: () => _editRerainan(context, r),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(formatTanggalPendek(r.tanggal)),
                              const SizedBox(width: 4),
                              const Icon(Icons.edit_outlined, size: 18),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
