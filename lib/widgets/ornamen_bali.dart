import 'package:material_ui/material_ui.dart';

import 'tema.dart';

/// Garis ornamen sederhana bermotif "tumpal" (segitiga berjajar) khas Bali,
/// digambar dengan kode tanpa gambar eksternal.
class OrnamenBali extends StatelessWidget {
  final double tinggi;
  final Color warna;
  const OrnamenBali({super.key, this.tinggi = 14, this.warna = WarnaBali.gold});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: tinggi,
      width: double.infinity,
      child: CustomPaint(painter: _TumpalPainter(warna)),
    );
  }
}

class _TumpalPainter extends CustomPainter {
  final Color warna;
  _TumpalPainter(this.warna);

  @override
  void paint(Canvas canvas, Size size) {
    final cat = Paint()
      ..color = warna
      ..style = PaintingStyle.fill;
    final lebar = size.height * 1.2;
    final jumlah = (size.width / lebar).ceil();
    for (var i = 0; i < jumlah; i++) {
      final x = i * lebar;
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + lebar / 2, 0)
        ..lineTo(x + lebar, size.height)
        ..close();
      canvas.drawPath(path, cat);
      // titik kecil di tengah sebagai hiasan
      canvas.drawCircle(
        Offset(x + lebar / 2, size.height * 0.72),
        size.height * 0.1,
        Paint()..color = WarnaBali.maroon,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TumpalPainter old) => old.warna != warna;
}

/// Label kecil berwarna untuk hari suci (Kajeng Kliwon / Purnama / Tilem).
class LabelHariSuci extends StatelessWidget {
  final String label;
  const LabelHariSuci(this.label, {super.key});

  static Color warnaUntuk(String label) {
    switch (label) {
      case 'Kajeng Kliwon':
        return WarnaBali.kajengKliwon;
      case 'Purnama':
        return WarnaBali.purnama;
      case 'Tilem':
        return WarnaBali.tilem;
      case 'Nyepi':
        return WarnaBali.nyepi;
      case 'Siwaratri':
        return WarnaBali.siwaratri;
      default:
        return WarnaBali.rerainan; // rerainan Pawukon
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4, top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: warnaUntuk(label),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }
}
