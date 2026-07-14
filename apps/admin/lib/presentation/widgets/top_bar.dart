import 'package:flutter/material.dart';
import 'package:admin_app/core/theme/admin_theme.dart';

class TopBar extends StatelessWidget {
  final VoidCallback? onMenuPressed;

  const TopBar({super.key, this.onMenuPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AdminTheme.sidebarBackground,
        border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: Row(
        children: [
          if (onMenuPressed != null) ...[
            IconButton(
              onPressed: onMenuPressed,
              icon: const Icon(Icons.menu),
            ),
            const SizedBox(width: 8),
          ],
          const Icon(Icons.grid_view, color: AdminTheme.textSecondary, size: 20),
          const SizedBox(width: 24),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: AdminTheme.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Search dashboard...',
                  prefixIcon: Icon(Icons.search, size: 20, color: AdminTheme.textSecondary),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.only(top: 8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 24),
          const Icon(Icons.dark_mode_outlined, color: AdminTheme.textSecondary, size: 20),
          const SizedBox(width: 16),
          const Icon(Icons.notifications_none, color: AdminTheme.textSecondary, size: 20),
          const SizedBox(width: 16),
          const CircleAvatar(
            radius: 16,
            backgroundColor: AdminTheme.primaryBlue,
            child: Icon(Icons.person, color: Colors.white, size: 20),
            // Replacing failing network image with a person icon or placeholder
            // backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=32'),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.settings_outlined, color: AdminTheme.textSecondary, size: 20),
        ],
      ),
    );
  }
}
