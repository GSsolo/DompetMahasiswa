
class AppConstants {
  AppConstants._();

  // Informasi mata uang utama aplikasi.
  static const String baseCurrency = 'IDR';

  // Jenis transaksi.
  static const String income = 'income';
  static const String expense = 'expense';

  // Format tanggal dan bulan.
  static const String dateFormat = 'yyyy-MM-dd';
  static const String monthFormat = 'yyyy-MM';

  // Nama tabel database.
  static const String transactionsTable = 'transactions';
  static const String categoriesTable = 'categories';
  static const String budgetsTable = 'budgets';

  // ID kategori pengeluaran.
  static const int categoryFood = 1;
  static const int categoryTransport = 2;
  static const int categoryEducation = 3;
  static const int categoryEntertainment = 4;
  static const int categoryShopping = 5;
  static const int categoryHealth = 6;
  static const int categoryBills = 7;
  static const int categoryOtherExpense = 8;

  // ID kategori pemasukan.
  static const int categoryAllowance = 9;
  static const int categoryPartTime = 10;
  static const int categoryScholarship = 11;
  static const int categoryOtherIncome = 12;
}
