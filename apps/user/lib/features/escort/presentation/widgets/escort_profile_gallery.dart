import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../shared/models/escort_model.dart';

class EscortProfileGallery extends StatelessWidget {
  final Escort escort;
  const EscortProfileGallery({super.key, required this.escort});

  @override
  Widget build(BuildContext context) {
    final List<dynamic> gallery = escort.professionalProfile?['gallery'] ?? [
      'https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=400',
      'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?q=80&w=400',
      'https://images.unsplash.com/photo-1503220317375-aaad61436b1b?q=80&w=400',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'GALLERY',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: gallery.length,
            itemBuilder: (context, index) {
              final imageUrl = gallery[index].toString();
              return Container(
                width: 120,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: kIsWeb
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: Colors.grey[900], child: const Icon(Icons.broken_image, color: Colors.white10)),
                      )
                    : CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(color: Colors.grey[900]),
                        errorWidget: (context, url, error) => const Icon(Icons.broken_image),
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}
