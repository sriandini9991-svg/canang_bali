import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../models/penjualan_harian.dart';
import '../providers/penjualan_provider.dart';
import '../widgets/dialog_util.dart';
import '../widgets/tema.dart';

/// Form tambah / edit penjualan harian.
class PenjualanFormScreen extends StatefulWidget {
  final PenjualanHarian? penjualan; // null = tambah baru
  const PenjualanFormScreen({super.key, this.penjualan});

  @override
  State<PenjualanFormScreen> createState() => _PenjualanFormScreenState();
}

class _PenjualanFormScreenState extends State<PenjualanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _jumlah;
  DateTime? _tanggal;
  String? _errorTanggal;
  bool _menyimpan = false;

  bool get _modeEdit => widget.penjualan != null;

  @override
  void initState() {
    super.initState();
    _jumlah = TextEditingController(
      text: widget.penjualan?.jumlahCanangTerjual.toString() ?? '',
    );
    _tanggal = widget.penjualan?.tanggal;
  }

  @override
  void dispose() {
    _jumlah.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await pilihTanggal(context, awal: _tanggal);
    if (!mounted) return;
    if (hasil != null) {
      setState(() {
        _tanggal = hasil;
        _errorTanggal = null;
      });
    }
  }

  Future<void> _simpan() async {
    final provider = context.read<PenjualanProvider>();
    final formValid = _formKey.currentState!.validate();

    // Validasi tanggal: wajib dipilih dan tidak boleh dobel
    String? errorTanggal;
    if (_tanggal == null) {
      errorTanggal = 'Tanggal wajib dipilih';
    } else if (provider.tanggalSudahAda(
      _tanggal!,
      kecualiId: widget.penjualan?.id,
    )) {
      errorTanggal = 'Tanggal ini sudah punya data penjualan';
    }
    setState(() => _errorTanggal = errorTanggal);
    if (!formValid || errorTanggal != null) return;

    final data = PenjualanHarian(
      id: widget.penjualan?.id,
      tanggal: _tanggal!,
      jumlahCanangTerjual: int.parse(_jumlah.text.trim()),
    );
    setState(() => _menyimpan = true);
    final error = _modeEdit
        ? await provider.ubah(data)
        : await provider.tambah(data);
    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (error != null) {
      tampilkanPesan(context, error, error: true);
      return;
    }
    tampilkanPesan(
      context,
      _modeEdit ? 'Data penjualan diperbarui' : 'Data penjualan ditambahkan',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarBali(
        _modeEdit ? 'Edit Penjualan Harian' : 'Tambah Penjualan Harian',
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            InkWell(
              onTap: _pilihTanggal,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: dekorasiInput(
                  'Tanggal',
                  ikon: Icons.event_outlined,
                ).copyWith(errorText: _errorTanggal),
                child: Text(
                  _tanggal == null
                      ? 'Ketuk untuk memilih tanggal'
                      : formatTanggalPanjang(_tanggal!),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _jumlah,
              decoration: dekorasiInput(
                'Jumlah canang terjual',
                hint: 'contoh: 100',
                ikon: Icons.spa_outlined,
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                final teks = v?.trim() ?? '';
                if (teks.isEmpty) return 'Jumlah wajib diisi';
                final angka = int.tryParse(teks);
                if (angka == null) return 'Jumlah harus berupa angka bulat';
                if (angka < 0) return 'Jumlah tidak boleh negatif';
                return null;
              },
            ),
            const SizedBox(height: 24),
            TombolSimpan(onPressed: _simpan, sedangMenyimpan: _menyimpan),
          ],
        ),
      ),
    );
  }
}
