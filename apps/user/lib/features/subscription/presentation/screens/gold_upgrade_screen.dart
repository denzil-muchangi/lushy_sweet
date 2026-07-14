import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GoldUpgradeScreen extends StatelessWidget {
  const GoldUpgradeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const _GoldHeroSection(),
            const SizedBox(height: 32),
            const _BenefitGrid(),
            const SizedBox(height: 48),
            const _PricingSection(),
            const SizedBox(height: 48),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Cancel anytime. Terms and conditions apply.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.withOpacity(0.5), fontSize: 12),
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}

class _GoldHeroSection extends StatelessWidget {
  const _GoldHeroSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 350,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFE2B259), Color(0xFFD4AF37), Color(0xFF1A1A1D)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -50,
            child: Icon(Icons.workspace_premium, size: 300, color: Colors.black.withOpacity(0.05)),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.workspace_premium, color: Colors.black, size: 60),
                const SizedBox(height: 16),
                Text(
                  'LUSHY SWEET GOLD',
                  style: GoogleFonts.cinzel(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'The ultimate directory experience.\nUnlock everything.',
                  style: TextStyle(color: Colors.black87, fontSize: 16, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitGrid extends StatelessWidget {
  const _BenefitGrid();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          _buildBenefit(Icons.visibility_outlined, 'Exclusive Profiles', 'Access elite "Gold Only" members.'),
          _buildBenefit(Icons.bolt, 'Priority Support', 'Skip the queue with 24/7 dedicated assistance.'),
          _buildBenefit(Icons.verified_outlined, 'Verification Shield', 'Instant verification for your own ads.'),
          _buildBenefit(Icons.star_outline, 'No Ads', 'Clean, distraction-free browsing experience.'),
        ],
      ),
    );
  }

  Widget _buildBenefit(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE2B259).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFFE2B259), size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PricingSection extends StatelessWidget {
  const _PricingSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          _buildPlan(context, 'MONTHLY', '\$49.99', 'Best for short term'),
          const SizedBox(height: 16),
          _buildPlan(context, 'YEARLY', '\$399.99', 'Save 33% - Best Value', isPopular: true),
        ],
      ),
    );
  }

  Widget _buildPlan(BuildContext context, String title, String price, String sub, {bool isPopular = false}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1D),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isPopular ? const Color(0xFFE2B259) : Colors.white10, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isPopular)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2B259),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('MOST POPULAR', style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1)),
              const SizedBox(height: 4),
              Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFFE2B259))),
              const Text('per period', style: TextStyle(color: Colors.grey, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}
