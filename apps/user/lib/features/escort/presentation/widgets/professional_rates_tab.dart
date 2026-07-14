import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';

class ProfessionalRatesTab extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic> data;
  final Function(Map<String, dynamic>) onChanged;

  const ProfessionalRatesTab({
    super.key,
    required this.isEditing,
    required this.data,
    required this.onChanged,
  });

  @override
  State<ProfessionalRatesTab> createState() => _ProfessionalRatesTabState();
}

class _ProfessionalRatesTabState extends State<ProfessionalRatesTab> with AutomaticKeepAliveClientMixin {
  late Map<String, dynamic> _rates;
  final Map<String, TextEditingController> _controllers = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _rates = Map<String, dynamic>.from(widget.data);
    if (_rates.isEmpty) {
      final user = context.read<UserProvider>().userModel;
      final defaultCurrency = user?.userCurrency ?? 'GBP';
      _rates = {
        '1 Hour (In-call)': '200',
        '1 Hour (Out-call)': '300',
        '2 Hours (In-call)': '350',
        '2 Hours (Out-call)': '500',
        'Overnight': '1500',
        'currency': defaultCurrency,
      };
    }
    _initControllers();
  }

  void _initControllers() {
    _rates.forEach((key, value) {
      if (key != 'currency') {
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

  void _updateRate(String key, String value) {
    _rates[key] = value;
    widget.onChanged(_rates);
  }

  void _removeRate(String key) {
    setState(() {
      _rates.remove(key);
      _controllers[key]?.dispose();
      _controllers.remove(key);
    });
    widget.onChanged(_rates);
  }

  Future<void> _addCustomRate() async {
    final titleController = TextEditingController();
    final valueController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: const Text('Add Custom Rate'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Duration/Type (e.g., 3 Hours)'),
              autofocus: true,
            ),
            TextField(
              controller: valueController,
              decoration: const InputDecoration(labelText: 'Rate Amount'),
              keyboardType: TextInputType.number,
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
      final key = titleController.text;
      final val = valueController.text;
      setState(() {
        _rates[key] = val;
        _controllers[key] = TextEditingController(text: val);
      });
      widget.onChanged(_rates);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final currency = _rates['currency'] ?? 'GBP';
    final currencySymbol = _getCurrencySymbol(currency);
    final sortedKeys = _rates.keys.where((k) => k != 'currency').toList();

    final List<String> supportedCurrencies = ['GBP', 'USD', 'EUR', 'AED', 'AUD', 'CAD', 'KES', 'JPY', 'CNY', 'ZAR'];
    if (!supportedCurrencies.contains(currency)) {
      supportedCurrencies.add(currency);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('Standard Rates', Icons.payments_outlined),
        ...sortedKeys.map((key) => _RateInput(
          label: key,
          controller: _controllers[key] ?? TextEditingController(text: _rates[key]?.toString() ?? '0'),
          isEditing: widget.isEditing,
          prefix: currencySymbol,
          onChanged: (val) => _updateRate(key, val),
          onDelete: () => _removeRate(key),
        )),
        
        if (widget.isEditing) ...[
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: _addCustomRate,
            icon: const Icon(Icons.add, size: 20),
            label: const Text('ADD CUSTOM RATE'),
            style: TextButton.styleFrom(foregroundColor: AppTheme.primaryGold),
          ),
        ],

        const SizedBox(height: 32),
        _buildSectionHeader('Settings', Icons.settings_outlined),
        const Text(
          'Currency',
          style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: currency,
          dropdownColor: AppTheme.surfaceDark,
          decoration: InputDecoration(
            enabled: widget.isEditing,
            filled: true,
            fillColor: AppTheme.surfaceDark,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          items: supportedCurrencies.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: widget.isEditing ? (val) {
            setState(() => _rates['currency'] = val!);
            widget.onChanged(_rates);
          } : null,
        ),
      ],
    );
  }

  String _getCurrencySymbol(String code) {
    switch (code) {
      case 'USD': return '\$';
      case 'EUR': return '€';
      case 'GBP': return '£';
      case 'KES': return 'KSh';
      case 'JPY': return '¥';
      case 'CNY': return '¥';
      case 'AED': return 'د.إ';
      default: return code;
    }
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

class _RateInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String prefix;
  final bool isEditing;
  final Function(String) onChanged;
  final VoidCallback onDelete;

  const _RateInput({
    required this.label,
    required this.controller,
    required this.isEditing,
    this.prefix = '',
    required this.onChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            ),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: controller,
                enabled: isEditing,
                onChanged: onChanged,
                textAlign: TextAlign.end,
                style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixText: prefix,
                  prefixStyle: const TextStyle(color: AppTheme.primaryGold),
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                ),
              ),
            ),
            if (isEditing)
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 20),
                onPressed: onDelete,
                padding: const EdgeInsets.only(left: 16),
                constraints: const BoxConstraints(),
              ),
          ],
        ),
      ),
    );
  }
}
