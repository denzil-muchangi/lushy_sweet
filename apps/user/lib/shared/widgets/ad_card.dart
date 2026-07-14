import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared/shared.dart';
import '../models/escort_model.dart';
import '../../features/escort/presentation/screens/escort_profile_screen.dart';

class AdCard extends StatelessWidget {
  final Map<String, dynamic> ad;
  const AdCard({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    final SharedAuthService authService = SharedAuthService();
    final String userId = ad['userId'] ?? '';

    return FutureBuilder<UserModel?>(
      future: authService.getUserProfile(userId),
      builder: (context, snapshot) {
        final user = snapshot.data;
        
        // Privacy: If the user doesn't exist or isn't an escort, don't show the ad
        // This satisfies "if they have no escort account details dont create an ad/show for latest posting"
        if (snapshot.connectionState == ConnectionState.done && (user == null || user.role != 'escort')) {
          return const SizedBox.shrink();
        }

        // Use professional details from user profile for privacy and consistency
        final name = user?.displayName ?? ad['name'] ?? 'Escort';
        final imageUrl = user?.effectivePhotoUrl ?? 
                        ((ad['images'] as List?)?.isNotEmpty == true ? ad['images'][0] : 'https://placehold.co/400x300/212121/gold?text=Ad+Image');
        
        final city = ad['city'] ?? 'Unknown';
        final rate = ad['rate'] != null ? '\$${ad['rate']}/hr' : 'Inquire for rate';

        return GestureDetector(
          onTap: () {
            // Pass the user's latest professional identity to the profile screen
            final escort = user != null 
              ? Escort.fromFirestore(user.uid, user.toFirestore())
              : Escort.fromFirestore(ad['userId'] ?? '', {
                  ...ad,
                  'professionalProfile': {
                    ...(ad['professionalProfile'] as Map<String, dynamic>? ?? {}),
                    'details': {
                      'Name': ad['name'],
                      'City': ad['city'],
                      'Age': ad['age']?.toString(),
                    },
                    'gallery': ad['images'],
                    'rates': {
                      '1 Hour (In-call)': ad['rate'],
                      'currency': 'USD',
                    }
                  }
                });
            
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EscortProfileScreen(escort: escort),
              ),
            );
          },
          child: Container(
            width: 160,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1D),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: kIsWeb
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: Colors.grey[900],
                            child: const Icon(Icons.image_not_supported, color: Colors.white10),
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          placeholder: (context, url) => Container(color: Colors.grey[900]),
                          errorWidget: (context, url, error) => const Icon(Icons.image_not_supported),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFE2B259)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        city,
                        style: const TextStyle(color: Colors.grey, fontSize: 10),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rate,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
