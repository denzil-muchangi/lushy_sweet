import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/nearby_list.dart';
import '../widgets/mood_grid.dart';
import '../widgets/recent_ads_list.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/search_bar.dart';
import '../../../map/presentation/screens/map_screen.dart';
import 'category_profiles_screen.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'DISCOVER',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MapScreen()),
              );
            },
            icon: const Icon(Icons.map_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CustomSearchBar(hintText: 'Search by name, city or service...'),
            SectionHeader(
              title: 'Nearby Profiles',
              action: 'See Map',
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MapScreen()),
                );
              },
            ),
            const NearbyList(),
            const SectionHeader(title: 'Explore Categories'),
            const MoodGrid(),
            SectionHeader(
              title: 'Latest Postings',
              action: 'View All',
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CategoryProfilesScreen(
                      categoryName: 'Trending',
                    ),
                  ),
                );
              },
            ),
            const RecentAdsList(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
