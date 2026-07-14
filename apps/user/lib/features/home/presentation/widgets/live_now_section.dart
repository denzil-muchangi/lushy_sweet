import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../escort/presentation/screens/escort_profile_screen.dart';
import '../../../../logic/providers/user_provider.dart';

class LiveNowSection extends StatelessWidget {
  const LiveNowSection({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width >= AppBreakpoints.tablet;
    final double avatarRadius = isWide ? 40 : 30;
    final double sectionHeight = isWide ? 130 : 95;

    final SharedAdService adService = SharedAdService();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: adService.getEscorts(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final data = snapshot.data!;

        final profiles = data
            .map((d) => Escort.fromFirestore(d['id'], d))
            .where((p) => p.professionalProfile != null && p.professionalProfile!.isNotEmpty)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, isWide ? 24 : 16, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.circle, color: Colors.red, size: 8),
                  const SizedBox(width: 8),
                  Text('LIVE NOW', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: isWide ? 15 : 13)),
                ],
              ),
            ),
            SizedBox(
              height: sectionHeight,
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
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFE2B259), width: 2),
                            ),
                            child: CircleAvatar(
                              radius: avatarRadius,
                              backgroundColor: Colors.grey[900],
                              child: ClipOval(
                                child: Image.network(
                                  escort.imageUrl,
                                  fit: BoxFit.cover,
                                  width: avatarRadius * 2,
                                  height: avatarRadius * 2,
                                  errorBuilder: (context, error, stackTrace) => 
                                    const Icon(Icons.person, color: Colors.white24),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            escort.name,
                            style: TextStyle(fontSize: isWide ? 12 : 10, color: Colors.grey, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }
    );
  }
}
