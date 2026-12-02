import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/db_helper.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../repositories/budget_repository.dart';
import '../repositories/transaction_repository.dart';
import '../utils/app_constants.dart';
import 'add_transaction_screen.dart';

class HistoryScreen extends StatefulWidget {
  final DBHelper? dbHelper;

  const HistoryScreen({super.key, this.dbHelper});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final TransactionRepository _repository;
  late final BudgetRepository _budgetRepository;
  late final Future<List<Category>> _categoriesFuture;

  final TextEditingController _searchController = TextEditingController();

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  Future<List<TransactionModel>>? _transactionsFuture;
  Timer? _searchDebounce;

  String _selectedType = 'all';
  String _keyword = '';
  int? _selectedCategoryId;
  DateTimeRange? _selectedDateRange;

  Map<int, Category> _categoriesById = {};

  @override
  void initState() {
    super.initState();

    _repository = TransactionRepository(dbHelper: widget.dbHelper);
    _budgetRepository = BudgetRepository(dbHelper: widget.dbHelper);

    _categoriesFuture = _loadCategories();
    _transactionsFuture = _searchTransactions();
  }

  Future<List<Category>> _loadCategories() async {
    final categories = await _budgetRepository.getCategories();

    _categoriesById = {
      for (final category in categories)
        if (category.id != null) category.id!: category,
    };

    return categories;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  String _dateToDatabaseString(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Future<List<TransactionModel>> _searchTransactions() {
    return _repository.searchTransactions(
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
  }

  void _applyFilters() {
    setState(() {
      _transactionsFuture = _searchTransactions();
    });
  }

  // Debounce agar pencarian tidak menjalankan query
  // SQLite setiap kali pengguna mengetik karakter.
  void _scheduleSearch(String value) {
    _keyword = value.trim();

    _searchDebounce?.cancel();

    setState(() {});

    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _applyFilters();
    });
  }

  Future<void> _refresh() async {
    _searchDebounce?.cancel();

    final future = _searchTransactions();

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

    _searchDebounce?.cancel();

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

      _transactionsFuture = _searchTransactions();
    });
  }

  void _clearDateFilter() {
    _searchDebounce?.cancel();

    setState(() {
      _selectedDateRange = null;
      _transactionsFuture = _searchTransactions();
    });
  }

  String _categoryName(int categoryId, String transactionType) {
    final category =
        _categoriesById[categoryId] ??
        Category.defaultCategories.firstWhere(
          (item) => item.id == categoryId,
          orElse: () => Category(
            id: categoryId,
            name: 'Lainnya',
            icon: 'category',
            type: transactionType,
          ),
        );

    if (category.name == 'Lainnya') {
      return transactionType == AppConstants.income
          ? 'Lainnya (Pemasukan)'
          : 'Lainnya (Pengeluaran)';
    }

    return category.name;
  }

  String _formatDate(String value) {
    try {
      return DateFormat('dd-MM-yyyy').format(DateTime.parse(value));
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

      if (transactionDay == today) {
        return 'Hari ini';
      }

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

        final categories = snapshot.data!
            .where(
              (category) =>
                  _selectedType == 'all' || category.type == _selectedType,
            )
            .toList();

        final validIds = categories.map((category) => category.id).toSet();

        final selectedId = validIds.contains(_selectedCategoryId)
            ? _selectedCategoryId
            : null;

        return DropdownButtonFormField<int>(
          key: ValueKey('category-$_selectedType-${selectedId ?? 'all'}'),
          initialValue: selectedId ?? -1,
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
                value: category.id!,
                child: Text(
                  category.name == 'Lainnya'
                      ? (category.type == AppConstants.income
                            ? 'Lainnya (Pemasukan)'
                            : 'Lainnya (Pengeluaran)')
                      : category.name,
                ),
              ),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _selectedCategoryId = value == -1 ? null : value;

              _transactionsFuture = _searchTransactions();
            });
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

  Widget _buildSummary(List<TransactionModel> transactions, ThemeData theme) {
    var totalIncome = 0;
    var totalExpense = 0;

    for (final transaction in transactions) {
      if (transaction.type == AppConstants.income) {
        totalIncome += transaction.amountBase;
      } else {
        totalExpense += transaction.amountBase;
      }
    }

    return Card(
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
                    amount: _currencyFormat.format(totalIncome),
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TotalItem(
                    label: 'Pengeluaran',
                    amount: _currencyFormat.format(totalExpense),
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editTransaction(TransactionModel transaction) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(transaction: transaction),
      ),
    );

    if (!mounted || result != true) return;

    await _refresh();
  }

  Widget _buildTransactionTile(
    TransactionModel transaction,
    ColorScheme colorScheme,
  ) {
    final isIncome = transaction.type == AppConstants.income;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => _editTransaction(transaction),
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          child: Icon(
            Icons.category_outlined,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          _categoryName(transaction.categoryId, transaction.type),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          transaction.note.isEmpty ? transaction.date : transaction.note,
          maxLines: 2,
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
  }

  Widget _buildResults(AsyncSnapshot<List<TransactionModel>> snapshot) {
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
              onPressed: _applyFilters,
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

    final groups = _groupByDate(transactions);

    final rows = <_HistoryRow>[];

    for (final entry in groups.entries) {
      rows.add(_HistoryRow.header(entry.key));

      for (final transaction in entry.value) {
        rows.add(_HistoryRow.transaction(transaction));
      }
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: rows.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildSummary(transactions, theme);
          }

          if (index == 1) {
            return const SizedBox(height: 8);
          }

          final row = rows[index - 2];

          if (row.isHeader) {
            return Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 10),
              child: Text(
                _dateGroupLabel(row.date),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            );
          }

          return _buildTransactionTile(row.transaction!, colorScheme);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              onChanged: _scheduleSearch,
              decoration: InputDecoration(
                hintText: 'Cari catatan atau kategori...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _keyword = '';
                          _searchDebounce?.cancel();
                          _applyFilters();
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
                return _buildResults(snapshot);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return Expanded(
      child: ChoiceChip(
        label: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        selected: _selectedType == value,
        showCheckmark: false,
        onSelected: (_) {
          setState(() {
            _selectedType = value;

            final selectedCategory = _selectedCategoryId == null
                ? null
                : _categoriesById[_selectedCategoryId!];

            if (selectedCategory != null &&
                value != 'all' &&
                selectedCategory.type != value) {
              _selectedCategoryId = null;
            }

            _transactionsFuture = _searchTransactions();
          });
        },
      ),
    );
  }
}

class _HistoryRow {
  final bool isHeader;
  final String date;
  final TransactionModel? transaction;

  const _HistoryRow._({
    required this.isHeader,
    required this.date,
    this.transaction,
  });

  factory _HistoryRow.header(String date) {
    return _HistoryRow._(isHeader: true, date: date);
  }

  factory _HistoryRow.transaction(TransactionModel transaction) {
    return _HistoryRow._(
      isHeader: false,
      date: transaction.date,
      transaction: transaction,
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
