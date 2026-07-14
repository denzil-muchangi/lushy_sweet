import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';
import '../../../ads/presentation/screens/post_ad_screen.dart';

class MyAdsScreen extends StatefulWidget {
  const MyAdsScreen({super.key});

  @override
  State<MyAdsScreen> createState() => _MyAdsScreenState();
}

class _MyAdsScreenState extends State<MyAdsScreen> {
  final SharedAdService _adService = SharedAdService();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().userModel;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _adService.getUserAds(user.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          // This will print the error link to your Android Studio Debug Console
          debugPrint('================ FIRESTORE ERROR ================');
          debugPrint('Please click the link below to create the required index:');
          debugPrint('${snapshot.error}');
          debugPrint('=================================================');
          
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                    const SizedBox(height: 16),
                    const Text(
                      'Index Required',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'A Firestore index is being created or is required for this view.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Check your Debug Console in Android Studio for the magic link to fix this!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        var ads = snapshot.data ?? [];

        if (_searchQuery.isNotEmpty) {
          ads = ads.where((ad) {
            final name = (ad['name'] ?? '').toString().toLowerCase();
            final city = (ad['city'] ?? '').toString().toLowerCase();
            return name.contains(_searchQuery.toLowerCase()) ||
                city.contains(_searchQuery.toLowerCase());
          }).toList();
        }

        final activeAds = ads.where((ad) => ad['status'] == 'approved' || ad['status'] == 'active').toList();
        final pendingAds = ads.where((ad) => ad['status'] == 'pending').toList();
        final expiredAds = ads.where((ad) => ad['status'] == 'expired').toList();

        final totalViews = ads.fold<int>(0, (sum, ad) => sum + (ad['viewsCount'] as int? ?? 0));
        // For inquiries, we might need another service or check a field if it exists
        final totalInquiries = ads.fold<int>(0, (sum, ad) => sum + (ad['reviewsCount'] as int? ?? 0));

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(
                'MY ADS',
                style: GoogleFonts.cinzel(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: AppTheme.primaryGold,
                ),
              ),
              actions: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PostAdScreen()),
                    );
                  },
                  icon: const Icon(Icons.add, color: AppTheme.primaryGold),
                  label: const Text(
                    'POST AD',
                    style: TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              bottom: TabBar(
                indicatorColor: AppTheme.primaryGold,
                labelColor: AppTheme.primaryGold,
                unselectedLabelColor: Colors.grey,
                indicatorSize: TabBarIndicatorSize.label,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                tabs: [
                  Tab(text: 'ACTIVE (${activeAds.length})'),
                  Tab(text: 'PENDING (${pendingAds.length})'),
                  Tab(text: 'EXPIRED (${expiredAds.length})'),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PostAdScreen()),
                );
              },
              backgroundColor: AppTheme.primaryGold,
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text(
                'POST NEW AD',
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
            body: TabBarView(
              children: [
                _ActiveAdsTab(
                  ads: activeAds,
                  totalViews: totalViews,
                  totalInquiries: totalInquiries,
                  onSearchChanged: (query) => setState(() => _searchQuery = query),
                ),
                _AdsList(status: 'pending', ads: pendingAds),
                _AdsList(status: 'expired', ads: expiredAds),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ActiveAdsTab extends StatelessWidget {
  final List<Map<String, dynamic>> ads;
  final int totalViews;
  final int totalInquiries;
  final ValueChanged<String> onSearchChanged;

  const _ActiveAdsTab({
    required this.ads,
    required this.totalViews,
    required this.totalInquiries,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _AdsSummaryHeader(
          activeCount: ads.length,
          totalViews: totalViews,
          totalInquiries: totalInquiries,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: _AdsSearchFilter(onChanged: onSearchChanged),
        ),
        Expanded(child: _AdsList(status: 'active', ads: ads)),
      ],
    );
  }
}

class _AdsSummaryHeader extends StatelessWidget {
  final int activeCount;
  final int totalViews;
  final int totalInquiries;

  const _AdsSummaryHeader({
    required this.activeCount,
    required this.totalViews,
    required this.totalInquiries,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryGold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SummaryItem(label: 'Active Ads', value: activeCount.toString(), icon: Icons.check_circle_outline),
          Container(width: 1, height: 40, color: Colors.white10),
          _SummaryItem(label: 'Total Views', value: _formatNumber(totalViews), icon: Icons.remove_red_eye_outlined),
          Container(width: 1, height: 40, color: Colors.white10),
          _SummaryItem(label: 'Inquiries', value: totalInquiries.toString(), icon: Icons.chat_bubble_outline),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _SummaryItem({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryGold, size: 20),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }
}

class _AdsSearchFilter extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const _AdsSearchFilter({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white10),
            ),
            child: TextField(
              onChanged: onChanged,
              decoration: const InputDecoration(
                hintText: 'Search ads...',
                hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                prefixIcon: Icon(Icons.search, color: Colors.grey, size: 18),
                border: InputBorder.none,
                contentPadding: EdgeInsets.only(top: 8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white10),
          ),
          child: const Icon(Icons.filter_list, color: AppTheme.primaryGold, size: 20),
        ),
      ],
    );
  }
}

class _AdsList extends StatelessWidget {
  final String status;
  final List<Map<String, dynamic>> ads;
  const _AdsList({required this.status, required this.ads});

  @override
  Widget build(BuildContext context) {
    if (ads.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.ads_click, size: 64, color: Colors.white10),
            const SizedBox(height: 16),
            Text(
              'No $status ads found',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            if (status == 'active' || status == 'pending')
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PostAdScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGold,
                  foregroundColor: Colors.black,
                ),
                child: const Text('CREATE YOUR FIRST AD'),
              ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ads.length,
      itemBuilder: (context, index) => _AdCard(ad: ads[index]),
    );
  }
}

class _AdCard extends StatelessWidget {
  final Map<String, dynamic> ad;
  const _AdCard({required this.ad});

  @override
  Widget build(BuildContext context) {
    final images = ad['images'] as List?;
    final imageUrl = (images != null && images.isNotEmpty)
        ? images.first
        : 'https://placehold.co/400x300/212121/gold?text=Ad+Image';
    final name = ad['name'] ?? 'No Name';
    final city = ad['city'] ?? 'Unknown Location';
    final status = ad['status'] ?? 'pending';
    final views = (ad['viewsCount'] ?? 0).toString();
    final likes = (ad['favoritesCount'] ?? 0).toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl,
                    width: 80,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 80,
                      height: 100,
                      color: Colors.grey[900],
                      child: const Icon(Icons.image_not_supported, color: Colors.white24),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _StatusBadge(status: status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        city,
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _StatIcon(icon: Icons.remove_red_eye_outlined, value: views),
                          const SizedBox(width: 16),
                          _StatIcon(icon: Icons.favorite_border, value: likes),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.white10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PostAdScreen(adToEdit: ad),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('EDIT'),
                  style: TextButton.styleFrom(foregroundColor: Colors.white70),
                ),
                const Spacer(),
                if (status == 'approved' || status == 'active')
                  ElevatedButton.icon(
                    onPressed: () async {
                      try {
                        await SharedAdService().boostAd(ad['id']);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Ad boosted to the top!')),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error boosting ad: $e')),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.bolt, size: 18),
                    label: const Text('BOOST'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold.withOpacity(0.1),
                      foregroundColor: AppTheme.primaryGold,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: AppTheme.primaryGold, width: 0.5),
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: () {
                    _showMoreOptions(context, ad);
                  },
                  icon: const Icon(Icons.more_vert, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMoreOptions(BuildContext outerContext, Map<String, dynamic> ad) {
    showModalBottomSheet(
      context: outerContext,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (innerContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
              title: const Text('Delete Ad', style: TextStyle(color: Colors.redAccent)),
              onTap: () async {
                Navigator.pop(innerContext);
                final confirm = await showDialog<bool>(
                  context: outerContext,
                  builder: (dialogContext) => AlertDialog(
                    backgroundColor: AppTheme.surfaceDark,
                    title: const Text('Delete Ad'),
                    content: const Text('Are you sure you want to delete this ad? This action cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('CANCEL'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('DELETE', style: TextStyle(color: Colors.redAccent)),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  try {
                    await SharedAdService().deleteAd(ad['id']);
                    if (outerContext.mounted) {
                      ScaffoldMessenger.of(outerContext).showSnackBar(
                        const SnackBar(content: Text('Ad deleted successfully')),
                      );
                    }
                  } catch (e) {
                    if (outerContext.mounted) {
                      ScaffoldMessenger.of(outerContext).showSnackBar(
                        SnackBar(content: Text('Error deleting ad: $e')),
                      );
                    }
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.pause_circle_outline, color: Colors.white70),
              title: const Text('Pause Ad'),
              onTap: () async {
                Navigator.pop(innerContext);
                try {
                  await SharedAdService().updateAd(ad['id'], {'status': 'paused'});
                  if (outerContext.mounted) {
                    ScaffoldMessenger.of(outerContext).showSnackBar(
                      const SnackBar(content: Text('Ad paused')),
                    );
                  }
                } catch (e) {
                  if (outerContext.mounted) {
                    ScaffoldMessenger.of(outerContext).showSnackBar(
                      SnackBar(content: Text('Error pausing ad: $e')),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label = status;
    switch (status) {
      case 'approved':
      case 'active':
        color = Colors.greenAccent;
        label = 'active';
        break;
      case 'pending':
        color = Colors.orangeAccent;
        break;
      case 'rejected':
        color = Colors.redAccent;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _StatIcon extends StatelessWidget {
  final IconData icon;
  final String value;
  const _StatIcon({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 4),
        Text(value, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
