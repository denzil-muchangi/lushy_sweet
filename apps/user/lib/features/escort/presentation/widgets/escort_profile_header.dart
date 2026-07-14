import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';

class EscortProfileHeader extends StatelessWidget {
  final Escort escort;

  const EscortProfileHeader({super.key, required this.escort});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final currencyService = SharedCurrencyService();
    
    final rates = escort.professionalProfile?['rates'] as Map<String, dynamic>?;
    final escortCurrency = rates?['currency'] ?? 'USD';
    final userCurrency = userProvider.userModel?.userCurrency ?? 'USD';
    
    // Get the base rate amount
    final baseRateStr = rates?['1 Hour (In-call)']?.toString() ?? '0';
    final baseRate = double.tryParse(baseRateStr) ?? 0.0;
    
    // Convert to user's currency
    final convertedRate = currencyService.convert(baseRate, escortCurrency, userCurrency);
    final formattedRate = currencyService.format(convertedRate, userCurrency);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    escort.name.toUpperCase(),
                    style: GoogleFonts.cinzel(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGold,
                    ),
                  ),
                  if (escort.isVerified) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.verified, color: Colors.blue, size: 24),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${escort.age} years • ${escort.city}',
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formattedRate,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              'Per Hour (${userCurrency != escortCurrency ? 'Approx. ' : ''}$userCurrency)',
              style: const TextStyle(color: Colors.grey, fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }
}
