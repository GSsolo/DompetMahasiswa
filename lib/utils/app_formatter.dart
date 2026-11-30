
import 'package:intl/intl.dart';

class AppFormatter {
  AppFormatter._();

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
  static String formatCurrency(
    num amount, {
    String currency = 'IDR',
  }) {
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
    final parsedDate = DateTime.parse(date);
    return DateFormat('d MMMM yyyy', 'id_ID').format(parsedDate);
  }

  // Format bulan ISO menjadi nama bulan dan tahun.
  // Contoh: 2026-12 menjadi Desember 2026.
  static String formatMonth(String month) {
    final parsedMonth = DateFormat('yyyy-MM').parseStrict(month);

    return DateFormat('MMMM yyyy', 'id_ID').format(parsedMonth);
  }

  // Format tanggal menjadi format ISO yyyy-MM-dd.
  static String toIsoDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // Format bulan menjadi yyyy-MM.
  static String toIsoMonth(DateTime date) {
    return DateFormat('yyyy-MM').format(date);
  }
}
