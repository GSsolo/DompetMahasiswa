
import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  // Private constructor agar class tidak dibuat menjadi objek.
  AppPrefs._();

  static SharedPreferences? _prefs;

  // Inisialisasi SharedPreferences.
  // Harus dipanggil sebelum getter atau setter digunakan.
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Memastikan SharedPreferences sudah diinisialisasi.
  static SharedPreferences get _instance {
    if (_prefs == null) {
      throw StateError(
        'AppPrefs belum diinisialisasi. Panggil AppPrefs.init() terlebih dahulu.',
      );
    }

    return _prefs!;
  }

  // KEY 1: Penanda onboarding selesai.
  static bool get isOnboarded {
    return _instance.getBool('onboarded') ?? false;
  }

  static Future<void> setOnboarded(bool value) async {
    await _instance.setBool('onboarded', value);
  }

  // KEY 2: Nama pengguna.
  static String get userName {
    return _instance.getString('user_name') ?? '';
  }

  static Future<void> setUserName(String value) async {
    await _instance.setString('user_name', value);
  }

  // KEY 3: Mata uang utama aplikasi.
  // Versi MVP hanya menggunakan IDR.
  static String get baseCurrency {
    return _instance.getString('base_currency') ?? 'IDR';
  }

  static Future<void> setBaseCurrency(String value) async {
    if (value != 'IDR') {
      throw ArgumentError(
        'Mata uang utama aplikasi dikunci ke IDR pada versi MVP.',
      );
    }

    await _instance.setString('base_currency', value);
  }

  // KEY 4: Preferensi tema gelap.
  static bool get isDarkMode {
    return _instance.getBool('dark_mode') ?? false;
  }

  static Future<void> setDarkMode(bool value) async {
    await _instance.setBool('dark_mode', value);
  }

  // KEY 5: Pasangan mata uang terakhir.
  // Contoh: USD-IDR.
  static String get lastPair {
    return _instance.getString('last_pair') ?? '';
  }

  static Future<void> setLastPair(String value) async {
    await _instance.setString('last_pair', value);
  }

  // KEY 6: Cache JSON kurs terakhir.
  static String get lastRateJson {
    return _instance.getString('last_rate_json') ?? '';
  }

  static Future<void> setLastRateJson(String value) async {
    await _instance.setString('last_rate_json', value);
  }

  // KEY 7: Kode pemulihan Cloud Backup.
  static String get backupCode {
    return _instance.getString('backup_code') ?? '';
  }

  static Future<void> setBackupCode(String value) async {
    await _instance.setString('backup_code', value);
  }
}
