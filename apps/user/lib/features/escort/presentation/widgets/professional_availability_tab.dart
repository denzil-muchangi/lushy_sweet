import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ProfessionalAvailabilityTab extends StatefulWidget {
  final bool isEditing;
  final List<dynamic> data;
  final Function(List<dynamic>) onChanged;

  const ProfessionalAvailabilityTab({
    super.key,
    required this.isEditing,
    required this.data,
    required this.onChanged,
  });

  @override
  State<ProfessionalAvailabilityTab> createState() => _ProfessionalAvailabilityTabState();
}

class _ProfessionalAvailabilityTabState extends State<ProfessionalAvailabilityTab> with AutomaticKeepAliveClientMixin {
  late List<Map<String, dynamic>> _days;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _days = widget.data.map((e) => Map<String, dynamic>.from(e)).toList();
    if (_days.isEmpty) {
      _days = [
        {'day': 'Monday', 'hours': '10:00 - 22:00', 'isOpen': true},
        {'day': 'Tuesday', 'hours': '10:00 - 22:00', 'isOpen': true},
        {'day': 'Wednesday', 'hours': '10:00 - 22:00', 'isOpen': true},
        {'day': 'Thursday', 'hours': '10:00 - 00:00', 'isOpen': true},
        {'day': 'Friday', 'hours': '10:00 - 02:00', 'isOpen': true},
        {'day': 'Saturday', 'hours': '12:00 - 02:00', 'isOpen': true},
        {'day': 'Sunday', 'hours': 'Closed', 'isOpen': false},
      ];
    }
  }

  void _toggleDay(int index, bool value) {
    setState(() {
      _days[index]['isOpen'] = value;
      if (value && _days[index]['hours'] == 'Closed') {
        _days[index]['hours'] = '10:00 - 22:00';
      } else if (!value) {
        _days[index]['hours'] = 'Closed';
      }
    });
    widget.onChanged(_days);
  }

  Future<void> _pickHours(int index) async {
    if (!widget.isEditing || !_days[index]['isOpen']) return;

    final startController = TextEditingController();
    final endController = TextEditingController();
    
    // Simple split of current hours if possible
    final currentHours = _days[index]['hours'].split(' - ');
    if (currentHours.length == 2) {
      startController.text = currentHours[0];
      endController.text = currentHours[1];
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: Text('Edit Hours - ${_days[index]['day']}'),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: startController,
                decoration: const InputDecoration(labelText: 'From', hintText: '10:00'),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Text('-'),
            ),
            Expanded(
              child: TextField(
                controller: endController,
                decoration: const InputDecoration(labelText: 'To', hintText: '22:00'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('UPDATE', style: TextStyle(color: AppTheme.primaryGold)),
          ),
        ],
      ),
    );

    if (result == true && startController.text.isNotEmpty && endController.text.isNotEmpty) {
      setState(() {
        _days[index]['hours'] = '${startController.text} - ${endController.text}';
      });
      widget.onChanged(_days);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Weekly Schedule',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 16),
        ...List.generate(_days.length, (index) => _buildDayItem(index)),
      ],
    );
  }

  Widget _buildDayItem(int index) {
    final day = _days[index];
    final isOpen = day['isOpen'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: widget.isEditing ? () => _pickHours(index) : null,
        title: Text(day['day'], style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          day['hours'],
          style: TextStyle(
            color: isOpen ? AppTheme.primaryGold : Colors.red.withOpacity(0.5),
            fontSize: 13,
          ),
        ),
        trailing: widget.isEditing
            ? Switch(
                value: isOpen,
                onChanged: (val) => _toggleDay(index, val),
                activeColor: AppTheme.primaryGold,
              )
            : (isOpen
                ? const Icon(Icons.check_circle, color: Colors.green, size: 20)
                : const Icon(Icons.cancel, color: Colors.red, size: 20)),
      ),
    );
  }
}
