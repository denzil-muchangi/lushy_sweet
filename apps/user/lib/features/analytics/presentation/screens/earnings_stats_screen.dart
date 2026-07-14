import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/wallet_card.dart';
import '../widgets/revenue_chart.dart';
import '../widgets/payout_history.dart';
import '../widgets/performance_metrics.dart';

class EarningsStatsScreen extends StatelessWidget {
  const EarningsStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'EARNINGS & STATS',
          style: GoogleFonts.cinzel(
            color: AppTheme.primaryGold,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const WalletCard(),
            const SizedBox(height: 24),
            Text(
              'REVENUE TREND',
              style: GoogleFonts.cinzel(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const RevenueChart(),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'RECENT PAYOUTS',
                  style: GoogleFonts.cinzel(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All', style: TextStyle(color: AppTheme.primaryGold)),
                ),
              ],
            ),
            const PayoutHistory(),
            const SizedBox(height: 24),
            const PerformanceMetrics(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
