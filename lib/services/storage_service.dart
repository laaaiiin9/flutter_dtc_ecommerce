// Service class handling storage service operations.
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/foundation.dart';

class StorageService {

  StorageService._privateConstructor();
  static final StorageService instance = StorageService._privateConstructor();

  static const String _cloudName = 'wu7zj2nz';
  static const String _uploadPreset = 'home-ease';

  final CloudinaryPublic _cloudinary = CloudinaryPublic(
    _cloudName,
    _uploadPreset,
    cache: false,
  );

  Future<String> uploadImageBytes({
    required Uint8List bytes,
    required String folder,
    required String fileName,
  }) async {
    final response = await _cloudinary.uploadFile(
      CloudinaryFile.fromBytesData(
        bytes,
        identifier: fileName,
        folder: folder,
        resourceType: CloudinaryResourceType.Image,
      ),
    );
    return response.secureUrl;
  }

  Future<void> deleteImageByUrl(String url) async {

    debugPrint(
      'StorageService.deleteImageByUrl: skipped (requires server-side API secret)',
    );
  }

  String generateFileName(String prefix) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${prefix}_$timestamp';
  }

  Future<String> uploadProductImage({
    required Uint8List bytes,
    required String productId,
  }) {
    return uploadImageBytes(
      bytes: bytes,
      folder: 'products/$productId',
      fileName: generateFileName('img'),
    );
  }

  Future<String> uploadCategoryImage({
    required Uint8List bytes,
    required String categoryId,
  }) {
    return uploadImageBytes(
      bytes: bytes,
      folder: 'categories/$categoryId',
      fileName: generateFileName('img'),
    );
  }

  Future<String> uploadBannerImage({
    required Uint8List bytes,
    required String bannerId,
  }) {
    return uploadImageBytes(
      bytes: bytes,
      folder: 'banners/$bannerId',
      fileName: generateFileName('img'),
    );
  }

  Future<String> uploadAvatar({required Uint8List bytes, required String uid}) {
    return uploadImageBytes(
      bytes: bytes,
      folder: 'avatars/$uid',
      fileName: generateFileName('avatar'),
    );
  }
}
