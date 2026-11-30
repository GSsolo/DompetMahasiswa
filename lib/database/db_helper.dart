
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/category.dart';

class DBHelper {
  // Constructor khusus untuk aplikasi.
  DBHelper._() : _testPath = null;

  // Constructor khusus integration test.
  DBHelper.forTesting({required String path}) : _testPath = path;

  // Instance utama aplikasi.
  static final DBHelper instance = DBHelper._();

  // Path khusus test. Jika null, gunakan database aplikasi.
  final String? _testPath;

  // Koneksi database milik masing-masing instance.
  Database? _database;

  // Mengambil database yang sudah ada atau membuatnya.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Membuka atau membuat database SQLite.
  Future<Database> _initDatabase() async {
    final String path;

    if (_testPath != null) {
      path = _testPath;
    } else {
      final databasePath = await getDatabasesPath();
      path = join(databasePath, 'dompet_mahasiswa.db');
    }

    return openDatabase(
      path,
      version: 1,

      // Mengaktifkan foreign key sebelum database digunakan.
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      // Membuat tabel ketika database pertama kali dibuat.
      onCreate: (db, version) async {
        await _createTables(db);
        await _seedCategories(db);
      },
    );
  }

  // Membuat seluruh tabel aplikasi.
  Future<void> _createTables(Database db) async {
    // Tabel kategori.
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        icon TEXT NOT NULL,
        type TEXT NOT NULL
          CHECK (type IN ('income', 'expense'))
      )
    ''');

    // Tabel transaksi.
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL
          CHECK (type IN ('income', 'expense')),
        amount REAL NOT NULL
          CHECK (amount > 0),
        currency TEXT NOT NULL,
        amount_base INTEGER NOT NULL
          CHECK (amount_base > 0),
        category_id INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        date TEXT NOT NULL,
        FOREIGN KEY (category_id)
          REFERENCES categories(id)
          ON DELETE RESTRICT
      )
    ''');

    // Tabel anggaran.
    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        month TEXT NOT NULL,
        limit_amount INTEGER NOT NULL
          CHECK (limit_amount > 0),
        FOREIGN KEY (category_id)
          REFERENCES categories(id)
          ON DELETE RESTRICT,
        UNIQUE (category_id, month)
      )
    ''');
  }

  // Memasukkan 12 kategori bawaan ke database.
  Future<void> _seedCategories(Database db) async {
    final batch = db.batch();

    for (final category in Category.defaultCategories) {
      batch.insert(
        'categories',
        category.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);
  }

  // Menutup koneksi database.
  Future<void> closeDatabase() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }

    _database = null;
  }
}
