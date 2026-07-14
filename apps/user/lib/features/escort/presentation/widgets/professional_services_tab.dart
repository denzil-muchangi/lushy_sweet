import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ProfessionalServicesTab extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic> data;
  final Function(Map<String, dynamic>) onChanged;

  const ProfessionalServicesTab({
    super.key,
    required this.isEditing,
    required this.data,
    required this.onChanged,
  });

  @override
  State<ProfessionalServicesTab> createState() => _ProfessionalServicesTabState();
}

class _ProfessionalServicesTabState extends State<ProfessionalServicesTab> with AutomaticKeepAliveClientMixin {
  late Map<String, dynamic> _services;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _services = Map<String, dynamic>.from(widget.data);
    if (_services.isEmpty) {
      _services = {
        'Dinner Date': true,
        'Travel Companion': true,
        'Social Events': false,
        'Massage': false,
        'Guided Tours': true,
      };
    }
  }

  void _toggleService(String title, bool value) {
    setState(() {
      _services[title] = value;
    });
    widget.onChanged(_services);
  }

  Future<void> _addCustomService() async {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: const Text('Add Custom Service'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Service Title'),
              autofocus: true,
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Description (Optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ADD', style: TextStyle(color: AppTheme.primaryGold)),
          ),
        ],
      ),
    );

    if (result == true && titleController.text.isNotEmpty) {
      setState(() {
        _services[titleController.text] = true;
      });
      widget.onChanged(_services);
    }
  }

  void _removeService(String title) {
    setState(() {
      _services.remove(title);
    });
    widget.onChanged(_services);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final standardServices = ['Dinner Date', 'Travel Companion', 'Social Events', 'Massage', 'Guided Tours'];
    final customServices = _services.keys.where((k) => !standardServices.contains(k)).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('Standard Services', Icons.star_outline),
        _buildServiceItem('Dinner Date', 'Accompaniment for dinner and social events'),
        _buildServiceItem('Travel Companion', 'Accompany you on business or leisure trips'),
        _buildServiceItem('Social Events', 'Parties, galas, and corporate events'),
        const SizedBox(height: 24),
        _buildSectionHeader('Specialties', Icons.auto_awesome_outlined),
        _buildServiceItem('Massage', 'Relaxing Swedish or deep tissue massage'),
        _buildServiceItem('Guided Tours', 'Local city tours and history'),
        
        if (customServices.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildSectionHeader('Custom Services', Icons.add_circle_outline),
          ...customServices.map((s) => _buildServiceItem(s, '', isCustom: true)),
        ],

        const SizedBox(height: 32),
        if (widget.isEditing)
          ElevatedButton.icon(
            onPressed: _addCustomService,
            icon: const Icon(Icons.add),
            label: const Text('ADD CUSTOM SERVICE'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGold,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
      ],
    );
  }

  Widget _buildServiceItem(String title, String description, {bool isCustom = false}) {
    final isSelected = _services[title] == true;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppTheme.primaryGold.withOpacity(0.5) : Colors.white10,
        ),
      ),
      child: CheckboxListTile(
        value: isSelected,
        onChanged: widget.isEditing ? (val) => _toggleService(title, val!) : null,
        activeColor: AppTheme.primaryGold,
        checkColor: Colors.black,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: description.isNotEmpty ? Text(description, style: const TextStyle(color: Colors.grey, fontSize: 12)) : null,
        secondary: isCustom && widget.isEditing 
          ? IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
              onPressed: () => _removeService(title),
            )
          : Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? AppTheme.primaryGold : Colors.grey,
            ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryGold, size: 20),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
