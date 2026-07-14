import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';

class AuthBrandingSection extends StatelessWidget {
  const AuthBrandingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1517048676732-d65bc937f952?q=80&w=1200',
          ),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(60.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'LUSHY SWEET',
              style: GoogleFonts.cinzel(
                color: AppTheme.primaryGold,
                fontSize: 48,
                fontWeight: FontWeight.bold,
                letterSpacing: 8,
              ),
            ),
            const SizedBox(height: 24),
            const SizedBox(
              width: 500,
              child: Text(
                'Experience the pinnacle of luxury and elegance. Connecting you with the most exclusive profiles across the globe.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 48),
            const Row(
              children: [
                _FeatureItem(icon: Icons.verified_user, label: 'Verified Profiles'),
                SizedBox(width: 32),
                _FeatureItem(icon: Icons.security, label: 'Secure Payments'),
                SizedBox(width: 32),
                _FeatureItem(icon: Icons.support_agent, label: '24/7 Support'),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryGold, size: 20),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ],
    );
  }
}
