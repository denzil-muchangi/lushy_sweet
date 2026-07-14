import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../logic/providers/user_provider.dart';
import '../widgets/nav_bar_item.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../escort/presentation/screens/escort_home_screen.dart';
import '../../../discover/presentation/screens/discover_screen.dart';
import '../../../chat/presentation/screens/chats_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../profile/presentation/screens/saved_profiles_screen.dart';
import '../../../profile/presentation/screens/my_ads_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final Set<int> _loadedIndices = {0};

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    final double width = MediaQuery.of(context).size.width;
    final bool isWide = width >= AppBreakpoints.tablet;

    // Track which indices have been visited to lazy-load them in the IndexedStack
    _loadedIndices.add(provider.currentIndex);

    final screens = _getScreens(provider.role, provider.currentIndex);
    // Defensive check: ensure index is within range of children
    final int safeIndex = provider.currentIndex < screens.length ? provider.currentIndex : 0;

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: screens,
      ),
      bottomNavigationBar: isWide
          ? null
          : StreamBuilder<int>(
              stream: SharedNotificationService().getUnreadCount(provider.userModel?.uid ?? ''),
              builder: (context, snapshot) {
                final int unreadCount = snapshot.data ?? 0;
                return BottomAppBar(
                  color: AppTheme.surfaceDark,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _getBottomNavItems(context, provider, unreadCount),
                  ),
                );
              },
            ),
    );
  }

  List<Widget> _getScreens(UserRole role, int currentIndex) {
    if (role == UserRole.escort) {
      return [
        _buildLazyScreen(0, const EscortHomeScreen()),
        _buildLazyScreen(1, const MyAdsScreen()),
        _buildLazyScreen(2, const ChatsScreen()),
        _buildLazyScreen(3, const ProfileScreen()),
      ];
    }
    return [
      _buildLazyScreen(0, const HomeScreen()),
      _buildLazyScreen(1, const DiscoverScreen()),
      _buildLazyScreen(2, const SavedProfilesScreen()),
      _buildLazyScreen(3, const ChatsScreen()),
      _buildLazyScreen(4, const ProfileScreen()),
    ];
  }

  Widget _buildLazyScreen(int index, Widget screen) {
    if (_loadedIndices.contains(index)) {
      return screen;
    }
    return const SizedBox.shrink();
  }

  List<Widget> _getBottomNavItems(BuildContext context, UserProvider provider, int unreadCount) {
    if (provider.isEscort) {
      return [
        NavBarItem(
          icon: Icons.dashboard,
          label: 'home'.tr(context),
          isSelected: provider.currentIndex == 0,
          onTap: () => provider.setIndex(0),
        ),
        NavBarItem(
          icon: Icons.ads_click,
          label: 'ads'.tr(context),
          isSelected: provider.currentIndex == 1,
          onTap: () => provider.setIndex(1),
        ),
        NavBarItem(
          icon: Icons.chat_bubble_rounded,
          label: 'chats'.tr(context),
          isSelected: provider.currentIndex == 2,
          onTap: () => provider.setIndex(2),
        ),
        NavBarItem(
          icon: Icons.person_rounded,
          label: 'me'.tr(context),
          isSelected: provider.currentIndex == 3,
          onTap: () => provider.setIndex(3),
          badgeCount: unreadCount,
        ),
      ];
    }
    return [
      NavBarItem(
        icon: Icons.home_filled,
        label: 'home'.tr(context),
        isSelected: provider.currentIndex == 0,
        onTap: () => provider.setIndex(0),
      ),
      NavBarItem(
        icon: Icons.explore_rounded,
        label: 'discover'.tr(context),
        isSelected: provider.currentIndex == 1,
        onTap: () => provider.setIndex(1),
      ),
      NavBarItem(
        icon: Icons.favorite_rounded,
        label: 'saved'.tr(context),
        isSelected: provider.currentIndex == 2,
        onTap: () => provider.setIndex(2),
      ),
      NavBarItem(
        icon: Icons.chat_bubble_rounded,
        label: 'chats'.tr(context),
        isSelected: provider.currentIndex == 3,
        onTap: () => provider.setIndex(3),
      ),
      NavBarItem(
        icon: Icons.person_rounded,
        label: 'me'.tr(context),
        isSelected: provider.currentIndex == 4,
        onTap: () => provider.setIndex(4),
        badgeCount: unreadCount,
      ),
    ];
  }
}
