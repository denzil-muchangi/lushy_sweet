import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class PayoutHistory extends StatelessWidget {
  const PayoutHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _PayoutItem(date: 'Oct 24, 2023', amount: '450.00', status: 'Completed'),
        _PayoutItem(date: 'Oct 17, 2023', amount: '320.50', status: 'Completed'),
        _PayoutItem(date: 'Oct 10, 2023', amount: '580.00', status: 'Processing', isPending: true),
      ],
    );
  }
}

class _PayoutItem extends StatelessWidget {
  final String date;
  final String amount;
  final String status;
  final bool isPending;

  const _PayoutItem({
    required this.date,
    required this.amount,
    required this.status,
    this.isPending = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isPending ? Colors.orange.withOpacity(0.1) : Colors.green.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPending ? Icons.access_time : Icons.check,
              color: isPending ? Colors.orange : Colors.green,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text(status, style: TextStyle(color: isPending ? Colors.orange : Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Text(
            '+\$ $amount',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
