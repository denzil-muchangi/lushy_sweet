import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class UserLocation {
  final String city;
  final String country;
  final String countryCode;
  final String currency;
  final double? latitude;
  final double? longitude;

  UserLocation({
    required this.city,
    required this.country,
    required this.countryCode,
    required this.currency,
    this.latitude,
    this.longitude,
  });

  @override
  String toString() => city.isNotEmpty && country.isNotEmpty ? "$city, $country" : "Unknown Location";

  Map<String, dynamic> toJson() => {
    'city': city,
    'country': country,
    'countryCode': countryCode,
    'currency': currency,
    'latitude': latitude,
    'longitude': longitude,
  };

  factory UserLocation.fromJson(Map<String, dynamic> json) {
    // Standardizing keys from various IP APIs (ipapi.co, ipwho.is, ip-api.com)
    String extractCurrency(dynamic currencyData) {
      if (currencyData is Map) return currencyData['code']?.toString() ?? 'USD';
      return currencyData?.toString() ?? 'USD';
    }

    return UserLocation(
      city: (json['city'] ?? '').toString(),
      country: (json['country_name'] ?? json['country'] ?? '').toString(),
      countryCode: (json['country_code'] ?? json['countryCode'] ?? '').toString(),
      currency: extractCurrency(json['currency']),
      latitude: double.tryParse((json['latitude'] ?? json['lat'] ?? '').toString()),
      longitude: double.tryParse((json['longitude'] ?? json['lon'] ?? json['lng'] ?? '').toString()),
    );
  }
}

class SharedLocationService {
  /// Detects location using multiple IP-based services for redundancy.
  Future<UserLocation?> detectLocation() async {
    // 1. ipwho.is (Reliable HTTPS and free)
    final loc1 = await _tryService('https://ipwho.is/');
    if (loc1 != null) return loc1;

    // 2. ipapi.co (Backup)
    final loc2 = await _tryService('https://ipapi.co/json/');
    if (loc2 != null) return loc2;

    // 3. ip-api.com (Fallback to HTTP if needed)
    final loc3 = await _tryService('http://ip-api.com/json/');
    if (loc3 != null) return loc3;

    return null;
  }

  Future<UserLocation?> _tryService(String url) async {
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Handle service-specific failure flags
        if (data['success'] == false || data['status'] == 'fail') return null;
        return UserLocation.fromJson(data);
      }
    } catch (e) {
      debugPrint("Location service $url failed: $e");
    }
    return null;
  }
}
