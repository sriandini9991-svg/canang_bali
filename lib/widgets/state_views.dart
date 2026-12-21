import 'package:material_ui/material_ui.dart';

import 'tema.dart';

/// Tampilan saat data sedang dimuat.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 12),
          Text('Memuat data...'),
        ],
      ),
    );
  }
}

/// Tampilan saat data masih kosong.
class EmptyState extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String pesan;
  const EmptyState({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              ikon,
              size: 64,
              color: WarnaBali.maroon.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 12),
            Text(
              judul,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(pesan, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Tampilan saat terjadi error, dengan tombol coba lagi.
class ErrorView extends StatelessWidget {
  final String pesan;
  final VoidCallback onCobaLagi;
  const ErrorView({super.key, required this.pesan, required this.onCobaLagi});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 12),
            const Text(
              'Terjadi kesalahan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onCobaLagi,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Memilih tampilan otomatis: loading -> error -> kosong -> isi data.
/// Pergantian tampilan dibuat memudar halus (AnimatedSwitcher), dan isi data
/// bisa ditarik ke bawah untuk menyegarkan (jika [onRefresh] diisi).
class TampilanData extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final bool isEmpty;
  final VoidCallback onCobaLagi;
  final Future<void> Function()? onRefresh;
  final Widget kosong;
  final Widget Function() isi;

  const TampilanData({
    super.key,
    required this.isLoading,
    required this.error,
    required this.isEmpty,
    required this.onCobaLagi,
    this.onRefresh,
    required this.kosong,
    required this.isi,
  });

  @override
  Widget build(BuildContext context) {
    final Widget tampilan;
    final String kunci;
    if (isLoading) {
      tampilan = const LoadingView();
      kunci = 'loading';
    } else if (error != null) {
      tampilan = ErrorView(pesan: error!, onCobaLagi: onCobaLagi);
      kunci = 'error';
    } else if (isEmpty) {
      tampilan = kosong;
      kunci = 'kosong';
    } else {
      final daftar = isi();
      tampilan = onRefresh == null
          ? daftar
          : RefreshIndicator(onRefresh: onRefresh!, child: daftar);
      kunci = 'isi';
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: KeyedSubtree(key: ValueKey(kunci), child: tampilan),
    );
  }
}
