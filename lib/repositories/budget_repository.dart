
import 'package:sqflite/sqflite.dart';

import '../database/db_helper.dart';
import '../models/budget.dart';
import '../models/category.dart';

class BudgetRepository {
  final DBHelper _dbHelper;

  BudgetRepository({DBHelper? dbHelper})
      : _dbHelper = dbHelper ?? DBHelper.instance;

  // Mengambil daftar kategori.
  // Jika type null, semua kategori akan diambil.
  Future<List<Category>> getCategories({String? type}) async {
    final Database db = await _dbHelper.database;

    final List<Map<String, dynamic>> result = await db.query(
      'categories',
      where: type != null ? 'type = ?' : null,
      whereArgs: type != null ? [type] : null,
      orderBy: 'id ASC',
    );

    return result.map(Category.fromMap).toList();
  }

  // Mengambil anggaran berdasarkan bulan (yyyy-MM).
  Future<List<Budget>> getBudgetsByMonth(String month) async {
    final Database db = await _dbHelper.database;

    final List<Map<String, dynamic>> result = await db.query(
      'budgets',
      where: 'month = ?',
      whereArgs: [month],
      orderBy: 'category_id ASC',
    );

    return result.map(Budget.fromMap).toList();
  }

  // Menambahkan atau memperbarui anggaran.
  // Satu kategori hanya boleh memiliki satu anggaran per bulan.
  Future<void> upsertBudget(Budget budget) async {
    final Database db = await _dbHelper.database;

    await db.transaction<void>((txn) async {
      final List<Map<String, dynamic>> existing = await txn.query(
        'budgets',
        columns: ['id'],
        where: 'category_id = ? AND month = ?',
        whereArgs: [budget.categoryId, budget.month],
        limit: 1,
      );

      final Map<String, dynamic> data = budget.toMap();
      data.remove('id');

      if (existing.isNotEmpty) {
        final int existingId = existing.first['id'] as int;

        await txn.update(
          'budgets',
          data,
          where: 'id = ?',
          whereArgs: [existingId],
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      } else {
        await txn.insert(
          'budgets',
          data,
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      }
    });
  }

  // Menghapus anggaran berdasarkan ID.
  Future<int> deleteBudget(int id) async {
    final Database db = await _dbHelper.database;

    return db.delete(
      'budgets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
