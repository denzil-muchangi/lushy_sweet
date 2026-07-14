import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared/shared.dart';
import 'package:provider/provider.dart';
import '../models/escort_model.dart';
import '../../features/escort/presentation/screens/escort_profile_screen.dart';
import '../../../logic/providers/user_provider.dart';

class ProfileCard extends StatelessWidget {
  final Escort escort;
  const ProfileCard({super.key, required this.escort});

  Future<void> _toggleFavorite(BuildContext context) async {
    final provider = Provider.of<UserProvider>(context, listen: false);

    if (!provider.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to save profiles')),
      );
      return;
    }

    try {
      await provider.toggleFavorite(escort.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Widget _buildPrice(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final currencyService = SharedCurrencyService();

    final ratesMap = escort.professionalProfile?['rates'] as Map<String, dynamic>? ?? {};
    final escortCurrency = ratesMap['currency'] ?? 'USD';
    final userCurrency = userProvider.userModel?.userCurrency ?? 'USD';

    // Get the base rate amount
    final baseRateStr = ratesMap['1 Hour (In-call)']?.toString() ?? '0';
    final baseRate = double.tryParse(baseRateStr) ?? 0.0;

    // If no professional profile rates, fallback to escort.rate string
    if (baseRate == 0 && escort.rate.isNotEmpty) {
      return Text(
        escort.rate,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      );
    }

    // Convert to user's currency
    final convertedRate = currencyService.convert(baseRate, escortCurrency, userCurrency);
    final formattedRate = currencyService.format(convertedRate, userCurrency);

    return Text(
      formattedRate,
      style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final isFavorited = userProvider.isFavorited(escort.id);
    final isMe = userProvider.userModel?.uid == escort.id;

    return GestureDetector(
      onTap: () {
        context.read<UserProvider>().addToHistory(escort.id);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EscortProfileScreen(escort: escort),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      kIsWeb 
                        ? Image.network(
                            escort.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(color: Colors.grey[900], child: const Icon(Icons.person, color: Colors.white24)),
                          )
                        : CachedNetworkImage(
                            imageUrl: escort.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            placeholder: (context, url) =>
                                Container(color: Colors.grey[900]),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.person),
                          ),
                      // Gradient overlay for readability
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.center,
                            colors: [
                              Colors.black.withOpacity(0.8),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      // Status Badge (Online/Offline)
                      if (isMe || escort.isOnline)
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isMe ? Colors.blue.withOpacity(0.8) : Colors.green.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.circle, color: Colors.white, size: 6),
                                const SizedBox(width: 4),
                                Text(
                                  isMe ? 'YOU' : 'ONLINE',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              escort.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                letterSpacing: 0.5,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (escort.isVerified)
                            const Icon(
                              Icons.verified,
                              color: Colors.blue,
                              size: 14,
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${escort.age} yrs • ${escort.city}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildPrice(context),
                          const Icon(Icons.star, color: Colors.amber, size: 12),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Heart button
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => _toggleFavorite(context),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFavorited ? Icons.favorite : Icons.favorite_border,
                    color: isFavorited ? Colors.red : Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
