// Unit test aturan bisnis Canang Bali.
// Hanya menguji kelas Dart murni di lib/logic/ (tanpa database).
import 'package:canang_bali/logic/aturan_produksi.dart';
import 'package:canang_bali/logic/pawukon.dart';
import 'package:canang_bali/models/hari_suci.dart';
import 'package:canang_bali/models/koreksi_hari_suci.dart';
import 'package:canang_bali/models/penjualan_harian.dart';
import 'package:canang_bali/models/pesanan.dart';
import 'package:canang_bali/models/produk.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Contoh uji dari dosen: acuan Kajeng Kliwon 1 Januari 2027.
  final acuan = DateTime(2027, 1, 1);

  Pesanan pesananCanang(
    DateTime tanggal,
    int jumlah, {
    String kategori = KategoriProduk.canang,
  }) {
    return Pesanan(
      namaPelanggan: 'Uji',
      produkId: 1,
      namaProduk: 'Produk uji',
      kategoriProduk: kategori,
      hargaSatuan: 1000,
      jumlah: jumlah,
      tanggalAmbil: tanggal,
    );
  }

  group('Kajeng Kliwon', () {
    test('1. Acuan 1 Jan 2027 -> berikutnya 16 Jan, 31 Jan, 15 Feb 2027', () {
      final kalender = KalenderHariSuci(acuanKajengKliwon: acuan);
      expect(kalender.kajengKliwonBerikutnya(acuan, 3), [
        DateTime(2027, 1, 16),
        DateTime(2027, 1, 31),
        DateTime(2027, 2, 15),
      ]);
      expect(kalender.isKajengKliwon(DateTime(2027, 1, 16)), isTrue);
      expect(kalender.isKajengKliwon(DateTime(2027, 1, 31)), isTrue);
      expect(kalender.isKajengKliwon(DateTime(2027, 2, 15)), isTrue);
    });

    test('2. 2 Jan 2027 bukan Kajeng Kliwon', () {
      final kalender = KalenderHariSuci(acuanKajengKliwon: acuan);
      expect(kalender.isKajengKliwon(DateTime(2027, 1, 2)), isFalse);
    });

    test('3. Tanggal sebelum acuan (17 Des 2026) tetap dikenali', () {
      final kalender = KalenderHariSuci(acuanKajengKliwon: acuan);
      expect(kalender.isKajengKliwon(DateTime(2026, 12, 17)), isTrue);
    });
  });

  group('Rekomendasi produksi (rata-rata 100)', () {
    test('4. Hari biasa tanpa pesanan -> 100', () {
      final kalender = KalenderHariSuci(acuanKajengKliwon: acuan);
      final tanggal = DateTime(2027, 1, 2);
      expect(kalender.faktorHari(tanggal), 1);
      expect(
        RekomendasiProduksi.hitung(
          rataRata: 100,
          faktor: kalender.faktorHari(tanggal),
          pesananCanang: 0,
        ),
        100,
      );
    });

    test('5. Kajeng Kliwon tanpa pesanan -> 200', () {
      final kalender = KalenderHariSuci(acuanKajengKliwon: acuan);
      final tanggal = DateTime(2027, 1, 16);
      expect(kalender.faktorHari(tanggal), 2);
      expect(
        RekomendasiProduksi.hitung(
          rataRata: 100,
          faktor: kalender.faktorHari(tanggal),
          pesananCanang: 0,
        ),
        200,
      );
    });

    test('6. Kajeng Kliwon + Purnama dengan pesanan canang 50 -> 350', () {
      final tanggal = DateTime(2027, 1, 16);
      final kalender = KalenderHariSuci(
        acuanKajengKliwon: acuan,
        daftarHariSuci: [
          HariSuci(tanggal: tanggal, jenis: JenisHariSuci.purnama),
        ],
      );
      expect(kalender.faktorHari(tanggal), 3);

      final baris = RekomendasiProduksi.untukBeberapaHari(
        mulai: tanggal,
        kalender: kalender,
        // rata-rata hari biasa = 100
        penjualan: [
          PenjualanHarian(
            tanggal: DateTime(2027, 1, 2),
            jumlahCanangTerjual: 100,
          ),
        ],
        pesanan: [pesananCanang(tanggal, 50)],
        jumlahHari: 1,
      );
      expect(baris.first.rekomendasi, 350);
    });

    test('7. Purnama atau Tilem saja -> faktor 2', () {
      final kalender = KalenderHariSuci(
        acuanKajengKliwon: acuan,
        daftarHariSuci: [
          HariSuci(tanggal: DateTime(2027, 1, 5), jenis: JenisHariSuci.purnama),
          HariSuci(tanggal: DateTime(2027, 1, 20), jenis: JenisHariSuci.tilem),
        ],
      );
      expect(kalender.faktorHari(DateTime(2027, 1, 5)), 2);
      expect(kalender.faktorHari(DateTime(2027, 1, 20)), 2);
    });

    test('8. Rata-rata hanya dari hari berfaktor 1', () {
      final kalender = KalenderHariSuci(acuanKajengKliwon: acuan);
      final penjualan = [
        PenjualanHarian(tanggal: DateTime(2027, 1, 2), jumlahCanangTerjual: 90),
        PenjualanHarian(
          tanggal: DateTime(2027, 1, 3),
          jumlahCanangTerjual: 110,
        ),
        // 16 Jan adalah Kajeng Kliwon -> tidak boleh ikut dihitung
        PenjualanHarian(
          tanggal: DateTime(2027, 1, 16),
          jumlahCanangTerjual: 500,
        ),
      ];
      expect(RekomendasiProduksi.rataRataHariBiasa(penjualan, kalender), 100);
    });

    test('9. Pesanan banten tidak menambah rekomendasi canang', () {
      final kalender = KalenderHariSuci(acuanKajengKliwon: acuan);
      final tanggal = DateTime(2027, 1, 2);
      final baris = RekomendasiProduksi.untukBeberapaHari(
        mulai: tanggal,
        kalender: kalender,
        penjualan: [
          PenjualanHarian(
            tanggal: DateTime(2027, 1, 3),
            jumlahCanangTerjual: 100,
          ),
        ],
        pesanan: [
          pesananCanang(tanggal, 30, kategori: KategoriProduk.banten),
          pesananCanang(tanggal, 20),
        ],
        jumlahHari: 1,
      );
      expect(baris.first.pesananCanang, 20);
      expect(baris.first.rekomendasi, 120);
    });

    test('10. Belum ada data penjualan -> rata-rata 0', () {
      final kalender = KalenderHariSuci(acuanKajengKliwon: acuan);
      expect(RekomendasiProduksi.rataRataHariBiasa([], kalender), 0);
    });

    test('11. Rekomendasi dibuat untuk 14 hari mulai hari pertama', () {
      final kalender = KalenderHariSuci(acuanKajengKliwon: acuan);
      final baris = RekomendasiProduksi.untukBeberapaHari(
        mulai: acuan,
        kalender: kalender,
        penjualan: const [],
        pesanan: const [],
      );
      expect(baris.length, 14);
      expect(baris.first.tanggal, acuan);
      expect(baris.last.tanggal, DateTime(2027, 1, 14));
    });
  });

  group('Hari suci Bali lainnya', () {
    final pawukon = Pawukon(); // acuan bawaan: Galungan 19 Nov 2025

    test('12. Galungan & Kuningan dihitung dari siklus Pawukon 210 hari', () {
      expect(pawukon.rerainanPada(DateTime(2026, 6, 17)), contains('Galungan'));
      expect(pawukon.rerainanPada(DateTime(2026, 6, 27)), contains('Kuningan'));
      expect(pawukon.rerainanPada(DateTime(2027, 1, 13)), contains('Galungan'));
      expect(pawukon.rerainanPada(DateTime(2027, 1, 23)), contains('Kuningan'));
    });

    test('13. Saraswati, Banyu Pinaruh, Pagerwesi, Tumpek Landep 2026', () {
      expect(pawukon.rerainanPada(DateTime(2026, 4, 4)), ['Saraswati']);
      expect(pawukon.rerainanPada(DateTime(2026, 4, 5)), ['Banyu Pinaruh']);
      expect(pawukon.rerainanPada(DateTime(2026, 4, 8)), ['Pagerwesi']);
      expect(pawukon.rerainanPada(DateTime(2026, 4, 18)), ['Tumpek Landep']);
      expect(pawukon.rerainanPada(DateTime(2026, 1, 3)), ['Tumpek Klurut']);
    });

    test('14. Galungan dan Nyepi hanya informasi, faktor tetap 1', () {
      final kalender = KalenderHariSuci(
        acuanKajengKliwon: acuan,
        daftarHariSuci: [
          HariSuci(tanggal: DateTime(2027, 3, 9), jenis: JenisHariSuci.nyepi),
        ],
      );
      final galungan = DateTime(2027, 1, 13);
      expect(kalender.labelHariSuci(galungan), contains('Galungan'));
      expect(kalender.faktorHari(galungan), 1);
      expect(kalender.labelHariSuci(DateTime(2027, 3, 9)), contains('Nyepi'));
      expect(kalender.faktorHari(DateTime(2027, 3, 9)), 1);
    });

    test('15. Koreksi tanggal: Kuningan dipindah ke tanggal lain', () {
      final kalender = KalenderHariSuci(
        daftarKoreksi: [
          KoreksiHariSuci(
            nama: 'Kuningan',
            tanggalAsli: DateTime(2026, 6, 27),
            tanggalBaru: DateTime(2026, 6, 28),
          ),
        ],
      );
      expect(
        kalender.labelHariSuci(DateTime(2026, 6, 27)),
        isNot(contains('Kuningan')),
      );
      expect(
        kalender.labelHariSuci(DateTime(2026, 6, 28)),
        contains('Kuningan'),
      );
    });

    test('16. Acuan Galungan diubah -> semua rerainan ikut bergeser', () {
      final kalender = KalenderHariSuci(
        acuanGalungan: DateTime(2026, 6, 18),
      ); // geser 1 hari
      expect(
        kalender.labelHariSuci(DateTime(2026, 6, 18)),
        contains('Galungan'),
      );
      expect(
        kalender.labelHariSuci(DateTime(2026, 6, 28)),
        contains('Kuningan'),
      );
      expect(
        kalender.labelHariSuci(DateTime(2026, 6, 17)),
        isNot(contains('Galungan')),
      );
    });
  });
}
