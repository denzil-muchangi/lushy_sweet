import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../../../../shared/widgets/ad_card.dart';

class RecentAdsList extends StatelessWidget {
  const RecentAdsList({super.key});

  @override
  Widget build(BuildContext context) {
    final SharedAdService adService = SharedAdService();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: adService.getRecentAds(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(),
          ));
        }

        final ads = snapshot.data ?? [];

        if (ads.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Text('No recent ads found', style: TextStyle(color: Colors.grey)),
            ),
          );
        }

        return SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: ads.length,
            itemBuilder: (context, index) {
              return AdCard(ad: ads[index]);
            },
          ),
        );
      },
    );
  }
}
