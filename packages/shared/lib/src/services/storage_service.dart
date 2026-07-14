import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:image/image.dart' as img;

class SharedStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  /// Maximum dimension (width or height) for uploaded images
  static const int _maxDimension = 1200;
  
  /// Image quality for JPG encoding (0-100)
  static const int _imageQuality = 80;

  Future<Uint8List> _optimizeImage(XFile image) async {
    final Uint8List originalBytes = await image.readAsBytes();
    
    // Decode the image
    img.Image? decodedImage = img.decodeImage(originalBytes);
    if (decodedImage == null) return originalBytes;

    // Fix orientation from EXIF data
    decodedImage = img.bakeOrientation(decodedImage);

    // Resize if necessary while maintaining aspect ratio
    if (decodedImage.width > _maxDimension || decodedImage.height > _maxDimension) {
      if (decodedImage.width > decodedImage.height) {
        decodedImage = img.copyResize(decodedImage, width: _maxDimension);
      } else {
        decodedImage = img.copyResize(decodedImage, height: _maxDimension);
      }
    }

    // Encode to JPG with specified quality
    return Uint8List.fromList(img.encodeJpg(decodedImage, quality: _imageQuality));
  }

  Future<String> uploadImage(XFile image, String folder) async {
    try {
      final String fileName = '${_uuid.v4()}.jpg';
      final Reference ref = _storage.ref().child(folder).child(fileName);

      final Uint8List optimizedBytes = await _optimizeImage(image);
      await ref.putData(optimizedBytes, SettableMetadata(contentType: 'image/jpeg'));

      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint("Upload error: $e");
      rethrow;
    }
  }

  Future<List<String>> uploadImages(List<XFile> images, String folder) async {
    final List<String> urls = [];
    for (final image in images) {
      final url = await uploadImage(image, folder);
      urls.add(url);
    }
    return urls;
  }
}
