import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';
import '../widgets/summary_grid.dart';
import '../widgets/views_chart.dart';
import '../widgets/interaction_breakdown.dart';
import '../widgets/location_stats.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _analyticsService = SharedAnalyticsService();
  Map<String, dynamic>? _summary;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final uid = context.read<UserProvider>().userModel?.uid;
    if (uid == null) return;

    try {
      final summary = await _analyticsService.getEscortSummary(uid);
      if (mounted) {
        setState(() {
          _summary = summary;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final uid = userProvider.userModel?.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ANALYTICS',
          style: GoogleFonts.cinzel(
            color: AppTheme.primaryGold,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _fetchData,
            icon: const Icon(Icons.refresh, size: 20, color: AppTheme.primaryGold),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SummaryGrid(summary: _summary),
                const SizedBox(height: 24),
                _AnalyticsHeader(title: 'Profile Views (Last 7 Days)'),
                const SizedBox(height: 16),
                ViewsChart(escortId: uid),
                const SizedBox(height: 24),
                _AnalyticsHeader(title: 'Interaction Distribution'),
                const SizedBox(height: 16),
                InteractionBreakdown(summary: _summary),
                const SizedBox(height: 24),
                _AnalyticsHeader(title: 'Top Locations'),
                const SizedBox(height: 16),
                LocationStats(escortId: uid),
                const SizedBox(height: 100),
              ],
            ),
          ),
    );
  }
}

class _AnalyticsHeader extends StatelessWidget {
  final String title;
  const _AnalyticsHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.cinzel(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
