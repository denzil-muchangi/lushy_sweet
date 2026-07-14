import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';

class ProfessionalDetailsTab extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic> data;
  final Function(Map<String, dynamic>) onChanged;

  const ProfessionalDetailsTab({
    super.key,
    required this.isEditing,
    required this.data,
    required this.onChanged,
  });

  @override
  State<ProfessionalDetailsTab> createState() => _ProfessionalDetailsTabState();
}

class _ProfessionalDetailsTabState extends State<ProfessionalDetailsTab> with AutomaticKeepAliveClientMixin {
  late Map<String, dynamic> _details;
  final Map<String, TextEditingController> _controllers = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _details = Map<String, dynamic>.from(widget.data);
    if (_details.isEmpty) {
      final user = context.read<UserProvider>().userModel;
      _details = {
        'Name': '',
        'Age': '',
        'About Me': '',
        'Gender': 'Female',
        'Location': '',
        'Height': '170 cm',
        'Hair': 'Blonde',
        'Eyes': 'Blue',
        'Body Type': 'Slim',
        'Primary Language': 'English (Fluent)',
        'Secondary Language': 'Spanish (Basic)',
        'Smoking': 'Non-smoker',
        'Tattoos': 'No',
        'Nationality': user?.country ?? 'British',
        'Orientation': 'Heterosexual',
      };
    }
    _initControllers();
  }

  void _initControllers() {
    _details.forEach((key, value) {
      // Only create controllers for fields that use them (the ones using _DetailInput)
      if (['Name', 'Age', 'About Me', 'Location', 'Height', 'Nationality', 'Orientation', 'Primary Language', 'Secondary Language'].contains(key)) {
        _controllers[key] = TextEditingController(text: value.toString());
      }
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _updateDetail(String key, String value) {
    _details[key] = value;
    widget.onChanged(_details);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildDetailSection('Basic Information', [
          _DetailInput(
            label: 'Display Name',
            controller: _controllers['Name']!,
            isEditing: widget.isEditing,
            onChanged: (val) => _updateDetail('Name', val),
          ),
          _DetailInput(
            label: 'Age',
            controller: _controllers['Age']!,
            isEditing: widget.isEditing,
            onChanged: (val) => _updateDetail('Age', val),
          ),
          _DetailTextArea(
            label: 'About Me',
            controller: _controllers['About Me']!,
            isEditing: widget.isEditing,
            onChanged: (val) => _updateDetail('About Me', val),
          ),
          _DetailDropdown(
            label: 'Gender',
            value: _details['Gender'] ?? 'Female',
            options: const ['Female', 'Male', 'Non-binary', 'Transgender'],
            isEditing: widget.isEditing,
            onChanged: (val) {
              setState(() => _details['Gender'] = val!);
              widget.onChanged(_details);
            },
          ),
          _DetailInput(
            label: 'Primary Location',
            controller: _controllers['Location']!,
            isEditing: widget.isEditing,
            onChanged: (val) => _updateDetail('Location', val),
          ),
        ]),
        const SizedBox(height: 24),
        _buildDetailSection('Appearance', [
          _DetailInput(
            label: 'Height',
            controller: _controllers['Height']!,
            isEditing: widget.isEditing,
            onChanged: (val) => _updateDetail('Height', val),
          ),
          _DetailDropdown(
            label: 'Hair Color',
            value: _details['Hair'] ?? 'Black',
            options: const ['Black', 'Brown', 'Blonde', 'Red', 'Grey', 'Other'],
            isEditing: widget.isEditing,
            onChanged: (val) {
              setState(() => _details['Hair'] = val!);
              widget.onChanged(_details);
            },
          ),
          _DetailDropdown(
            label: 'Eye Color',
            value: _details['Eyes'] ?? 'Brown',
            options: const ['Brown', 'Blue', 'Green', 'Hazel', 'Grey', 'Other'],
            isEditing: widget.isEditing,
            onChanged: (val) {
              setState(() => _details['Eyes'] = val!);
              widget.onChanged(_details);
            },
          ),
          _DetailDropdown(
            label: 'Body Type',
            value: _details['Body Type'] ?? 'Average',
            options: const ['Slim', 'Athletic', 'Average', 'Curvy', 'Plus Size'],
            isEditing: widget.isEditing,
            onChanged: (val) {
              setState(() => _details['Body Type'] = val!);
              widget.onChanged(_details);
            },
          ),
        ]),
        const SizedBox(height: 24),
        _buildDetailSection('Background', [
          _DetailInput(
            label: 'Nationality',
            controller: _controllers['Nationality']!,
            isEditing: widget.isEditing,
            onChanged: (val) => _updateDetail('Nationality', val),
          ),
          _DetailInput(
            label: 'Orientation',
            controller: _controllers['Orientation']!,
            isEditing: widget.isEditing,
            onChanged: (val) => _updateDetail('Orientation', val),
          ),
        ]),
        const SizedBox(height: 24),
        _buildDetailSection('Languages', [
          _DetailInput(
            label: 'Primary',
            controller: _controllers['Primary Language']!,
            isEditing: widget.isEditing,
            onChanged: (val) => _updateDetail('Primary Language', val),
          ),
          _DetailInput(
            label: 'Secondary',
            controller: _controllers['Secondary Language']!,
            isEditing: widget.isEditing,
            onChanged: (val) => _updateDetail('Secondary Language', val),
          ),
        ]),
        const SizedBox(height: 24),
        _buildDetailSection('Preferences', [
          _DetailDropdown(
            label: 'Smoking',
            value: _details['Smoking'] ?? 'Non-smoker',
            options: const ['Non-smoker', 'Light smoker', 'Smoker'],
            isEditing: widget.isEditing,
            onChanged: (val) {
              setState(() => _details['Smoking'] = val!);
              widget.onChanged(_details);
            },
          ),
          _DetailDropdown(
            label: 'Tattoos',
            value: _details['Tattoos'] ?? 'No',
            options: const ['No', 'Few', 'Many'],
            isEditing: widget.isEditing,
            onChanged: (val) {
              setState(() => _details['Tattoos'] = val!);
              widget.onChanged(_details);
            },
          ),
        ]),
      ],
    );
  }

  Widget _buildDetailSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            fontSize: 14,
            color: AppTheme.primaryGold,
          ),
        ),
        const SizedBox(height: 12),
        ...items,
      ],
    );
  }
}

class _DetailTextArea extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool isEditing;
  final Function(String) onChanged;

  const _DetailTextArea({
    required this.label,
    required this.controller,
    required this.isEditing,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            enabled: isEditing,
            onChanged: onChanged,
            maxLines: 5,
            minLines: 1,
            style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 14),
            decoration: InputDecoration(
              isDense: true,
              filled: isEditing,
              fillColor: Colors.white.withOpacity(0.05),
              border: isEditing ? OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.white10)) : InputBorder.none,
              contentPadding: isEditing ? const EdgeInsets.all(12) : EdgeInsets.zero,
              hintText: 'Describe yourself...',
              hintStyle: const TextStyle(color: Colors.white24, fontWeight: FontWeight.normal),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool isEditing;
  final Function(String) onChanged;

  const _DetailInput({
    required this.label,
    required this.controller,
    required this.isEditing,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              controller: controller,
              enabled: isEditing,
              onChanged: onChanged,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                hintText: 'Add info...',
                hintStyle: TextStyle(color: Colors.white24, fontWeight: FontWeight.normal),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final bool isEditing;
  final Function(String?) onChanged;

  const _DetailDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.isEditing,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 16),
          if (!isEditing)
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold))
          else
            Expanded(
              child: DropdownButton<String>(
                value: options.contains(value) ? value : options.first,
                isExpanded: true,
                underline: const SizedBox(),
                dropdownColor: AppTheme.surfaceDark,
                alignment: Alignment.centerRight,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                items: options.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: onChanged,
              ),
            ),
        ],
      ),
    );
  }
}
