
import 'package:sqflite/sqflite.dart';

import '../database/db_helper.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  final DBHelper _dbHelper;

  TransactionRepository({DBHelper? dbHelper})
      : _dbHelper = dbHelper ?? DBHelper.instance;

  // Menambahkan transaksi baru.
  Future<int> insertTransaction(TransactionModel transaction) async {
    final Database db = await _dbHelper.database;

    return db.insert(
      'transactions',
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Memperbarui transaksi berdasarkan ID.
  Future<int> updateTransaction(TransactionModel transaction) async {
    if (transaction.id == null) {
      throw ArgumentError('ID transaksi tidak boleh kosong.');
    }

    final Database db = await _dbHelper.database;

    return db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Menghapus transaksi berdasarkan ID.
  Future<int> deleteTransaction(int id) async {
    final Database db = await _dbHelper.database;

    return db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Mengambil seluruh transaksi, dari yang terbaru.
  Future<List<TransactionModel>> getAllTransactions() async {
    final Database db = await _dbHelper.database;

    final List<Map<String, dynamic>> result = await db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
    );

    return result.map(TransactionModel.fromMap).toList();
  }

  // Mengambil transaksi terbaru dengan batas jumlah tertentu.
  Future<List<TransactionModel>> getRecentTransactions({
    int limit = 5,
  }) async {
    if (limit < 1) {
      throw ArgumentError('Limit harus minimal 1.');
    }

    final Database db = await _dbHelper.database;

    final List<Map<String, dynamic>> result = await db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
      limit: limit,
    );

    return result.map(TransactionModel.fromMap).toList();
  }

  // Mengambil transaksi pada bulan tertentu (format yyyy-MM).
  Future<List<TransactionModel>> getTransactionsByMonth(
    String month,
  ) async {
    final Database db = await _dbHelper.database;

    final List<Map<String, dynamic>> result = await db.query(
      'transactions',
      where: "substr(date, 1, 7) = ?",
      whereArgs: [month],
      orderBy: 'date DESC, id DESC',
    );

    return result.map(TransactionModel.fromMap).toList();
  }

  // Mencari transaksi berdasarkan kata kunci dan filter.
  Future<List<TransactionModel>> searchTransactions({
    String? keyword,
    int? categoryId,
    String? type,
    String? startDate,
    String? endDate,
  }) async {
    final Database db = await _dbHelper.database;

    final List<String> conditions = [];
    final List<Object?> arguments = [];

    final String searchKeyword = keyword?.trim() ?? '';

    if (searchKeyword.isNotEmpty) {
      conditions.add(
        '(t.note LIKE ? OR c.name LIKE ?)',
      );

      final String pattern = '%$searchKeyword%';
      arguments.add(pattern);
      arguments.add(pattern);
    }

    if (categoryId != null) {
      conditions.add('t.category_id = ?');
      arguments.add(categoryId);
    }

    if (type != null && type.isNotEmpty) {
      conditions.add('t.type = ?');
      arguments.add(type);
    }

    if (startDate != null && startDate.isNotEmpty) {
      conditions.add('t.date >= ?');
      arguments.add(startDate);
    }

    if (endDate != null && endDate.isNotEmpty) {
      conditions.add('t.date <= ?');
      arguments.add(endDate);
    }

    final String whereClause = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';

    final List<Map<String, dynamic>> result = await db.rawQuery(
      '''
      SELECT t.*
      FROM transactions AS t
      LEFT JOIN categories AS c
        ON t.category_id = c.id
      $whereClause
      ORDER BY t.date DESC, t.id DESC
      ''',
      arguments,
    );

    return result.map(TransactionModel.fromMap).toList();
  }

  // Mengganti seluruh transaksi secara atomik.
  // Digunakan ketika memulihkan data dari backup.
  Future<void> replaceAllTransactions(
    List<TransactionModel> transactions,
  ) async {
    final Database db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.delete('transactions');

      for (final transaction in transactions) {
        await txn.insert(
          'transactions',
          transaction.toMap(),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      }
    });
  }
}
