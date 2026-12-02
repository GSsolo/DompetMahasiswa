import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'database/app_prefs.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);
  await AppPrefs.init();

  runApp(const DompetMahasiswaApp());
}

class DompetMahasiswaApp extends StatefulWidget {
  const DompetMahasiswaApp({super.key});

  @override
  State<DompetMahasiswaApp> createState() => _DompetMahasiswaAppState();
}

class _DompetMahasiswaAppState extends State<DompetMahasiswaApp> {
  late bool _isOnboarded;
  late final ValueNotifier<bool> _isDarkMode;

  @override
  void initState() {
    super.initState();

    _isOnboarded = AppPrefs.isOnboarded && AppPrefs.userName.trim().isNotEmpty;
    _isDarkMode = ValueNotifier<bool>(AppPrefs.isDarkMode);
  }

  @override
  void dispose() {
    _isDarkMode.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final userName = AppPrefs.userName.trim();

    if (userName.isEmpty) {
      throw StateError('Nama pengguna belum tersimpan.');
    }

    await AppPrefs.setOnboarded(true);

    if (!mounted) return;

    setState(() {
      _isOnboarded = true;
    });
  }

  Future<void> _setDarkMode(bool value) async {
    final previousValue = _isDarkMode.value;

    // Perbarui UI lebih dahulu agar perubahan tema terasa langsung.
    _isDarkMode.value = value;

    try {
      await AppPrefs.setDarkMode(value);
    } catch (error) {
      // Kembalikan state jika penyimpanan gagal.
      _isDarkMode.value = previousValue;
      debugPrint('Gagal menyimpan preferensi tema: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isDarkMode,
      builder: (context, isDarkMode, _) {
        return MaterialApp(
          title: 'DompetMahasiswa',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: _isOnboarded
              ? HomeScreen(
                  isDarkMode: _isDarkMode,
                  onThemeChanged: _setDarkMode,
                )
              : OnboardingScreen(onCompleted: _completeOnboarding),
        );
      },
    );
  }
}
