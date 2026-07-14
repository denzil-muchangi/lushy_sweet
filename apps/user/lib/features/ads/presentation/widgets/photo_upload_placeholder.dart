import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PhotoUploadPlaceholder extends StatelessWidget {
  final XFile? image;
  final String? imageUrl;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const PhotoUploadPlaceholder({
    super.key,
    this.image,
    this.imageUrl,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final hasContent = image != null || imageUrl != null;
    
    return Stack(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1D),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasContent ? const Color(0xFFE2B259) : Colors.white10,
                width: hasContent ? 2 : 1,
              ),
              image: imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(imageUrl!),
                      fit: BoxFit.cover,
                    )
                  : (image != null
                      ? DecorationImage(
                          image: kIsWeb
                              ? NetworkImage(image!.path)
                              : FileImage(File(image!.path)) as ImageProvider,
                          fit: BoxFit.cover,
                        )
                      : null),
            ),
            child: !hasContent
                ? const Icon(
                    Icons.add_a_photo_outlined,
                    color: Color(0xFFE2B259),
                    size: 28,
                  )
                : null,
          ),
        ),
        if (hasContent)
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
