import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';

class ViewsChart extends StatelessWidget {
  final String? escortId;
  const ViewsChart({super.key, this.escortId});

  @override
  Widget build(BuildContext context) {
    if (escortId == null) return const SizedBox.shrink();

    final analyticsService = SharedAnalyticsService();

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: analyticsService.getDailyViews(escortId!),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No data yet', style: TextStyle(color: Colors.grey)));
          }

          final data = snapshot.data!;
          final spots = <FlSpot>[];
          for (int i = 0; i < data.length; i++) {
            spots.add(FlSpot(i.toDouble(), (data[i]['count'] as num).toDouble()));
          }

          // If we have less than 7 days, we might want to pad it for a better looking chart
          // But for now let's just show what we have.

          return LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppTheme.primaryGold,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.primaryGold.withOpacity(0.1),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
