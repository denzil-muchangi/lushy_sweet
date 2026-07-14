import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';
import '../../../../shared/models/escort_model.dart';

class BookingScreen extends StatefulWidget {
  final Escort escort;
  const BookingScreen({super.key, required this.escort});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String? _selectedService;
  String? _selectedDuration;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 20, minute: 0);
  String _locationType = 'In-call';
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryGold,
              onPrimary: Colors.black,
              surface: AppTheme.surfaceDark,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryGold,
              onPrimary: Colors.black,
              surface: AppTheme.surfaceDark,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _submitBooking() async {
    if (_selectedService == null || _selectedDuration == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select service and duration')),
      );
      return;
    }

    final userProvider = context.read<UserProvider>();
    if (!userProvider.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to book')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final bookingService = SharedBookingService();
      
      final rates = widget.escort.professionalProfile?['rates'] as Map<String, dynamic>? ?? {};
      final price = double.tryParse(rates[_selectedDuration] ?? '0') ?? 0.0;
      final currency = rates['currency'] ?? 'GBP';

      final bookingDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final booking = BookingModel(
        id: '',
        clientId: userProvider.userModel!.uid,
        escortId: widget.escort.id,
        escortName: widget.escort.name,
        escortImageUrl: widget.escort.imageUrl,
        serviceType: _selectedService!,
        dateTime: bookingDateTime,
        duration: _selectedDuration!,
        location: _locationType,
        locationDetails: _locationController.text,
        totalPrice: price,
        currency: currency,
        notes: _notesController.text,
        createdAt: DateTime.now(),
      );

      await bookingService.createBooking(booking);

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: AppTheme.surfaceDark,
            title: const Text('Booking Requested', style: TextStyle(color: Colors.white)),
            content: const Text(
              'Your booking request has been sent to the provider. You will be notified once they confirm it.',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Go back to profile
                },
                child: const Text('OK', style: TextStyle(color: AppTheme.primaryGold)),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = (widget.escort.professionalProfile?['services'] as Map<String, dynamic>? ?? {})
        .entries
        .where((e) => e.value == true)
        .map((e) => e.key)
        .toList();

    final rates = (widget.escort.professionalProfile?['rates'] as Map<String, dynamic>? ?? {})
        .keys
        .where((k) => k != 'currency')
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: Text('BOOK ${widget.escort.name.toUpperCase()}', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Select Service'),
            const SizedBox(height: 12),
            if (services.isEmpty)
              const Text('No services listed.', style: TextStyle(color: Colors.grey))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: services.map((s) => ChoiceChip(
                  label: Text(s),
                  selected: _selectedService == s,
                  onSelected: (selected) => setState(() => _selectedService = selected ? s : null),
                  selectedColor: AppTheme.primaryGold,
                  backgroundColor: AppTheme.surfaceDark,
                  labelStyle: TextStyle(color: _selectedService == s ? Colors.black : Colors.white70),
                )).toList(),
              ),
            const SizedBox(height: 24),
            _buildSectionTitle('Select Duration / Rate'),
            const SizedBox(height: 12),
            if (rates.isEmpty)
              const Text('No rates listed.', style: TextStyle(color: Colors.grey))
            else
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: rates.map((rate) => RadioListTile<String>(
                    title: Text(rate, style: const TextStyle(color: Colors.white)),
                    value: rate,
                    groupValue: _selectedDuration,
                    onChanged: (val) => setState(() => _selectedDuration = val),
                    activeColor: AppTheme.primaryGold,
                    dense: true,
                  )).toList(),
                ),
              ),
            const SizedBox(height: 24),
            _buildSectionTitle('Date & Time'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceDark,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: AppTheme.primaryGold, size: 18),
                          const SizedBox(width: 12),
                          Text(_selectedDate.toString().split(' ')[0], style: const TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectTime(context),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceDark,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, color: AppTheme.primaryGold, size: 18),
                          const SizedBox(width: 12),
                          Text(_selectedTime.format(context), style: const TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Location'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('In-call')),
                    selected: _locationType == 'In-call',
                    onSelected: (s) => setState(() => _locationType = 'In-call'),
                    selectedColor: AppTheme.primaryGold,
                    backgroundColor: AppTheme.surfaceDark,
                    labelStyle: TextStyle(color: _locationType == 'In-call' ? Colors.black : Colors.white70),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Out-call')),
                    selected: _locationType == 'Out-call',
                    onSelected: (s) => setState(() => _locationType = 'Out-call'),
                    selectedColor: AppTheme.primaryGold,
                    backgroundColor: AppTheme.surfaceDark,
                    labelStyle: TextStyle(color: _locationType == 'Out-call' ? Colors.black : Colors.white70),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locationController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: _locationType == 'In-call' ? 'Hotel / Apartment Name' : 'Enter your address',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: AppTheme.surfaceDark,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Additional Notes'),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Any special requests or details...',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: AppTheme.surfaceDark,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSubmitting 
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : const Text('CONFIRM BOOKING REQUEST', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold, letterSpacing: 1, fontSize: 14),
      ),
    );
  }
}
