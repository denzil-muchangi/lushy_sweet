import 'package:flutter/material.dart';

class FilterOptions {
  final RangeValues priceRange;
  final List<String> locations;
  final List<String> services;
  final List<String> genders;

  FilterOptions({
    this.priceRange = const RangeValues(0, 2000),
    this.locations = const [],
    this.services = const [],
    this.genders = const [],
  });

  bool get isEmpty => 
    priceRange.start == 0 && 
    priceRange.end == 2000 && 
    locations.isEmpty && 
    services.isEmpty &&
    genders.isEmpty;

  FilterOptions copyWith({
    RangeValues? priceRange,
    List<String>? locations,
    List<String>? services,
    List<String>? genders,
  }) {
    return FilterOptions(
      priceRange: priceRange ?? this.priceRange,
      locations: locations ?? this.locations,
      services: services ?? this.services,
      genders: genders ?? this.genders,
    );
  }
}
