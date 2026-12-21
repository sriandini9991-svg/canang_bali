import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../models/pesanan.dart';
import '../models/produk.dart';
import '../providers/pesanan_provider.dart';
import '../providers/produk_provider.dart';
import '../widgets/dialog_util.dart';
import '../widgets/tema.dart';

/// Form tambah / edit pesanan. Total harga dihitung otomatis.
class PesananFormScreen extends StatefulWidget {
  final Pesanan? pesanan; // null = tambah baru
  const PesananFormScreen({super.key, this.pesanan});

  @override
  State<PesananFormScreen> createState() => _PesananFormScreenState();
}

class _PesananFormScreenState extends State<PesananFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _jumlah;
  late final TextEditingController _catatan;
  int? _produkId;
  DateTime? _tanggalAmbil;
  bool _tanggalBelumDipilih = false;
  bool _menyimpan = false;

  bool get _modeEdit => widget.pesanan != null;

  @override
  void initState() {
    super.initState();
    final p = widget.pesanan;
    _nama = TextEditingController(text: p?.namaPelanggan ?? '');
    _jumlah = TextEditingController(text: p?.jumlah.toString() ?? '');
    _catatan = TextEditingController(text: p?.catatan ?? '');
    _produkId = p?.produkId;
    _tanggalAmbil = p?.tanggalAmbil;
    _jumlah.addListener(() => setState(() {})); // perbarui total otomatis
  }

  @override
  void dispose() {
    _nama.dispose();
    _jumlah.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Produk? _produkTerpilih(List<Produk> daftar) {
    for (final p in daftar) {
      if (p.id == _produkId) return p;
    }
    return null;
  }

  /// Saat edit dan produk tidak diganti, pakai data produk yang tersimpan
  /// di pesanan (harga lama), supaya pesanan lama tidak ikut berubah.
  bool _pakaiDataLama(Produk produk) =>
      _modeEdit && produk.id == widget.pesanan!.produkId;

  int _hargaSatuan(Produk produk) =>
      _pakaiDataLama(produk) ? widget.pesanan!.hargaSatuan : produk.harga;

  Future<void> _pilihTanggal() async {
    final hasil = await pilihTanggal(context, awal: _tanggalAmbil);
    if (!mounted) return;
    if (hasil != null) {
      setState(() {
        _tanggalAmbil = hasil;
        _tanggalBelumDipilih = false;
      });
    }
  }

  Future<void> _simpan(List<Produk> daftarProduk) async {
    final formValid = _formKey.currentState!.validate();
    setState(() => _tanggalBelumDipilih = _tanggalAmbil == null);
    if (!formValid || _tanggalAmbil == null) return;

    final produk = _produkTerpilih(daftarProduk)!;
    final pesanan = Pesanan(
      id: widget.pesanan?.id,
      namaPelanggan: _nama.text.trim(),
      produkId: produk.id!,
      // salin data produk ke pesanan
      namaProduk: _pakaiDataLama(produk)
          ? widget.pesanan!.namaProduk
          : produk.nama,
      kategoriProduk: produk.kategori,
      hargaSatuan: _hargaSatuan(produk),
      jumlah: int.parse(_jumlah.text.trim()),
      tanggalAmbil: _tanggalAmbil!,
      catatan: _catatan.text.trim(),
    );

    setState(() => _menyimpan = true);
    final provider = context.read<PesananProvider>();
    final error = _modeEdit
        ? await provider.ubah(pesanan)
        : await provider.tambah(pesanan);
    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (error != null) {
      tampilkanPesan(context, error, error: true);
      return;
    }
    tampilkanPesan(
      context,
      _modeEdit ? 'Pesanan diperbarui' : 'Pesanan ditambahkan',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final daftarProduk = context.watch<ProdukProvider>().items;
    final produk = _produkTerpilih(daftarProduk);
    final jumlah = int.tryParse(_jumlah.text.trim()) ?? 0;
    final harga = produk == null ? 0 : _hargaSatuan(produk);
    final total = harga * (jumlah > 0 ? jumlah : 0);

    return Scaffold(
      appBar: appBarBali(_modeEdit ? 'Edit Pesanan' : 'Tambah Pesanan'),
      body: daftarProduk.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Belum ada produk.\nTambahkan produk terlebih dahulu di menu Produk.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nama,
                    decoration: dekorasiInput(
                      'Nama pelanggan',
                      ikon: Icons.person_outline,
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama pelanggan wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    initialValue: produk?.id,
                    isExpanded: true,
                    decoration: dekorasiInput(
                      'Produk',
                      ikon: Icons.local_florist_outlined,
                    ),
                    items: [
                      for (final p in daftarProduk)
                        DropdownMenuItem(
                          value: p.id,
                          child: Text(
                            '${p.nama} (${formatRupiah(p.harga)})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) => setState(() => _produkId = v),
                    validator: (v) => v == null ? 'Pilih produk' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _jumlah,
                    decoration: dekorasiInput(
                      'Jumlah',
                      ikon: Icons.numbers_outlined,
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final teks = v?.trim() ?? '';
                      if (teks.isEmpty) return 'Jumlah wajib diisi';
                      final angka = int.tryParse(teks);
                      if (angka == null) {
                        return 'Jumlah harus berupa angka bulat';
                      }
                      if (angka <= 0) return 'Jumlah harus lebih dari 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  // Pilih tanggal ambil
                  InkWell(
                    onTap: _pilihTanggal,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration:
                          dekorasiInput(
                            'Tanggal ambil',
                            ikon: Icons.event_outlined,
                          ).copyWith(
                            errorText: _tanggalBelumDipilih
                                ? 'Tanggal ambil wajib dipilih'
                                : null,
                          ),
                      child: Text(
                        _tanggalAmbil == null
                            ? 'Ketuk untuk memilih tanggal'
                            : formatTanggalPanjang(_tanggalAmbil!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _catatan,
                    decoration: dekorasiInput(
                      'Catatan (opsional)',
                      ikon: Icons.notes_outlined,
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    margin: EdgeInsets.zero,
                    color: WarnaBali.gold,
                    child: ListTile(
                      leading: const Icon(
                        Icons.calculate_outlined,
                        color: WarnaBali.maroon,
                      ),
                      title: const Text('Total harga (otomatis)'),
                      // Total berganti dengan animasi setiap jumlah/produk berubah
                      trailing: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: Text(
                          formatRupiah(total),
                          key: ValueKey(total),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TombolSimpan(
                    onPressed: () => _simpan(daftarProduk),
                    sedangMenyimpan: _menyimpan,
                  ),
                ],
              ),
            ),
    );
  }
}
