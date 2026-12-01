import 'package:flutter/material.dart';

import 'database/app_prefs.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isOnboarded = AppPrefs.isOnboarded;
    _isDarkMode = AppPrefs.isDarkMode;
  }

  Future<void> _completeOnboarding() async {
    await AppPrefs.setOnboarded(true);
    if (!mounted) return;

    setState(() {
      _isOnboarded = true;
    });
  }

  Future<void> _setDarkMode(bool value) async {
    await AppPrefs.setDarkMode(value);
    if (!mounted) return;
      setState(() {
        _isDarkMode = value;
      });
}

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DompetMahasiswa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: _isOnboarded
          ? HomeScreen(
            isDarkMode: _isDarkMode,
            onThemeChanged: _setDarkMode,
            )
          : OnboardingScreen(onCompleted: _completeOnboarding),
    );
  }
}