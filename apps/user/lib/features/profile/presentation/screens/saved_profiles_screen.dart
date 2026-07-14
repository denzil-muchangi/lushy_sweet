import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared/shared.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../shared/widgets/profile_card.dart';
import '../../../../logic/providers/user_provider.dart';

class SavedProfilesScreen extends StatefulWidget {
  const SavedProfilesScreen({super.key});

  @override
  State<SavedProfilesScreen> createState() => _SavedProfilesScreenState();
}

class _SavedProfilesScreenState extends State<SavedProfilesScreen> {
  final SharedFavoriteService _favoriteService = SharedFavoriteService();
  final SharedAuthService _authService = SharedAuthService();
  String _currentSort = 'Default';
  List<Escort>? _lastProfiles;

  void _sortProfiles(List<Escort> profiles, String criteria) {
    if (criteria == 'Price: Low to High') {
      profiles.sort((a, b) => _parseRate(a.rate).compareTo(_parseRate(b.rate)));
    } else if (criteria == 'Price: High to Low') {
      profiles.sort((a, b) => _parseRate(b.rate).compareTo(_parseRate(a.rate)));
    } else if (criteria == 'Age') {
      profiles.sort((a, b) => a.age.compareTo(b.age));
    } else if (criteria == 'Name') {
      profiles.sort((a, b) => a.name.compareTo(b.name));
    }
  }

  int _parseRate(String rate) {
    return int.tryParse(rate.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  void _showSortMenu(List<Escort> profiles) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'SORT BY',
                style: GoogleFonts.cinzel(
                  color: const Color(0xFFE2B259),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            _sortOption(profiles, 'Default'),
            _sortOption(profiles, 'Price: Low to High'),
            _sortOption(profiles, 'Price: High to Low'),
            _sortOption(profiles, 'Age'),
            _sortOption(profiles, 'Name'),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  Widget _sortOption(List<Escort> profiles, String criteria) {
    final isSelected = _currentSort == criteria;
    return ListTile(
      title: Text(
        criteria,
        style: TextStyle(
          color: isSelected ? const Color(0xFFE2B259) : Colors.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: Color(0xFFE2B259))
          : null,
      onTap: () {
        setState(() {
          _currentSort = criteria;
        });
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final provider = context.watch<UserProvider>();
    final user = provider.userModel;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'SAVED PROFILES',
            style: GoogleFonts.cinzel(
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        body: const Center(child: Text('Please login to see your favorites')),
      );
    }

    final favoriteIds = provider.favoriteIds;

    if (favoriteIds.isEmpty) {
      return Scaffold(
        appBar: _buildAppBar(context, []),
        body: _buildEmptyState(context),
      );
    }

    return FutureBuilder<List<Escort>>(
      future: _fetchFavoriteProfiles(favoriteIds),
      builder: (context, profileSnapshot) {
        if (profileSnapshot.connectionState == ConnectionState.waiting && _lastProfiles == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final profiles = profileSnapshot.data ?? _lastProfiles ?? [];
        _lastProfiles = profiles;
        _sortProfiles(profiles, _currentSort);

        if (profiles.isEmpty && profileSnapshot.connectionState != ConnectionState.waiting) {
          return Scaffold(
            appBar: _buildAppBar(context, []),
            body: _buildEmptyState(context),
          );
        }

        int crossAxisCount = 2;
        if (width >= AppBreakpoints.desktop) {
          crossAxisCount = 4;
        } else if (width >= AppBreakpoints.tablet) {
          crossAxisCount = 3;
        }

        return Scaffold(
          appBar: _buildAppBar(context, profiles),
          body: GridView.builder(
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
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, List<Escort> profiles) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Text(
        'SAVED PROFILES',
        style: GoogleFonts.cinzel(
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      actions: [
        if (profiles.isNotEmpty)
          IconButton(
            onPressed: () => _showSortMenu(profiles),
            icon: const Icon(Icons.sort_rounded),
          ),
        const SizedBox(width: 8),
      ],
    );
  }

  Future<List<Escort>> _fetchFavoriteProfiles(List<String> ids) async {
    if (ids.isEmpty) return [];
    
    final List<Escort> profiles = [];
    final firestore = FirebaseFirestore.instance;

    try {
      if (ids.length <= 30) {
        // More efficient for small lists (Firestore whereIn limit is 30)
        final snapshot = await firestore
            .collection('users')
            .where('role', isEqualTo: 'escort') // Privacy: only show escorts
            .where(FieldPath.documentId, whereIn: ids)
            .get();
            
        for (final doc in snapshot.docs) {
          profiles.add(Escort.fromFirestore(doc.id, doc.data()));
        }
      } else {
        // Fallback for larger lists
        for (final id in ids) {
          final doc = await firestore.collection('users').doc(id).get();
          if (doc.exists && doc.data()?['role'] == 'escort') {
            profiles.add(Escort.fromFirestore(doc.id, doc.data()!));
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching favorite profiles: $e");
    }

    return profiles;
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border_rounded,
            size: 80,
            color: Colors.white.withOpacity(0.1),
          ),
          const SizedBox(height: 24),
          Text(
            'No favorites yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Profiles you like will appear here.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE2B259),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('EXPLORE PROFILES', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
