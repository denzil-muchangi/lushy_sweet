import 'package:flutter/material.dart';

class PaymentCard extends StatelessWidget {
  final String type;
  final String last4;
  final String? subtitle;
  final String? expiry;
  final IconData? icon;
  final bool isDefault;

  const PaymentCard({
    super.key,
    required this.type,
    required this.last4,
    this.subtitle,
    this.expiry,
    this.icon,
    this.isDefault = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDefault ? const Color(0xFFE2B259) : Colors.white10),
      ),
      child: Row(
        children: [
          Icon(
            icon ?? Icons.credit_card,
            color: const Color(0xFFE2B259),
            size: 32,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$type • $last4', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle ?? 'Expires $expiry', style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          if (isDefault)
            const Text(
              'DEFAULT',
              style: TextStyle(color: Color(0xFFE2B259), fontSize: 10, fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }
}
