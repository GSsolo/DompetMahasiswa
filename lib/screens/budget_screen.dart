import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/budget.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../repositories/budget_repository.dart';
import '../repositories/transaction_repository.dart';
import '../utils/finance_calculator.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final BudgetRepository _budgetRepository = BudgetRepository();
  final TransactionRepository _transactionRepository = TransactionRepository();

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  late Future<_BudgetData> _budgetFuture;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _budgetFuture = _loadBudgetData();
  }

  String get _monthKey => DateFormat('yyyy-MM').format(_selectedMonth);

  Future<_BudgetData> _loadBudgetData() async {
    final results = await Future.wait<Object>([
      _budgetRepository.getBudgetsByMonth(_monthKey),
      _budgetRepository.getCategories(type: 'expense'),
      _transactionRepository.getTransactionsByMonth(_monthKey),
    ]);

    return _BudgetData(
      budgets: results[0] as List<Budget>,
      categories: results[1] as List<Category>,
      transactions: results[2] as List<TransactionModel>,
    );
  }

  Future<void> _refresh() async {
    final future = _loadBudgetData();

    setState(() {
      _budgetFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );

      _budgetFuture = _loadBudgetData();
    });
  }

  Future<void> _showBudgetForm({
    required List<Category> categories,
    required List<Budget> budgets,
    Budget? existingBudget,
  }) async {
    final availableCategories = categories.where((category) {
      if (category.id == null) return false;

      if (existingBudget?.categoryId == category.id) {
        return true;
      }

      return !budgets.any((budget) => budget.categoryId == category.id);
    }).toList();

    if (availableCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua kategori pengeluaran sudah memiliki anggaran.'),
        ),
      );
      return;
    }

    final result = await showDialog<Budget>(
      context: context,
      builder: (_) => _BudgetFormDialog(
        categories: availableCategories,
        month: _monthKey,
        existingBudget: existingBudget,
      ),
    );

    if (!mounted || result == null) return;

    try {
      await _budgetRepository.upsertBudget(result);

      if (!mounted) return;

      await _refresh();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existingBudget == null
                ? 'Anggaran berhasil ditambahkan.'
                : 'Anggaran berhasil diperbarui.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan anggaran: $error')),
      );
    }
  }

  Future<void> _deleteBudget(Budget budget, String categoryName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Anggaran?'),
          content: Text(
            'Anggaran kategori $categoryName untuk '
            '${DateFormat('MMMM yyyy', 'id_ID').format(_selectedMonth)} '
            'akan dihapus.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true || budget.id == null) {
      return;
    }

    try {
      await _budgetRepository.deleteBudget(budget.id!);

      if (!mounted) return;

      await _refresh();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anggaran berhasil dihapus.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus anggaran: $error')),
      );
    }
  }

  Widget _buildMonthSelector(ThemeData theme) {
    final now = DateTime.now();

    final isCurrentMonth =
        _selectedMonth.year == now.year && _selectedMonth.month == now.month;

    return Row(
      children: [
        IconButton(
          tooltip: 'Bulan sebelumnya',
          onPressed: () => _changeMonth(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            DateFormat('MMMM yyyy', 'id_ID').format(_selectedMonth),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Bulan berikutnya',
          onPressed: isCurrentMonth ? null : () => _changeMonth(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildSummary({
    required int totalBudget,
    required int totalExpense,
    required ThemeData theme,
  }) {
    final remaining = totalBudget - totalExpense;
    final isOverBudget = remaining < 0;
    final colors = theme.colorScheme;

    return Card(
      color: colors.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Total Anggaran',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 6),
            Text(
              _currencyFormat.format(totalBudget),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _SummaryItem(
                    label: 'Terpakai',
                    value: _currencyFormat.format(totalExpense),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryItem(
                    label: isOverBudget ? 'Kelebihan' : 'Sisa',
                    value: _currencyFormat.format(remaining.abs()),
                    valueColor: isOverBudget
                        ? const Color(0xFFFFCDD2)
                        : Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetCard({
    required Budget budget,
    required Category category,
    required int spent,
    required ThemeData theme,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    final colors = theme.colorScheme;

    final percentage = FinanceCalculator.budgetUsagePercentage(
      limitAmount: budget.limitAmount,
      totalExpense: spent,
    );

    final status = FinanceCalculator.budgetStatus(
      limitAmount: budget.limitAmount,
      totalExpense: spent,
    );

    final remaining = budget.limitAmount - spent;
    final isOverBudget = remaining < 0;

    final statusColor = switch (status) {
      'aman' => Colors.green,
      'waspada' => Colors.orange,
      'melebihi' => colors.error,
      _ => colors.primary,
    };

    final statusLabel = switch (status) {
      'aman' => 'Aman',
      'waspada' => 'Waspada',
      'melebihi' => 'Melebihi',
      _ => status,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    _categoryIcon(category.icon),
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    category.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Pilihan anggaran',
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Edit'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete_outline),
                        title: Text('Hapus'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _currencyFormat.format(spent),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${(percentage * 100).round()}%',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: percentage,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: statusColor,
              backgroundColor: colors.surfaceContainerHighest,
            ),
            const SizedBox(height: 8),
            Text(
              'Batas: ${_currencyFormat.format(budget.limitAmount)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isOverBudget
                  ? 'Melebihi anggaran sebesar '
                        '${_currencyFormat.format(remaining.abs())}'
                  : 'Sisa anggaran: '
                        '${_currencyFormat.format(remaining)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isOverBudget ? colors.error : colors.onSurfaceVariant,
                fontWeight: isOverBudget ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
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
      default:
        return Icons.category_outlined;
    }
  }

  Widget _buildContent(_BudgetData data, ThemeData theme) {
    final expenseByCategory = FinanceCalculator.expenseByCategory(
      data.transactions,
    );

    final totalBudget = data.budgets.fold<int>(
      0,
      (total, budget) => total + budget.limitAmount,
    );

    final totalExpense = data.budgets.fold<int>(
      0,
      (total, budget) => total + (expenseByCategory[budget.categoryId] ?? 0),
    );

    final categoriesById = {
      for (final category in data.categories)
        if (category.id != null) category.id!: category,
    };

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          _buildMonthSelector(theme),
          const SizedBox(height: 12),
          _buildSummary(
            totalBudget: totalBudget,
            totalExpense: totalExpense,
            theme: theme,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Anggaran per Kategori',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${data.budgets.length} kategori',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (data.budgets.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.savings_outlined, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada anggaran',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tambahkan batas pengeluaran untuk '
                      'mulai mengatur keuanganmu.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            )
          else
            ...data.budgets.map((budget) {
              final category =
                  categoriesById[budget.categoryId] ??
                  Category(
                    id: budget.categoryId,
                    name: 'Kategori tidak ditemukan',
                    icon: 'category',
                    type: 'expense',
                  );

              return _buildBudgetCard(
                budget: budget,
                category: category,
                spent: expenseByCategory[budget.categoryId] ?? 0,
                theme: theme,
                onEdit: () => _showBudgetForm(
                  categories: data.categories,
                  budgets: data.budgets,
                  existingBudget: budget,
                ),
                onDelete: () => _deleteBudget(budget, category.name),
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Anggaran',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FutureBuilder<_BudgetData>(
        future: _budgetFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const SizedBox.shrink();
          }

          return FloatingActionButton.extended(
            onPressed: () => _showBudgetForm(
              categories: snapshot.data!.categories,
              budgets: snapshot.data!.budgets,
            ),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Anggaran'),
          );
        },
      ),
      body: FutureBuilder<_BudgetData>(
        future: _budgetFuture,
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
                    const Text('Gagal memuat data anggaran.'),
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

          return _buildContent(snapshot.data!, theme);
        },
      ),
    );
  }
}

class _BudgetData {
  final List<Budget> budgets;
  final List<Category> categories;
  final List<TransactionModel> transactions;

  const _BudgetData({
    required this.budgets,
    required this.categories,
    required this.transactions,
  });
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _SummaryItem({
    required this.label,
    required this.value,
    this.valueColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(color: valueColor, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _BudgetFormDialog extends StatefulWidget {
  final List<Category> categories;
  final String month;
  final Budget? existingBudget;

  const _BudgetFormDialog({
    required this.categories,
    required this.month,
    this.existingBudget,
  });

  @override
  State<_BudgetFormDialog> createState() => _BudgetFormDialogState();
}

class _BudgetFormDialogState extends State<_BudgetFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _amountController;
  late int _selectedCategoryId;

  @override
  void initState() {
    super.initState();

    _amountController = TextEditingController(
      text: widget.existingBudget?.limitAmount.toString() ?? '',
    );

    _selectedCategoryId =
        widget.existingBudget?.categoryId ?? widget.categories.first.id!;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final amount = int.parse(_amountController.text.replaceAll('.', '').trim());

    Navigator.pop(
      context,
      Budget(
        id: widget.existingBudget?.id,
        categoryId: _selectedCategoryId,
        month: widget.month,
        limitAmount: amount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existingBudget == null ? 'Tambah Anggaran' : 'Edit Anggaran',
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _selectedCategoryId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Kategori Pengeluaran',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: widget.categories.map((category) {
                  return DropdownMenuItem<int>(
                    value: category.id!,
                    child: Text(category.name),
                  );
                }).toList(),
                onChanged: widget.existingBudget != null
                    ? null
                    : (value) {
                        if (value == null) return;

                        setState(() {
                          _selectedCategoryId = value;
                        });
                      },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Batas Anggaran',
                  prefixText: 'Rp ',
                  prefixIcon: Icon(Icons.account_balance_wallet),
                  border: OutlineInputBorder(),
                  hintText: 'Contoh: 500000',
                ),
                validator: (value) {
                  final amount = int.tryParse(
                    (value ?? '').replaceAll('.', '').trim(),
                  );

                  if (amount == null || amount <= 0) {
                    return 'Masukkan nominal lebih dari 0';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
