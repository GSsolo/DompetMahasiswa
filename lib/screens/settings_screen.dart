import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../database/app_prefs.dart';

class SettingsScreen extends StatelessWidget {
  final ValueListenable<bool> isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pengaturan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Profil',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: Text(AppPrefs.userName),
              subtitle: const Text('Pengguna DompetMahasiswa'),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Preferensi',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: isDarkMode,
                  builder: (context, darkMode, _) {
                    return SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Mode Gelap'),
                      subtitle: Text(
                        darkMode ? 'Tema gelap aktif' : 'Tema terang aktif',
                      ),
                      value: darkMode,
                      onChanged: onThemeChanged,
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.currency_exchange),
                  title: const Text('Mata Uang Utama'),
                  subtitle: Text(AppPrefs.baseCurrency),
                  trailing: const Icon(Icons.lock_outline),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Tentang',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang DompetMahasiswa'),
              subtitle: const Text('Informasi aplikasi'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'DompetMahasiswa',
                  applicationVersion: '1.0.0',
                  applicationLegalese:
                      'Aplikasi pencatatan keuangan mahasiswa.',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
