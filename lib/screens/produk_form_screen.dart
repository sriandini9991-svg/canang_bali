import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/produk.dart';
import '../providers/produk_provider.dart';
import '../widgets/dialog_util.dart';
import '../widgets/tema.dart';

/// Form tambah / edit produk (dengan validasi).
class ProdukFormScreen extends StatefulWidget {
  final Produk? produk; // null = tambah baru
  const ProdukFormScreen({super.key, this.produk});

  @override
  State<ProdukFormScreen> createState() => _ProdukFormScreenState();
}

class _ProdukFormScreenState extends State<ProdukFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _harga;
  late final TextEditingController _satuan;
  late String _kategori;
  bool _menyimpan = false;

  bool get _modeEdit => widget.produk != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produk;
    _nama = TextEditingController(text: p?.nama ?? '');
    _harga = TextEditingController(text: p?.harga.toString() ?? '');
    _satuan = TextEditingController(text: p?.satuan ?? 'pcs');
    _kategori = p?.kategori ?? KategoriProduk.canang;
  }

  @override
  void dispose() {
    _nama.dispose();
    _harga.dispose();
    _satuan.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    final provider = context.read<ProdukProvider>();
    final produk = Produk(
      id: widget.produk?.id,
      nama: _nama.text.trim(),
      kategori: _kategori,
      harga: int.parse(_harga.text.trim()),
      satuan: _satuan.text.trim(),
    );
    final error = _modeEdit
        ? await provider.ubah(produk)
        : await provider.tambah(produk);
    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (error != null) {
      tampilkanPesan(context, error, error: true);
      return;
    }
    tampilkanPesan(
      context,
      _modeEdit ? 'Produk diperbarui' : 'Produk ditambahkan',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarBali(_modeEdit ? 'Edit Produk' : 'Tambah Produk'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nama,
              decoration: dekorasiInput(
                'Nama produk',
                hint: 'contoh: Canang Sari',
                ikon: Icons.local_florist_outlined,
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama produk wajib diisi'
                  : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              decoration: dekorasiInput(
                'Kategori',
                ikon: Icons.category_outlined,
              ),
              items: [
                for (final k in KategoriProduk.semua)
                  DropdownMenuItem(value: k, child: Text(k)),
              ],
              onChanged: (v) => setState(() => _kategori = v ?? _kategori),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _harga,
              decoration: dekorasiInput(
                'Harga (Rp)',
                hint: 'contoh: 15000',
                ikon: Icons.payments_outlined,
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                final teks = v?.trim() ?? '';
                if (teks.isEmpty) return 'Harga wajib diisi';
                final angka = int.tryParse(teks);
                if (angka == null) return 'Harga harus berupa angka bulat';
                if (angka < 0) return 'Harga tidak boleh negatif';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _satuan,
              decoration: dekorasiInput(
                'Satuan',
                hint: 'contoh: pcs, tanding, set',
                ikon: Icons.straighten,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Satuan wajib diisi' : null,
            ),
            const SizedBox(height: 24),
            TombolSimpan(onPressed: _simpan, sedangMenyimpan: _menyimpan),
          ],
        ),
      ),
    );
  }
}
