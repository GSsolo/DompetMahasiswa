
import '../models/transaction_model.dart';

class FinanceCalculator {
  FinanceCalculator._();

  // =========================================================
  // 1. KONVERSI NOMINAL KE IDR
  // =========================================================

  static int toBaseAmount({
    required double amount,
    required String currency,
    double rate = 1,
  }) {
    if (amount <= 0 || !amount.isFinite) {
      throw ArgumentError('Nominal transaksi harus lebih dari 0.');
    }

    if (rate <= 0 || !rate.isFinite) {
      throw ArgumentError('Nilai kurs tidak valid.');
    }

    final int amountBase = currency.toUpperCase() == 'IDR'
        ? amount.round()
        : (amount * rate).round();

    if (amountBase < 1) {
      throw ArgumentError(
        'Nominal terlalu kecil setelah dikonversi ke IDR.',
      );
    }

    return amountBase;
  }

  // =========================================================
  // 2. PERHITUNGAN PEMASUKAN, PENGELUARAN, DAN SALDO
  // =========================================================

  static int totalIncome(List<TransactionModel> transactions) {
    return transactions
        .where((transaction) => transaction.type == 'income')
        .fold<int>(
          0,
          (total, transaction) => total + transaction.amountBase,
        );
  }

  static int totalExpense(List<TransactionModel> transactions) {
    return transactions
        .where((transaction) => transaction.type == 'expense')
        .fold<int>(
          0,
          (total, transaction) => total + transaction.amountBase,
        );
  }

  static int calculateBalance(List<TransactionModel> transactions) {
    return totalIncome(transactions) - totalExpense(transactions);
  }

  // =========================================================
  // 3. PERHITUNGAN ANGGARAN
  // =========================================================

  static int remainingBudget({
    required int limitAmount,
    required int totalExpense,
  }) {
    return limitAmount - totalExpense;
  }

  static double budgetUsagePercentage({
    required int limitAmount,
    required int totalExpense,
  }) {
    if (limitAmount <= 0) {
      return 0;
    }

    final percentage = totalExpense / limitAmount;

    return percentage.clamp(0.0, 1.0);
  }

  // Status anggaran:
  // Aman: penggunaan kurang dari 80%.
  // Waspada: penggunaan 80% sampai 100%.
  // Melebihi: penggunaan lebih dari 100%.
  static String budgetStatus({
    required int limitAmount,
    required int totalExpense,
  }) {
    if (limitAmount <= 0) {
      throw ArgumentError('Batas anggaran harus lebih dari 0.');
    }

    if (totalExpense > limitAmount) {
      return 'melebihi';
    }

    final percentage = totalExpense / limitAmount;

    if (percentage >= 0.8) {
      return 'waspada';
    }

    return 'aman';
  }

  // =========================================================
  // 4. FILTER TRANSAKSI BERDASARKAN BULAN
  // =========================================================

  static List<TransactionModel> filterByMonth({
    required List<TransactionModel> transactions,
    required String month,
  }) {
    if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(month)) {
      throw ArgumentError('Format bulan harus yyyy-MM.');
    }

    return transactions.where((transaction) {
      return transaction.date.startsWith('$month-');
    }).toList();
  }

  // =========================================================
  // 5. LAPORAN BULANAN
  // =========================================================

  static Map<String, dynamic> monthlyReport({
    required List<TransactionModel> transactions,
    required String month,
  }) {
    final monthlyTransactions = filterByMonth(
      transactions: transactions,
      month: month,
    );

    final income = totalIncome(monthlyTransactions);
    final expense = totalExpense(monthlyTransactions);

    return {
      'month': month,
      'total_income': income,
      'total_expense': expense,
      'balance': income - expense,
      'transaction_count': monthlyTransactions.length,
    };
  }

  // =========================================================
  // 6. PERSENTASE PENGELUARAN PER KATEGORI
  // =========================================================

  static Map<int, int> expenseByCategory(
    List<TransactionModel> transactions,
  ) {
    final Map<int, int> result = {};

    for (final transaction in transactions) {
      if (transaction.type != 'expense') {
        continue;
      }

      result.update(
        transaction.categoryId,
        (total) => total + transaction.amountBase,
        ifAbsent: () => transaction.amountBase,
      );
    }

    return result;
  }

  static Map<int, double> expensePercentageByCategory(
    List<TransactionModel> transactions,
  ) {
    final categoryTotals = expenseByCategory(transactions);
    final total = categoryTotals.values.fold<int>(
      0,
      (sum, amount) => sum + amount,
    );

    if (total == 0) {
      return {};
    }

    return categoryTotals.map((categoryId, amount) {
      return MapEntry(categoryId, amount / total * 100);
    });
  }

  // =========================================================
  // 7. PERBANDINGAN DENGAN BULAN SEBELUMNYA
  // =========================================================

  static String previousMonth(String month) {
    if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(month)) {
      throw ArgumentError('Format bulan harus yyyy-MM.');
    }

    final parts = month.split('-');
    final year = int.parse(parts[0]);
    final monthNumber = int.parse(parts[1]);

    final previous = DateTime(year, monthNumber - 1);

    return '${previous.year.toString().padLeft(4, '0')}-'
        '${previous.month.toString().padLeft(2, '0')}';
  }

  static Map<String, dynamic> compareWithPreviousMonth({
    required List<TransactionModel> transactions,
    required String month,
  }) {
    final currentReport = monthlyReport(
      transactions: transactions,
      month: month,
    );

    final previous = previousMonth(month);

    final previousReport = monthlyReport(
      transactions: transactions,
      month: previous,
    );

    final currentExpense = currentReport['total_expense'] as int;
    final previousExpense = previousReport['total_expense'] as int;

    final currentIncome = currentReport['total_income'] as int;
    final previousIncome = previousReport['total_income'] as int;

    return {
      'current_month': month,
      'previous_month': previous,
      'income_difference': currentIncome - previousIncome,
      'expense_difference': currentExpense - previousExpense,
      'income_change_percentage': _changePercentage(
        currentIncome,
        previousIncome,
      ),
      'expense_change_percentage': _changePercentage(
        currentExpense,
        previousExpense,
      ),
    };
  }

  // Menghitung persentase perubahan.
  static double _changePercentage(int current, int previous) {
    if (previous == 0) {
      return current == 0 ? 0 : 100;
    }

    return ((current - previous) / previous) * 100;
  }
}
