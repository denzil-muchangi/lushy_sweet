import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../escort/presentation/screens/escort_profile_screen.dart';
import '../../../../logic/providers/user_provider.dart';

class NearbyList extends StatelessWidget {
  const NearbyList({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final SharedAdService adService = SharedAdService();

    return SizedBox(
      height: 125,
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: adService.getEscorts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final data = snapshot.data ?? [];

          final List<Escort> nearbyEscorts = data
              .map((data) => Escort.fromFirestore(data['id'], data))
              .where((p) => p.professionalProfile != null && p.professionalProfile!.isNotEmpty)
              .toList();

          if (nearbyEscorts.isEmpty) {
            return const Center(child: Text('No profiles nearby', style: TextStyle(color: Colors.grey)));
          }

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: nearbyEscorts.length,
            itemBuilder: (context, index) {
              final escort = nearbyEscorts[index];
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
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFE2B259), width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 35,
                              backgroundColor: Colors.grey[900],
                              backgroundImage: (!kIsWeb && escort.imageUrl.startsWith('http')) 
                                ? NetworkImage(escort.imageUrl) 
                                : null,
                              child: (kIsWeb && escort.imageUrl.startsWith('http'))
                                ? ClipOval(
                                    child: Image.network(
                                      escort.imageUrl,
                                      fit: BoxFit.cover,
                                      width: 70,
                                      height: 70,
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(Icons.person, color: Colors.white24, size: 40),
                                    ),
                                  )
                                : (!escort.imageUrl.startsWith('http') 
                                    ? const Icon(Icons.person, color: Colors.white24, size: 40) 
                                    : null),
                            ),
                          ),
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                              child: const Icon(Icons.circle, color: Colors.green, size: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        escort.name,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        '0.${index + 1} miles',
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
