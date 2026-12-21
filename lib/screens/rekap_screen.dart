import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../logic/tanggal_util.dart';
import '../models/pesanan.dart';
import '../providers/pesanan_provider.dart';
import '../widgets/animasi.dart';
import '../widgets/dialog_util.dart';
import '../widgets/state_views.dart';
import '../widgets/tema.dart';

/// Rekap pesanan per tanggal ambil, dengan filter tanggal.
class RekapScreen extends StatefulWidget {
  const RekapScreen({super.key});

  @override
  State<RekapScreen> createState() => _RekapScreenState();
}

class _RekapScreenState extends State<RekapScreen> {
  DateTime? _filter; // null = semua tanggal

  Future<void> _pilihFilter() async {
    final hasil = await pilihTanggal(context, awal: _filter);
    if (!mounted) return;
    if (hasil != null) setState(() => _filter = hasil);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PesananProvider>();
    final rekap = provider.rekapPerTanggal;
    final tanggalTampil = rekap.keys
        .where((t) => _filter == null || hariSama(t, _filter!))
        .toList();

    return Scaffold(
      appBar: appBarBali('Rekap Pesanan'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pilihFilter,
                    icon: const Icon(Icons.filter_alt_outlined),
                    label: Text(
                      _filter == null
                          ? 'Filter tanggal: semua'
                          : formatTanggalPendek(_filter!),
                    ),
                  ),
                ),
                if (_filter != null)
                  IconButton(
                    tooltip: 'Hapus filter',
                    onPressed: () => setState(() => _filter = null),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
          ),
          Expanded(
            child: TampilanData(
              isLoading: provider.isLoading,
              error: provider.error,
              isEmpty: tanggalTampil.isEmpty,
              onCobaLagi: provider.muat,
              onRefresh: () => provider.muat(diam: true),
              kosong: EmptyState(
                ikon: Icons.summarize_outlined,
                judul: 'Tidak ada pesanan',
                pesan: _filter == null
                    ? 'Belum ada pesanan yang tercatat.'
                    : 'Tidak ada pesanan dengan tanggal ambil ${formatTanggalPanjang(_filter!)}.',
              ),
              isi: () => ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  for (final (i, tanggal) in tanggalTampil.indexed)
                    MunculBertahap(
                      index: i,
                      child: _KartuRekap(
                        tanggal: tanggal,
                        daftar: rekap[tanggal] ?? const [],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuRekap extends StatelessWidget {
  final DateTime tanggal;
  final List<Pesanan> daftar;
  const _KartuRekap({required this.tanggal, required this.daftar});

  @override
  Widget build(BuildContext context) {
    final totalJumlah = daftar.fold<int>(0, (s, p) => s + p.jumlah);
    final totalRupiah = daftar.fold<int>(0, (s, p) => s + p.totalHarga);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formatTanggalPanjang(tanggal),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: WarnaBali.maroon,
              ),
            ),
            const Divider(),
            for (final p in daftar)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${p.namaPelanggan} — ${p.jumlah} × ${p.namaProduk}',
                      ),
                    ),
                    Text(formatRupiah(p.totalHarga)),
                  ],
                ),
              ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${daftar.length} pesanan · $totalJumlah item',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  formatRupiah(totalRupiah),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: WarnaBali.hijau,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
