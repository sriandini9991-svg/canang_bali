import 'package:material_ui/material_ui.dart';

import 'animasi.dart';
import 'tema.dart';

/// Dialog konfirmasi sebelum menghapus data. Mengembalikan true jika setuju.
Future<bool> konfirmasiHapus(BuildContext context, String namaData) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus data?'),
      content: Text('"$namaData" akan dihapus permanen.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return hasil ?? false;
}

/// Dialog konfirmasi umum (Ya / Batal). Mengembalikan true jika setuju.
Future<bool> konfirmasi(
  BuildContext context, {
  required String judul,
  required String pesan,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(judul),
      content: Text(pesan),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Ya, ubah'),
        ),
      ],
    ),
  );
  return hasil ?? false;
}

/// Menampilkan pesan singkat di bagian bawah layar.
void tampilkanPesan(BuildContext context, String pesan, {bool error = false}) {
  getarRingan();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(pesan)),
          ],
        ),
        backgroundColor: error ? Colors.red.shade700 : WarnaBali.hijau,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ),
    );
}

/// Pemilih tanggal dengan teks Bahasa Indonesia.
Future<DateTime?> pilihTanggal(BuildContext context, {DateTime? awal}) {
  final sekarang = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: awal ?? sekarang,
    firstDate: DateTime(2020),
    lastDate: DateTime(2035, 12, 31),
    helpText: 'Pilih tanggal',
    cancelText: 'Batal',
    confirmText: 'Pilih',
  );
}
