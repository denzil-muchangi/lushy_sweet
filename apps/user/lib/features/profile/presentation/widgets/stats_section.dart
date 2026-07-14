import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../logic/providers/user_provider.dart';
import '../screens/saved_profiles_screen.dart';
import '../screens/my_reviews_screen.dart';
import '../../../referral/presentation/screens/referral_screen.dart';

class StatsSection extends StatelessWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    final user = provider.userModel;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          if (provider.isClient)
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SavedProfilesScreen()),
                );
              },
              child: StatItem(label: 'Favorites', value: provider.favoriteIds.length.toString()),
            ),
          if (provider.isEscort)
            StatItem(label: 'Views', value: user?.viewsCount.toString() ?? '0'),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyReviewsScreen()),
              );
            },
            child: StatItem(label: 'Reviews', value: user?.reviewsCount.toString() ?? '0'),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReferralScreen()),
              );
            },
            child: StatItem(label: 'Points', value: user?.points.toString() ?? '0'),
          ),
        ],
      ),
    );
  }
}

class StatItem extends StatelessWidget {
  final String label;
  final String value;
  const StatItem({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFE2B259)),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
    );
  }
}
