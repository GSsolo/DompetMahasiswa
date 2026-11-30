
class Budget {
  final int? id;
  final int categoryId;
  final String month;
  final int limitAmount;

  const Budget({
    this.id,
    required this.categoryId,
    required this.month,
    required this.limitAmount,
  });

  // Mengubah objek Budget menjadi Map untuk SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'month': month,
      'limit_amount': limitAmount,
    };
  }

  // Membuat objek Budget dari data Map SQLite.
  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'] as int?,
      categoryId: (map['category_id'] as num).toInt(),
      month: map['month'] as String,
      limitAmount: (map['limit_amount'] as num).toInt(),
    );
  }

  // Membuat salinan Budget dengan nilai yang dapat diubah.
  Budget copyWith({
    int? id,
    int? categoryId,
    String? month,
    int? limitAmount,
  }) {
    return Budget(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      month: month ?? this.month,
      limitAmount: limitAmount ?? this.limitAmount,
    );
  }
}
