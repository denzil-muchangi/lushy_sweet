import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../logic/providers/user_provider.dart';

class LanguageSettingsScreen extends StatefulWidget {
  const LanguageSettingsScreen({super.key});

  @override
  State<LanguageSettingsScreen> createState() => _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState extends State<LanguageSettingsScreen> {
  final List<Map<String, String>> _languages = [
    {'name': 'English', 'flag': '🇺🇸', 'native': 'English'},
    {'name': 'Spanish', 'flag': '🇪🇸', 'native': 'Español'},
    {'name': 'French', 'flag': '🇫🇷', 'native': 'Français'},
    {'name': 'German', 'flag': '🇩🇪', 'native': 'Deutsch'},
    {'name': 'Italian', 'flag': '🇮🇹', 'native': 'Italiano'},
    {'name': 'Portuguese', 'flag': '🇵🇹', 'native': 'Português'},
    {'name': 'Russian', 'flag': '🇷🇺', 'native': 'Русский'},
    {'name': 'Chinese', 'flag': '🇨🇳', 'native': '中文'},
    {'name': 'Arabic', 'flag': '🇦🇪', 'native': 'العربية'},
    {'name': 'Japanese', 'flag': '🇯🇵', 'native': '日本語'},
    {'name': 'Korean', 'flag': '🇰🇷', 'native': '한국어'},
    {'name': 'Turkish', 'flag': '🇹🇷', 'native': 'Türkçe'},
    {'name': 'Dutch', 'flag': '🇳🇱', 'native': 'Nederlands'},
    {'name': 'Greek', 'flag': '🇬🇷', 'native': 'Ελληνικά'},
    {'name': 'Hindi', 'flag': '🇮🇳', 'native': 'हिन्दी'},
  ];

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final selectedLanguage = userProvider.userModel?.language ?? 'English';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'LANGUAGE',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: _languages.length,
        separatorBuilder: (context, index) => const Divider(height: 1, indent: 20, endIndent: 20, color: Colors.white10),
        itemBuilder: (context, index) {
          final lang = _languages[index];
          final isSelected = selectedLanguage == lang['name'];

          return ListTile(
            onTap: () async {
              try {
                await userProvider.updateProfile(language: lang['name']);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Language changed to ${lang['native']}'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error updating language: $e')),
                  );
                }
              }
            },
            leading: Text(
              lang['flag']!,
              style: const TextStyle(fontSize: 24),
            ),
            title: Text(
              lang['name']!,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.white70,
              ),
            ),
            subtitle: Text(
              lang['native']!,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey,
              ),
            ),
            trailing: isSelected
                ? const Icon(Icons.check_circle, color: Color(0xFFE2B259))
                : null,
          );
        },
      ),
    );
  }
}

