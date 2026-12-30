import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class ImageService {
  ImageService._();

  static final ImagePicker _picker = ImagePicker();

  static Future<List<String>> pickAndCompressImages({int maxImages = 5}) async {
    final picked = await _picker.pickMultiImage(limit: maxImages);
    if (picked.isEmpty) return const [];

    final List<String> compressedPaths = [];
    for (final xFile in picked.take(maxImages)) {
      final targetPath = '${xFile.path}_compressed.jpg';
      final result = await FlutterImageCompress.compressAndGetFile(
        xFile.path,
        targetPath,
        quality: 70,
        minWidth: 1080,
        minHeight: 1080,
      );
      if (result != null) {
        compressedPaths.add(result.path);
      } else if (File(xFile.path).existsSync()) {
        compressedPaths.add(xFile.path);
      }
    }
    return compressedPaths;
  }
}
