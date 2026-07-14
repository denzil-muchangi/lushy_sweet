import 'package:flutter/material.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/theme/app_theme.dart';

class EscortProfileServices extends StatelessWidget {
  final Escort escort;
  const EscortProfileServices({super.key, required this.escort});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> services = escort.professionalProfile?['services'] ?? {
      'Dinner Date': true,
      'Travel Companion': true,
      'Massage': false,
    };

    final activeServices = services.entries
        .where((e) => e.value == true)
        .map((e) => e.key)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SERVICES',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: activeServices.map((service) => _buildServiceChip(service)).toList(),
        ),
      ],
    );
  }

  Widget _buildServiceChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: AppTheme.primaryGold, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
