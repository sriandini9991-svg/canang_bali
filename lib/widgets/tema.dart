import 'package:material_ui/material_ui.dart';

/// Palet warna khas Canang Bali.
class WarnaBali {
  static const maroon = Color(0xFF6D2737);
  static const gold = Color(0xFFE8D8BC);
  static const ivory = Color(0xFFF8F4EC);
  static const hijau = Color(0xFF345747);
  static const teks = Color(0xFF292522);

  // Warna penanda hari suci (kalender & rekomendasi)
  static const kajengKliwon = maroon;
  static const purnama = Color(0xFFC9A227); // emas bulan purnama
  static const tilem = Color(0xFF3B3F5C); // biru gelap bulan mati
  static const nyepi = Color(0xFF5A5A5A); // abu-abu, hari sepi
  static const siwaratri = Color(0xFF5B3F8C); // ungu malam Siwa
  static const rerainan = hijau; // Galungan, Kuningan, Tumpek, dll.
}

/// Tema aplikasi (Material 3).
ThemeData buatTema() {
  final skema = ColorScheme.fromSeed(
    seedColor: WarnaBali.maroon,
    primary: WarnaBali.maroon,
    onPrimary: Colors.white,
    secondary: WarnaBali.hijau,
    onSecondary: Colors.white,
    surface: WarnaBali.ivory,
    onSurface: WarnaBali.teks,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: WarnaBali.ivory,
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: WarnaBali.gold),
      ),
    ),
  );
}

/// AppBar seragam berwarna maroon untuk semua layar.
AppBar appBarBali(String judul, {List<Widget>? actions}) {
  return AppBar(
    title: Text(judul, style: const TextStyle(fontWeight: FontWeight.w600)),
    backgroundColor: WarnaBali.maroon,
    foregroundColor: Colors.white,
    actions: actions,
  );
}

/// Dekorasi kolom isian form yang seragam.
InputDecoration dekorasiInput(String label, {String? hint, IconData? ikon}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: ikon == null ? null : Icon(ikon),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  );
}

/// Tombol simpan besar di bagian bawah form.
class TombolSimpan extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool sedangMenyimpan;
  const TombolSimpan({
    super.key,
    required this.onPressed,
    this.sedangMenyimpan = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: sedangMenyimpan ? null : onPressed,
        icon: sedangMenyimpan
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.save_outlined),
        label: const Text('Simpan'),
      ),
    );
  }
}
