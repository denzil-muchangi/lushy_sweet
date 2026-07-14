import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class SharedCurrencyService {
  // Simple fallback conversion rates if API fails or for demo purposes
  // In a real app, you'd use an API like Fixer.io, ExchangeRate-API, etc.
  static const Map<String, double> _fallbackRates = {
    'USD': 1.0,
    'EUR': 0.92,
    'GBP': 0.79,
    'AED': 3.67,
    'AUD': 1.52,
    'CAD': 1.35,
    'JPY': 150.0,
    'CNY': 7.20,
    'KES': 130.0,
    'ZAR': 19.0,
  };

  /// Converts an amount from one currency to another.
  /// This is a simplified version for demonstration.
  double convert(double amount, String fromCurrency, String toCurrency) {
    if (fromCurrency == toCurrency) return amount;

    final fromRate = _fallbackRates[fromCurrency] ?? 1.0;
    final toRate = _fallbackRates[toCurrency] ?? 1.0;

    // Convert to USD first (base), then to target
    final amountInUsd = amount / fromRate;
    return amountInUsd * toRate;
  }

  /// Formats the currency according to the locale.
  String format(double amount, String currencyCode) {
    final symbol = _getSymbol(currencyCode);
    return "$symbol${amount.toStringAsFixed(0)}";
  }

  String _getSymbol(String code) {
    switch (code) {
      case 'USD': return '\$';
      case 'EUR': return '€';
      case 'GBP': return '£';
      case 'JPY': return '¥';
      case 'AED': return 'د.إ';
      case 'KES': return 'KSh';
      default: return code;
    }
  }

  /// Gets the currency code based on the country code.
  String getCurrencyForCountry(String countryCode) {
    final map = {
      'US': 'USD',
      'GB': 'GBP',
      'ES': 'EUR',
      'FR': 'EUR',
      'DE': 'EUR',
      'IT': 'EUR',
      'AE': 'AED',
      'AU': 'AUD',
      'CA': 'CAD',
      'JP': 'JPY',
      'CN': 'CNY',
    };
    return map[countryCode.toUpperCase()] ?? 'USD';
  }
}
