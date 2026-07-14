import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'photo_upload_placeholder.dart';

class PhotosStep extends StatelessWidget {
  final List<XFile> images;
  final List<String> existingImageUrls;
  final Function(XFile) onImageAdded;
  final Function(int) onImageRemoved;
  final Function(int) onExistingImageRemoved;

  const PhotosStep({
    super.key,
    required this.images,
    this.existingImageUrls = const [],
    required this.onImageAdded,
    required this.onImageRemoved,
    required this.onExistingImageRemoved,
  });

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );
    if (image != null) {
      onImageAdded(image);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload up to 6 high-quality photos',
          style: TextStyle(color: Colors.grey, fontSize: 14),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ...List.generate(
              existingImageUrls.length,
              (index) => PhotoUploadPlaceholder(
                imageUrl: existingImageUrls[index],
                onTap: () {},
                onRemove: () => onExistingImageRemoved(index),
              ),
            ),
            ...List.generate(
              images.length,
              (index) => PhotoUploadPlaceholder(
                image: images[index],
                onTap: () {}, // Maybe add preview logic later
                onRemove: () => onImageRemoved(index),
              ),
            ),
            if (images.length + existingImageUrls.length < 6)
              PhotoUploadPlaceholder(
                onTap: _pickImage,
                onRemove: () {},
              ),
          ],
        ),
        if (images.isEmpty && existingImageUrls.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'At least one photo is required',
              style: TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
