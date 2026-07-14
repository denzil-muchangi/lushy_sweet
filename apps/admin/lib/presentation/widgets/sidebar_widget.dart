import 'package:flutter/material.dart';
import 'package:sidebarx/sidebarx.dart';
import 'package:provider/provider.dart';
import 'package:admin_app/core/theme/admin_theme.dart';
import 'package:admin_app/logic/providers/admin_provider.dart';

class SidebarWidget extends StatelessWidget {
  const SidebarWidget({
    super.key,
    required SidebarXController controller,
  }) : _controller = controller;

  final SidebarXController _controller;

  @override
  Widget build(BuildContext context) {
    return SidebarX(
      controller: _controller,
      theme: SidebarXTheme(
        width: 260,
        decoration: const BoxDecoration(
          color: AdminTheme.sidebarBackground,
          border: Border(right: BorderSide(color: Color(0xFFE0E0E0))),
        ),
        textStyle: const TextStyle(color: AdminTheme.textSecondary, fontSize: 14),
        selectedTextStyle: const TextStyle(color: AdminTheme.primaryBlue, fontSize: 14, fontWeight: FontWeight.w600),
        itemTextPadding: const EdgeInsets.only(left: 20),
        selectedItemTextPadding: const EdgeInsets.only(left: 20),
        itemMargin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        selectedItemMargin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        selectedItemPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        itemDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
        ),
        selectedItemDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AdminTheme.primaryBlue.withValues(alpha: 0.08),
        ),
        iconTheme: const IconThemeData(color: AdminTheme.textSecondary, size: 20),
        selectedIconTheme: const IconThemeData(color: AdminTheme.primaryBlue, size: 20),
      ),
      extendedTheme: const SidebarXTheme(
        width: 260,
      ),
      headerBuilder: (context, extended) {
        return Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, color: AdminTheme.primaryBlue, size: 28),
              const SizedBox(width: 12),
              Text(
                'Lushy Sweet',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AdminTheme.primaryBlue,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
      items: [
        const SidebarXItem(icon: Icons.dashboard_outlined, label: 'Dashboard'),
        const SidebarXItem(icon: Icons.settings_remote_outlined, label: 'System Control'),
        const SidebarXItem(icon: Icons.person_outline, label: 'Users'),
        const SidebarXItem(icon: Icons.ads_click, label: 'Ads Management'),
        const SidebarXItem(icon: Icons.calendar_today_outlined, label: 'Calendar'),
        const SidebarXItem(icon: Icons.map_outlined, label: 'Map'),
        const SidebarXItem(icon: Icons.widgets_outlined, label: 'Widgets'),
        const SidebarXItem(icon: Icons.bar_chart_outlined, label: 'Charts'),
        const SidebarXItem(icon: Icons.table_chart_outlined, label: 'Tables'),
      ],
      footerBuilder: (context, extended) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Material(
            color: Colors.transparent,
            child: ListTile(
              leading: const Icon(Icons.logout, color: AdminTheme.errorRed),
              title: extended ? const Text('Logout', style: TextStyle(color: AdminTheme.errorRed)) : null,
              onTap: () => context.read<AdminProvider>().logout(),
            ),
          ),
        );
      },
    );
  }
}
