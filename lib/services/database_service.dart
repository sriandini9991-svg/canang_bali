import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../logic/tanggal_util.dart';
import '../models/hari_suci.dart';
import '../models/koreksi_hari_suci.dart';
import '../models/penjualan_harian.dart';
import '../models/pesanan.dart';
import '../models/produk.dart';

/// Semua operasi database SQLite (sqflite) ada di sini.
/// Data tersimpan di perangkat, jadi tetap ada setelah aplikasi ditutup.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _namaDb = 'canang_bali.db';
  static const _kunciAcuanKajeng = 'acuan_kajeng_kliwon';
  static const _kunciAcuanGalungan = 'acuan_galungan';

  Database? _db;

  /// Membuka database (sekali saja), membuat tabel jika belum ada.
  Future<Database> get database async {
    final db = _db;
    if (db != null) return db;
    final lokasi = join(await getDatabasesPath(), _namaDb);
    // Versi 2: menambah tabel koreksi_hari_suci.
    _db = await openDatabase(
      lokasi,
      version: 2,
      onCreate: _buatTabel,
      onUpgrade: _upgrade,
    );
    return _db!;
  }

  Future<void> _buatTabel(Database db, int versi) async {
    await db.execute('''
      CREATE TABLE produk (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        harga INTEGER NOT NULL,
        satuan TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_pelanggan TEXT NOT NULL,
        produk_id INTEGER NOT NULL,
        nama_produk TEXT NOT NULL,
        kategori_produk TEXT NOT NULL,
        harga_satuan INTEGER NOT NULL,
        jumlah INTEGER NOT NULL,
        total_harga INTEGER NOT NULL,
        tanggal_ambil TEXT NOT NULL,
        catatan TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE penjualan_harian (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL UNIQUE,
        jumlah_canang_terjual INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE hari_suci (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL UNIQUE,
        jenis TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE pengaturan (
        kunci TEXT PRIMARY KEY,
        nilai TEXT NOT NULL
      )
    ''');
    await _buatTabelKoreksi(db);
  }

  /// Untuk HP yang sudah memasang versi lama: tambah tabel baru tanpa
  /// menghapus data yang sudah ada.
  Future<void> _upgrade(Database db, int versiLama, int versiBaru) async {
    if (versiLama < 2) await _buatTabelKoreksi(db);
  }

  Future<void> _buatTabelKoreksi(Database db) async {
    await db.execute('''
      CREATE TABLE koreksi_hari_suci (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        tanggal_asli TEXT NOT NULL,
        tanggal_baru TEXT NOT NULL,
        UNIQUE(nama, tanggal_asli)
      )
    ''');
  }

  // ---------------- PRODUK ----------------
  Future<List<Produk>> ambilSemuaProduk() async {
    final db = await database;
    final rows = await db.query('produk', orderBy: 'kategori, nama');
    return rows.map(Produk.fromMap).toList();
  }

  Future<int> tambahProduk(Produk p) async =>
      (await database).insert('produk', p.toMap());

  Future<int> ubahProduk(Produk p) async => (await database).update(
    'produk',
    p.toMap(),
    where: 'id = ?',
    whereArgs: [p.id],
  );

  Future<int> hapusProduk(int id) async =>
      (await database).delete('produk', where: 'id = ?', whereArgs: [id]);

  // ---------------- PESANAN ----------------
  Future<List<Pesanan>> ambilSemuaPesanan() async {
    final db = await database;
    final rows = await db.query(
      'pesanan',
      orderBy: 'tanggal_ambil DESC, id DESC',
    );
    return rows.map(Pesanan.fromMap).toList();
  }

  Future<int> tambahPesanan(Pesanan p) async =>
      (await database).insert('pesanan', p.toMap());

  Future<int> ubahPesanan(Pesanan p) async => (await database).update(
    'pesanan',
    p.toMap(),
    where: 'id = ?',
    whereArgs: [p.id],
  );

  Future<int> hapusPesanan(int id) async =>
      (await database).delete('pesanan', where: 'id = ?', whereArgs: [id]);

  // ---------------- PENJUALAN HARIAN ----------------
  Future<List<PenjualanHarian>> ambilSemuaPenjualan() async {
    final db = await database;
    final rows = await db.query('penjualan_harian', orderBy: 'tanggal DESC');
    return rows.map(PenjualanHarian.fromMap).toList();
  }

  Future<int> tambahPenjualan(PenjualanHarian p) async =>
      (await database).insert('penjualan_harian', p.toMap());

  Future<int> ubahPenjualan(PenjualanHarian p) async => (await database).update(
    'penjualan_harian',
    p.toMap(),
    where: 'id = ?',
    whereArgs: [p.id],
  );

  Future<int> hapusPenjualan(int id) async => (await database).delete(
    'penjualan_harian',
    where: 'id = ?',
    whereArgs: [id],
  );

  // ---------------- HARI SUCI (Purnama / Tilem) ----------------
  Future<List<HariSuci>> ambilSemuaHariSuci() async {
    final db = await database;
    final rows = await db.query('hari_suci', orderBy: 'tanggal');
    return rows.map(HariSuci.fromMap).toList();
  }

  Future<int> tambahHariSuci(HariSuci h) async =>
      (await database).insert('hari_suci', h.toMap());

  Future<int> ubahHariSuci(HariSuci h) async => (await database).update(
    'hari_suci',
    h.toMap(),
    where: 'id = ?',
    whereArgs: [h.id],
  );

  Future<int> hapusHariSuci(int id) async =>
      (await database).delete('hari_suci', where: 'id = ?', whereArgs: [id]);

  // ---------------- PENGATURAN (acuan Kajeng Kliwon) ----------------
  Future<DateTime?> ambilAcuanKajengKliwon() =>
      _ambilTanggal(_kunciAcuanKajeng);

  Future<void> simpanAcuanKajengKliwon(DateTime tanggal) =>
      _simpanTanggal(_kunciAcuanKajeng, tanggal);

  // ---------------- PENGATURAN (acuan Galungan / Pawukon) ----------------
  Future<DateTime?> ambilAcuanGalungan() => _ambilTanggal(_kunciAcuanGalungan);

  Future<void> simpanAcuanGalungan(DateTime tanggal) =>
      _simpanTanggal(_kunciAcuanGalungan, tanggal);

  Future<void> hapusAcuanGalungan() async => (await database).delete(
    'pengaturan',
    where: 'kunci = ?',
    whereArgs: [_kunciAcuanGalungan],
  );

  Future<DateTime?> _ambilTanggal(String kunci) async {
    final db = await database;
    final rows = await db.query(
      'pengaturan',
      where: 'kunci = ?',
      whereArgs: [kunci],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return teksKeTanggal(rows.first['nilai'] as String);
  }

  Future<void> _simpanTanggal(String kunci, DateTime tanggal) async {
    final db = await database;
    await db.insert('pengaturan', {
      'kunci': kunci,
      'nilai': tanggalKeTeks(tanggal),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ---------------- KOREKSI TANGGAL RERAINAN PAWUKON ----------------
  Future<List<KoreksiHariSuci>> ambilSemuaKoreksi() async {
    final db = await database;
    final rows = await db.query('koreksi_hari_suci', orderBy: 'tanggal_baru');
    return rows.map(KoreksiHariSuci.fromMap).toList();
  }

  /// Simpan koreksi baru, atau ganti koreksi lama untuk rerainan yang sama.
  Future<void> simpanKoreksi(KoreksiHariSuci k) async {
    final db = await database;
    await db.insert(
      'koreksi_hari_suci',
      k.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> hapusKoreksi(int id) async => (await database).delete(
    'koreksi_hari_suci',
    where: 'id = ?',
    whereArgs: [id],
  );
}
