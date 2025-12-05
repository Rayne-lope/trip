import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:timezone/timezone.dart' as tz;

class LocationData {
  final double latitude;
  final double longitude;
  final String country;
  final String countryCode;
  final String currency;
  final String timezone;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.country,
    required this.countryCode,
    required this.currency,
    required this.timezone,
  });
}

class LocationService {
  final Map<String, String> _countryToCurrency = {
    'ID': 'IDR',
    'SG': 'SGD',
    'MY': 'MYR',
    'US': 'USD',
    'GB': 'GBP',
    'JP': 'JPY',
    'TH': 'THB',
    'AU': 'AUD',
    'SA': 'SAR',
    'DE': 'EUR',
    'FR': 'EUR',
  };

  /// Main method to get location data:
  /// Position -> Reverse Geocode -> Currency Mapping -> Device Timezone
  Future<LocationData> getCurrentLocationData() async {
    try {
      Position position = await _getVerifiedPosition();

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        throw Exception("Gagal melakukan reverse geocoding (tidak ada hasil).");
      }

      Placemark place = placemarks.first;
      String country = place.country ?? "Negara Tidak Dikenal";
      String countryCode = place.isoCountryCode ?? "N/A";
      String currency = _countryToCurrency[countryCode.toUpperCase()] ?? "IDR";
      String timezoneName = tz.TZDateTime.now(tz.local).timeZoneName;

      return LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        country: country,
        countryCode: countryCode,
        currency: currency,
        timezone: timezoneName,
      );
    } catch (e) {
      debugPrint("Error di LocationService: ${e.toString()}");
      throw Exception("Gagal mendapatkan lokasi: ${e.toString()}");
    }
  }

  /// Internal helper for handling location permissions
  Future<Position> _getVerifiedPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("Layanan lokasi (GPS) tidak aktif. Harap aktifkan GPS.");
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception("Izin lokasi ditolak.");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception("Izin lokasi ditolak permanen. Aktifkan manual di pengaturan aplikasi.");
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );
  }
}
