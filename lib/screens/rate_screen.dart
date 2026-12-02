import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/rate.dart';
import '../utils/app_formatter.dart';

class RateScreen extends StatefulWidget {
  /// Data kurs yang diberikan setelah service berhasil mengambil data.
  final Rate? rate;

  /// Status loading dari proses pengambilan kurs.
  final bool isLoading;

  /// Pesan error dari service, jika ada.
  final String? errorMessage;

  /// Callback untuk meminta kurs terbaru.
  final ValueChanged<String>? onConvert;

  /// Callback untuk mencoba mengambil kurs kembali.
  final ValueChanged<String>? onRetry;

  /// Callback untuk menggunakan kurs dari cache.
  final ValueChanged<String>? onUseCache;

  const RateScreen({
    super.key,
    this.rate,
    this.isLoading = false,
    this.errorMessage,
    this.onConvert,
    this.onRetry,
    this.onUseCache,
  });

  @override
  State<RateScreen> createState() => _RateScreenState();
}

class _RateScreenState extends State<RateScreen> {
  final TextEditingController _amountController = TextEditingController(
    text: '1',
  );

  String _selectedCurrency = 'USD';

  static const List<Map<String, String>> _currencies = [
    {'code': 'USD', 'name': 'US Dollar'},
    {'code': 'EUR', 'name': 'Euro'},
    {'code': 'SGD', 'name': 'Singapore Dollar'},
    {'code': 'MYR', 'name': 'Malaysian Ringgit'},
    {'code': 'JPY', 'name': 'Japanese Yen'},
    {'code': 'GBP', 'name': 'British Pound'},
    {'code': 'AUD', 'name': 'Australian Dollar'},
    {'code': 'CNY', 'name': 'Chinese Yuan'},
  ];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double? get _amount {
    final normalized = _amountController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(normalized);

    if (value == null || !value.isFinite || value <= 0) {
      return null;
    }

    return value;
  }

  bool get _hasMatchingRate {
    final rate = widget.rate;

    return rate != null && rate.from == _selectedCurrency && rate.to == 'IDR';
  }

  int? get _convertedAmount {
    if (!_hasMatchingRate || _amount == null) return null;

    try {
      return widget.rate!.convertToBase(_amount!);
    } on ArgumentError {
      return null;
    } on StateError {
      return null;
    }
  }

  void _selectCurrency(String? currency) {
    if (currency == null) return;

    setState(() {
      _selectedCurrency = currency;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError =
        widget.errorMessage != null && widget.errorMessage!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Konversi Kurs',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildHeader(theme),
          const SizedBox(height: 24),
          _buildConverterCard(theme),
          const SizedBox(height: 20),
          if (widget.isLoading)
            _buildLoadingState(theme)
          else if (hasError)
            _buildErrorState(theme)
          else if (_hasMatchingRate)
            _buildSuccessState(theme)
          else
            _buildInitialState(theme),
          const SizedBox(height: 24),
          _buildInformation(theme),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Konversi Mata Uang',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Hitung nilai mata uang asing ke Rupiah '
          'menggunakan kurs referensi harian terbaru.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildConverterCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mata Uang Asal',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _selectedCurrency,
              isExpanded: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.currency_exchange),
                border: OutlineInputBorder(),
              ),
              items: _currencies.map((currency) {
                return DropdownMenuItem<String>(
                  value: currency['code'],
                  child: Text(
                    '${currency['code']} - ${currency['name']}',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: _selectCurrency,
            ),
            const SizedBox(height: 20),
            Text(
              'Nominal',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.payments_outlined),
                suffixText: _selectedCurrency,
                hintText: 'Masukkan nominal',
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Mata uang tujuan',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    'IDR - Rupiah',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: widget.isLoading || _amount == null
                    ? null
                    : () => widget.onConvert?.call(_selectedCurrency),
                icon: const Icon(Icons.currency_exchange),
                label: const Text('Konversi Sekarang'),
              ),
            ),
            if (widget.onConvert == null) ...[
              const SizedBox(height: 8),
              Text(
                'Menunggu integrasi ExchangeRateService.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInitialState(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            Icon(
              Icons.currency_exchange,
              size: 42,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Siap Mengonversi',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Pilih mata uang dan masukkan nominal, '
              'kemudian tekan tombol konversi.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Mengambil data kurs...',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Mohon tunggu sebentar.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 42, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(
              'Gagal Mengambil Kurs',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.errorMessage!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (widget.onRetry != null)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: widget.isLoading
                      ? null
                      : () => widget.onRetry?.call(_selectedCurrency),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ),
            if (widget.onUseCache != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: widget.isLoading
                      ? null
                      : () => widget.onUseCache?.call(_selectedCurrency),
                  icon: const Icon(Icons.history),
                  label: const Text('Gunakan Kurs Tersimpan'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessState(ThemeData theme) {
    final rate = widget.rate!;
    final convertedAmount = _convertedAmount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Hasil Konversi',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Nilai Rupiah',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              convertedAmount == null
                  ? 'Nominal tidak valid atau terlalu kecil'
                  : AppFormatter.formatRupiah(convertedAmount),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 28),
            _buildRateDetail(
              theme,
              'Kurs',
              '1 ${rate.from} = ${AppFormatter.formatCurrency(rate.rate, currency: rate.to)}',
            ),
            const SizedBox(height: 12),
            _buildRateDetail(
              theme,
              'Tanggal referensi',
              AppFormatter.isValidDate(rate.date)
                  ? AppFormatter.formatDate(rate.date)
                  : rate.date,
            ),
            const SizedBox(height: 12),
            _buildRateDetail(
              theme,
              'Pasangan mata uang',
              '${rate.from} → ${rate.to}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRateDetail(ThemeData theme, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInformation(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Kurs yang ditampilkan merupakan kurs referensi harian '
              'terbaru, bukan nilai transaksi real-time. '
              'Nilai akhir dibulatkan ke Rupiah.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
