import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'interaction_indicator.dart';

class InteractionBreakdown extends StatelessWidget {
  final Map<String, dynamic>? summary;
  const InteractionBreakdown({super.key, this.summary});

  @override
  Widget build(BuildContext context) {
    final views = summary?['totalViews'] ?? 1;
    final leads = summary?['totalLeads'] ?? 0;
    final favorites = summary?['totalFavorites'] ?? 0;

    final conversionRate = views > 0 ? (leads / views) * 100 : 0.0;
    final favoriteRate = views > 0 ? (favorites / views) * 100 : 0.0;
    final viewsPercentage = 100.0 - conversionRate - favoriteRate;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          InteractionIndicator(
            label: 'Views',
            percentage: viewsPercentage.clamp(0, 100),
            icon: Icons.remove_red_eye_outlined,
            color: Colors.grey,
          ),
          InteractionIndicator(
            label: 'Leads',
            percentage: conversionRate.clamp(0, 100),
            icon: Icons.message_outlined,
            color: Colors.blueAccent,
          ),
          InteractionIndicator(
            label: 'Saved',
            percentage: favoriteRate.clamp(0, 100),
            icon: Icons.favorite_border,
            color: AppTheme.primaryGold,
          ),
        ],
      ),
    );
  }
}
