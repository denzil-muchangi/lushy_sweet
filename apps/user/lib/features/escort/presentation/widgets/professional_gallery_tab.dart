import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared/shared.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../logic/providers/user_provider.dart';

class ProfessionalGalleryTab extends StatefulWidget {
  final bool isEditing;
  final List<dynamic> data;
  final Function(List<dynamic>) onChanged;

  const ProfessionalGalleryTab({
    super.key,
    required this.isEditing,
    required this.data,
    required this.onChanged,
  });

  @override
  State<ProfessionalGalleryTab> createState() => _ProfessionalGalleryTabState();
}

class _ProfessionalGalleryTabState extends State<ProfessionalGalleryTab> with AutomaticKeepAliveClientMixin {
  late List<String> _imageUrls;

  @override
  bool get wantKeepAlive => true;
  final SharedStorageService _storageService = SharedStorageService();
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _imageUrls = List<String>.from(widget.data);
  }

  Future<void> _pickAndUploadImage() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isEmpty) return;

    setState(() => _isUploading = true);
    try {
      final uid = context.read<UserProvider>().userModel?.uid;
      if (uid == null) throw Exception("User not logged in");

      // Upload images one by one or in batch if service supports it
      for (var image in images) {
        final url = await _storageService.uploadImage(image, 'escorts/$uid/gallery');
        setState(() {
          _imageUrls.add(url);
        });
      }
      
      setState(() => _isUploading = false);
      widget.onChanged(_imageUrls);
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload images: $e')),
        );
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imageUrls.removeAt(index);
    });
    widget.onChanged(_imageUrls);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        if (widget.isEditing)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Manage Gallery',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : _pickAndUploadImage,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('ADD PHOTOS'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGold,
                    foregroundColor: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        if (_isUploading)
          const LinearProgressIndicator(backgroundColor: Colors.transparent, color: AppTheme.primaryGold),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemCount: _imageUrls.length,
            itemBuilder: (context, index) {
              final url = _imageUrls[index];
              return Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        url,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: AppTheme.surfaceDark,
                            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppTheme.surfaceDark,
                          child: const Icon(Icons.error_outline, color: Colors.red),
                        ),
                      ),
                    ),
                  ),
                  if (widget.isEditing)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removeImage(index),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
                          child: const Icon(Icons.close, size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
