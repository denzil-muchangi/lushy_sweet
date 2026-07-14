import 'package:flutter/material.dart';
import 'post_ad_input_field.dart';
import 'category_selector.dart';

class DetailsStep extends StatelessWidget {
  final TextEditingController rateController;
  final List<String> selectedCategories;
  final Function(String) onCategoryToggled;
  final String? categoryError;

  const DetailsStep({
    super.key,
    required this.rateController,
    required this.selectedCategories,
    required this.onCategoryToggled,
    this.categoryError,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PostAdInputField(
          label: 'Rate per Hour (\$)',
          hint: 'e.g. 500',
          keyboardType: TextInputType.number,
          controller: rateController,
          validator: (value) {
            if (value == null || value.isEmpty) return 'Please enter rate';
            if (double.tryParse(value) == null) return 'Please enter a valid amount';
            return null;
          },
        ),
        CategorySelector(
          selectedCategories: selectedCategories,
          onCategoryToggled: onCategoryToggled,
          errorText: categoryError,
        ),
      ],
    );
  }
}
