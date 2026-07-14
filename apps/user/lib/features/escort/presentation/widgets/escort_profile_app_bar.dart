import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared/shared.dart';
import 'package:provider/provider.dart';
import '../../../../shared/models/escort_model.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:lushy_sweet/logic/providers/user_provider.dart';

class EscortProfileAppBar extends StatelessWidget {
  final Escort escort;
  final bool isWide;

  const EscortProfileAppBar({
    super.key,
    required this.escort,
    required this.isWide,
  });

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

  @override
  Widget build(BuildContext context) {
    final isFavorited = Provider.of<UserProvider>(context).isFavorited(escort.id);

    return SliverAppBar(
      expandedHeight: isWide ? 500 : 400,
      pinned: true,
      backgroundColor: AppTheme.backgroundDark,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            kIsWeb
                ? Image.network(
                    escort.imageUrl,
                    fit: BoxFit.cover,
                  )
                : CachedNetworkImage(
                    imageUrl: escort.imageUrl,
                    fit: BoxFit.cover,
                  ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                    Colors.black.withOpacity(0.8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: Icon(
            isFavorited ? Icons.favorite : Icons.favorite_border,
            color: isFavorited ? Colors.red : Colors.white,
          ),
          onPressed: () => _toggleFavorite(context),
        ),
        IconButton(
          icon: const Icon(Icons.share_outlined, color: Colors.white),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
