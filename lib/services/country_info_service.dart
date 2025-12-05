import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class CountryInfo {
  final String capital;
  final int population;
  final String language;
  final String countryCode;
  final String flagUrl;
  final String region;
  final String subregion;
  final String currency;
  final String currencySymbol;
  final List<String> timezones;

  CountryInfo({
    required this.capital,
    required this.population,
    required this.language,
    required this.countryCode,
    required this.flagUrl,
    required this.region,
    required this.subregion,
    required this.currency,
    required this.currencySymbol,
    required this.timezones,
  });

  factory CountryInfo.fromJson(Map<String, dynamic> json) {
    String currency = 'N/A';
    String currencySymbol = '';
    final currencies = json['currencies'] as Map<String, dynamic>?;
    if (currencies != null && currencies.isNotEmpty) {
      final firstCurrency = currencies.values.first as Map<String, dynamic>;
      currency = firstCurrency['name'] as String? ?? 'N/A';
      currencySymbol = firstCurrency['symbol'] as String? ?? '';
    }

    List<String> timezones = [];
    final tzList = json['timezones'] as List<dynamic>?;
    if (tzList != null && tzList.isNotEmpty) {
      timezones = tzList.take(3).map((e) => e.toString()).toList();
    }

    return CountryInfo(
      capital: (json['capital'] as List<dynamic>?)?.first ?? 'N/A',
      population: json['population'] as int? ?? 0,
      language:
          (json['languages'] as Map<String, dynamic>?)?.values.first ?? 'N/A',
      countryCode: json['cca2'] as String? ?? 'XX',
      flagUrl: json['flags']?['png'] as String? ?? '',
      region: json['region'] as String? ?? 'N/A',
      subregion: json['subregion'] as String? ?? 'N/A',
      currency: currency,
      currencySymbol: currencySymbol,
      timezones: timezones,
    );
  }
}

class CountryInfoService {
  final String _baseUrl = "https://restcountries.com/v3.1/name/";

  Future<CountryInfo> getCountryInfo(String countryName) async {
    final String fields =
        "?fields=capital,population,languages,cca2,flags,region,subregion,currencies,timezones";

    try {
      final response = await http
          .get(Uri.parse("$_baseUrl$countryName$fields"))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data == null || (data is List && data.isEmpty)) {
          throw Exception("Country info not found.");
        }

        return CountryInfo.fromJson(data[0] as Map<String, dynamic>);
      } else {
        throw Exception(
            "Failed to load country info (Error: ${response.statusCode}).");
      }
    } catch (e) {
      debugPrint("CountryInfoService Error: ${e.toString()}");
      if (e.toString().contains("404") || e.toString().contains("Not Found")) {
        throw Exception(
            "Country info for '$countryName' not found in database.");
      }
      throw Exception("Failed to get info: ${e.toString()}");
    }
  }
}
