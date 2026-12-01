
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/app_prefs.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import '../utils/app_constants.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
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
  final TransactionRepository _repository = TransactionRepository();

  late Future<List<TransactionModel>> _transactionsFuture;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _transactionsFuture = _repository.getAllTransactions();
  }

  Future<void> _refresh() async {
    final future = _repository.getAllTransactions();
    setState(() => _transactionsFuture = future);
    await future;
  }

  String _categoryName(int categoryId) {
    final category = Category.defaultCategories.firstWhere(
      (item) => item.id == categoryId,
      orElse: () => Category(
        id: categoryId,
        name: 'Lainnya',
        icon: 'category',
        type: AppConstants.expense,
      ),
    );

    return category.name;
  }

  IconData _categoryIcon(int categoryId) {
    final category = Category.defaultCategories.firstWhere(
      (item) => item.id == categoryId,
      orElse: () => Category.defaultCategories[7],
    );

    switch (category.icon) {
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
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DompetMahasiswa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              widget.onThemeChanged(!widget.isDarkMode);
            },
            icon: const Icon(Icons.brightness_6_outlined),
            tooltip: 'Ganti tema',
          ),
        ],
      ),

      // Navigasi utama aplikasi.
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
          ],
        ),
      ),

      body: FutureBuilder<List<TransactionModel>>(
        future: _transactionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat transaksi.'),
                  TextButton(
                    onPressed: _refresh,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final transactions = snapshot.data ?? [];

          int totalIncome = 0;
          int totalExpense = 0;

          for (final transaction in transactions) {
            if (transaction.type == AppConstants.income) {
              totalIncome += transaction.amountBase;
            } else {
              totalExpense += transaction.amountBase;
            }
          }

          final balance = totalIncome - totalExpense;
          final recentTransactions = transactions.take(5).toList();

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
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

                // Kartu saldo.
                Card(
                  color: colorScheme.primary,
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
                          _currencyFormat.format(balance),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Mata uang utama: IDR',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Ringkasan pemasukan dan pengeluaran.
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pemasukan',
                        amount: _currencyFormat.format(totalIncome),
                        icon: Icons.arrow_downward,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pengeluaran',
                        amount: _currencyFormat.format(totalExpense),
                        icon: Icons.arrow_upward,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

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
                      '${transactions.length} transaksi',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (recentTransactions.isEmpty)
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
                  ...recentTransactions.map((transaction) {
                    final isIncome =
                        transaction.type == AppConstants.income;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(
                            _categoryIcon(transaction.categoryId),
                          ),
                        ),
                        title: Text(
                          _categoryName(transaction.categoryId),
                        ),
                        subtitle: Text(
                          transaction.note.isEmpty
                              ? transaction.date
                              : '${transaction.note} • ${transaction.date}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Text(
                          '${isIncome ? '+' : '-'}'
                          '${_currencyFormat.format(transaction.amountBase)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isIncome ? Colors.green : Colors.red,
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
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
