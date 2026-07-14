import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/admin_theme.dart';

class ChartsScreen extends StatelessWidget {
  const ChartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Morris Chart', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('Admin / Charts / Morris Chart', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 32),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _LineChartCard()),
              SizedBox(width: 24),
              Expanded(child: _DonutChartCard()),
              SizedBox(width: 24),
              Expanded(child: _BarChartCard()),
            ],
          ),
          const SizedBox(height: 32),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _AreaChartCard()),
              SizedBox(width: 24),
              Expanded(child: _ColumnChartCard()),
            ],
          ),
        ],
      ),
    );
  }
}

class _LineChartCard extends StatelessWidget {
  const _LineChartCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Line Chart', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 1), FlSpot(1, 3), FlSpot(2, 10), FlSpot(3, 7), FlSpot(4, 12), FlSpot(5, 18), FlSpot(6, 5),
                      ],
                      isCurved: true,
                      color: const Color(0xFF1E3A8A),
                      barWidth: 2,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutChartCard extends StatelessWidget {
  const _DonutChartCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Donut Chart', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 0,
                  centerSpaceRadius: 40,
                  sections: [
                    PieChartSectionData(color: Colors.orange, value: 30, title: '30%', radius: 40, showTitle: true),
                    PieChartSectionData(color: Colors.blue, value: 15, title: '15%', radius: 40, showTitle: true),
                    PieChartSectionData(color: Colors.green, value: 15, title: '15%', radius: 40, showTitle: true),
                    PieChartSectionData(color: Colors.lightBlue, value: 40, title: '40%', radius: 40, showTitle: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarChartCard extends StatelessWidget {
  const _BarChartCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bar Chart', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 8, color: Colors.blue, width: 8)]),
                    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 10, color: Colors.blue, width: 8)]),
                    BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 14, color: Colors.blue, width: 8)]),
                    BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 15, color: Colors.blue, width: 8)]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AreaChartCard extends StatelessWidget {
  const _AreaChartCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Area Chart', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 3), FlSpot(1, 4), FlSpot(2, 3.5), FlSpot(3, 5), FlSpot(4, 4.5), FlSpot(5, 6),
                      ],
                      isCurved: true,
                      color: Colors.teal.withOpacity(0.5),
                      barWidth: 0,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: true, color: Colors.teal.withOpacity(0.3)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColumnChartCard extends StatelessWidget {
  const _ColumnChartCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Column Chart', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 12, color: Colors.grey.shade300, width: 12)]),
                    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 15, color: Colors.grey.shade300, width: 12)]),
                    BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 10, color: Colors.grey.shade300, width: 12)]),
                    BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 14, color: Colors.grey.shade300, width: 12)]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
