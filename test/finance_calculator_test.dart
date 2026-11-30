
import 'package:flutter_test/flutter_test.dart';

import 'package:dompet_mahasiswa/models/transaction_model.dart';
import 'package:dompet_mahasiswa/utils/finance_calculator.dart';

void main() {
  // Data transaksi untuk pengujian.
  final transactions = <TransactionModel>[
    const TransactionModel(
      id: 1,
      type: 'income',
      amount: 2000000,
      currency: 'IDR',
      amountBase: 2000000,
      categoryId: 9,
      date: '2026-11-05',
    ),
    const TransactionModel(
      id: 2,
      type: 'expense',
      amount: 500000,
      currency: 'IDR',
      amountBase: 500000,
      categoryId: 1,
      date: '2026-11-06',
    ),
    const TransactionModel(
      id: 3,
      type: 'expense',
      amount: 300000,
      currency: 'IDR',
      amountBase: 300000,
      categoryId: 2,
      date: '2026-11-10',
    ),
    const TransactionModel(
      id: 4,
      type: 'income',
      amount: 1000000,
      currency: 'IDR',
      amountBase: 1000000,
      categoryId: 11,
      date: '2026-12-02',
    ),
    const TransactionModel(
      id: 5,
      type: 'expense',
      amount: 400000,
      currency: 'IDR',
      amountBase: 400000,
      categoryId: 1,
      date: '2026-12-03',
    ),
  ];

  group('FinanceCalculator - Konversi Mata Uang', () {
    test('Mengubah nominal IDR tanpa kurs', () {
      final result = FinanceCalculator.toBaseAmount(
        amount: 150000,
        currency: 'IDR',
      );

      expect(result, 150000);
    });

    test('Mengubah mata uang asing menjadi IDR', () {
      final result = FinanceCalculator.toBaseAmount(
        amount: 10,
        currency: 'USD',
        rate: 16000,
      );

      expect(result, 160000);
    });

    test('Menolak nominal yang tidak valid', () {
      expect(
        () => FinanceCalculator.toBaseAmount(
          amount: 0,
          currency: 'IDR',
        ),
        throwsArgumentError,
      );
    });
  });

  group('FinanceCalculator - Saldo', () {
    test('Menghitung total pemasukan', () {
      final result = FinanceCalculator.totalIncome(transactions);

      expect(result, 3000000);
    });

    test('Menghitung total pengeluaran', () {
      final result = FinanceCalculator.totalExpense(transactions);

      expect(result, 1200000);
    });

    test('Menghitung saldo keseluruhan', () {
      final result = FinanceCalculator.calculateBalance(transactions);

      expect(result, 1800000);
    });
  });

  group('FinanceCalculator - Anggaran', () {
    test('Menghitung sisa anggaran', () {
      final result = FinanceCalculator.remainingBudget(
        limitAmount: 1000000,
        totalExpense: 600000,
      );

      expect(result, 400000);
    });

    test('Menghitung persentase penggunaan anggaran', () {
      final result = FinanceCalculator.budgetUsagePercentage(
        limitAmount: 1000000,
        totalExpense: 600000,
      );

      expect(result, 0.6);
    });

    test('Status anggaran aman', () {
      final result = FinanceCalculator.budgetStatus(
        limitAmount: 1000000,
        totalExpense: 500000,
      );

      expect(result, 'aman');
    });

    test('Status anggaran waspada pada 80%', () {
      final result = FinanceCalculator.budgetStatus(
        limitAmount: 1000000,
        totalExpense: 800000,
      );

      expect(result, 'waspada');
    });

    test('Status anggaran melebihi batas', () {
      final result = FinanceCalculator.budgetStatus(
        limitAmount: 1000000,
        totalExpense: 1200000,
      );

      expect(result, 'melebihi');
    });
  });

  group('FinanceCalculator - Laporan Bulanan', () {
    test('Memfilter transaksi berdasarkan bulan', () {
      final result = FinanceCalculator.filterByMonth(
        transactions: transactions,
        month: '2026-11',
      );

      expect(result.length, 3);
    });

    test('Menghasilkan ringkasan laporan bulanan', () {
      final result = FinanceCalculator.monthlyReport(
        transactions: transactions,
        month: '2026-11',
      );

      expect(result['month'], '2026-11');
      expect(result['total_income'], 2000000);
      expect(result['total_expense'], 800000);
      expect(result['balance'], 1200000);
      expect(result['transaction_count'], 3);
    });

    test('Menghitung pengeluaran berdasarkan kategori', () {
      final novemberTransactions = FinanceCalculator.filterByMonth(
        transactions: transactions,
        month: '2026-11',
      );

      final result = FinanceCalculator.expenseByCategory(
        novemberTransactions,
      );

      expect(result[1], 500000);
      expect(result[2], 300000);
    });

    test('Menghitung persentase pengeluaran per kategori', () {
      final novemberTransactions = FinanceCalculator.filterByMonth(
        transactions: transactions,
        month: '2026-11',
      );

      final result =
          FinanceCalculator.expensePercentageByCategory(
        novemberTransactions,
      );

      expect(result[1], closeTo(62.5, 0.001));
      expect(result[2], closeTo(37.5, 0.001));
    });
  });

  group('FinanceCalculator - Perbandingan Bulanan', () {
    test('Menentukan bulan sebelumnya', () {
      expect(
        FinanceCalculator.previousMonth('2026-12'),
        '2026-11',
      );
    });

    test('Menangani pergantian tahun', () {
      expect(
        FinanceCalculator.previousMonth('2027-01'),
        '2026-12',
      );
    });

    test('Membandingkan laporan dengan bulan sebelumnya', () {
      final result =
          FinanceCalculator.compareWithPreviousMonth(
        transactions: transactions,
        month: '2026-12',
      );

      expect(result['current_month'], '2026-12');
      expect(result['previous_month'], '2026-11');

      expect(result['income_difference'], -1000000);
      expect(result['expense_difference'], -400000);

      expect(
        result['income_change_percentage'],
        -50.0,
      );

      expect(
        result['expense_change_percentage'],
        -50.0,
      );
    });
  });
}
