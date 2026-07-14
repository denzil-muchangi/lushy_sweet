import 'package:flutter/material.dart';

class VerificationStepTile extends StatelessWidget {
  final String step;
  final String title;
  final String subtitle;
  final String status;
  final bool isDone;

  const VerificationStepTile({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.status,
    this.isDone = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1D),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: isDone ? Colors.green : Colors.grey[800],
            child: isDone
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : Text(step, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Text(
            status,
            style: TextStyle(
              color: isDone ? Colors.green : Colors.orange,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
