import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';
import 'package:lushy_sweet/features/notifications/presentation/screens/notifications_screen.dart';
import '../widgets/hero_section.dart';
import '../widgets/live_now_section.dart';
import '../widgets/quick_filters.dart';
import '../widgets/featured_section.dart';
import '../widgets/category_grid.dart';
import '../widgets/profiles_grid.dart';
import '../widgets/filter_drawer.dart';
import '../../models/filter_options.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String? _selectedFilter;
  FilterOptions _advancedFilters = FilterOptions();
  
  List<String> _availableLocations = [];
  List<String> _availableServices = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final photoUrl = userProvider.effectivePhotoUrl ?? 
                    'https://ui-avatars.com/api/?name=${(userProvider.userModel?.displayName ?? 'User').replaceAll(' ', '+')}&background=E2B259&color=000';

    return Scaffold(
      extendBodyBehindAppBar: true,
      endDrawer: FilterDrawer(
        initialFilters: _advancedFilters,
        availableLocations: _availableLocations,
        availableServices: _availableServices,
        onApply: (filters) {
          setState(() {
            _advancedFilters = filters;
          });
        },
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () {
              userProvider.setIndex(userProvider.isEscort ? 3 : 4);
            },
            child: CircleAvatar(
              backgroundImage: NetworkImage(photoUrl),
            ),
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.8),
                Colors.transparent,
              ],
            ),
          ),
        ),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'search_profiles'.tr(context),
                  hintStyle: const TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  // Implement search logic here
                },
              )
            : Text(
                SharedConstants.appName.toUpperCase(),
                style: GoogleFonts.cinzel(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
        actions: [
          if (userProvider.userModel?.role == 'escort')
            IconButton(
              onPressed: () => userProvider.toggleRole(),
              icon: Icon(userProvider.isEscort ? Icons.person : Icons.female, color: AppTheme.primaryGold),
              tooltip: userProvider.isEscort ? 'Switch to Client Mode' : 'Switch to Escort Mode',
            ),
          IconButton(
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
            icon: Icon(_isSearching ? Icons.close : Icons.search, color: Colors.white),
          ),
          if (userProvider.userModel != null)
            StreamBuilder<int>(
              stream: SharedNotificationService().getUnreadCount(userProvider.userModel!.uid),
              builder: (context, snapshot) {
                final count = snapshot.data ?? 0;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_none, color: Colors.white),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => NotificationsScreen()),
                        );
                      },
                    ),
                    if (count > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            count > 9 ? '9+' : '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          Builder(
            builder: (context) => Stack(
              children: [
                IconButton(
                  onPressed: () => Scaffold.of(context).openEndDrawer(),
                  icon: const Icon(Icons.tune_rounded, color: Colors.white),
                ),
                if (!_advancedFilters.isEmpty)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryGold,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HeroSection(),
            const LiveNowSection(),
            QuickFilters(
              selectedFilter: _selectedFilter,
              onFilterSelected: (filter) {
                setState(() {
                  if (_selectedFilter == filter) {
                    _selectedFilter = null;
                  } else {
                    _selectedFilter = filter;
                  }
                });
              },
            ),
            const FeaturedSection(),
            const CategoryGrid(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                _selectedFilter == null && _advancedFilters.isEmpty 
                    ? 'nearby'.tr(context) 
                    : (_selectedFilter ?? 'Filtered') + ' Profiles',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            ProfilesGrid(
              selectedFilter: _selectedFilter,
              advancedFilters: _advancedFilters,
              onMetadataLoaded: (locations, services) {
                final userCity = userProvider.userModel?.city;
                if (userCity != null && locations.contains(userCity)) {
                  locations.remove(userCity);
                  locations.insert(0, userCity);
                }
                
                if (_availableLocations.join(',') != locations.join(',') || 
                    _availableServices.join(',') != services.join(',')) {
                  setState(() {
                    _availableLocations = locations;
                    _availableServices = services;
                  });
                }
              },
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
