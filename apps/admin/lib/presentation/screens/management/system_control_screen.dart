import 'package:flutter/material.dart';
import 'package:admin_app/core/theme/admin_theme.dart';

class SystemControlScreen extends StatefulWidget {
  const SystemControlScreen({super.key});

  @override
  State<SystemControlScreen> createState() => _SystemControlScreenState();
}

class _SystemControlScreenState extends State<SystemControlScreen> {
  bool _maintenanceMode = false;
  bool _registrationEnabled = true;
  String _minAppVersion = "1.0.0";
  final TextEditingController _notificationController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('System Control', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          Expanded(
            child: ListView(
              children: [
                _buildSection(
                  title: 'App Status',
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        title: const Text('Maintenance Mode'),
                        subtitle: const Text('Prevent users from accessing the app during updates'),
                        value: _maintenanceMode,
                        onChanged: (val) => setState(() => _maintenanceMode = val),
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        title: const Text('Enable New Registrations'),
                        subtitle: const Text('Allow or disallow new users to sign up'),
                        value: _registrationEnabled,
                        onChanged: (val) => setState(() => _registrationEnabled = val),
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        title: const Text('Minimum App Version'),
                        subtitle: Text('Current: $_minAppVersion'),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showVersionDialog(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildSection(
                  title: 'Broadcast Notification',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          TextField(
                            controller: _notificationController,
                            decoration: const InputDecoration(
                              labelText: 'Message to all users',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Notification broadcasted!')),
                              );
                              _notificationController.clear();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AdminTheme.primaryBlue,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Send Broadcast'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AdminTheme.primaryBlue)),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  void _showVersionDialog() {
    String newVersion = _minAppVersion;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Min Version'),
        content: TextField(
          onChanged: (val) => newVersion = val,
          decoration: const InputDecoration(hintText: "e.g. 1.1.0"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              setState(() => _minAppVersion = newVersion);
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
