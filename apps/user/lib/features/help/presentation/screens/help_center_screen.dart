import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/faq_tile.dart';
import '../widgets/help_contact_tile.dart';
import '../widgets/help_search_bar.dart';
import '../widgets/help_section_header.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'HELP CENTER',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HelpSearchBar(),
            const HelpSectionHeader(title: 'Top Questions'),
            const FaqTile(
              question: 'How do I verify my profile?',
              answer: 'Go to Account > Verification to start the process.',
            ),
            const FaqTile(
              question: 'What is Lushy Sweet Gold?',
              answer: 'Gold is our premium subscription offering exclusive benefits.',
            ),
            const FaqTile(
              question: 'How do I contact a provider?',
              answer: 'You can message providers directly from their profile.',
            ),
            const FaqTile(
              question: 'Are payments secure?',
              answer: 'Yes, all transactions are encrypted and processed securely.',
            ),
            const HelpSectionHeader(title: 'Contact Support'),
            HelpContactTile(
              icon: Icons.chat_bubble_outline,
              title: 'Live Chat',
              subtitle: 'Average response time: 5 mins',
              onTap: () {},
            ),
            HelpContactTile(
              icon: Icons.email_outlined,
              title: 'Email Support',
              subtitle: 'support@lushysweet.com',
              onTap: () {},
            ),
            HelpContactTile(
              icon: Icons.phone_outlined,
              title: 'Phone Support',
              subtitle: 'Available for Gold members',
              onTap: () {},
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
