import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/hari_suci_provider.dart';
import 'providers/penjualan_provider.dart';
import 'providers/pesanan_provider.dart';
import 'providers/produk_provider.dart';
import 'providers/rekomendasi_provider.dart';
import 'screens/beranda_screen.dart';
import 'widgets/tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Format tanggal & nama hari/bulan Bahasa Indonesia
  await initializeDateFormatting('id_ID');
  Intl.defaultLocale = 'id_ID';
  runApp(const CanangBaliApp());
}

class CanangBaliApp extends StatelessWidget {
  const CanangBaliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Setiap provider langsung memuat data dari SQLite saat aplikasi dibuka
        ChangeNotifierProvider(create: (_) => ProdukProvider()..muat()),
        ChangeNotifierProvider(create: (_) => PesananProvider()..muat()),
        ChangeNotifierProvider(create: (_) => PenjualanProvider()..muat()),
        ChangeNotifierProvider(create: (_) => HariSuciProvider()..muat()),
        // Rekomendasi dihitung ulang otomatis jika salah satu data di atas berubah
        ProxyProvider3<
          PesananProvider,
          PenjualanProvider,
          HariSuciProvider,
          RekomendasiProvider
        >(
          update: (_, pesanan, penjualan, hariSuci, _) =>
              RekomendasiProvider.hitung(
                pesanan: pesanan,
                penjualan: penjualan,
                hariSuci: hariSuci,
              ),
        ),
      ],
      child: MaterialApp(
        title: 'Canang Bali',
        debugShowCheckedModeBanner: false,
        theme: buatTema(),
        // Jembatan agar package lama (table_calendar) tetap membaca
        // tema & lokalisasi dari material_ui (Flutter 3.50).
        builder: (context, child) {
          // 1. Batasi pembesaran huruf dari pengaturan HP agar tata letak
          //    tidak rusak di HP yang memakai huruf sangat besar.
          // 2. SafeArea(bawah): konten tidak tertutup tombol navigasi HP
          //    (Android terbaru menggambar aplikasi sampai ke tepi layar).
          return MediaQuery.withClampedTextScaling(
            minScaleFactor: 0.9,
            maxScaleFactor: 1.2,
            child: ColoredBox(
              color: WarnaBali.ivory,
              child: SafeArea(
                top: false,
                // ignore: deprecated_member_use
                child: MaterialUiCompatibilityBridge(child: child!),
              ),
            ),
          );
        },
        home: const BerandaScreen(),
      ),
    );
  }
}
