import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../logic/providers/user_provider.dart';
import '../screens/edit_profile_screen.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final firebaseUser = SharedAuthService().currentUser;
    final user = userProvider.userModel;
    
    // Fallback logic: Firestore -> Auth Profile -> Guest
    final displayName = user?.displayName ?? 
                       firebaseUser?.displayName ?? 
                       (firebaseUser?.email != null ? firebaseUser!.email!.split('@')[0] : 'Guest User');
    
    final email = user?.email ?? firebaseUser?.email ?? 'Sign in to sync your profile';
    
    final photoUrl = userProvider.effectivePhotoUrl ??
                    firebaseUser?.photoURL ?? 
                    'https://ui-avatars.com/api/?name=${displayName.replaceAll(' ', '+')}&background=E2B259&color=000';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: (user?.isGold ?? false) ? const Color(0xFFD4AF37) : const Color(0xFFE2B259), 
                    width: 2,
                  ),
                ),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                    );
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey[900],
                    backgroundImage: (!kIsWeb) ? NetworkImage(photoUrl) : null,
                    child: kIsWeb 
                      ? ClipOval(
                          child: Image.network(
                            photoUrl,
                            fit: BoxFit.cover,
                            width: 100,
                            height: 100,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.person, color: Colors.white24, size: 50),
                          ),
                        )
                      : null,
                  ),
                ),
              ),
              if (user?.isGold ?? false)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFD4AF37),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.workspace_premium, color: Colors.black, size: 16),
                  ),
                ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE2B259),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, color: Colors.black, size: 18),
                ),
              ),
            ],
          ),
          if (user?.role == 'escort' && user?.professionalProfile?['details']?['Name'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                'Stage Name: ${user!.professionalProfile!['details']!['Name']}',
                style: const TextStyle(color: Color(0xFFE2B259), fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                displayName,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.white70),
              ),
              if ((user?.isGold ?? false) || (user?.isVerified ?? false)) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.verified,
                  color: (user?.isGold ?? false) ? const Color(0xFFD4AF37) : const Color(0xFFE2B259),
                  size: 20,
                ),
              ],
            ],
          ),
          if (user?.username != null && user!.username!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '@${user.username}',
                style: TextStyle(color: Theme.of(context).colorScheme.primary.withOpacity(0.8), fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            email,
            style: const TextStyle(color: Colors.grey),
          ),
          if (user?.age != null || user?.gender != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (user?.age != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${user!.age} years',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ),
                if (user?.age != null && user?.gender != null) const SizedBox(width: 8),
                if (user?.gender != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      user!.gender!,
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ),
              ],
            ),
          ],
          if (user?.location != null && user!.location!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on_outlined, color: Colors.grey, size: 14),
                const SizedBox(width: 4),
                Text(
                  user.location!,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
          if (user?.phoneNumber != null && user!.phoneNumber!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.phone_outlined, color: Colors.grey, size: 14),
                const SizedBox(width: 4),
                Text(
                  user.phoneNumber!,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
