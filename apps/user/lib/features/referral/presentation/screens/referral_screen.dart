import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:shared/shared.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../logic/providers/user_provider.dart';

class ReferralScreen extends StatefulWidget {
  const ReferralScreen({super.key});

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  final SharedReferralService _referralService = SharedReferralService();
  String? _referralCode;
  int _totalInvited = 0;
  int _pendingReferrals = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReferralData();
  }

  Future<void> _loadReferralData() async {
    final user = context.read<UserProvider>().userModel;
    if (user == null) return;

    try {
      final code = await _referralService.getOrCreateReferralCode(user.uid);
      final stats = await _referralService.getReferralStats(user.uid);
      
      if (mounted) {
        setState(() {
          _referralCode = code;
          _totalInvited = stats['totalInvited'] ?? 0;
          _pendingReferrals = stats['pending'] ?? 0;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading referral data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width >= AppBreakpoints.tablet;
    final userPoints = context.watch<UserProvider>().userModel?.points ?? 0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'REFER & EARN',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 600 : double.infinity),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Icon(Icons.card_giftcard, size: 80, color: Color(0xFFE2B259)),
                    const SizedBox(height: 24),
                    Text(
                      'Invite your friends',
                      style: GoogleFonts.cinzel(fontSize: 24, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Share your referral code with friends and earn points for every successful sign-up!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1D),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'YOUR REFERRAL CODE',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _referralCode ?? '...',
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 4),
                              ),
                              const SizedBox(width: 16),
                              IconButton(
                                onPressed: _referralCode == null ? null : () {
                                  Clipboard.setData(ClipboardData(text: _referralCode!));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Referral code copied to clipboard')),
                                  );
                                },
                                icon: const Icon(Icons.copy, color: Color(0xFFE2B259)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE2B259),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _referralCode == null ? null : () {
                          Share.share(
                            'Join me on Lushy Sweet! Use my referral code: $_referralCode to get 50 bonus points on sign-up. Download now!',
                            subject: 'Lushy Sweet Referral',
                          );
                        },
                        child: const Text('SHARE CODE', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 40),
                    _ReferralStats(
                      totalInvited: _totalInvited,
                      pending: _pendingReferrals,
                      earnedPoints: userPoints,
                    ),
                    const SizedBox(height: 40),
                    _HowItWorks(),
                  ],
                ),
              ),
            ),
          ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'HOW IT WORKS',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1),
        ),
        const SizedBox(height: 16),
        _StepItem(
          icon: Icons.share_outlined,
          title: 'Share your code',
          description: 'Send your unique referral code to your friends.',
        ),
        const SizedBox(height: 16),
        _StepItem(
          icon: Icons.person_add_outlined,
          title: 'Friends Sign Up',
          description: 'Your friends use your code when creating their account.',
        ),
        const SizedBox(height: 16),
        _StepItem(
          icon: Icons.stars_outlined,
          title: 'Both Earn Points',
          description: 'You get 100 points and your friend gets 50 points!',
        ),
      ],
    );
  }
}

class _StepItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _StepItem({required this.icon, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE2B259).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFFE2B259), size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReferralStats extends StatelessWidget {
  final int totalInvited;
  final int pending;
  final int earnedPoints;

  const _ReferralStats({
    required this.totalInvited,
    required this.pending,
    required this.earnedPoints,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR REFERRALS',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1D),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(label: 'Total Invited', value: totalInvited.toString()),
              _StatItem(label: 'Pending', value: pending.toString()),
              _StatItem(label: 'Earned Points', value: earnedPoints.toString()),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFE2B259)),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 10),
        ),
      ],
    );
  }
}
