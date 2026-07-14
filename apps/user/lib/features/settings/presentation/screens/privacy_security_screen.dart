import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _profilePublic = true;
  bool _showOnlineStatus = true;
  bool _twoFactorEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'PRIVACY & SECURITY',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      body: ListView(
        children: [
          _buildSectionHeader('Privacy'),
          SwitchListTile(
            activeColor: const Color(0xFFE2B259),
            title: const Text('Public Profile', style: TextStyle(fontSize: 15)),
            subtitle: const Text('Allow everyone to see your profile details', style: TextStyle(color: Colors.grey, fontSize: 12)),
            value: _profilePublic,
            onChanged: (v) => setState(() => _profilePublic = v),
          ),
          SwitchListTile(
            activeColor: const Color(0xFFE2B259),
            title: const Text('Online Status', style: TextStyle(fontSize: 15)),
            subtitle: const Text('Show when you are active on the app', style: TextStyle(color: Colors.grey, fontSize: 12)),
            value: _showOnlineStatus,
            onChanged: (v) => setState(() => _showOnlineStatus = v),
          ),
          _buildSectionHeader('Security'),
          _buildActionTile(
            icon: Icons.password_outlined,
            title: 'Change Password',
            onTap: () {},
          ),
          SwitchListTile(
            activeColor: const Color(0xFFE2B259),
            title: const Text('Two-Factor Authentication', style: TextStyle(fontSize: 15)),
            subtitle: const Text('Add an extra layer of security to your account', style: TextStyle(color: Colors.grey, fontSize: 12)),
            value: _twoFactorEnabled,
            onChanged: (v) => setState(() => _twoFactorEnabled = v),
          ),
          _buildActionTile(
            icon: Icons.devices_outlined,
            title: 'Active Sessions',
            subtitle: 'Manage devices where you are logged in',
            onTap: () {},
          ),
          _buildSectionHeader('Data Management'),
          _buildActionTile(
            icon: Icons.download_outlined,
            title: 'Download My Data',
            onTap: () {},
          ),
          _buildActionTile(
            icon: Icons.history_outlined,
            title: 'Clear Activity History',
            onTap: () {},
          ),
          const SizedBox(height: 40),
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

  Widget _buildActionTile({required IconData icon, required String title, String? subtitle, required VoidCallback onTap}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: const Color(0xFFE2B259)),
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)) : null,
      trailing: const Icon(Icons.chevron_right, color: Colors.white24),
    );
  }
}
