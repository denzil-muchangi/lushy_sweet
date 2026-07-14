import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../../../../shared/widgets/profile_card.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/constants/breakpoints.dart';

class FeaturedSection extends StatelessWidget {
  const FeaturedSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isDesktop = width >= AppBreakpoints.desktop;
    final bool isTablet = width >= AppBreakpoints.tablet && width < AppBreakpoints.desktop;

    final double sectionHeight = isDesktop ? 400 : (isTablet ? 340 : 280);
    final double cardWidth = isDesktop ? 280 : (isTablet ? 230 : 190);

    final SharedAdService adService = SharedAdService();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: adService.getFeaturedEscorts(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          // Fallback to general escorts if none are marked high-end
          return StreamBuilder<List<Map<String, dynamic>>>(
            stream: adService.getEscorts(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();
              return _buildList(context, snapshot.data!, isDesktop, isTablet, sectionHeight, cardWidth);
            },
          );
        }

        return _buildList(context, snapshot.data!, isDesktop, isTablet, sectionHeight, cardWidth);
      }
    );
  }

  Widget _buildList(BuildContext context, List<Map<String, dynamic>> data, bool isDesktop, bool isTablet, double sectionHeight, double cardWidth) {
    final profiles = data
        .map((d) => Escort.fromFirestore(d['id'], d))
        .where((p) => p.professionalProfile != null && p.professionalProfile!.isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, isDesktop ? 32 : 20, 16, 12),
          child: Text(
            'Featured Profiles',
            style: TextStyle(
              fontSize: isDesktop ? 24 : 19,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: const Color(0xFFE2B259),
            ),
          ),
        ),
        SizedBox(
          height: sectionHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              return Container(
                width: cardWidth,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: ProfileCard(
                  escort: profiles[index],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
