import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../shared/widgets/profile_card.dart';
import '../../../../logic/providers/user_provider.dart';

class TrendingList extends StatelessWidget {
  const TrendingList({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final SharedAdService adService = SharedAdService();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: adService.getEscorts(), // Reusing getEscorts for simplicity in demo
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(),
          ));
        }

        final data = snapshot.data ?? [];

        final List<Escort> profiles = data.map((data) {
          return Escort.fromFirestore(data['id'], data);
        }).toList();

        if (profiles.isEmpty) {
          return const Center(child: Text('No trending profiles found', style: TextStyle(color: Colors.grey)));
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: profiles.length > 5 ? 5 : profiles.length,
          itemBuilder: (context, index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              height: 200,
              child: ProfileCard(
                escort: profiles[index],
              ),
            );
          },
        );
      },
    );
  }
}
