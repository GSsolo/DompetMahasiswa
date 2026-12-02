
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../database/app_prefs.dart';
import '../models/api_exception.dart';
import '../models/rate.dart';

class ExchangeRateService {
  final http.Client _client;

  ExchangeRateService({http.Client? client})
      : _client = client ?? http.Client();

  static const String _baseUrl = 'https://api.frankfurter.app';
  static const Duration _timeout = Duration(seconds: 10);

  Future<Rate> fetchRate({
    required String from,
    required String to,
  }) async {
    final source = from.trim().toUpperCase();
    final target = to.trim().toUpperCase();

    if (!RegExp(r'^[A-Z]{3}$').hasMatch(source) ||
        !RegExp(r'^[A-Z]{3}$').hasMatch(target)) {
      throw const ApiException(
        message: 'Kode mata uang tidak valid.',
      );
    }

    final uri = Uri.parse('$_baseUrl/latest').replace(
      queryParameters: {
        'from': source,
        'to': target,
      },
    );

    try {
      final response = await _client
          .get(uri)
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw _handleHttpError(response.statusCode);
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      final rates = data['rates'] as Map<String, dynamic>?;
      final rawRate = rates?[target];

      if (data['base'] != source ||
          data['date'] is! String ||
          rawRate is! num ||
          !rawRate.toDouble().isFinite ||
          rawRate <= 0) {
        throw const ApiException(
          message: 'Data kurs dari server tidak valid.',
        );
      }

      final rate = Rate(
        from: source,
        to: target,
        rate: rawRate.toDouble(),
        date: data['date'] as String,
        fetchedAt: DateTime.now().toUtc().toIso8601String(),
      );

      await AppPrefs.setLastPair('$source-$target');
      await AppPrefs.setLastRateJson(
        jsonEncode(rate.toJson()),
      );

      return rate;
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        message: 'Tidak ada koneksi internet.',
      );
    } on TimeoutException {
      throw const ApiException(
        message: 'Tidak ada koneksi internet.',
      );
    } on http.ClientException {
      throw const ApiException(
        message: 'Tidak dapat terhubung ke server kurs.',
      );
    } on FormatException {
      throw const ApiException(
        message: 'Format data kurs dari server tidak valid.',
      );
    } on TypeError {
      throw const ApiException(
        message: 'Struktur data kurs dari server tidak sesuai.',
      );
    }
  }

  ApiException _handleHttpError(int statusCode) {
    switch (statusCode) {
      case 400:
        return const ApiException(
          message: 'Permintaan kurs tidak valid.',
          statusCode: 400,
        );
      case 404:
        return const ApiException(
          message: 'Pasangan mata uang tidak didukung.',
          statusCode: 404,
        );
      case 429:
        return const ApiException(
          message: 'Terlalu banyak permintaan. Silakan coba lagi nanti.',
          statusCode: 429,
        );
      default:
        if (statusCode >= 500) {
          return ApiException(
            message:
                'Server kurs sedang bermasalah, silakan coba beberapa saat lagi',
            statusCode: statusCode,
          );
        }

        return ApiException(
          message: 'Permintaan kurs gagal. Silakan coba lagi.',
          statusCode: statusCode,
        );
    }
  }

  Rate? getCachedRate() {
    final cachedJson = AppPrefs.lastRateJson;

    if (cachedJson.isEmpty) {
      return null;
    }

    try {
      final data = jsonDecode(cachedJson) as Map<String, dynamic>;
      final rate = Rate.fromJson(data);

      if (!rate.rate.isFinite || rate.rate <= 0) {
        return null;
      }

      return rate;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  void dispose() {
    _client.close();
  }
}
