import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';
import '../widgets/professional_services_tab.dart';
import '../widgets/professional_rates_tab.dart';
import '../widgets/professional_details_tab.dart';
import '../widgets/professional_availability_tab.dart';
import '../widgets/professional_gallery_tab.dart';

class ProfessionalProfileScreen extends StatefulWidget {
  const ProfessionalProfileScreen({super.key});

  @override
  State<ProfessionalProfileScreen> createState() => _ProfessionalProfileScreenState();
}

class _ProfessionalProfileScreenState extends State<ProfessionalProfileScreen> {
  bool _isEditing = false;
  bool _isLoading = false;
  late Map<String, dynamic> _profileData;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().userModel;
    
    // Merge existing professional details with signup information
    final existingDetails = user?.professionalProfile?['details'] as Map<String, dynamic>? ?? {};
    
    _profileData = {
      'services': Map<String, dynamic>.from(user?.professionalProfile?['services'] ?? {
        'Dinner Date': true,
        'Travel Companion': true,
        'Social Events': false,
        'Massage': false,
        'Guided Tours': true,
      }),
      'rates': Map<String, dynamic>.from(user?.professionalProfile?['rates'] ?? {
        '1 Hour (In-call)': '200',
        '1 Hour (Out-call)': '300',
        '2 Hours (In-call)': '350',
        '2 Hours (Out-call)': '500',
        'Overnight': '1500',
        'currency': 'GBP',
      }),
      'details': {
        'Name': existingDetails['Name'] ?? user?.displayName ?? '',
        'Age': existingDetails['Age'] ?? user?.age?.toString() ?? '',
        'About Me': existingDetails['About Me'] ?? '',
        'Gender': existingDetails['Gender'] ?? user?.gender ?? '',
        'Location': existingDetails['Location'] ?? user?.location ?? user?.city ?? '',
        'Height': existingDetails['Height'] ?? '170 cm',
        'Hair': existingDetails['Hair'] ?? 'Blonde',
        'Eyes': existingDetails['Eyes'] ?? 'Blue',
        'Body Type': existingDetails['Body Type'] ?? 'Slim',
        'Nationality': existingDetails['Nationality'] ?? user?.country ?? 'British',
        'Orientation': existingDetails['Orientation'] ?? 'Heterosexual',
        'Primary Language': existingDetails['Primary Language'] ?? 'English (Fluent)',
        'Secondary Language': existingDetails['Secondary Language'] ?? 'Spanish (Basic)',
        'Smoking': existingDetails['Smoking'] ?? 'Non-smoker',
        'Tattoos': existingDetails['Tattoos'] ?? 'No',
      },
      'availability': List<dynamic>.from(user?.professionalProfile?['availability'] ?? [
        {'day': 'Monday', 'hours': '10:00 - 22:00', 'isOpen': true},
        {'day': 'Tuesday', 'hours': '10:00 - 22:00', 'isOpen': true},
        {'day': 'Wednesday', 'hours': '10:00 - 22:00', 'isOpen': true},
        {'day': 'Thursday', 'hours': '10:00 - 00:00', 'isOpen': true},
        {'day': 'Friday', 'hours': '10:00 - 02:00', 'isOpen': true},
        {'day': 'Saturday', 'hours': '12:00 - 02:00', 'isOpen': true},
        {'day': 'Sunday', 'hours': 'Closed', 'isOpen': false},
      ]),
      'gallery': List<dynamic>.from(user?.professionalProfile?['gallery'] ?? []),
    };
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    try {
      final user = context.read<UserProvider>().userModel;
      final details = _profileData['details'] as Map<String, dynamic>;
      
      await context.read<UserProvider>().updateProfile(
        firstName: details['Name'],
        age: int.tryParse(details['Age'] ?? ''),
        gender: details['Gender'],
        location: details['Location'],
        city: details['Location'],
        professionalProfile: _profileData,
        // Ensure the user has the escort role to show up in discovery
        role: user?.role != 'escort' ? 'escort' : null,
      );
      if (mounted) {
        setState(() {
          _isEditing = false;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Professional profile updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving profile: $e')),
        );
      }
    }
  }

  void _updateData(String key, dynamic value) {
    setState(() {
      _profileData[key] = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'PROFESSIONAL PROFILE',
            style: GoogleFonts.cinzel(
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: AppTheme.primaryGold,
            ),
          ),
          actions: [
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                ),
              )
            else if (_isEditing)
              TextButton(
                onPressed: _saveProfile,
                child: const Text('SAVE', style: TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold)),
              )
            else
              IconButton(
                onPressed: () => setState(() => _isEditing = true),
                icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryGold),
              ),
            const SizedBox(width: 8),
          ],
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: AppTheme.primaryGold,
            labelColor: AppTheme.primaryGold,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'SERVICES'),
              Tab(text: 'RATES'),
              Tab(text: 'DETAILS'),
              Tab(text: 'AVAILABILITY'),
              Tab(text: 'GALLERY'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ProfessionalServicesTab(
              isEditing: _isEditing,
              data: _profileData['services'],
              onChanged: (val) => _updateData('services', val),
            ),
            ProfessionalRatesTab(
              isEditing: _isEditing,
              data: _profileData['rates'],
              onChanged: (val) => _updateData('rates', val),
            ),
            ProfessionalDetailsTab(
              isEditing: _isEditing,
              data: _profileData['details'],
              onChanged: (val) => _updateData('details', val),
            ),
            ProfessionalAvailabilityTab(
              isEditing: _isEditing,
              data: _profileData['availability'],
              onChanged: (val) => _updateData('availability', val),
            ),
            ProfessionalGalleryTab(
              isEditing: _isEditing,
              data: _profileData['gallery'],
              onChanged: (val) => _updateData('gallery', val),
            ),
          ],
        ),
      ),
    );
  }
}
