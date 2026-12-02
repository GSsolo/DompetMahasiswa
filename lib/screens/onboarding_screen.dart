import 'package:flutter/material.dart';

import '../database/app_prefs.dart';

class OnboardingScreen extends StatefulWidget {
  final Future<void> Function() onCompleted;

  const OnboardingScreen({super.key, required this.onCompleted});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _startApp() async {
    if (_isLoading) return;

    final name = _nameController.text.trim();

    if (name.isEmpty) {
      _showMessage('Masukkan nama terlebih dahulu.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await AppPrefs.setUserName(name);
      await AppPrefs.setBaseCurrency('IDR');
      await widget.onCompleted();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Gagal menyimpan data. Silakan coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 90,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 28),
                Text(
                  'Selamat datang di\nDompetMahasiswa!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  'Kelola pemasukan dan pengeluaranmu '
                  'dengan lebih mudah.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),

                Card(
                  child: ListTile(
                    leading: const Icon(Icons.currency_exchange),
                    title: const Text('Mata Uang Utama'),
                    subtitle: const Text('IDR — Rupiah Indonesia'),
                    trailing: const Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 20),
                const SizedBox(height: 40),
                TextField(
                  controller: _nameController,
                  enabled: !_isLoading,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama kamu',
                    hintText: 'Masukkan nama',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _isLoading ? null : _startApp,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Mulai Sekarang'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
