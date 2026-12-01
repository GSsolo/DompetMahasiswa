
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dompet_mahasiswa/database/app_prefs.dart';
import 'package:dompet_mahasiswa/models/api_exception.dart';
import 'package:dompet_mahasiswa/services/exchange_rate_service.dart';

void main() {
  group('ExchangeRateService', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await AppPrefs.init();
    });

    test('Berhasil mengambil kurs dari API dan menyimpan cache', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.queryParameters['from'], 'USD');
        expect(request.url.queryParameters['to'], 'IDR');

        return http.Response(
          jsonEncode({
            'amount': 1.0,
            'base': 'USD',
            'date': '2026-11-30',
            'rates': {'IDR': 18395},
          }),
          200,
        );
      });

      final service = ExchangeRateService(client: client);

      final rate = await service.fetchRate(
        from: 'USD',
        to: 'IDR',
      );

      expect(rate.from, 'USD');
      expect(rate.to, 'IDR');
      expect(rate.rate, 18395.0);
      expect(rate.date, '2026-11-30');

      final cachedRate = service.getCachedRate();

      expect(cachedRate, isNotNull);
      expect(cachedRate!.from, 'USD');
      expect(cachedRate.to, 'IDR');
      expect(cachedRate.rate, 18395.0);

      expect(AppPrefs.lastPair, 'USD-IDR');

      service.dispose();
    });

    test('Menghasilkan ApiException ketika server mengembalikan 404',
        () async {
      final client = MockClient((request) async {
        return http.Response('Not Found', 404);
      });

      final service = ExchangeRateService(client: client);

      await expectLater(
        service.fetchRate(from: 'USD', to: 'IDR'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            404,
          ),
        ),
      );

      service.dispose();
    });

    test('Menolak kode mata uang yang tidak valid', () async {
      var requestSent = false;

      final client = MockClient((request) async {
        requestSent = true;
        return http.Response('{}', 200);
      });

      final service = ExchangeRateService(client: client);

      await expectLater(
        service.fetchRate(from: 'US', to: 'IDR'),
        throwsA(isA<ApiException>()),
      );

      expect(requestSent, isFalse);

      service.dispose();
    });

    test('Mengembalikan null ketika cache JSON tidak valid', () async {
      await AppPrefs.setLastRateJson('{invalid json}');

      final client = MockClient((request) async {
        return http.Response('{}', 200);
      });

      final service = ExchangeRateService(client: client);

      expect(service.getCachedRate(), isNull);

      service.dispose();
    });

    test('Menghasilkan ApiException ketika server mengembalikan 500',
        () async {
      final client = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final service = ExchangeRateService(client: client);

      await expectLater(
        service.fetchRate(from: 'USD', to: 'IDR'),
        throwsA(
          isA<ApiException>()
              .having(
                (error) => error.statusCode,
                'statusCode',
                500,
              )
              .having(
                (error) => error.message,
                'message',
                contains('Server kurs sedang bermasalah'),
              ),
        ),
      );

      service.dispose();
    });

    test('Menghasilkan ApiException ketika server mengembalikan 429',
        () async {
      final client = MockClient((request) async {
        return http.Response('Too Many Requests', 429);
      });

      final service = ExchangeRateService(client: client);

      await expectLater(
        service.fetchRate(from: 'USD', to: 'IDR'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            429,
          ),
        ),
      );

      service.dispose();
    });
  });
}
