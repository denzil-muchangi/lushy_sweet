import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared/shared.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/profile_card.dart';

class CategoryProfilesScreen extends StatelessWidget {
  final String categoryName;

  const CategoryProfilesScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    final SharedAdService adService = SharedAdService();
    final width = MediaQuery.of(context).size.width;
    int crossAxisCount = 2;
    if (width >= AppBreakpoints.desktop) {
      crossAxisCount = 4;
    } else if (width >= AppBreakpoints.tablet) {
      crossAxisCount = 3;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          categoryName.toUpperCase(),
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: AppTheme.primaryGold,
          ),
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: adService.getEscorts(), // In a real app, filter by category
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<Escort> allProfiles = (snapshot.data ?? []).map((data) {
            return Escort.fromFirestore(data['id'], data);
          }).toList();

          // Filter by category if possible
          List<Escort> profiles = allProfiles;
          if (categoryName == 'Elite') {
            profiles = allProfiles.where((p) => p.isHighEnd || p.isVerified).toList();
          } else if (categoryName == 'New Girls') {
            // For now just show all, but in real app we'd sort by createdAt
            profiles = allProfiles;
          } else if (categoryName != 'Trending' && categoryName != 'Nearby') {
            // Check if service is in professionalProfile
            profiles = allProfiles.where((p) {
              final services = p.professionalProfile?['services'] as Map<String, dynamic>?;
              return services?[categoryName] == true;
            }).toList();
          }

          if (profiles.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_off_outlined, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No profiles found for $categoryName',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: 0.7,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              return ProfileCard(escort: profiles[index]);
            },
          );
        },
      ),
    );
  }
}
