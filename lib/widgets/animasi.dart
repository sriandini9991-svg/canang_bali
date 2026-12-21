// Kumpulan efek animasi agar aplikasi terasa halus (tidak kaku).
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Transisi pindah halaman: memudar sambil bergeser sedikit dari bawah.
Route<T> ruteHalus<T>(Widget halaman) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (_, _, _) => halaman,
    transitionsBuilder: (_, animasi, _, child) {
      final kurva = CurvedAnimation(
        parent: animasi,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: kurva,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(kurva),
          child: child,
        ),
      );
    },
  );
}

/// Membuka halaman baru dengan transisi halus.
Future<T?> bukaHalaman<T>(BuildContext context, Widget halaman) =>
    Navigator.push<T>(context, ruteHalus<T>(halaman));

/// Item yang muncul bertahap (memudar + naik) sesuai urutannya di daftar.
class MunculBertahap extends StatelessWidget {
  final int index;
  final Widget child;
  const MunculBertahap({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final urutan = index.clamp(0, 10); // jeda maksimal untuk item ke-10
    const dasar = 320;
    const jeda = 55;
    final total = dasar + urutan * jeda;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      // Interval membuat item berikutnya mulai sedikit lebih lambat
      curve: Interval(urutan * jeda / total, 1, curve: Curves.easeOutCubic),
      builder: (context, nilai, child) => Opacity(
        opacity: nilai,
        child: Transform.translate(
          offset: Offset(0, (1 - nilai) * 20),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Efek "membal": sedikit mengecil saat ditekan, lalu kembali.
class TekanMembal extends StatefulWidget {
  final Widget child;
  const TekanMembal({super.key, required this.child});

  @override
  State<TekanMembal> createState() => _TekanMembalState();
}

class _TekanMembalState extends State<TekanMembal> {
  bool _ditekan = false;

  void _atur(bool nilai) {
    if (_ditekan != nilai) setState(() => _ditekan = nilai);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _atur(true),
      onPointerUp: (_) => _atur(false),
      onPointerCancel: (_) => _atur(false),
      child: AnimatedScale(
        scale: _ditekan ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Angka yang "berjalan" dari nilai lama ke nilai baru.
class AngkaBerjalan extends StatelessWidget {
  final int nilai;
  final TextStyle? style;
  const AngkaBerjalan(this.nilai, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: nilai),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text('$v', style: style),
    );
  }
}

/// Batang kemajuan yang terisi dengan animasi (nilai 0.0 sampai 1.0).
class BatangAnimasi extends StatelessWidget {
  final double nilai;
  final Color warna;
  const BatangAnimasi({super.key, required this.nilai, required this.warna});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: nilai.clamp(0, 1).toDouble()),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: v,
          minHeight: 6,
          color: warna,
          backgroundColor: warna.withValues(alpha: 0.12),
        ),
      ),
    );
  }
}

/// Latar merah saat item digeser untuk dihapus.
class LatarHapus extends StatelessWidget {
  const LatarHapus({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: Colors.red.shade400,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Hapus',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          SizedBox(width: 8),
          Icon(Icons.delete_outline, color: Colors.white),
        ],
      ),
    );
  }
}

/// Getaran halus saat tombol ditekan.
void getarRingan() => HapticFeedback.lightImpact();
