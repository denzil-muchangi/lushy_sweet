import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../shared/widgets/profile_card.dart';
import '../../../../logic/providers/user_provider.dart';

class RecentlyViewedScreen extends StatefulWidget {
  const RecentlyViewedScreen({super.key});

  @override
  State<RecentlyViewedScreen> createState() => _RecentlyViewedScreenState();
}

class _RecentlyViewedScreenState extends State<RecentlyViewedScreen> {
  List<Escort>? _lastProfiles;

  Future<List<Escort>> _fetchProfiles(List<String> ids) async {
    if (ids.isEmpty) return [];

    final List<Escort> profiles = [];
    final firestore = FirebaseFirestore.instance;

    try {
      if (ids.length <= 30) {
        final snapshot = await firestore
            .collection('users')
            .where('role', isEqualTo: 'escort') // Privacy: only show escorts to others
            .where(FieldPath.documentId, whereIn: ids)
            .get();

        final fetchedProfiles = {
          for (var doc in snapshot.docs) 
            doc.id: Escort.fromFirestore(doc.id, doc.data())
        };
        
        // Maintain the order of IDs (most recent first)
        for (final id in ids) {
          if (fetchedProfiles.containsKey(id)) {
            profiles.add(fetchedProfiles[id]!);
          }
        }
      } else {
        for (final id in ids) {
          final doc = await firestore.collection('users').doc(id).get();
          if (doc.exists && doc.data()?['role'] == 'escort') {
            profiles.add(Escort.fromFirestore(doc.id, doc.data()!));
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching recently viewed profiles: $e");
    }

    return profiles;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final provider = context.watch<UserProvider>();
    final historyIds = provider.recentlyViewedIds;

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
        title: Text(
          'RECENTLY VIEWED',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        actions: [
          if (historyIds.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClearHistory(context, provider),
              child: const Text('CLEAR',
                  style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: historyIds.isEmpty
          ? _buildEmptyState(context)
          : FutureBuilder<List<Escort>>(
              future: _fetchProfiles(historyIds),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    _lastProfiles == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final profiles = snapshot.data ?? _lastProfiles ?? [];
                _lastProfiles = profiles;

                if (profiles.isEmpty && snapshot.connectionState != ConnectionState.waiting) {
                  return _buildEmptyState(context);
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

  Future<void> _confirmClearHistory(BuildContext context, UserProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to clear your viewing history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('CLEAR', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.clearHistory();
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_rounded,
            size: 80,
            color: Colors.white.withOpacity(0.1),
          ),
          const SizedBox(height: 24),
          const Text(
            'No history found',
            style: TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 18),
          ),
          const SizedBox(height: 8),
          const Text(
            'Profiles you view will appear here.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
