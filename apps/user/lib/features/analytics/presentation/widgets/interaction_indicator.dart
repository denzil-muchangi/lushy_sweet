import 'package:flutter/material.dart';

class InteractionIndicator extends StatelessWidget {
  final String label;
  final double percentage;
  final IconData icon;
  final Color color;

  const InteractionIndicator({
    super.key,
    required this.label,
    required this.percentage,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 60,
          width: 60,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: percentage / 100,
                strokeWidth: 4,
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
              Center(
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${percentage.toInt()}%',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 10),
        ),
      ],
    );
  }
}
