import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'stat_card.dart';

class SummaryGrid extends StatelessWidget {
  final Map<String, dynamic>? summary;
  const SummaryGrid({super.key, this.summary});

  @override
  Widget build(BuildContext context) {
    final totalViews = summary?['totalViews']?.toString() ?? '0';
    final totalLeads = summary?['totalLeads']?.toString() ?? '0';
    final avgRating = (summary?['avgRating'] as num?)?.toDouble().toStringAsFixed(1) ?? '0.0';
    final earnings = (summary?['totalEarnings'] as num?)?.toDouble() ?? 0.0;
    
    String formattedEarnings = '\$${earnings.toStringAsFixed(1)}k';
    if (earnings < 1000) {
      formattedEarnings = '\$${earnings.toInt()}';
    } else {
      formattedEarnings = '\$${(earnings / 1000).toStringAsFixed(1)}k';
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: [
        StatCard(
          title: 'Total Views',
          value: totalViews,
          change: '+0%', // Future: Compare with previous period
          icon: Icons.remove_red_eye_outlined,
          color: AppTheme.primaryGold,
        ),
        StatCard(
          title: 'Total Leads',
          value: totalLeads,
          change: '+0%',
          icon: Icons.message_outlined,
          color: Colors.blueAccent,
        ),
        StatCard(
          title: 'Avg Rating',
          value: avgRating,
          change: '0%',
          icon: Icons.star_border,
          color: Colors.orangeAccent,
        ),
        StatCard(
          title: 'Earnings',
          value: formattedEarnings,
          change: '+0%',
          icon: Icons.attach_money,
          color: Colors.greenAccent,
        ),
      ],
    );
  }
}
