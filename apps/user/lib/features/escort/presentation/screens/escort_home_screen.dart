import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';
import '../../../../shared/models/escort_model.dart';
import 'escort_profile_screen.dart';
import 'professional_profile_screen.dart';
import '../../../profile/presentation/screens/my_ads_screen.dart';
import '../../../analytics/presentation/screens/analytics_screen.dart';
import '../../../booking/presentation/screens/my_bookings_screen.dart';

class EscortHomeScreen extends StatelessWidget {
  const EscortHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.userModel;

    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, user),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatsRow(user),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Quick Actions'),
                  const SizedBox(height: 16),
                  _buildQuickActions(context, userProvider),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Recent Performance'),
                  const SizedBox(height: 16),
                  _buildPerformanceCard(context),
                  const SizedBox(height: 32),
                  _buildProfilePreviewCard(context, user),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, UserModel user) {
    return SliverAppBar(
      expandedHeight: 120,
      backgroundColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        title: Text(
          'DASHBOARD',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: AppTheme.primaryGold,
            fontSize: 20,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.primaryGold.withOpacity(0.1),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
            );
          },
          icon: const Icon(Icons.analytics_outlined, color: AppTheme.primaryGold),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildStatsRow(UserModel user) {
    return Row(
      children: [
        Expanded(child: _buildStatCard('Profile Views', user.viewsCount.toString(), Icons.remove_red_eye_outlined)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Favorites', user.favoritesCount.toString(), Icons.favorite_border)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Points', user.points.toString(), Icons.stars_outlined)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryGold, size: 20),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: Colors.white70,
        fontSize: 14,
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, UserProvider provider) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 2.5,
      children: [
        _buildActionItem(
          context,
          'Post New Ad',
          Icons.add_box_outlined,
          () => provider.setIndex(1),
        ),
        _buildActionItem(
          context,
          'Edit Profile',
          Icons.edit_note_outlined,
          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfessionalProfileScreen())),
        ),
        _buildActionItem(
          context,
          provider.userModel?.isOnline == true ? 'Go Offline' : 'Go Online',
          provider.userModel?.isOnline == true ? Icons.wifi_tethering_off : Icons.wifi_tethering,
          () => provider.toggleOnlineStatus(),
          isHighlight: provider.userModel?.isOnline == true,
        ),
        _buildActionItem(
          context,
          'Messages',
          Icons.chat_bubble_outline,
          () => provider.setIndex(2),
        ),
        _buildActionItem(
          context,
          'My Bookings',
          Icons.calendar_month_outlined,
          () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBookingsScreen()));
          },
        ),
        _buildActionItem(
          context,
          'My Reviews',
          Icons.star_outline,
          () {},
        ),
      ],
    );
  }

  Widget _buildActionItem(BuildContext context, String label, IconData icon, VoidCallback onTap, {bool isHighlight = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isHighlight ? AppTheme.primaryGold : AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isHighlight ? Colors.transparent : Colors.white10),
        ),
        child: Row(
          children: [
            Icon(icon, color: isHighlight ? Colors.black : AppTheme.primaryGold, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isHighlight ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your profile is trending!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 4),
                Text('You received 45% more views this week.', style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AnalyticsScreen()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGold.withOpacity(0.1),
              foregroundColor: AppTheme.primaryGold,
              elevation: 0,
            ),
            child: const Text('DETAILS'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePreviewCard(BuildContext context, UserModel user) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Stack(
            children: [
              Image.network(
                user.escortPhotoUrl ?? user.photoUrl ?? 'https://placehold.co/400x200/212121/gold?text=Profile+Preview',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 200,
                  color: AppTheme.surfaceDark,
                  child: const Icon(Icons.person, size: 50, color: AppTheme.primaryGold),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('PUBLIC PREVIEW', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      Text('${user.age} yrs • ${user.location ?? 'Unknown'}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EscortProfileScreen(
                          escort: Escort.fromFirestore(user.uid, user.toFirestore()),
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(foregroundColor: AppTheme.primaryGold, side: const BorderSide(color: AppTheme.primaryGold)),
                  child: const Text('VIEW PROFILE'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
