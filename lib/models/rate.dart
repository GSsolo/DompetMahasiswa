
class Rate {
  final String from;
  final String to;
  final double rate;
  final String date;
  final String fetchedAt;

  const Rate({
    required this.from,
    required this.to,
    required this.rate,
    required this.date,
    required this.fetchedAt,
  });

  /// Mengonversi nominal mata uang asal ke mata uang tujuan.
  /// Untuk kebutuhan aplikasi, mata uang tujuan adalah IDR.
  int convertToBase(double amount) {
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError('Nominal harus lebih besar dari 0.');
    }

    if (!rate.isFinite || rate <= 0) {
      throw StateError('Nilai kurs tidak valid.');
    }

    final result = (amount * rate).round();

    if (result < 1) {
      throw ArgumentError(
        'Nominal terlalu kecil setelah dikonversi ke IDR',
      );
    }

    return result;
  }

  /// Membaca objek Rate dari JSON cache.
  factory Rate.fromJson(Map<String, dynamic> json) {
    return Rate(
      from: json['from'] as String,
      to: json['to'] as String,
      rate: (json['rate'] as num).toDouble(),
      date: json['date'] as String,
      fetchedAt: json['fetchedAt'] as String,
    );
  }

  /// Mengubah objek Rate menjadi JSON untuk disimpan di cache.
  Map<String, dynamic> toJson() {
    return {
      'from': from,
      'to': to,
      'rate': rate,
      'date': date,
      'fetchedAt': fetchedAt,
    };
  }
}
