// ATURAN BISNIS aplikasi Canang Bali.
// File ini Dart murni (tanpa Flutter, Provider, atau SQLite)
// sehingga bisa diuji langsung dengan unit test di folder test/.

import '../models/hari_suci.dart';
import '../models/koreksi_hari_suci.dart';
import '../models/penjualan_harian.dart';
import '../models/pesanan.dart';
import '../models/produk.dart';
import 'pawukon.dart';
import 'tanggal_util.dart';

/// Mengenali hari suci pada suatu tanggal:
/// - Kajeng Kliwon (dihitung dari tanggal acuan, setiap 15 hari)
/// - Purnama, Tilem, Nyepi, Siwaratri (diisi pengguna)
/// - Rerainan Pawukon: Galungan, Kuningan, Saraswati, dll. (dihitung otomatis)
class KalenderHariSuci {
  /// Tanggal acuan Kajeng Kliwon. Boleh kosong jika belum diatur.
  final DateTime? acuanKajengKliwon;

  /// Kunci: "yyyy-MM-dd", nilai: jenis hari suci yang diisi pengguna.
  final Map<String, String> _hariSuciInput;

  /// Penghitung rerainan Pawukon (acuan Galungan bisa diubah pengguna).
  final Pawukon pawukon;

  /// Koreksi tanggal rerainan Pawukon dari pengguna.
  final List<KoreksiHariSuci> daftarKoreksi;

  KalenderHariSuci({
    DateTime? acuanKajengKliwon,
    List<HariSuci> daftarHariSuci = const [],
    DateTime? acuanGalungan,
    this.daftarKoreksi = const [],
  }) : acuanKajengKliwon = acuanKajengKliwon == null
           ? null
           : hanyaTanggal(acuanKajengKliwon),
       pawukon = Pawukon(acuanGalungan: acuanGalungan),
       _hariSuciInput = {
         for (final h in daftarHariSuci) tanggalKeTeks(h.tanggal): h.jenis,
       };

  /// Koreksi untuk rerainan [nama] yang aslinya jatuh pada [tanggalAsli].
  KoreksiHariSuci? koreksiUntuk(String nama, DateTime tanggalAsli) {
    for (final k in daftarKoreksi) {
      if (k.nama == nama && hariSama(k.tanggalAsli, tanggalAsli)) return k;
    }
    return null;
  }

  /// Rerainan Pawukon pada tanggal itu SETELAH koreksi pengguna:
  /// - yang tanggal aslinya dipindah, tidak tampil lagi di tanggal asli
  /// - yang dipindah ke tanggal ini, tampil di sini
  List<String> rerainanPada(DateTime tanggal) {
    return [
      for (final nama in pawukon.rerainanPada(tanggal))
        if (koreksiUntuk(nama, tanggal) == null) nama,
      for (final k in daftarKoreksi)
        if (hariSama(k.tanggalBaru, tanggal)) k.nama,
    ];
  }

  /// Jadwal rerainan Pawukon berikutnya (mulai [dari]), sudah termasuk koreksi,
  /// diurutkan dari tanggal terdekat.
  List<JadwalRerainan> jadwalRerainan(DateTime dari) {
    final hasil = <JadwalRerainan>[];
    for (final nama in Pawukon.jarakDariGalungan.keys) {
      final asli = pawukon.berikutnya(nama, dari);
      final koreksi = koreksiUntuk(nama, asli);
      hasil.add(
        JadwalRerainan(
          nama: nama,
          tanggalAsli: asli,
          tanggal: koreksi?.tanggalBaru ?? asli,
          koreksi: koreksi,
        ),
      );
    }
    hasil.sort((a, b) => a.tanggal.compareTo(b.tanggal));
    return hasil;
  }

  /// Kajeng Kliwon berulang setiap 15 hari dari tanggal acuan.
  /// Memakai modulo yang selalu positif, sehingga tanggal SEBELUM acuan
  /// juga dikenali dengan benar (contoh: -15 % 15 = 0).
  bool isKajengKliwon(DateTime tanggal) {
    final acuan = acuanKajengKliwon;
    if (acuan == null) return false;
    final selisih = selisihHari(acuan, tanggal);
    return ((selisih % 15) + 15) % 15 == 0;
  }

  /// Jenis hari suci yang diisi pengguna pada tanggal itu (atau null).
  String? jenisInput(DateTime tanggal) =>
      _hariSuciInput[tanggalKeTeks(tanggal)];

  /// "Purnama", "Tilem", atau null jika bukan keduanya.
  String? jenisPurnamaTilem(DateTime tanggal) {
    final jenis = jenisInput(tanggal);
    return JenisHariSuci.penentuFaktor.contains(jenis) ? jenis : null;
  }

  bool isPurnamaAtauTilem(DateTime tanggal) =>
      jenisPurnamaTilem(tanggal) != null;

  /// Faktor hari:
  /// - Kajeng Kliwon bersamaan dengan Purnama/Tilem = 3
  /// - Kajeng Kliwon saja = 2
  /// - Purnama atau Tilem saja = 2
  /// - Hari biasa = 1
  int faktorHari(DateTime tanggal) {
    final kajeng = isKajengKliwon(tanggal);
    final purnamaTilem = isPurnamaAtauTilem(tanggal);
    if (kajeng && purnamaTilem) return 3;
    if (kajeng || purnamaTilem) return 2;
    return 1;
  }

  /// Semua label hari suci pada tanggal itu, untuk ditampilkan.
  /// Contoh: ["Kajeng Kliwon", "Purnama", "Tumpek Landep"].
  /// Catatan: hanya Kajeng Kliwon, Purnama, dan Tilem yang mengubah faktor.
  List<String> labelHariSuci(DateTime tanggal) {
    final input = jenisInput(tanggal);
    return [
      if (isKajengKliwon(tanggal)) 'Kajeng Kliwon',
      ?input, // hanya ditambahkan jika tidak null
      ...rerainanPada(tanggal),
    ];
  }

  /// Daftar [jumlah] Kajeng Kliwon berikutnya setelah tanggal [dari].
  List<DateTime> kajengKliwonBerikutnya(DateTime dari, int jumlah) {
    final hasil = <DateTime>[];
    if (acuanKajengKliwon == null) return hasil;
    var t = hanyaTanggal(dari).add(const Duration(days: 1));
    while (hasil.length < jumlah) {
      if (isKajengKliwon(t)) {
        hasil.add(t);
        t = DateTime(t.year, t.month, t.day + 15);
      } else {
        t = DateTime(t.year, t.month, t.day + 1);
      }
    }
    return hasil;
  }

  /// Hari suci terdekat mulai dari [dari] (termasuk hari itu), maksimal 60 hari.
  DateTime? hariSuciTerdekat(DateTime dari) {
    for (var i = 0; i <= 60; i++) {
      final t = DateTime(dari.year, dari.month, dari.day + i);
      if (labelHariSuci(t).isNotEmpty) return t;
    }
    return null;
  }
}

/// Satu rerainan Pawukon beserta tanggalnya (asli dan setelah koreksi).
class JadwalRerainan {
  final String nama;
  final DateTime tanggalAsli;
  final DateTime tanggal;
  final KoreksiHariSuci? koreksi;

  const JadwalRerainan({
    required this.nama,
    required this.tanggalAsli,
    required this.tanggal,
    this.koreksi,
  });

  bool get dikoreksi => koreksi != null;
}

/// Satu baris tabel rekomendasi produksi.
class BarisRekomendasi {
  final DateTime tanggal;
  final List<String> labelHariSuci;
  final int faktor;
  final int pesananCanang;
  final int rekomendasi;

  const BarisRekomendasi({
    required this.tanggal,
    required this.labelHariSuci,
    required this.faktor,
    required this.pesananCanang,
    required this.rekomendasi,
  });
}

/// Perhitungan rekomendasi produksi canang.
class RekomendasiProduksi {
  /// Rata-rata penjualan harian biasa.
  /// HANYA memakai data penjualan pada hari berfaktor 1 (bukan hari suci).
  /// Mengembalikan 0 jika belum ada data hari biasa.
  static double rataRataHariBiasa(
    List<PenjualanHarian> penjualan,
    KalenderHariSuci kalender,
  ) {
    final hariBiasa = penjualan
        .where((p) => kalender.faktorHari(p.tanggal) == 1)
        .toList();
    if (hariBiasa.isEmpty) return 0;
    final total = hariBiasa.fold<int>(
      0,
      (sum, p) => sum + p.jumlahCanangTerjual,
    );
    return total / hariBiasa.length;
  }

  /// Total jumlah pesanan berkategori CANANG yang diambil pada [tanggal].
  /// Pesanan Banten/Lainnya tidak dihitung.
  static int pesananCanangPadaTanggal(List<Pesanan> pesanan, DateTime tanggal) {
    return pesanan
        .where(
          (p) =>
              p.kategoriProduk == KategoriProduk.canang &&
              hariSama(p.tanggalAmbil, tanggal),
        )
        .fold<int>(0, (sum, p) => sum + p.jumlah);
  }

  /// RUMUS UTAMA:
  /// rekomendasi = bulatkan(rata-rata x faktor) + pesanan canang tanggal itu.
  static int hitung({
    required double rataRata,
    required int faktor,
    required int pesananCanang,
  }) {
    return (rataRata * faktor).round() + pesananCanang;
  }

  /// Rekomendasi untuk [jumlahHari] hari, dimulai dari [mulai] (biasanya hari ini).
  static List<BarisRekomendasi> untukBeberapaHari({
    required DateTime mulai,
    required KalenderHariSuci kalender,
    required List<PenjualanHarian> penjualan,
    required List<Pesanan> pesanan,
    int jumlahHari = 14,
  }) {
    final rataRata = rataRataHariBiasa(penjualan, kalender);
    final awal = hanyaTanggal(mulai);
    return List.generate(jumlahHari, (i) {
      final tanggal = DateTime(awal.year, awal.month, awal.day + i);
      final faktor = kalender.faktorHari(tanggal);
      final jumlahPesanan = pesananCanangPadaTanggal(pesanan, tanggal);
      return BarisRekomendasi(
        tanggal: tanggal,
        labelHariSuci: kalender.labelHariSuci(tanggal),
        faktor: faktor,
        pesananCanang: jumlahPesanan,
        rekomendasi: hitung(
          rataRata: rataRata,
          faktor: faktor,
          pesananCanang: jumlahPesanan,
        ),
      );
    });
  }
}
