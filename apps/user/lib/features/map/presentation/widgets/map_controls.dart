import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class MapControls extends StatelessWidget {
  final VoidCallback onGpsPressed;

  const MapControls({super.key, required this.onGpsPressed});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          heroTag: 'gps',
          backgroundColor: AppTheme.surfaceDark,
          onPressed: onGpsPressed,
          child: const Icon(Icons.my_location, color: AppTheme.primaryGold),
        ),
      ],
    );
  }
}
