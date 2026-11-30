
class Category {
  final int? id;
  final String name;
  final String icon;
  final String type;

  const Category({
    this.id,
    required this.name,
    required this.icon,
    required this.type,
  });

  // Mengubah objek Category menjadi Map untuk SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'type': type,
    };
  }

  // Membuat objek Category dari data Map SQLite.
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      icon: map['icon'] as String,
      type: map['type'] as String,
    );
  }

  // 12 kategori bawaan dengan ID permanen sesuai keputusan tim.
  static const List<Category> defaultCategories = [
    // Kategori pengeluaran (expense).
    Category(
      id: 1,
      name: 'Makan',
      icon: 'restaurant',
      type: 'expense',
    ),
    Category(
      id: 2,
      name: 'Transportasi',
      icon: 'directions_bus',
      type: 'expense',
    ),
    Category(
      id: 3,
      name: 'Kuliah',
      icon: 'school',
      type: 'expense',
    ),
    Category(
      id: 4,
      name: 'Hiburan',
      icon: 'movie',
      type: 'expense',
    ),
    Category(
      id: 5,
      name: 'Belanja',
      icon: 'shopping_bag',
      type: 'expense',
    ),
    Category(
      id: 6,
      name: 'Kesehatan',
      icon: 'health_and_safety',
      type: 'expense',
    ),
    Category(
      id: 7,
      name: 'Tagihan',
      icon: 'receipt_long',
      type: 'expense',
    ),
    Category(
      id: 8,
      name: 'Lainnya',
      icon: 'category',
      type: 'expense',
    ),

    // Kategori pemasukan (income).
    Category(
      id: 9,
      name: 'Uang Saku',
      icon: 'account_balance_wallet',
      type: 'income',
    ),
    Category(
      id: 10,
      name: 'Kerja Paruh Waktu',
      icon: 'work',
      type: 'income',
    ),
    Category(
      id: 11,
      name: 'Beasiswa',
      icon: 'school',
      type: 'income',
    ),
    Category(
      id: 12,
      name: 'Lainnya',
      icon: 'category',
      type: 'income',
    ),
  ];
}
