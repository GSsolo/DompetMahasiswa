import 'package:flutter_test/flutter_test.dart';

import 'package:dompet_mahasiswa/utils/app_formatter.dart';

void main() {
  group('AppFormatter - Validasi Tanggal', () {
    test('Tanggal valid harus diterima', () {
      expect(AppFormatter.isValidDate('2026-12-01'), isTrue);
    });

    test('Tanggal dengan format salah harus ditolak', () {
      expect(AppFormatter.isValidDate('01-12-2026'), isFalse);
    });

    test('Tanggal kalender tidak valid harus ditolak', () {
      expect(AppFormatter.isValidDate('2026-02-30'), isFalse);
    });

    test('Tanggal kosong harus ditolak', () {
      expect(AppFormatter.isValidDate(''), isFalse);
    });
  });

  group('AppFormatter - Validasi Bulan', () {
    test('Bulan valid harus diterima', () {
      expect(AppFormatter.isValidMonth('2026-12'), isTrue);
    });

    test('Format bulan salah harus ditolak', () {
      expect(AppFormatter.isValidMonth('12-2026'), isFalse);
    });

    test('Bulan di luar rentang harus ditolak', () {
      expect(AppFormatter.isValidMonth('2026-13'), isFalse);
    });

    test('Bulan kosong harus ditolak', () {
      expect(AppFormatter.isValidMonth(''), isFalse);
    });
  });

  group('AppFormatter - Format Tanggal', () {
    test('Tanggal ISO harus menjadi format Indonesia', () {
      expect(AppFormatter.formatDate('2026-12-01'), '1 Desember 2026');
    });

    test('Tanggal tidak valid harus menghasilkan FormatException', () {
      expect(
        () => AppFormatter.formatDate('2026-02-30'),
        throwsFormatException,
      );
    });
  });

  group('AppFormatter - Format Bulan', () {
    test('Bulan ISO harus menjadi format Indonesia', () {
      expect(AppFormatter.formatMonth('2026-12'), 'Desember 2026');
    });

    test('Bulan tidak valid harus menghasilkan FormatException', () {
      expect(() => AppFormatter.formatMonth('2026-13'), throwsFormatException);
    });
  });

  group('AppFormatter - Konversi ISO', () {
    test('DateTime harus dikonversi menjadi tanggal ISO', () {
      expect(AppFormatter.toIsoDate(DateTime(2026, 12, 1)), '2026-12-01');
    });

    test('DateTime harus dikonversi menjadi bulan ISO', () {
      expect(AppFormatter.toIsoMonth(DateTime(2026, 12, 1)), '2026-12');
    });
  });

  group('AppFormatter - Format Rupiah', () {
    test('Nominal harus diformat menjadi Rupiah', () {
      final result = AppFormatter.formatRupiah(1500000);

      expect(result, contains('Rp'));
      expect(result, contains('1.500.000'));
    });
  });
}
