import 'package:flutter/material.dart';

class CategorySelector extends StatelessWidget {
  final List<String> selectedCategories;
  final Function(String) onCategoryToggled;
  final String? errorText;

  const CategorySelector({
    super.key,
    required this.selectedCategories,
    required this.onCategoryToggled,
    this.errorText,
  });

  static const List<String> categories = [
    'Featured',
    'Massage',
    'Duos',
    'BDSM',
    'Elite',
    'Dinner Date',
    'Travel',
    'New Girls',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Service Categories',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((category) {
            final isSelected = selectedCategories.contains(category);
            return FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (_) => onCategoryToggled(category),
              selectedColor: const Color(0xFFE2B259).withOpacity(0.2),
              checkmarkColor: const Color(0xFFE2B259),
              labelStyle: TextStyle(
                color: isSelected ? const Color(0xFFE2B259) : Colors.white70,
                fontSize: 12,
              ),
              backgroundColor: const Color(0xFF1A1A1D),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: isSelected ? const Color(0xFFE2B259) : Colors.white10,
                ),
              ),
            );
          }).toList(),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 12),
            child: Text(
              errorText!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
