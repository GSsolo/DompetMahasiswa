import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/transaction_model.dart';
import '../repositories/budget_repository.dart';
import '../repositories/transaction_repository.dart';
import '../utils/app_constants.dart';
import '../utils/finance_calculator.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  bool get isEditing => transaction != null;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  final TransactionRepository _transactionRepository = TransactionRepository();

  final BudgetRepository _budgetRepository = BudgetRepository();

  late String _selectedType;
  late DateTime _selectedDate;
  late Future<List<Category>> _categoriesFuture;

  int? _selectedCategoryId;
  bool _isSaving = false;

  bool get _isIncome => _selectedType == AppConstants.income;

  @override
  void initState() {
    super.initState();

    final existingTransaction = widget.transaction;

    _selectedType = existingTransaction?.type ?? AppConstants.expense;

    _selectedDate = existingTransaction != null
        ? DateTime.parse(existingTransaction.date)
        : DateTime.now();

    if (existingTransaction != null) {
      _amountController.text = existingTransaction.amount.toStringAsFixed(
        existingTransaction.amount % 1 == 0 ? 0 : 2,
      );

      _noteController.text = existingTransaction.note;
      _selectedCategoryId = existingTransaction.categoryId;
    }

    _categoriesFuture = _loadCategories();
  }

  Future<List<Category>> _loadCategories() {
    return _budgetRepository.getCategories(type: _selectedType);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _changeType(String type) {
    if (_selectedType == type) return;

    setState(() {
      _selectedType = type;
      _selectedCategoryId = null;
      _categoriesFuture = _loadCategories();
    });
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal transaksi',
    );

    if (selectedDate != null && mounted) {
      setState(() {
        _selectedDate = selectedDate;
      });
    }
  }

  Future<void> _saveTransaction() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      _showMessage('Silakan pilih kategori transaksi.');
      return;
    }

    final amount = double.tryParse(_amountController.text.trim());

    if (amount == null || !amount.isFinite || amount <= 0) {
      _showMessage('Nominal transaksi tidak valid.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final amountBase = FinanceCalculator.toBaseAmount(
        amount: amount,
        currency: 'IDR',
      );

      final transaction = TransactionModel(
        id: widget.transaction?.id,
        type: _selectedType,
        amount: amount,
        currency: 'IDR',
        amountBase: amountBase,
        categoryId: _selectedCategoryId!,
        note: _noteController.text.trim(),
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
      );

      if (widget.isEditing) {
        await _transactionRepository.updateTransaction(transaction);
      } else {
        await _transactionRepository.insertTransaction(transaction);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      _showMessage('Gagal menyimpan transaksi: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Transaksi' : 'Tambah Transaksi',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Jenis Transaksi',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _buildTypeButton(
                    label: 'Pemasukan',
                    icon: Icons.arrow_downward,
                    selected: _isIncome,
                    color: Colors.green,
                    onTap: () => _changeType(AppConstants.income),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTypeButton(
                    label: 'Pengeluaran',
                    icon: Icons.arrow_upward,
                    selected: !_isIncome,
                    color: colors.error,
                    onTap: () => _changeType(AppConstants.expense),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              'Nominal Transaksi',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                prefixText: 'Rp ',
                hintText: 'Contoh: 50000',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                filled: true,
                fillColor: colors.surface,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nominal wajib diisi.';
                }

                final amount = double.tryParse(value.trim());

                if (amount == null || !amount.isFinite || amount <= 0) {
                  return 'Masukkan nominal yang valid.';
                }

                return null;
              },
            ),

            const SizedBox(height: 8),

            Text(
              'Mata uang utama: IDR',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Kategori',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            FutureBuilder<List<Category>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return _buildCategoryError();
                }

                final categories = snapshot.data ?? <Category>[];

                if (categories.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Belum ada kategori untuk jenis transaksi ini.',
                      ),
                    ),
                  );
                }

                final selectedCategoryExists = categories.any(
                  (category) => category.id == _selectedCategoryId,
                );

                return DropdownButtonFormField<int>(
                  initialValue: selectedCategoryExists
                      ? _selectedCategoryId
                      : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    hintText: 'Pilih kategori',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  items: categories.map((category) {
                    return DropdownMenuItem<int>(
                      value: category.id,
                      child: Row(
                        children: [
                          Icon(_categoryIcon(category.icon), size: 20),
                          const SizedBox(width: 12),
                          Expanded(child: Text(category.name)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategoryId = value;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 24),

            Text(
              'Tanggal Transaksi',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: colors.outlineVariant),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        DateFormat('dd/MM/yyyy').format(_selectedDate),
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Catatan (Opsional)',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: _noteController,
              maxLines: 3,
              maxLength: 200,
              decoration: InputDecoration(
                hintText: 'Contoh: Makan siang di kampus',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _saveTransaction,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _isSaving
                      ? 'Menyimpan...'
                      : widget.isEditing
                      ? 'Simpan Perubahan'
                      : 'Simpan Transaksi',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeButton({
    required String label,
    required IconData icon,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: _isSaving ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.12)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? color
                : Theme.of(context).colorScheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: selected
                      ? color
                      : Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryError() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.error_outline),
            const SizedBox(height: 8),
            const Text('Gagal memuat kategori.'),
            TextButton(
              onPressed: () {
                setState(() {
                  _categoriesFuture = _loadCategories();
                });
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
