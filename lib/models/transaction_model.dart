
class TransactionModel {
  final int? id;
  final String type;
  final double amount;
  final String currency;
  final int amountBase;
  final int categoryId;
  final String note;
  final String date;

  const TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.currency,
    required this.amountBase,
    required this.categoryId,
    this.note = '',
    required this.date,
  });

  // Mengubah objek TransactionModel menjadi Map
  // agar dapat disimpan ke SQLite atau dikirim ke Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'currency': currency,
      'amount_base': amountBase,
      'category_id': categoryId,
      'note': note,
      'date': date,
    };
  }

  // Membuat objek TransactionModel dari data Map.
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      type: map['type'] as String,
      amount: (map['amount'] as num).toDouble(),
      currency: map['currency'] as String,
      amountBase: (map['amount_base'] as num).toInt(),
      categoryId: (map['category_id'] as num).toInt(),
      note: map['note'] as String? ?? '',
      date: map['date'] as String,
    );
  }
}
