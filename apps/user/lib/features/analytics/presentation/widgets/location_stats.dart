import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';

class LocationStats extends StatelessWidget {
  final String? escortId;
  const LocationStats({super.key, this.escortId});

  @override
  Widget build(BuildContext context) {
    if (escortId == null) return const SizedBox.shrink();
    
    final analyticsService = SharedAnalyticsService();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: analyticsService.getTopLocations(escortId!),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No location data yet', style: TextStyle(color: Colors.grey)));
          }

          final locations = snapshot.data!;
          final maxViews = locations.first['count'] as int;

          return Column(
            children: locations.map((loc) {
              final count = loc['count'] as int;
              final percent = maxViews > 0 ? count / maxViews : 0.0;
              final city = loc['city'] as String;

              String formattedViews = count.toString();
              if (count >= 1000) {
                formattedViews = '${(count / 1000).toStringAsFixed(1)}k';
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(city, style: const TextStyle(color: Colors.white)),
                        Text(formattedViews, style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: percent,
                      backgroundColor: Colors.white10,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryGold),
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
