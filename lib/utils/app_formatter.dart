import 'package:intl/intl.dart';

import 'app_constants.dart';

class AppFormatter {
  AppFormatter._();

  // Nama bulan dalam Bahasa Indonesia.
  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  // Memeriksa tanggal yyyy-MM-dd dan validitas kalender.
  static bool isValidDate(String date) {
    try {
      DateFormat(AppConstants.dateFormat).parseStrict(date);
      return true;
    } on FormatException {
      return false;
    }
  }

  // Memeriksa format dan validitas bulan yyyy-MM.
  static bool isValidMonth(String month) {
    final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(month);

    if (match == null) return false;

    final monthNumber = int.parse(match.group(2)!);

    return monthNumber >= 1 && monthNumber <= 12;
  }

  // Format nominal menjadi Rupiah.
  // Contoh: 1500000 menjadi Rp1.500.000.
  static String formatRupiah(num amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    return formatter.format(amount);
  }

  // Format angka sesuai mata uang transaksi.
  static String formatCurrency(num amount, {String currency = 'IDR'}) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      name: currency,
      decimalDigits: currency.toUpperCase() == 'IDR' ? 0 : 2,
    );

    return formatter.format(amount);
  }

  // Format tanggal ISO menjadi tanggal Indonesia.
  // Contoh: 2026-12-01 menjadi 1 Desember 2026.
  static String formatDate(String date) {
    if (!isValidDate(date)) {
      throw FormatException(
        'Tanggal harus valid dan menggunakan format yyyy-MM-dd.',
        date,
      );
    }

    final parsedDate = DateFormat(AppConstants.dateFormat).parseStrict(date);

    final day = parsedDate.day;
    final month = _monthNames[parsedDate.month - 1];
    final year = parsedDate.year;

    return '$day $month $year';
  }

  // Format bulan ISO menjadi nama bulan dan tahun.
  // Contoh: 2026-12 menjadi Desember 2026.
  static String formatMonth(String month) {
    if (!isValidMonth(month)) {
      throw FormatException(
        'Bulan harus valid dan menggunakan format yyyy-MM.',
        month,
      );
    }

    final parts = month.split('-');
    final year = parts[0];
    final monthNumber = int.parse(parts[1]);

    return '${_monthNames[monthNumber - 1]} $year';
  }

  // Format tanggal menjadi yyyy-MM-dd.
  static String toIsoDate(DateTime date) {
    return DateFormat(AppConstants.dateFormat).format(date);
  }

  // Format bulan menjadi yyyy-MM.
  static String toIsoMonth(DateTime date) {
    return DateFormat(AppConstants.monthFormat).format(date);
  }
}
