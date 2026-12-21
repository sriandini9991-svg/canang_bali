import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../providers/hari_suci_provider.dart';
import '../providers/pesanan_provider.dart';
import '../providers/produk_provider.dart';
import '../providers/rekomendasi_provider.dart';
import '../widgets/animasi.dart';
import '../widgets/ornamen_bali.dart';
import '../widgets/state_views.dart';
import '../widgets/tema.dart';
import 'hari_suci_screen.dart';
import 'kalender_screen.dart';
import 'penjualan_list_screen.dart';
import 'pesanan_list_screen.dart';
import 'produk_list_screen.dart';
import 'rekap_screen.dart';
import 'rekomendasi_screen.dart';

/// Layar utama: ringkasan + menu menuju semua fitur.
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  void _buka(BuildContext context, Widget layar) {
    bukaHalaman(context, layar);
  }

  @override
  Widget build(BuildContext context) {
    final produk = context.watch<ProdukProvider>();
    final pesanan = context.watch<PesananProvider>();
    final hariSuci = context.watch<HariSuciProvider>();
    final rekomendasi = context.watch<RekomendasiProvider>();

    final hariIni = DateTime.now();
    final pesananHariIni = pesanan.padaTanggal(hariIni).length;
    final terdekat = hariSuci.kalender.hariSuciTerdekat(hariIni);

    final menu = <_MenuItem>[
      _MenuItem(
        'Produk',
        Icons.local_florist_outlined,
        const ProdukListScreen(),
      ),
      _MenuItem(
        'Pesanan',
        Icons.receipt_long_outlined,
        const PesananListScreen(),
      ),
      _MenuItem(
        'Penjualan Harian',
        Icons.point_of_sale_outlined,
        const PenjualanListScreen(),
      ),
      _MenuItem(
        'Hari Suci',
        Icons.brightness_3_outlined,
        const HariSuciScreen(),
      ),
      _MenuItem(
        'Rekomendasi Produksi',
        Icons.insights_outlined,
        const RekomendasiScreen(),
      ),
      _MenuItem('Rekap Pesanan', Icons.summarize_outlined, const RekapScreen()),
      _MenuItem(
        'Kalender',
        Icons.calendar_month_outlined,
        const KalenderScreen(),
      ),
    ];

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            produk.muat(diam: true),
            pesanan.muat(diam: true),
            hariSuci.muat(diam: true),
          ]);
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            MunculBertahap(index: 0, child: _Header(tanggal: hariIni)),
            const SizedBox(height: 12),
            if (produk.isLoading || pesanan.isLoading || hariSuci.isLoading)
              const Padding(padding: EdgeInsets.all(24), child: LoadingView())
            else if (produk.error != null || pesanan.error != null)
              ErrorView(
                pesan: produk.error ?? pesanan.error!,
                onCobaLagi: () {
                  produk.muat();
                  pesanan.muat();
                },
              )
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: MunculBertahap(
                  index: 1,
                  // IntrinsicHeight: ketiga kartu angka selalu sama tinggi
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _KartuAngka(
                          label: 'Produk',
                          nilai: produk.items.length,
                          ikon: Icons.local_florist_outlined,
                        ),
                        _KartuAngka(
                          label: 'Pesanan hari ini',
                          nilai: pesananHariIni,
                          ikon: Icons.today_outlined,
                        ),
                        _KartuAngka(
                          label: 'Produksi hari ini',
                          nilai: rekomendasi.baris.isEmpty
                              ? null
                              : rekomendasi.baris.first.rekomendasi,
                          ikon: Icons.spa_outlined,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              MunculBertahap(
                index: 2,
                child: Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.auto_awesome,
                      color: WarnaBali.maroon,
                    ),
                    title: const Text('Hari suci terdekat'),
                    subtitle: Text(
                      terdekat == null
                          ? 'Tidak ada dalam 60 hari ke depan'
                          : '${formatTanggalPanjang(terdekat)}\n'
                                '${hariSuci.kalender.labelHariSuci(terdekat).join(' + ')}',
                    ),
                    isThreeLine: terdekat != null,
                  ),
                ),
              ),
            ],
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'Menu',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            // Menu responsif: 2 kolom di HP, 3-4 kolom di layar lebar.
            // Tinggi kartu mengikuti isi, jadi tetap pas walau huruf HP diperbesar.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: LayoutBuilder(
                builder: (context, batas) {
                  final kolom = batas.maxWidth >= 900
                      ? 4
                      : batas.maxWidth >= 600
                      ? 3
                      : 2;
                  final baris = <Widget>[];
                  for (var awal = 0; awal < menu.length; awal += kolom) {
                    baris.add(
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var j = awal; j < awal + kolom; j++)
                              Expanded(
                                child: j < menu.length
                                    ? MunculBertahap(
                                        index: j + 3,
                                        child: _KartuMenu(
                                          item: menu[j],
                                          onTap: () {
                                            getarRingan();
                                            _buka(context, menu[j].layar);
                                          },
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                          ],
                        ),
                      ),
                    );
                  }
                  return Column(children: baris);
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final String judul;
  final IconData ikon;
  final Widget layar;
  const _MenuItem(this.judul, this.ikon, this.layar);
}

/// Kartu menu ringkas: ikon dalam kotak + judul di sebelahnya.
class _KartuMenu extends StatelessWidget {
  final _MenuItem item;
  final VoidCallback onTap;
  const _KartuMenu({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TekanMembal(
      child: Card(
        margin: const EdgeInsets.all(6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: WarnaBali.gold.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.ikon, color: WarnaBali.maroon, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final DateTime tanggal;
  const _Header({required this.tanggal});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: WarnaBali.maroon,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 20,
        20,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Om Swastyastu',
            style: TextStyle(color: WarnaBali.gold, fontSize: 14),
          ),
          const SizedBox(height: 4),
          const Text(
            'Canang Bali',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Pesanan Canang dan Banten',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            formatTanggalPanjang(tanggal),
            style: const TextStyle(color: WarnaBali.gold),
          ),
          const SizedBox(height: 16),
          const OrnamenBali(),
        ],
      ),
    );
  }
}

class _KartuAngka extends StatelessWidget {
  final String label;
  final int? nilai; // null = belum ada data
  final IconData ikon;
  const _KartuAngka({
    required this.label,
    required this.nilai,
    required this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        margin: const EdgeInsets.all(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(ikon, color: WarnaBali.hijau),
              const SizedBox(height: 6),
              // Angka berjalan naik saat data berubah
              nilai == null
                  ? const Text(
                      '-',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : AngkaBerjalan(
                      nilai!,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
