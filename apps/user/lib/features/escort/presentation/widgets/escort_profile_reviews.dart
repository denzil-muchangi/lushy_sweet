import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';

class EscortProfileReviews extends StatelessWidget {
  final int reviewsCount;
  final double rating;

  const EscortProfileReviews({
    super.key,
    this.reviewsCount = 0,
    this.rating = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'REVIEWS',
              style: GoogleFonts.cinzel(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            Row(
              children: [
                const Icon(Icons.star, color: AppTheme.primaryGold, size: 18),
                const SizedBox(width: 4),
                Text(
                  '${rating > 0 ? rating.toStringAsFixed(1) : "New"} ($reviewsCount reviews)',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        // In a real app, we would list the actual reviews here
        const _ReviewItem(),
      ],
    );
  }
}

class _ReviewItem extends StatelessWidget {
  const _ReviewItem();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('James W.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              Row(
                children: [
                  Icon(Icons.star, color: Colors.amber, size: 14),
                  Icon(Icons.star, color: Colors.amber, size: 14),
                  Icon(Icons.star, color: Colors.amber, size: 14),
                  Icon(Icons.star, color: Colors.amber, size: 14),
                  Icon(Icons.star, color: Colors.amber, size: 14),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Incredible evening. Very professional, elegant, and a great conversationalist. Would highly recommend.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 8),
          const Text('2 weeks ago', style: TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }
}
