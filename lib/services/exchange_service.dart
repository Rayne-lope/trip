import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:trip/main.dart';

class ExchangeService {
  final String _baseUrl = "https://open.er-api.com/v6/latest";
  final Duration _cacheTTL = const Duration(hours: 12);

  Future<double> getRate(String baseCurrency) async {
    if (baseCurrency == "IDR") {
      return 1.0;
    }

    final cachedData = settingsBox.get(baseCurrency);
    if (cachedData != null && cachedData is Map) {
      try {
        final DateTime cacheTime =
            DateTime.parse(cachedData['timestamp'] as String);
        final double rate = (cachedData['rate'] as num).toDouble();

        if (DateTime.now().difference(cacheTime) < _cacheTTL) {
          debugPrint("ExchangeService: Using CACHED rate for $baseCurrency");
          return rate;
        }
      } catch (e) {
        debugPrint("ExchangeService: Cache corrupt, fetching new data");
      }
    }

    debugPrint("ExchangeService: Fetching new rate from API for $baseCurrency");

    try {
      final uri = Uri.parse('$_baseUrl/$baseCurrency');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data == null || data is! Map<String, dynamic>) {
          throw Exception("Invalid API response format");
        }

        final String result = data['result'] ?? '';

        if (result != 'success') {
          String errorMsg = data['error-type']?.toString() ??
              data['error']?.toString() ??
              "API Error occurred";

          throw Exception("API Error: $errorMsg");
        }

        if (data['rates'] == null || data['rates'] is! Map) {
          throw Exception("Rates data not found in API response");
        }

        final rates = data['rates'] as Map<String, dynamic>;

        if (!rates.containsKey('IDR')) {
          throw Exception("IDR rate not available for $baseCurrency");
        }

        final dynamic rateValue = rates['IDR'];
        final double rate = (rateValue as num).toDouble();

        await settingsBox.put(baseCurrency, {
          'rate': rate,
          'timestamp': DateTime.now().toIso8601String(),
        });

        debugPrint("ExchangeService: Successfully got rate $baseCurrency = $rate IDR");
        return rate;
      } else {
        throw Exception("HTTP Error: Status ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("ExchangeService: API Error -> ${e.toString()}");

      if (cachedData != null && cachedData is Map) {
        try {
          final double staleRate = (cachedData['rate'] as num).toDouble();
          debugPrint("ExchangeService: Using STALE CACHE as fallback");
          return staleRate;
        } catch (_) {}
      }

      throw Exception("Failed to fetch exchange rate: ${e.toString()}\nCheck your internet connection.");
    }
  }
}
