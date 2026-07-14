import 'package:flutter/material.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/constants/breakpoints.dart';
import '../widgets/escort_profile_app_bar.dart';
import '../widgets/escort_profile_header.dart';
import '../widgets/escort_profile_actions.dart';
import '../widgets/escort_profile_details.dart';
import '../widgets/escort_profile_gallery.dart';
import '../widgets/escort_profile_services.dart';
import '../widgets/escort_profile_rates.dart';
import '../widgets/escort_profile_reviews.dart';
import '../widgets/escort_profile_bottom_bar.dart';

class EscortProfileScreen extends StatelessWidget {
  final Escort escort;

  const EscortProfileScreen({super.key, required this.escort});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width >= AppBreakpoints.tablet;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          EscortProfileAppBar(escort: escort, isWide: isWide),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? width * 0.15 : 16.0,
                vertical: 24.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EscortProfileHeader(escort: escort),
                  const SizedBox(height: 24),
                  EscortProfileActions(escort: escort),
                  const SizedBox(height: 32),
                  EscortProfileDetails(escort: escort),
                  const SizedBox(height: 32),
                  EscortProfileGallery(escort: escort),
                  const SizedBox(height: 32),
                  EscortProfileRates(escort: escort),
                  const SizedBox(height: 32),
                  EscortProfileServices(escort: escort),
                  if (escort.reviewsCount > 0) ...[
                    const SizedBox(height: 32),
                    EscortProfileReviews(reviewsCount: escort.reviewsCount),
                  ],
                  const SizedBox(height: 120), // Padding for bottom buttons
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: EscortProfileBottomBar(isWide: isWide, escort: escort),
    );
  }
}
