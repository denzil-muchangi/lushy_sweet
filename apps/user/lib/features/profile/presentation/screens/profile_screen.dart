import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../logic/providers/user_provider.dart';
import 'package:lushy_sweet/features/notifications/presentation/screens/notifications_screen.dart';
import '../widgets/profile_header.dart';
import '../widgets/stats_section.dart';
import '../widgets/premium_cta.dart';
import '../widgets/menu_section.dart';
import '../widgets/menu_item.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import 'edit_profile_screen.dart';
import '../../../auth/presentation/screens/verification_screen.dart';
import '../../../payments/presentation/screens/payments_screen.dart';
import 'saved_profiles_screen.dart';
import 'recently_viewed_screen.dart';
import 'my_reviews_screen.dart';
import '../../../booking/presentation/screens/my_bookings_screen.dart';
import '../../../settings/presentation/screens/notification_settings_screen.dart';
import '../../../settings/presentation/screens/language_settings_screen.dart';
import '../../../settings/presentation/screens/appearance_settings_screen.dart';
import '../../../referral/presentation/screens/referral_screen.dart';
import 'my_ads_screen.dart';
import '../../../escort/presentation/screens/professional_profile_screen.dart';
import '../../../escort/presentation/screens/escort_profile_screen.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../help/presentation/screens/help_center_screen.dart';
import '../../../legal/presentation/screens/legal_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width >= AppBreakpoints.tablet;
    final provider = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'my_account'.tr(context).toUpperCase(),
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isWide ? 800 : double.infinity),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const ProfileHeader(),
                
                if (provider.userModel?.bio != null && provider.userModel!.bio!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Text(
                      provider.userModel!.bio!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
                    ),
                  ),

                // Role Switcher for Demo
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      if (!provider.isEscort) {
                        // If switching to escort, ask for confirmation
                        final result = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: Theme.of(context).cardColor,
                            title: const Text('Become a Provider?', style: TextStyle(color: Colors.white)),
                            content: const Text('This will make your profile public as a service provider.', style: TextStyle(color: Colors.grey)),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true), 
                                child: Text('GO PUBLIC', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        );
                        if (result == true) {
                          await provider.toggleRole(persist: true);
                        }
                      } else {
                        provider.toggleRole(); // Switch back to client view locally
                      }
                    },
                    icon: Icon(provider.isEscort ? Icons.person : Icons.female),
                    label: Text(provider.isEscort 
                      ? 'switch_to_client'.tr(context).toUpperCase() 
                      : 'Become a Provider'.tr(context).toUpperCase()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      side: BorderSide(color: Theme.of(context).colorScheme.primary),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                ),

                if (provider.isClient) const StatsSection(),
                if (provider.isClient) const PremiumCTA(),
                const SizedBox(height: 20),
                
                if (provider.isEscort)
                  ProfileMenuSection(
                    title: 'Provider Tools',
                    items: [
                      ProfileMenuItem(
                        icon: Icons.visibility_outlined,
                        title: 'Preview My Profile',
                        onTap: () {
                          if (provider.userModel != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EscortProfileScreen(
                                  escort: Escort.fromFirestore(
                                    provider.userModel!.uid, 
                                    provider.userModel!.toFirestore()
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      ProfileMenuItem(
                        icon: Icons.business_center_outlined,
                        title: 'Professional Profile',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ProfessionalProfileScreen()),
                          );
                        },
                      ),
                      ProfileMenuItem(
                        icon: Icons.ads_click,
                        title: 'Manage My Ads',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const MyAdsScreen()),
                          );
                        },
                      ),
                      ProfileMenuItem(
                        icon: Icons.verified_user_outlined,
                        title: 'Request Verification',
                        trailing: (provider.userModel?.isVerified ?? false) ? 'Verified' : 'Get Verified',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const VerificationScreen()),
                          );
                        },
                      ),
                    ],
                  ),

                ProfileMenuSection(
                  title: 'Account Settings',
                  items: [
                    ProfileMenuItem(
                      icon: Icons.person_outline,
                      title: 'edit_profile'.tr(context),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                        );
                      },
                    ),
                    if (provider.isClient)
                      ProfileMenuItem(
                        icon: Icons.verified_user_outlined,
                        title: 'Verification',
                        trailing: (provider.userModel?.isVerified ?? false) ? 'Verified' : 'Get Verified',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const VerificationScreen()),
                          );
                        },
                      ),
                    ProfileMenuItem(
                      icon: Icons.payment_outlined,
                      title: 'Payment Methods',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const PaymentsScreen()),
                        );
                      },
                    ),
                  ],
                ),
                ProfileMenuSection(
                  title: 'Activity',
                  items: [
                    if (provider.isClient)
                      ProfileMenuItem(
                        icon: Icons.favorite_border,
                        title: 'My Favorites',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SavedProfilesScreen()),
                          );
                        },
                      ),
                    ProfileMenuItem(
                      icon: Icons.history,
                      title: 'Recently Viewed',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const RecentlyViewedScreen()),
                        );
                      },
                    ),
                    ProfileMenuItem(
                      icon: Icons.star_outline,
                      title: 'My Reviews',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const MyReviewsScreen()),
                        );
                      },
                    ),
                    ProfileMenuItem(
                      icon: Icons.calendar_month_outlined,
                      title: 'My Bookings',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const MyBookingsScreen()),
                        );
                      },
                    ),
                    ProfileMenuItem(
                      icon: Icons.card_giftcard,
                      title: 'Refer & Earn',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ReferralScreen()),
                        );
                      },
                    ),
                  ],
                ),
                ProfileMenuSection(
                  title: 'Preferences',
                  items: [
                    ProfileMenuItem(
                      icon: Icons.notifications_none,
                      title: 'notifications'.tr(context),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => NotificationsScreen()),
                        );
                      },
                    ),
                    ProfileMenuItem(
                      icon: Icons.language,
                      title: 'language'.tr(context),
                      trailing: provider.userModel?.language ?? 'English',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LanguageSettingsScreen()),
                        );
                      },
                    ),
                    ProfileMenuItem(
                      icon: Icons.dark_mode_outlined,
                      title: 'appearance'.tr(context),
                      trailing: 'Dark',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AppearanceSettingsScreen()),
                        );
                      },
                    ),
                  ],
                ),
                ProfileMenuSection(
                  title: 'Support',
                  items: [
                    ProfileMenuItem(
                      icon: Icons.help_outline,
                      title: 'help_center'.tr(context),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const HelpCenterScreen()),
                        );
                      },
                    ),
                    ProfileMenuItem(
                      icon: Icons.info_outline,
                      title: 'Terms & Privacy',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LegalScreen()),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: () => context.read<UserProvider>().logout(),
                  child: Text(
                    'logout'.tr(context).toUpperCase(),
                    style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Version 1.0.0',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
