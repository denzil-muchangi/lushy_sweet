import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../shared/widgets/profile_card.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../logic/providers/user_provider.dart';
import '../../models/filter_options.dart';

class ProfilesGrid extends StatelessWidget {
  final String? selectedFilter;
  final FilterOptions? advancedFilters;
  final Function(List<String> locations, List<String> services)? onMetadataLoaded;
  
  const ProfilesGrid({
    super.key, 
    this.selectedFilter,
    this.advancedFilters,
    this.onMetadataLoaded,
  });

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width >= AppBreakpoints.tablet;
    final bool isDesktop = width >= AppBreakpoints.desktop;

    int crossAxisCount = 2;
    if (isDesktop) {
      crossAxisCount = 4;
    } else if (isWide) {
      crossAxisCount = 3;
    }

    final SharedAdService adService = SharedAdService();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: adService.getEscorts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final data = snapshot.data ?? [];
        
        // Convert to Escort models and filter for valid professional profiles
        List<Escort> allProfiles = data
            .map((d) => Escort.fromFirestore(d['id'], d))
            .where((p) => p.professionalProfile != null && p.professionalProfile!.isNotEmpty)
            .toList();

        // Extract metadata for filters
        if (onMetadataLoaded != null) {
          final locations = allProfiles.map((p) => p.city).toSet().toList()..sort();
          final servicesSet = <String>{};
          for (var p in allProfiles) {
            final s = p.professionalProfile?['services'] as Map<String, dynamic>? ?? {};
            s.forEach((key, value) {
              if (value == true) servicesSet.add(key);
            });
          }
          final services = servicesSet.toList()..sort();
          
          // Use post frame callback to avoid state update during build
          WidgetsBinding.instance.addPostFrameCallback((_) {
            onMetadataLoaded!(locations, services);
          });
        }

        List<Escort> profiles = List.from(allProfiles);

        // Apply quick filters if selected
        if (selectedFilter != null) {
          profiles = profiles.where((p) {
            final prof = p.professionalProfile;
            final services = prof?['services'] as Map<String, dynamic>? ?? {};
            
            switch (selectedFilter) {
              case 'Verified':
                return p.isVerified;
              case 'Independent':
                return p.isIndependent || (prof?['details']?['Type'] == 'Independent');
              case 'High-End':
                return p.isHighEnd || (prof?['details']?['Level'] == 'Elite');
              case 'New':
                return true; 
              case 'Travel':
                return p.isOutCall || (services['Travel'] == true);
              default:
                return services[selectedFilter] == true;
            }
          }).toList();
        }

        // Apply advanced filters if present
        if (advancedFilters != null && !advancedFilters!.isEmpty) {
          profiles = profiles.where((p) {
            final prof = p.professionalProfile;
            final services = prof?['services'] as Map<String, dynamic>? ?? {};
            
            // Filter by Gender
            if (advancedFilters!.genders.isNotEmpty) {
              if (!advancedFilters!.genders.contains(p.gender)) {
                return false;
              }
            }

            // Filter by Price Range
            final rateValue = double.tryParse(p.rate.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
            if (rateValue < advancedFilters!.priceRange.start || rateValue > advancedFilters!.priceRange.end) {
              return false;
            }

            // Filter by Location
            if (advancedFilters!.locations.isNotEmpty) {
              if (!advancedFilters!.locations.contains(p.city)) {
                return false;
              }
            }

            // Filter by Services
            if (advancedFilters!.services.isNotEmpty) {
              bool matchesService = false;
              for (final service in advancedFilters!.services) {
                if (services[service] == true) {
                  matchesService = true;
                  break;
                }
              }
              if (!matchesService) return false;
            }

            return true;
          }).toList();
        }
        
        if (profiles.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                selectedFilter == null && (advancedFilters == null || advancedFilters!.isEmpty)
                    ? 'No profiles found nearby' 
                    : 'No profiles matching these filters',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: isDesktop ? 0.75 : 0.7,
                crossAxisSpacing: isWide ? 24 : 16,
                mainAxisSpacing: isWide ? 24 : 16,
              ),
              itemCount: profiles.length,
              itemBuilder: (context, index) {
                return ProfileCard(escort: profiles[index]);
              },
            ),
          ),
        );
      }
    );
  }
}
