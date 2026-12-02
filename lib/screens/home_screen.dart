import 'package:flutter/material.dart';

import '../database/app_prefs.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../repositories/budget_repository.dart';
import '../repositories/transaction_repository.dart';
import '../utils/app_constants.dart';
import '../utils/app_formatter.dart';
import '../utils/finance_calculator.dart';
import 'budget_screen.dart';

import 'package:flutter/foundation.dart' show ValueListenable;

import 'settings_screen.dart';
import 'history_screen.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueListenable<bool> isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TransactionRepository _transactionRepository = TransactionRepository();
  final BudgetRepository _budgetRepository = BudgetRepository();

  late Future<_DashboardData> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboard();
  }

  Future<_DashboardData> _loadDashboard() async {
    final now = DateTime.now();
    final currentMonth = AppFormatter.toIsoMonth(now);

    final results = await Future.wait([
      _transactionRepository.getAllTransactions(),
      _transactionRepository.getRecentTransactions(limit: 5),
      _budgetRepository.getBudgetsByMonth(currentMonth),
    ]);

    final allTransactions = results[0] as List<TransactionModel>;
    final recentTransactions = results[1] as List<TransactionModel>;
    final budgets = results[2] as List<Budget>;

    final monthlyTransactions = FinanceCalculator.filterByMonth(
      transactions: allTransactions,
      month: currentMonth,
    );

    return _DashboardData(
      allTransactions: allTransactions,
      monthlyTransactions: monthlyTransactions,
      recentTransactions: recentTransactions,
      budgets: budgets,
      currentMonth: currentMonth,
    );
  }

  Future<void> _refresh() async {
    //debugPrint('Dashboard: memuat ulang data...');

    final future = _loadDashboard();

    setState(() {
      _dashboardFuture = future;
    });

    await future;

    //debugPrint('Dashboard: data berhasil dimuat ulang.');
  }

  Future<void> _addTransaction() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );

    //debugPrint('Hasil kembali dari AddTransactionScreen: $result');

    if (!mounted || result != true) return;

    //debugPrint('Memulai refresh Dashboard...');
    await _refresh();
    //debugPrint('Refresh Dashboard selesai.');
  }

  Category _category(int categoryId) {
    return Category.defaultCategories.firstWhere(
      (category) => category.id == categoryId,
      orElse: () => Category(
        id: categoryId,
        name: 'Lainnya',
        icon: 'category',
        type: AppConstants.expense,
      ),
    );
  }

  IconData _categoryIcon(String icon) {
    switch (icon) {
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_bus':
        return Icons.directions_bus;
      case 'school':
        return Icons.school;
      case 'movie':
        return Icons.movie;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'health_and_safety':
        return Icons.health_and_safety;
      case 'receipt_long':
        return Icons.receipt_long;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet;
      case 'work':
        return Icons.work;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTransaction,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Transaksi'),
      ),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          'DompetMahasiswa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              widget.isDarkMode.value ? Icons.light_mode : Icons.dark_mode,
            ),
            tooltip: 'Ubah tema',
            onPressed: () {
              widget.onThemeChanged(!widget.isDarkMode.value);
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(AppPrefs.userName),
              accountEmail: const Text('DompetMahasiswa'),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.person, size: 32),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Pengaturan'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SettingsScreen(
                      isDarkMode: widget.isDarkMode,
                      onThemeChanged: widget.onThemeChanged,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Riwayat Transaksi'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.savings_outlined),
              title: const Text('Anggaran'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const BudgetScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: FutureBuilder<_DashboardData>(
        future: _dashboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    const Text('Gagal memuat dashboard.'),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                    TextButton(
                      onPressed: _refresh,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;

          final balance = FinanceCalculator.calculateBalance(
            data.allTransactions,
          );

          final income = FinanceCalculator.totalIncome(
            data.monthlyTransactions,
          );

          final expense = FinanceCalculator.totalExpense(
            data.monthlyTransactions,
          );

          final expenseByCategory = FinanceCalculator.expenseByCategory(
            data.monthlyTransactions,
          );

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Halo, ${AppPrefs.userName}!',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Berikut ringkasan keuanganmu.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),

                // Saldo keseluruhan.
                Card(
                  color: colors.primary,
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Saldo',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          AppFormatter.formatRupiah(balance),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Mata uang utama: IDR',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  'Ringkasan ${AppFormatter.formatMonth(data.currentMonth)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pemasukan',
                        amount: AppFormatter.formatRupiah(income),
                        icon: Icons.arrow_downward,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pengeluaran',
                        amount: AppFormatter.formatRupiah(expense),
                        icon: Icons.arrow_upward,
                        color: colors.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Anggaran Bulan Ini',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${data.budgets.length} anggaran',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (data.budgets.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        'Belum ada anggaran untuk bulan ini.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...data.budgets.map((budget) {
                    final category = _category(budget.categoryId);
                    final spent = expenseByCategory[budget.categoryId] ?? 0;
                    final remaining = FinanceCalculator.remainingBudget(
                      limitAmount: budget.limitAmount,
                      totalExpense: spent,
                    );
                    final percentage = FinanceCalculator.budgetUsagePercentage(
                      limitAmount: budget.limitAmount,
                      totalExpense: spent,
                    );

                    final isOverBudget = spent > budget.limitAmount;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(_categoryIcon(category.icon)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    category.name,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${(percentage * 100).round()}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isOverBudget
                                        ? colors.error
                                        : colors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: percentage,
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(8),
                              color: isOverBudget
                                  ? colors.error
                                  : colors.primary,
                              backgroundColor: colors.surfaceContainerHighest,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${AppFormatter.formatRupiah(spent)} / '
                              '${AppFormatter.formatRupiah(budget.limitAmount)}',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isOverBudget
                                  ? 'Melebihi anggaran sebesar '
                                        '${AppFormatter.formatRupiah(-remaining)}'
                                  : 'Sisa anggaran: '
                                        '${AppFormatter.formatRupiah(remaining)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isOverBudget
                                    ? colors.error
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Transaksi Terbaru',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${data.allTransactions.length} transaksi',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (data.recentTransactions.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(Icons.receipt_long_outlined, size: 42),
                          SizedBox(height: 10),
                          Text('Belum ada transaksi'),
                          SizedBox(height: 4),
                          Text(
                            'Transaksi yang kamu tambahkan akan muncul di sini.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...data.recentTransactions.map((transaction) {
                    final isIncome = transaction.type == AppConstants.income;
                    final category = _category(transaction.categoryId);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(_categoryIcon(category.icon)),
                        ),
                        title: Text(category.name),
                        subtitle: Text(
                          transaction.note.isEmpty
                              ? AppFormatter.formatDate(transaction.date)
                              : '${transaction.note} • '
                                    '${AppFormatter.formatDate(transaction.date)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Text(
                          '${isIncome ? '+' : '-'}'
                          '${AppFormatter.formatRupiah(transaction.amountBase)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isIncome ? Colors.green : colors.error,
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DashboardData {
  final List<TransactionModel> allTransactions;
  final List<TransactionModel> monthlyTransactions;
  final List<TransactionModel> recentTransactions;
  final List<Budget> budgets;
  final String currentMonth;

  const _DashboardData({
    required this.allTransactions,
    required this.monthlyTransactions,
    required this.recentTransactions,
    required this.budgets,
    required this.currentMonth,
  });
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(title),
            const SizedBox(height: 6),
            Text(
              amount,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
