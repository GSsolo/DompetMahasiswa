import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:dompet_mahasiswa/database/db_helper.dart';
import 'package:dompet_mahasiswa/models/transaction_model.dart';
import 'package:dompet_mahasiswa/models/budget.dart';
import 'package:dompet_mahasiswa/repositories/transaction_repository.dart';
import 'package:dompet_mahasiswa/repositories/budget_repository.dart';

void main() {
  late DBHelper dbHelper;
  late TransactionRepository transactionRepository;
  late BudgetRepository budgetRepository;

  setUpAll(() {
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dbHelper = DBHelper.forTesting(path: inMemoryDatabasePath);

    transactionRepository = TransactionRepository(dbHelper: dbHelper);

    budgetRepository = BudgetRepository(dbHelper: dbHelper);

    // Memastikan database dibuat dan kategori bawaan dimasukkan.
    await dbHelper.database;
  });

  tearDown(() async {
    await dbHelper.closeDatabase();
  });

  TransactionModel createTransaction({
    int? id,
    String type = 'expense',
    double amount = 25000,
    int amountBase = 25000,
    int categoryId = 1,
    String note = 'Makan siang',
    String date = '2026-12-01',
  }) {
    return TransactionModel(
      id: id,
      type: type,
      amount: amount,
      currency: 'IDR',
      amountBase: amountBase,
      categoryId: categoryId,
      note: note,
      date: date,
    );
  }

  group('Database dan kategori', () {
    test(
      'Database menyediakan 12 kategori bawaan sesuai kontrak v1.1',
      () async {
        final categories = await budgetRepository.getCategories();

        expect(categories.length, 12);

        // Urutkan berdasarkan ID agar pemeriksaan tidak bergantung
        // pada urutan hasil query database.
        final orderedCategories = [...categories]
          ..sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));

        expect(orderedCategories.map((category) => category.id).toList(), [
          1,
          2,
          3,
          4,
          5,
          6,
          7,
          8,
          9,
          10,
          11,
          12,
        ]);

        expect(orderedCategories.map((category) => category.name).toList(), [
          'Makan',
          'Transportasi',
          'Kuliah',
          'Hiburan',
          'Belanja',
          'Kesehatan',
          'Tagihan',
          'Lainnya',
          'Uang Saku',
          'Kerja Paruh Waktu',
          'Beasiswa',
          'Lainnya',
        ]);

        expect(orderedCategories.map((category) => category.type).toList(), [
          'expense',
          'expense',
          'expense',
          'expense',
          'expense',
          'expense',
          'expense',
          'expense',
          'income',
          'income',
          'income',
          'income',
        ]);

        final expenses = await budgetRepository.getCategories(type: 'expense');

        final incomes = await budgetRepository.getCategories(type: 'income');

        expect(expenses.length, 8);
        expect(incomes.length, 4);
      },
    );

    test(
      'Menolak penghapusan kategori yang masih digunakan transaksi',
      () async {
        // Membuat transaksi dengan kategori ID 1.
        await transactionRepository.insertTransaction(
          createTransaction(
            categoryId: 1,
            note: 'Transaksi untuk pengujian foreign key',
          ),
        );

        // Mengakses database SQLite.
        final database = await dbHelper.database;

        // Memastikan kategori yang masih digunakan tidak dapat dihapus.
        await expectLater(
          database.delete('categories', where: 'id = ?', whereArgs: [1]),
          throwsA(isA<sqflite.DatabaseException>()),
        );

        // Memastikan kategori masih tersedia.
        final categories = await budgetRepository.getCategories();

        expect(categories.any((category) => category.id == 1), isTrue);
      },
    );
  });

  group('TransactionRepository', () {
    test('Insert, membaca, update, dan delete transaksi', () async {
      final id = await transactionRepository.insertTransaction(
        createTransaction(),
      );

      expect(id, greaterThan(0));

      var transactions = await transactionRepository.getAllTransactions();

      expect(transactions.length, 1);
      expect(transactions.first.note, 'Makan siang');

      await transactionRepository.updateTransaction(
        createTransaction(
          id: id,
          amount: 35000,
          amountBase: 35000,
          note: 'Makan malam',
        ),
      );

      transactions = await transactionRepository.getAllTransactions();

      expect(transactions.length, 1);
      expect(transactions.first.amount, 35000);
      expect(transactions.first.note, 'Makan malam');

      final deleted = await transactionRepository.deleteTransaction(id);

      expect(deleted, 1);

      transactions = await transactionRepository.getAllTransactions();

      expect(transactions, isEmpty);
    });

    test('Filter transaksi berdasarkan bulan dan pencarian', () async {
      await transactionRepository.insertTransaction(
        createTransaction(note: 'Makan di kantin', date: '2026-12-01'),
      );

      await transactionRepository.insertTransaction(
        createTransaction(
          type: 'income',
          amount: 500000,
          amountBase: 500000,
          categoryId: 9,
          note: 'Uang saku bulanan',
          date: '2026-12-02',
        ),
      );

      await transactionRepository.insertTransaction(
        createTransaction(note: 'Transportasi kampus', date: '2026-11-20'),
      );

      final december = await transactionRepository.getTransactionsByMonth(
        '2026-12',
      );

      expect(december.length, 2);

      final keywordResults = await transactionRepository.searchTransactions(
        keyword: 'kantin',
      );

      expect(keywordResults.length, 1);
      expect(keywordResults.first.note, 'Makan di kantin');

      final categoryResults = await transactionRepository.searchTransactions(
        categoryId: 1,
      );

      expect(categoryResults.length, 2);

      final incomeResults = await transactionRepository.searchTransactions(
        type: 'income',
      );

      expect(incomeResults.length, 1);

      final dateResults = await transactionRepository.searchTransactions(
        startDate: '2026-12-01',
        endDate: '2026-12-01',
      );

      expect(dateResults.length, 1);
      expect(dateResults.first.note, 'Makan di kantin');
    });

    test('Pencarian dan kombinasi filter transaksi secara lengkap', () async {
      // Data pengeluaran kategori Makan.
      await transactionRepository.insertTransaction(
        createTransaction(
          type: 'expense',
          categoryId: 1,
          note: 'Makan siang di kantin',
          date: '2026-12-01',
        ),
      );

      // Data pengeluaran kategori Transportasi.
      await transactionRepository.insertTransaction(
        createTransaction(
          type: 'expense',
          categoryId: 2,
          note: 'Ojek ke kampus',
          date: '2026-12-02',
        ),
      );

      // Data pemasukan kategori Uang Saku.
      await transactionRepository.insertTransaction(
        createTransaction(
          type: 'income',
          amount: 500000,
          amountBase: 500000,
          categoryId: 9,
          note: 'Uang saku bulanan',
          date: '2026-12-03',
        ),
      );

      // 1. Pencarian berdasarkan nama kategori.
      final categoryKeywordResults = await transactionRepository
          .searchTransactions(keyword: 'Makan');

      expect(categoryKeywordResults.length, 1);
      expect(categoryKeywordResults.first.categoryId, 1);

      // 2. Filter berdasarkan tipe pengeluaran.
      final expenseResults = await transactionRepository.searchTransactions(
        type: 'expense',
      );

      expect(expenseResults.length, 2);
      expect(expenseResults.every((item) => item.type == 'expense'), isTrue);

      // 3. Kombinasi kata kunci dan kategori.
      final combinedResults = await transactionRepository.searchTransactions(
        keyword: 'Ojek',
        categoryId: 2,
      );

      expect(combinedResults.length, 1);
      expect(combinedResults.first.note, 'Ojek ke kampus');

      // 4. Kombinasi kata kunci, tipe, dan rentang tanggal.
      final combinedFilterResults = await transactionRepository
          .searchTransactions(
            keyword: 'Uang saku',
            type: 'income',
            startDate: '2026-12-03',
            endDate: '2026-12-03',
          );

      expect(combinedFilterResults.length, 1);
      expect(combinedFilterResults.first.note, 'Uang saku bulanan');

      // 5. Filter rentang tanggal.
      final dateRangeResults = await transactionRepository.searchTransactions(
        startDate: '2026-12-01',
        endDate: '2026-12-02',
      );

      expect(dateRangeResults.length, 2);

      // 6. Kata kunci yang tidak ditemukan.
      final emptyResults = await transactionRepository.searchTransactions(
        keyword: 'Transaksi yang tidak tersedia',
      );

      expect(emptyResults, isEmpty);
    });

    test('Mengambil transaksi terbaru sesuai limit', () async {
      await transactionRepository.insertTransaction(
        createTransaction(note: 'Transaksi pertama', date: '2026-12-01'),
      );

      await transactionRepository.insertTransaction(
        createTransaction(note: 'Transaksi kedua', date: '2026-12-02'),
      );

      await transactionRepository.insertTransaction(
        createTransaction(note: 'Transaksi ketiga', date: '2026-12-03'),
      );

      final recent = await transactionRepository.getRecentTransactions(
        limit: 2,
      );

      expect(recent.length, 2);
      expect(recent.first.note, 'Transaksi ketiga');
      expect(recent.last.note, 'Transaksi kedua');
    });

    test('Menolak transaksi dengan kategori yang tidak tersedia', () async {
      await expectLater(
        transactionRepository.insertTransaction(
          createTransaction(categoryId: 999),
        ),
        throwsA(isA<sqflite.DatabaseException>()),
      );
    });

    test(
      'Menolak transaksi dengan nominal amount atau amountBase tidak valid',
      () async {
        // Menguji amount bernilai nol.
        await expectLater(
          transactionRepository.insertTransaction(
            createTransaction(amount: 0, amountBase: 25000),
          ),
          throwsA(isA<sqflite.DatabaseException>()),
        );

        // Menguji amount bernilai negatif.
        await expectLater(
          transactionRepository.insertTransaction(
            createTransaction(amount: -10000, amountBase: 25000),
          ),
          throwsA(isA<sqflite.DatabaseException>()),
        );

        // Menguji amountBase bernilai nol.
        await expectLater(
          transactionRepository.insertTransaction(
            createTransaction(amount: 25000, amountBase: 0),
          ),
          throwsA(isA<sqflite.DatabaseException>()),
        );

        // Menguji amountBase bernilai negatif.
        await expectLater(
          transactionRepository.insertTransaction(
            createTransaction(amount: 25000, amountBase: -10000),
          ),
          throwsA(isA<sqflite.DatabaseException>()),
        );

        // Memastikan tidak ada transaksi tidak valid yang tersimpan.
        final transactions = await transactionRepository.getAllTransactions();

        expect(transactions, isEmpty);
      },
    );

    test('Replace seluruh transaksi berhasil', () async {
      await transactionRepository.insertTransaction(
        createTransaction(note: 'Data lama'),
      );

      await transactionRepository.replaceAllTransactions([
        createTransaction(
          type: 'income',
          amount: 100000,
          amountBase: 100000,
          categoryId: 9,
          note: 'Data hasil restore',
        ),
        createTransaction(
          amount: 15000,
          amountBase: 15000,
          categoryId: 1,
          note: 'Data kedua hasil restore',
        ),
      ]);

      final transactions = await transactionRepository.getAllTransactions();

      expect(transactions.length, 2);
      expect(
        transactions.map((item) => item.note),
        contains('Data hasil restore'),
      );
      expect(
        transactions.map((item) => item.note),
        isNot(contains('Data lama')),
      );
    });

    test('Replace gagal tidak merusak data transaksi lama', () async {
      await transactionRepository.insertTransaction(
        createTransaction(note: 'Data lama tetap aman'),
      );

      await expectLater(
        transactionRepository.replaceAllTransactions([
          createTransaction(note: 'Data pengganti valid'),
          createTransaction(
            categoryId: 999,
            note: 'Data pengganti tidak valid',
          ),
        ]),
        throwsA(isA<sqflite.DatabaseException>()),
      );

      final transactions = await transactionRepository.getAllTransactions();

      expect(transactions.length, 1);
      expect(transactions.first.note, 'Data lama tetap aman');
    });
  });

  group('BudgetRepository', () {
    test('Insert, upsert, membaca, dan delete budget', () async {
      const firstBudget = Budget(
        categoryId: 1,
        month: '2026-12',
        limitAmount: 1000000,
      );

      await budgetRepository.upsertBudget(firstBudget);

      var budgets = await budgetRepository.getBudgetsByMonth('2026-12');

      expect(budgets.length, 1);
      expect(budgets.first.limitAmount, 1000000);

      const updatedBudget = Budget(
        categoryId: 1,
        month: '2026-12',
        limitAmount: 1500000,
      );

      await budgetRepository.upsertBudget(updatedBudget);

      budgets = await budgetRepository.getBudgetsByMonth('2026-12');

      expect(budgets.length, 1);
      expect(budgets.first.limitAmount, 1500000);

      final deleted = await budgetRepository.deleteBudget(budgets.first.id!);

      expect(deleted, 1);

      budgets = await budgetRepository.getBudgetsByMonth('2026-12');

      expect(budgets, isEmpty);
    });

    test(
      'Database menolak budget duplikat untuk kategori dan bulan yang sama',
      () async {
        final database = await dbHelper.database;

        // Menyimpan budget pertama.
        await database.insert('budgets', {
          'category_id': 1,
          'month': '2026-12',
          'limit_amount': 1000000,
        });

        // Mencoba menyimpan budget kedua dengan kategori dan bulan sama.
        await expectLater(
          database.insert('budgets', {
            'category_id': 1,
            'month': '2026-12',
            'limit_amount': 1500000,
          }),
          throwsA(isA<sqflite.DatabaseException>()),
        );

        // Memastikan hanya satu budget yang tersimpan.
        final budgets = await budgetRepository.getBudgetsByMonth('2026-12');

        expect(budgets.length, 1);
        expect(budgets.first.limitAmount, 1000000);
      },
    );

    test('Budget menolak kategori yang tidak tersedia', () async {
      await expectLater(
        budgetRepository.upsertBudget(
          const Budget(categoryId: 999, month: '2026-12', limitAmount: 500000),
        ),
        throwsA(isA<sqflite.DatabaseException>()),
      );
    });
  });
}
