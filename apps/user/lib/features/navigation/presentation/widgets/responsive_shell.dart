import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../logic/providers/user_provider.dart';

class ResponsiveShell extends StatelessWidget {
  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;

  const ResponsiveShell({
    super.key,
    required this.child,
    required this.navigatorKey,
  });

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isWide = width >= AppBreakpoints.tablet;

    if (!isWide) return child;

    final provider = context.watch<UserProvider>();
    final bool isDesktop = width >= AppBreakpoints.desktop;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: isDesktop,
            minExtendedWidth: 200,
            backgroundColor: AppTheme.surfaceDark,
            selectedIndex: provider.currentIndex,
            onDestinationSelected: (index) {
              provider.setIndex(index);
              navigatorKey.currentState?.popUntil((route) => route.isFirst);
            },
            labelType: isDesktop ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            selectedIconTheme: const IconThemeData(color: AppTheme.primaryGold, size: 28),
            unselectedIconTheme: const IconThemeData(color: Colors.grey, size: 24),
            selectedLabelTextStyle: const TextStyle(color: AppTheme.primaryGold, fontSize: 14, fontWeight: FontWeight.bold),
            unselectedLabelTextStyle: const TextStyle(color: Colors.grey, fontSize: 14),
            leading: Column(
              children: [
                const SizedBox(height: 24),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isDesktop ? 20.0 : 8.0),
                  child: Row(
                    mainAxisAlignment: isDesktop ? MainAxisAlignment.start : MainAxisAlignment.center,
                    children: [
                      Text(
                        isDesktop ? 'LUSHY SWEET' : 'LS',
                        style: GoogleFonts.cinzel(
                          color: AppTheme.primaryGold,
                          fontWeight: FontWeight.bold,
                          fontSize: isDesktop ? 20 : 24,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
            destinations: _getNavDestinations(provider.role),
          ),
          const VerticalDivider(thickness: 1, width: 1, color: Colors.white10),
          Expanded(child: child),
        ],
      ),
    );
  }

  List<NavigationRailDestination> _getNavDestinations(UserRole role) {
    if (role == UserRole.escort) {
      return const [
        NavigationRailDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: Text('Home'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.ads_click),
          selectedIcon: Icon(Icons.ads_click),
          label: Text('My Ads'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.chat_bubble_outline_rounded),
          selectedIcon: Icon(Icons.chat_bubble_rounded),
          label: Text('Chats'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: Text('Me'),
        ),
      ];
    }
    return const [
      NavigationRailDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_filled),
        label: Text('Home'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.explore_outlined),
        selectedIcon: Icon(Icons.explore_rounded),
        label: Text('Discover'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.favorite_outline_rounded),
        selectedIcon: Icon(Icons.favorite_rounded),
        label: Text('Saved'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.chat_bubble_outline_rounded),
        selectedIcon: Icon(Icons.chat_bubble_rounded),
        label: Text('Chats'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: Text('Me'),
      ),
    ];
  }
}
