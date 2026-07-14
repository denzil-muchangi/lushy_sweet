import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:admin_app/core/theme/admin_theme.dart';
import 'package:shared/shared.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dashboard Overview', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text('Lushy Sweet / Admin Panel', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              Row(
                children: [
                  _buildQuickAction(context, Icons.person_add_outlined, 'New Escort'),
                  const SizedBox(width: 12),
                  _buildQuickAction(context, Icons.post_add, 'Post Alert'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          const _StatsGrid(),
          const SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(flex: 2, child: _RevenueReport()),
              const SizedBox(width: 24),
              const Expanded(flex: 1, child: _VerificationList()),
            ],
          ),
          const SizedBox(height: 32),
          const _RecentAdsTable(),
        ],
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, IconData icon, String label) {
    return OutlinedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AdminTheme.primaryBlue,
        side: const BorderSide(color: AdminTheme.primaryBlue),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 4;
        if (constraints.maxWidth < 600) crossAxisCount = 1;
        else if (constraints.maxWidth < 1100) crossAxisCount = 2;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          childAspectRatio: 1.8,
          children: const [
            _StatCard(
              title: 'Total Escorts',
              value: '1,240',
              increase: '12%',
              gradient: [Color(0xFFBB86FC), Color(0xFF9B51E0)],
              icon: Icons.people_outline,
            ),
            _StatCard(
              title: 'Active Ads',
              value: '856',
              increase: '5%',
              gradient: [Color(0xFF4AC7ED), Color(0xFF2F80ED)],
              icon: Icons.ads_click,
            ),
            _StatCard(
              title: 'Pending Verifications',
              value: '42',
              increase: '18%',
              isWarning: true,
              gradient: [Color(0xFFF2C94C), Color(0xFFF2994A)],
              icon: Icons.verified_user_outlined,
            ),
            _StatCard(
              title: 'Total Revenue',
              value: '\$14,250',
              increase: '22%',
              gradient: [Color(0xFF81E5B4), Color(0xFF27AE60)],
              icon: Icons.monetization_on_outlined,
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value, increase;
  final List<Color> gradient;
  final IconData icon;
  final bool isWarning;

  const _StatCard({
    required this.title,
    required this.value,
    required this.increase,
    required this.gradient,
    required this.icon,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradient.last.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Icon(icon, color: Colors.white.withValues(alpha: 0.5), size: 32),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '+$increase this month',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RevenueReport extends StatelessWidget {
  const _RevenueReport();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Revenue Analytics', style: Theme.of(context).textTheme.titleLarge),
                DropdownButton<String>(
                  value: 'Monthly',
                  underline: const SizedBox(),
                  items: ['Weekly', 'Monthly', 'Yearly'].map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (_) {},
                ),
              ],
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          if (value.toInt() >= 0 && value.toInt() < days.length) {
                            return Text(days[value.toInt()], style: const TextStyle(fontSize: 12, color: Colors.grey));
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 3),
                        FlSpot(1, 4),
                        FlSpot(2, 3.5),
                        FlSpot(3, 5),
                        FlSpot(4, 4),
                        FlSpot(5, 7),
                        FlSpot(6, 6),
                      ],
                      isCurved: true,
                      color: AdminTheme.primaryBlue,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AdminTheme.primaryBlue.withValues(alpha: 0.1),
                      ),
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

class _VerificationList extends StatelessWidget {
  const _VerificationList();

  @override
  Widget build(BuildContext context) {
    final verificationService = SharedVerificationService();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pending Verifications', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            StreamBuilder<List<VerificationRequestModel>>(
              stream: verificationService.getPendingRequests(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final requests = snapshot.data ?? [];
                if (requests.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('No pending requests', style: TextStyle(color: Colors.grey)),
                  );
                }
                return Column(
                  children: requests.take(5).map((request) => _VerificationItem(request: request)).toList(),
                );
              },
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {},
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('View All Requests'),
                  Icon(Icons.chevron_right, size: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerificationItem extends StatelessWidget {
  final VerificationRequestModel request;
  const _VerificationItem({required this.request});

  @override
  Widget build(BuildContext context) {
    final timeAgo = DateFormat.jm().format(request.createdAt);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AdminTheme.primaryBlue.withValues(alpha: 0.1),
            child: Text(
              request.userName.isNotEmpty ? request.userName[0].toUpperCase() : 'U',
              style: const TextStyle(color: AdminTheme.primaryBlue, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(request.userName, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(timeAgo, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_red_eye_outlined, color: AdminTheme.primaryBlue, size: 20),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => _VerificationDetailDialog(request: request),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _VerificationDetailDialog extends StatefulWidget {
  final VerificationRequestModel request;
  const _VerificationDetailDialog({required this.request});

  @override
  State<_VerificationDetailDialog> createState() => _VerificationDetailDialogState();
}

class _VerificationDetailDialogState extends State<_VerificationDetailDialog> {
  bool _isLoading = false;
  final _verificationService = SharedVerificationService();

  Future<void> _handleAction(VerificationStatus status) async {
    setState(() => _isLoading = true);
    try {
      String? reason;
      if (status == VerificationStatus.rejected) {
        // Simple prompt for reason
        reason = await showDialog<String>(
          context: context,
          builder: (context) {
            final controller = TextEditingController();
            return AlertDialog(
              title: const Text('Rejection Reason'),
              content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Enter reason')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Confirm')),
              ],
            );
          },
        );
        if (reason == null) {
          setState(() => _isLoading = false);
          return;
        }
      }

      await _verificationService.updateRequestStatus(widget.request.userId, status, rejectionReason: reason);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Verification: ${widget.request.userName}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('ID Card:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Image.network(widget.request.idImageUrl, height: 200, fit: BoxFit.contain),
            const SizedBox(height: 16),
            const Text('Selfie:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Image.network(widget.request.selfieImageUrl, height: 200, fit: BoxFit.contain),
          ],
        ),
      ),
      actions: [
        if (_isLoading)
          const CircularProgressIndicator()
        else ...[
          TextButton(
            onPressed: () => _handleAction(VerificationStatus.rejected),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reject'),
          ),
          ElevatedButton(
            onPressed: () => _handleAction(VerificationStatus.approved),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            child: const Text('Approve'),
          ),
        ]
      ],
    );
  }
}

class _RecentAdsTable extends StatelessWidget {
  const _RecentAdsTable();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Ad Placements', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
                4: FlexColumnWidth(1),
              },
              children: [
                const TableRow(
                  children: [
                    Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Ad Title', style: TextStyle(fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('User', style: TextStyle(fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Views', style: TextStyle(fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Action', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                ),
                _buildAdRow('VIP Weekend Special', 'Jane Smith', 'Active', '1.2k'),
                _buildAdRow('Luxury Photography', 'Alice Brown', 'Pending', '0'),
                _buildAdRow('Evening Escort Service', 'Bella Thorne', 'Active', '850'),
                _buildAdRow('Private Party Hosting', 'Scarlett J.', 'Active', '2.1k'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  TableRow _buildAdRow(String title, String user, String status, String views) {
    return TableRow(
      children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(title)),
        Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(user)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Chip(
            label: Text(status, style: const TextStyle(fontSize: 10, color: Colors.white)),
            backgroundColor: status == 'Active' ? Colors.green : Colors.orange,
            padding: EdgeInsets.zero,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(views)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
        ),
      ],
    );
  }
}
