import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';

class EscortProfileRates extends StatelessWidget {
  final Escort escort;
  const EscortProfileRates({super.key, required this.escort});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final currencyService = SharedCurrencyService();
    
    final ratesMap = escort.professionalProfile?['rates'] as Map<String, dynamic>? ?? {};
    final escortCurrency = ratesMap['currency'] ?? 'USD';
    final userCurrency = userProvider.userModel?.userCurrency ?? 'USD';
    
    final sortedKeys = ratesMap.keys.where((k) => k != 'currency').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RATES',
          style: GoogleFonts.cinzel(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedKeys.length,
            separatorBuilder: (context, index) => const Divider(color: Colors.white10, height: 1),
            itemBuilder: (context, index) {
              final key = sortedKeys[index];
              final baseRate = double.tryParse(ratesMap[key].toString()) ?? 0.0;
              final convertedRate = currencyService.convert(baseRate, escortCurrency, userCurrency);
              final formattedRate = currencyService.format(convertedRate, userCurrency);

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(key, style: const TextStyle(color: Colors.white70)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formattedRate,
                          style: const TextStyle(
                            color: AppTheme.primaryGold,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (userCurrency != escortCurrency)
                          Text(
                            'Original: ${currencyService.format(baseRate, escortCurrency)}',
                            style: const TextStyle(color: Colors.grey, fontSize: 10),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
