import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/theme/app_theme.dart';

class EscortProfileDetails extends StatelessWidget {
  final Escort escort;
  const EscortProfileDetails({super.key, required this.escort});

  @override
  Widget build(BuildContext context) {
    final profDetails = escort.professionalProfile?['details'] as Map<String, dynamic>?;
    final aboutMe = profDetails?['About Me']?.toString();
    final hasAboutMe = aboutMe != null && aboutMe.trim().isNotEmpty;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasAboutMe) ...[
          _buildSectionTitle('About Me'),
          const SizedBox(height: 12),
          Text(
            aboutMe,
            style: const TextStyle(color: Colors.white70, height: 1.6, fontSize: 15),
          ),
          const SizedBox(height: 32),
        ],
        _buildSectionTitle('Details'),
        const SizedBox(height: 16),
        _buildDetailsGrid(profDetails),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: GoogleFonts.cinzel(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildDetailsGrid(Map<String, dynamic>? profDetails) {
    final List<Map<String, dynamic>> details = [
      {'label': 'Nationality', 'value': profDetails?['Nationality'] ?? 'British', 'icon': Icons.flag_outlined},
      {'label': 'Height', 'value': profDetails?['Height'] ?? '170 cm', 'icon': Icons.height},
      {'label': 'Hair', 'value': profDetails?['Hair'] ?? 'Blonde', 'icon': Icons.face_retouching_natural},
      {'label': 'Eyes', 'value': profDetails?['Eyes'] ?? 'Blue', 'icon': Icons.remove_red_eye_outlined},
      {'label': 'Body Type', 'value': profDetails?['Body Type'] ?? 'Slim', 'icon': Icons.accessibility_new},
      {'label': 'Languages', 'value': profDetails?['Primary Language'] ?? 'English', 'icon': Icons.translate},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: 2.5,
      ),
      itemCount: details.length,
      itemBuilder: (context, index) {
        return Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(details[index]['icon'] as IconData, color: AppTheme.primaryGold, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(details[index]['label'] as String, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 2),
                  Text(
                    details[index]['value'] as String,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
