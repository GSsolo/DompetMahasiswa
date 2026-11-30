
import '../models/transaction_model.dart';

class FinanceCalculator {
  // Private constructor agar class digunakan secara statis.
  FinanceCalculator._();

  // Mengubah nominal transaksi menjadi nilai dasar IDR.
  //
  // Jika mata uang sudah IDR, rate tidak perlu digunakan.
  // Jika mata uang asing, nominal dikalikan dengan nilai kurs.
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

  // Menghitung seluruh pemasukan dalam IDR.
  static int totalIncome(List<TransactionModel> transactions) {
    return transactions
        .where((transaction) => transaction.type == 'income')
        .fold<int>(
          0,
          (total, transaction) => total + transaction.amountBase,
        );
  }

  // Menghitung seluruh pengeluaran dalam IDR.
  static int totalExpense(List<TransactionModel> transactions) {
    return transactions
        .where((transaction) => transaction.type == 'expense')
        .fold<int>(
          0,
          (total, transaction) => total + transaction.amountBase,
        );
  }

  // Menghitung saldo: total pemasukan dikurangi pengeluaran.
  static int calculateBalance(List<TransactionModel> transactions) {
    return totalIncome(transactions) - totalExpense(transactions);
  }

  // Menghitung sisa anggaran.
  static int remainingBudget({
    required int limitAmount,
    required int totalExpense,
  }) {
    return limitAmount - totalExpense;
  }

  // Menghitung persentase penggunaan anggaran.
  // Hasil dibatasi maksimum 100% untuk tampilan progress.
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
}
