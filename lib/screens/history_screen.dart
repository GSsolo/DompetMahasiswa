import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/budget_repository.dart';
import '../utils/app_constants.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TransactionRepository _repository = TransactionRepository();
  final BudgetRepository _budgetRepository = BudgetRepository();
  final TextEditingController _searchController = TextEditingController();

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  Future<List<TransactionModel>>? _transactionsFuture;
  Future<List<Category>>? _categoriesFuture;

  String _selectedType = 'all';
  String _keyword = '';
  int? _selectedCategoryId;
  DateTimeRange? _selectedDateRange;

  Map<int, String> _categoryNames = {};

  @override
  void initState() {
    super.initState();

    _categoriesFuture = _budgetRepository.getCategories();

    _categoriesFuture!.then((categories) {
      if (!mounted) return;

      setState(() {
        _categoryNames = {
          for (final category in categories)
            if (category.id != null) category.id!: category.name,
        };
      });
    });

    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _dateToDatabaseString(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  void _loadTransactions() {
    final future = _repository.searchTransactions(
      keyword: _keyword,
      type: _selectedType == 'all' ? null : _selectedType,
      categoryId: _selectedCategoryId,
      startDate: _selectedDateRange == null
          ? null
          : _dateToDatabaseString(_selectedDateRange!.start),
      endDate: _selectedDateRange == null
          ? null
          : _dateToDatabaseString(_selectedDateRange!.end),
    );

    setState(() {
      _transactionsFuture = future;
    });
  }

  Future<void> _refresh() async {
    final future = _repository.searchTransactions(
      keyword: _keyword,
      type: _selectedType == 'all' ? null : _selectedType,
      categoryId: _selectedCategoryId,
      startDate: _selectedDateRange == null
          ? null
          : _dateToDatabaseString(_selectedDateRange!.start),
      endDate: _selectedDateRange == null
          ? null
          : _dateToDatabaseString(_selectedDateRange!.end),
    );

    setState(() {
      _transactionsFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  Future<void> _pickDateRange() async {
    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: _selectedDateRange,
      helpText: 'Pilih Rentang Tanggal',
      cancelText: 'BATAL',
      confirmText: 'PILIH',
      saveText: 'PILIH',
    );

    if (!mounted || pickedRange == null) return;

    setState(() {
      _selectedDateRange = DateTimeRange(
        start: DateTime(
          pickedRange.start.year,
          pickedRange.start.month,
          pickedRange.start.day,
        ),
        end: DateTime(
          pickedRange.end.year,
          pickedRange.end.month,
          pickedRange.end.day,
        ),
      );
    });

    _loadTransactions();
  }

  void _clearDateFilter() {
    setState(() {
      _selectedDateRange = null;
    });

    _loadTransactions();
  }

  String _categoryName(int categoryId) {
    if (_categoryNames.containsKey(categoryId)) {
      return _categoryNames[categoryId]!;
    }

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

  final dateFormat = DateFormat('dd-MM-yyyy');
  String _formatDate(String value) {
    try {
      final date = DateTime.parse(value);
      return DateFormat('dd-MM-yyyy').format(date);
    } catch (_) {
      return value;
    }
  }

  String _dateGroupLabel(String value) {
    try {
      final date = DateTime.parse(value);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final transactionDay = DateTime(date.year, date.month, date.day);

      if (transactionDay == today) return 'Hari ini';

      if (transactionDay == today.subtract(const Duration(days: 1))) {
        return 'Kemarin';
      }

      return _formatDate(value);
    } catch (_) {
      return value;
    }
  }

  Map<String, List<TransactionModel>> _groupByDate(
    List<TransactionModel> transactions,
  ) {
    final groups = <String, List<TransactionModel>>{};

    for (final transaction in transactions) {
      groups.putIfAbsent(transaction.date, () => []).add(transaction);
    }

    return groups;
  }

  Widget _buildCategoryFilter() {
    return FutureBuilder<List<Category>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Gagal memuat kategori');
        }

        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }

        final categories = snapshot.data!;

        return DropdownButtonFormField<int>(
          initialValue: _selectedCategoryId ?? -1,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Kategori',
            prefixIcon: const Icon(Icons.category_outlined),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          items: [
            const DropdownMenuItem<int>(
              value: -1,
              child: Text('Semua kategori'),
            ),
            ...categories.map(
              (category) => DropdownMenuItem<int>(
                value: category.id ?? -1,
                child: Text(category.name),
              ),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _selectedCategoryId = value == -1 ? null : value;
            });

            _loadTransactions();
          },
        );
      },
    );
  }

  Widget _buildDateFilter() {
    final dateFormat = DateFormat('dd-MM-yyyy');

    final selectedRangeText = _selectedDateRange == null
        ? 'Semua tanggal'
        : '${dateFormat.format(_selectedDateRange!.start)}'
              ' - ${dateFormat.format(_selectedDateRange!.end)}';

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _pickDateRange,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(selectedRangeText, overflow: TextOverflow.ellipsis),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              alignment: Alignment.centerLeft,
            ),
          ),
        ),
        if (_selectedDateRange != null) ...[
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Hapus filter tanggal',
            onPressed: _clearDateFilter,
            icon: const Icon(Icons.close),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Transaksi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                _keyword = value.trim();
                _loadTransactions();
              },
              decoration: InputDecoration(
                hintText: 'Cari catatan atau kategori...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _keyword = '';
                          _loadTransactions();
                        },
                        icon: const Icon(Icons.close),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                filled: true,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip('Semua', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Pemasukan', AppConstants.income),
                const SizedBox(width: 8),
                _buildFilterChip('Pengeluaran', AppConstants.expense),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _buildCategoryFilter(),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: _buildDateFilter(),
          ),

          Expanded(
            child: FutureBuilder<List<TransactionModel>>(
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
                        const SizedBox(height: 8),
                        const Text('Gagal memuat riwayat transaksi.'),
                        TextButton(
                          onPressed: _loadTransactions,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final transactions = snapshot.data ?? [];

                if (transactions.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 100),
                        Icon(Icons.receipt_long_outlined, size: 56),
                        SizedBox(height: 12),
                        Center(child: Text('Tidak ada transaksi')),
                        SizedBox(height: 6),
                        Center(
                          child: Text(
                            'Coba ubah kata kunci atau filter pencarian.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                int totalIncome = 0;
                int totalExpense = 0;

                for (final transaction in transactions) {
                  if (transaction.type == AppConstants.income) {
                    totalIncome += transaction.amountBase;
                  } else {
                    totalExpense += transaction.amountBase;
                  }
                }

                final groupedTransactions = _groupByDate(transactions);

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${transactions.length} transaksi ditemukan',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _TotalItem(
                                      label: 'Pemasukan',
                                      amount: _currencyFormat.format(
                                        totalIncome,
                                      ),
                                      color: Colors.green,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _TotalItem(
                                      label: 'Pengeluaran',
                                      amount: _currencyFormat.format(
                                        totalExpense,
                                      ),
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      ...groupedTransactions.entries.map((entry) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 8,
                                bottom: 10,
                              ),
                              child: Text(
                                _dateGroupLabel(entry.key),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),

                            ...entry.value.map((transaction) {
                              final isIncome =
                                  transaction.type == AppConstants.income;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        colorScheme.primaryContainer,
                                    child: Icon(
                                      Icons.category_outlined,
                                      color: colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  title: Text(
                                    _categoryName(transaction.categoryId),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    transaction.note.isEmpty
                                        ? transaction.date
                                        : transaction.note,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: Text(
                                    '${isIncome ? '+' : '-'}'
                                    '${_currencyFormat.format(transaction.amountBase)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isIncome
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final selected = _selectedType == value;

    return Expanded(
      child: ChoiceChip(
        label: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) {
          setState(() {
            _selectedType = value;
          });

          _loadTransactions();
        },
      ),
    );
  }
}

class _TotalItem extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;

  const _TotalItem({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          amount,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
