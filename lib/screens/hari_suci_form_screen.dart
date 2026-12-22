import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../models/hari_suci.dart';
import '../providers/hari_suci_provider.dart';
import '../widgets/dialog_util.dart';
import '../widgets/ornamen_bali.dart';
import '../widgets/tema.dart';

/// Form tambah / edit hari suci yang diisi pengguna:
/// Kajeng Kliwon, Purnama, Tilem, Nyepi, atau Siwaratri.
/// Kajeng Kliwon tidak disimpan per tanggal: tanggal yang dipilih menjadi
/// tanggal acuan, lalu Kajeng Kliwon berulang otomatis setiap 15 hari.
class HariSuciFormScreen extends StatefulWidget {
  final HariSuci? hariSuci; // null = tambah baru
  const HariSuciFormScreen({super.key, this.hariSuci});

  @override
  State<HariSuciFormScreen> createState() => _HariSuciFormScreenState();
}

class _HariSuciFormScreenState extends State<HariSuciFormScreen> {
  DateTime? _tanggal;
  late String _jenis;
  String? _errorTanggal;
  bool _menyimpan = false;

  static const _kajengKliwon = 'Kajeng Kliwon';

  bool get _modeEdit => widget.hariSuci != null;
  bool get _pilihKajeng => _jenis == _kajengKliwon;

  /// Pilihan jenis: saat menambah ada Kajeng Kliwon, saat mengedit tidak
  /// (data yang diedit pasti Purnama, Tilem, Nyepi, atau Siwaratri).
  List<String> get _pilihanJenis =>
      _modeEdit ? JenisHariSuci.semua : [_kajengKliwon, ...JenisHariSuci.semua];

  @override
  void initState() {
    super.initState();
    _tanggal = widget.hariSuci?.tanggal;
    _jenis = widget.hariSuci?.jenis ?? JenisHariSuci.purnama;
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

  /// Kajeng Kliwon: tanggal yang dipilih disimpan sebagai tanggal acuan.
  Future<void> _simpanKajengKliwon(HariSuciProvider provider) async {
    if (_tanggal == null) {
      setState(() => _errorTanggal = 'Tanggal wajib dipilih');
      return;
    }
    setState(() {
      _errorTanggal = null;
      _menyimpan = true;
    });
    final hasil = await provider.simpanAcuan(_tanggal!);
    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (hasil != null) {
      tampilkanPesan(context, hasil, error: true);
      return;
    }
    tampilkanPesan(
      context,
      'Kajeng Kliwon disimpan, berulang setiap 15 hari',
    );
    Navigator.pop(context);
  }

  Future<void> _simpan() async {
    final provider = context.read<HariSuciProvider>();
    if (_pilihKajeng) {
      await _simpanKajengKliwon(provider);
      return;
    }
    String? error;
    if (_tanggal == null) {
      error = 'Tanggal wajib dipilih';
    } else if (provider.tanggalSudahAda(
      _tanggal!,
      kecualiId: widget.hariSuci?.id,
    )) {
      error = 'Tanggal ini sudah tercatat sebagai hari suci lain';
    }
    setState(() => _errorTanggal = error);
    if (error != null) return;

    final data = HariSuci(
      id: widget.hariSuci?.id,
      tanggal: _tanggal!,
      jenis: _jenis,
    );
    setState(() => _menyimpan = true);
    final hasil = _modeEdit
        ? await provider.ubah(data)
        : await provider.tambah(data);
    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (hasil != null) {
      tampilkanPesan(context, hasil, error: true);
      return;
    }
    tampilkanPesan(
      context,
      _modeEdit ? 'Hari suci diperbarui' : 'Hari suci ditambahkan',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final memengaruhiFaktor = JenisHariSuci.penentuFaktor.contains(_jenis);
    final acuanLama = context.watch<HariSuciProvider>().acuanKajengKliwon;
    final String keterangan;
    if (_pilihKajeng) {
      keterangan =
          'Tanggal ini menjadi acuan. Kajeng Kliwon berulang otomatis setiap '
          '15 hari (faktor 2, atau 3 jika bersamaan dengan Purnama/Tilem).'
          '${acuanLama == null ? '' : ' Menggantikan acuan sebelumnya: ${formatTanggalPanjang(acuanLama)}.'}';
    } else if (memengaruhiFaktor) {
      keterangan = '$_jenis memengaruhi faktor produksi canang (faktor 2).';
    } else {
      keterangan =
          '$_jenis hanya ditampilkan sebagai informasi (faktor tetap 1).';
    }
    return Scaffold(
      appBar: appBarBali(_modeEdit ? 'Edit Hari Suci' : 'Tambah Hari Suci'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Jenis hari suci',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final j in _pilihanJenis)
                ChoiceChip(
                  label: Text(j),
                  selected: _jenis == j,
                  avatar: Icon(
                    Icons.circle,
                    size: 14,
                    color: LabelHariSuci.warnaUntuk(j),
                  ),
                  onSelected: (_) => setState(() => _jenis = j),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(keterangan, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 20),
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
          const SizedBox(height: 24),
          TombolSimpan(onPressed: _simpan, sedangMenyimpan: _menyimpan),
        ],
      ),
    );
  }
}
