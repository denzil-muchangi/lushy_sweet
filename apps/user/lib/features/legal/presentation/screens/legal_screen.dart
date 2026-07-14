import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'LEGAL & POLICIES',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildLegalItem(
            context,
            'Terms of Service',
            'Our general terms of use for the platform.',
            () => _showContent(context, 'Terms of Service', '''
1. Acceptance of Terms: By using Lushy Sweet, you agree to these terms.
2. Eligibility: You must be at least 18 years old to use this service.
3. Nature of Service: Lushy Sweet is an advertising platform and directory for independent service providers. We do not provide the services listed by our users.
4. User Conduct: Users must not use the platform for any illegal activities.
5. Account Responsibility: You are responsible for maintaining the confidentiality of your account.
'''),
          ),
          _buildLegalItem(
            context,
            'Privacy Policy',
            'How we handle and protect your data.',
            () => _showContent(context, 'Privacy Policy', '''
1. Data Collection: We collect information you provide (name, email) and usage data to improve our service.
2. Data Usage: We use your data to facilitate connections and process transactions via our payment partners.
3. Third Parties: We share data with payment processors (e.g., Paystack) to complete transactions. We do not sell your personal data.
4. Security: We use industry-standard encryption to protect your information.
'''),
          ),
          _buildLegalItem(
            context,
            'Refund & Cancellation Policy',
            'Our policies on transaction refunds.',
            () => _showContent(context, 'Refund Policy', '''
1. Advertising Fees: Fees paid for ad placements and visibility are generally non-refundable once the ad is live.
2. Subscription Fees: Gold membership fees can be refunded within 24 hours of purchase if no premium features have been used.
3. Service Disputes: Lushy Sweet is not responsible for disputes between customers and providers. However, we may mediate in cases of platform-related issues.
4. Contact: For refund requests, please contact support@lushysweet.com.
'''),
          ),
          _buildLegalItem(
            context,
            'Merchant Disclosure',
            'Information about billing and transaction identity.',
            () => _showContent(context, 'Merchant Disclosure', '''
Transactions on your bank statement will appear as LUSHY SWEET. 

Lushy Sweet is a registered advertising platform. We facilitate the connection between independent contractors and customers. All payments made through the app are for digital advertising services or platform access fees.
'''),
          ),
          const SizedBox(height: 40),
          const Center(
            child: Text(
              'Lushy Sweet is a registered advertising directory.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalItem(BuildContext context, String title, String subtitle, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Theme.of(context).cardColor,
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _showContent(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: GoogleFonts.cinzel(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const Divider(),
            Expanded(
              child: SingleChildScrollView(
                child: Text(content, style: const TextStyle(height: 1.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
