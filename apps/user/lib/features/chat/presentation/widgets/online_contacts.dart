import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../escort/presentation/screens/escort_profile_screen.dart';

class OnlineContacts extends StatelessWidget {
  const OnlineContacts({super.key});

  @override
  Widget build(BuildContext context) {
    final SharedAdService adService = SharedAdService();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: adService.getEscorts(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final profiles = snapshot.data!.map((d) => Escort.fromFirestore(d['id'], d)).toList();

        return SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              final escort = profiles[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EscortProfileScreen(escort: escort),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundImage: NetworkImage(escort.imageUrl),
                          ),
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              height: 10,
                              width: 10,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF0F0F12), width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        escort.name,
                        style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
