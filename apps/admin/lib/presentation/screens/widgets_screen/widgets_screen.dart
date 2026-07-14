import 'package:flutter/material.dart';
import '../../../core/theme/admin_theme.dart';

class WidgetsScreen extends StatelessWidget {
  const WidgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Button Element', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('Admin / Widgets / Button Element', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 32),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _ButtonsSection()),
              SizedBox(width: 24),
              Expanded(child: _OutlineButtonsSection()),
            ],
          ),
          const SizedBox(height: 32),
          Text('Tabs', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 32),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _TabsSection(title: 'Default Tabs')),
              SizedBox(width: 24),
              Expanded(child: _TabsSection(title: 'Justify Tabs', isJustified: true)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ButtonsSection extends StatelessWidget {
  const _ButtonsSection();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Simple buttons', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _btn('Primary', AdminTheme.primaryBlue),
                _btn('Secondary', const Color(0xFF6C757D)),
                _btn('Success', AdminTheme.successGreen),
                _btn('Info', const Color(0xFF0DCAF0)),
                _btn('Warning', AdminTheme.warningYellow),
                _btn('Error', AdminTheme.errorRed),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Simple with icon buttons', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _btnIcon('Primary', AdminTheme.primaryBlue, Icons.home),
                _btnIcon('Secondary', const Color(0xFF6C757D), Icons.settings),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _btn(String label, Color color) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      child: Text(label),
    );
  }

  Widget _btnIcon(String label, Color color, IconData icon) {
    return ElevatedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
}

class _OutlineButtonsSection extends StatelessWidget {
  const _OutlineButtonsSection();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Outline buttons', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _btn('Primary', AdminTheme.primaryBlue),
                _btn('Secondary', const Color(0xFF6C757D)),
                _btn('Success', AdminTheme.successGreen),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _btn(String label, Color color) {
    return OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      child: Text(label),
    );
  }
}

class _TabsSection extends StatelessWidget {
  final String title;
  final bool isJustified;
  const _TabsSection({required this.title, this.isJustified = false});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            DefaultTabController(
              length: 5,
              child: Column(
                children: [
                  TabBar(
                    isScrollable: !isJustified,
                    indicatorSize: isJustified ? TabBarIndicatorSize.tab : TabBarIndicatorSize.label,
                    labelColor: AdminTheme.primaryBlue,
                    unselectedLabelColor: AdminTheme.textSecondary,
                    indicatorColor: AdminTheme.primaryBlue,
                    tabs: const [
                      Tab(text: 'Home'),
                      Tab(text: 'Profile'),
                      Tab(text: 'Messages'),
                      Tab(text: 'Settings'),
                      Tab(text: 'Extra'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const SizedBox(
                    height: 100,
                    child: TabBarView(
                      children: [
                        Text('Lorem Ipsum is simply dummy text of the printing and typesetting industry...'),
                        Text('Profile content...'),
                        Text('Messages content...'),
                        Text('Settings content...'),
                        Text('Extra content...'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
