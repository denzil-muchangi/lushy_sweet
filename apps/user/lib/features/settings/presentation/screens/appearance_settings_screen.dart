import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../logic/providers/user_provider.dart';

class AppearanceSettingsScreen extends StatelessWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final themeMode = userProvider.userModel?.themeMode ?? 'dark';
    final highContrast = userProvider.highContrast;
    final animationsEnabled = userProvider.animationsEnabled;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'APPEARANCE',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      body: ListView(
        children: [
          _buildSectionHeader('Theme Mode'),
          _buildThemeOption(
            context,
            'Dark',
            Icons.dark_mode_outlined,
            themeMode == 'dark',
            () => userProvider.updateProfile(themeMode: 'dark'),
          ),
          _buildThemeOption(
            context,
            'Light',
            Icons.light_mode_outlined,
            themeMode == 'light',
            () => userProvider.updateProfile(themeMode: 'light'),
          ),
          _buildThemeOption(
            context,
            'System',
            Icons.settings_brightness_outlined,
            themeMode == 'system',
            () => userProvider.updateProfile(themeMode: 'system'),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Visual Style'),
          SwitchListTile(
            value: highContrast,
            onChanged: (v) => userProvider.updateProfile(highContrast: v),
            activeColor: Theme.of(context).colorScheme.primary,
            title: const Text('High Contrast', style: TextStyle(fontSize: 15)),
            subtitle: const Text('Increase readability of UI elements', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
          SwitchListTile(
            value: animationsEnabled,
            onChanged: (v) => userProvider.updateProfile(animationsEnabled: v),
            activeColor: Theme.of(context).colorScheme.primary,
            title: const Text('Animations', style: TextStyle(fontSize: 15)),
            subtitle: const Text('Enable interface transition effects', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    String name,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        color: isSelected ? colorScheme.primary : Colors.grey,
      ),
      title: Text(
        name,
        style: TextStyle(
          color: isSelected ? colorScheme.onSurface : colorScheme.onSurface.withOpacity(0.7),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.radio_button_checked, color: colorScheme.primary)
          : const Icon(Icons.radio_button_off, color: Colors.grey),
    );
  }
}
