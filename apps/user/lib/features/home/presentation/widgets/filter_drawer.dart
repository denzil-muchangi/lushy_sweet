import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/filter_options.dart';

class FilterDrawer extends StatefulWidget {
  final FilterOptions initialFilters;
  final Function(FilterOptions) onApply;
  final List<String> availableLocations;
  final List<String> availableServices;

  const FilterDrawer({
    super.key,
    required this.initialFilters,
    required this.onApply,
    this.availableLocations = const ['London', 'Manchester', 'Birmingham'],
    this.availableServices = const ['Dinner Date', 'Travel Companion', 'Massage'],
  });

  @override
  State<FilterDrawer> createState() => _FilterDrawerState();
}

class _FilterDrawerState extends State<FilterDrawer> {
  late RangeValues _currentRange;
  late List<String> _selectedLocations;
  late List<String> _selectedServices;
  late List<String> _selectedGenders;

  final List<String> _genderOptions = ['Female', 'Male', 'Trans', 'Duo'];

  @override
  void initState() {
    super.initState();
    _currentRange = widget.initialFilters.priceRange;
    _selectedLocations = List.from(widget.initialFilters.locations);
    _selectedServices = List.from(widget.initialFilters.services);
    _selectedGenders = List.from(widget.initialFilters.genders);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0F0F12),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'FILTERS',
                    style: GoogleFonts.cinzel(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _buildSectionTitle('Gender'),
                  Wrap(
                    spacing: 8,
                    children: _genderOptions.map((g) => _buildFilterChip(g, _selectedGenders)).toList(),
                  ),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Price Range'),
                  RangeSlider(
                    values: _currentRange,
                    min: 0,
                    max: 2000,
                    divisions: 20,
                    activeColor: const Color(0xFFE2B259),
                    labels: RangeLabels(
                      '\$${_currentRange.start.round()}',
                      '\$${_currentRange.end.round()}',
                    ),
                    onChanged: (val) {
                      setState(() {
                        _currentRange = val;
                      });
                    },
                  ),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Location'),
                  if (widget.availableLocations.isEmpty)
                    const Text('No locations available', style: TextStyle(color: Colors.grey, fontSize: 12))
                  else
                    Wrap(
                      spacing: 8,
                      children: widget.availableLocations.map((l) => _buildFilterChip(l, _selectedLocations)).toList(),
                    ),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Services'),
                  if (widget.availableServices.isEmpty)
                    const Text('No services available', style: TextStyle(color: Colors.grey, fontSize: 12))
                  else
                    Wrap(
                      spacing: 8,
                      children: widget.availableServices.map((s) => _buildFilterChip(s, _selectedServices)).toList(),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24),
                        minimumSize: const Size(0, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        setState(() {
                          _currentRange = const RangeValues(0, 2000);
                          _selectedLocations.clear();
                          _selectedServices.clear();
                          _selectedGenders.clear();
                        });
                      },
                      child: const Text('RESET'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE2B259),
                        foregroundColor: Colors.black,
                        minimumSize: const Size(0, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        widget.onApply(FilterOptions(
                          priceRange: _currentRange,
                          locations: _selectedLocations,
                          services: _selectedServices,
                          genders: _selectedGenders,
                        ));
                        Navigator.pop(context);
                      },
                      child: const Text('APPLY FILTERS', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1),
      ),
    );
  }

  Widget _buildFilterChip(String label, List<String> selectedList) {
    final isSelected = selectedList.contains(label);
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        setState(() {
          if (selected) {
            selectedList.add(label);
          } else {
            selectedList.remove(label);
          }
        });
      },
      selectedColor: const Color(0xFFE2B259).withOpacity(0.2),
      checkmarkColor: const Color(0xFFE2B259),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFFE2B259) : Colors.white,
        fontSize: 14,
      ),
      backgroundColor: Colors.white10,
    );
  }
}
