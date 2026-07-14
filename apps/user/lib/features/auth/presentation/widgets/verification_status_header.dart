import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

class VerificationStatusHeader extends StatelessWidget {
  final VerificationStatus? status;

  const VerificationStatusHeader({super.key, this.status});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case VerificationStatus.approved:
        statusColor = Colors.green;
        statusText = 'VERIFIED';
        statusIcon = Icons.verified;
        break;
      case VerificationStatus.rejected:
        statusColor = Colors.red;
        statusText = 'REJECTED';
        statusIcon = Icons.error_outline;
        break;
      case VerificationStatus.pending:
        statusColor = const Color(0xFFE2B259);
        statusText = 'PENDING REVIEW';
        statusIcon = Icons.hourglass_empty_rounded;
        break;
      default:
        statusColor = Colors.grey;
        statusText = 'NOT VERIFIED';
        statusIcon = Icons.no_accounts_outlined;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: statusColor,
            child: Icon(statusIcon, color: Colors.black, size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Status',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  statusText,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: statusColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
