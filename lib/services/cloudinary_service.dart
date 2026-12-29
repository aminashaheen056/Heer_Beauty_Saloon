import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// User-facing exception thrown when a Cloudinary image upload fails.
class CloudinaryUploadException implements Exception {
  final String code;
  final String message;

  const CloudinaryUploadException(this.code, this.message);

  @override
  String toString() => message;
}

/// Supported image upload constraints for Cloudinary unsigned uploads.
class CloudinaryUploadConstraints {
  CloudinaryUploadConstraints._();

  static const int maxBytes = 10 * 1024 * 1024; // 10 MB

  static const Set<String> allowedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'bmp',
    'heic',
    'heif',
  };

  static const Map<String, String> extensionByMime = {
    'image/jpeg': 'jpg',
    'image/jpg': 'jpg',
    'image/png': 'png',
    'image/webp': 'webp',
    'image/gif': 'gif',
    'image/bmp': 'bmp',
    'image/heic': 'heic',
    'image/heif': 'heif',
  };
}

/// Unsigned Cloudinary image upload service for HEER Beauty Saloon.
///
/// Uses only the public Cloud Name and unsigned Upload Preset.
/// Never store the Cloudinary API Secret in Flutter code.
class CloudinaryService {
  CloudinaryService._();

  static final CloudinaryService instance = CloudinaryService._();

  static const String cloudName = 'h4b99sss';
  static const String uploadPreset = 'heer_unsigned';
  static const String baseFolder = 'heer_beauty_saloon';
  static const Duration uploadTimeout = Duration(seconds: 60);

  static Uri get _uploadUri =>
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

  /// Validates format using declared MIME type, file extension, or magic bytes.
  static String _resolveExtension({
    required Uint8List bytes,
    required String fileName,
    String? declaredMimeType,
  }) {
    final normalizedMime = declaredMimeType?.trim().toLowerCase() ?? '';
    if (normalizedMime.isNotEmpty) {
      final mapped = CloudinaryUploadConstraints.extensionByMime[normalizedMime];
      if (mapped != null) return mapped;
      if (normalizedMime.startsWith('image/')) {
        throw CloudinaryUploadException(
          'unsupported-image-format',
          'Unsupported image format ($normalizedMime). Please select JPG, JPEG, PNG, WEBP, GIF, BMP, or HEIC.',
        );
      }
    }

    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < fileName.length - 1) {
      final ext = fileName.substring(dotIndex + 1).trim().toLowerCase();
      if (CloudinaryUploadConstraints.allowedExtensions.contains(ext)) {
        return ext == 'jpeg' ? 'jpg' : ext;
      }
    }

    // Fallback: inspect common image header magic bytes.
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'webp';
    }
    if (bytes.length >= 6 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46) {
      return 'gif';
    }

    throw CloudinaryUploadException(
      'unsupported-image-format',
      'Unsupported image format ("$fileName"). Please select JPG, JPEG, PNG, WEBP, GIF, BMP, or HEIC.',
    );
  }

  static String _sanitizeBaseName(String fileName) {
    final withoutPath = fileName.replaceAll('\\', '/').split('/').last;
    final dotIndex = withoutPath.lastIndexOf('.');
    final rawBase =
        dotIndex > 0 ? withoutPath.substring(0, dotIndex) : withoutPath;
    final cleaned = rawBase
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    if (cleaned.isEmpty) return 'image';
    return cleaned.length > 32 ? cleaned.substring(0, 32) : cleaned;
  }

  static String _buildFolder(String? folder) {
    final raw = (folder ?? '').trim();
    if (raw.isEmpty) return baseFolder;
    final cleaned = raw
        .replaceAll('\\', '/')
        .split('/')
        .where((s) => s.isNotEmpty)
        .map((s) => s.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_'))
        .join('/');
    if (cleaned.isEmpty) return baseFolder;
    if (cleaned == baseFolder || cleaned.startsWith('$baseFolder/')) {
      return cleaned;
    }
    return '$baseFolder/$cleaned';
  }

  /// Uploads raw image bytes to Cloudinary and returns the `secure_url`.
  Future<String> uploadImageBytes({
    required Uint8List bytes,
    String folder = 'salon_media',
    String fileName = 'image.jpg',
    String? mimeType,
  }) async {
    if (bytes.isEmpty) {
      throw const CloudinaryUploadException(
        'empty-file',
        'The selected image file is empty.',
      );
    }

    if (bytes.length > CloudinaryUploadConstraints.maxBytes) {
      final mb = (bytes.length / (1024 * 1024)).toStringAsFixed(1);
      throw CloudinaryUploadException(
        'file-too-large',
        'Image size ($mb MB) exceeds the 10 MB limit.',
      );
    }

    final ext = _resolveExtension(
      bytes: bytes,
      fileName: fileName,
      declaredMimeType: mimeType,
    );
    final baseName = _sanitizeBaseName(fileName);
    final uploadFileName = '${DateTime.now().millisecondsSinceEpoch}_$baseName.$ext';
    final targetFolder = _buildFolder(folder);

    try {
      final request = http.MultipartRequest('POST', _uploadUri)
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] = targetFolder
        ..files.add(
          http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: uploadFileName,
          ),
        );

      final streamedResponse = await request.send().timeout(uploadTimeout);
      final responseBody =
          await streamedResponse.stream.bytesToString().timeout(uploadTimeout);

      Map<String, dynamic> data = const {};
      if (responseBody.trim().isNotEmpty) {
        final decoded = jsonDecode(responseBody);
        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      }

      if (streamedResponse.statusCode >= 200 &&
          streamedResponse.statusCode < 300) {
        final imageUrl = data['secure_url']?.toString().trim() ?? '';
        if (imageUrl.isEmpty) {
          throw const CloudinaryUploadException(
            'missing-url',
            'Upload succeeded, but Cloudinary did not return a secure image URL.',
          );
        }
        return imageUrl;
      }

      final errorObj = data['error'];
      final serverMessage = errorObj is Map
          ? errorObj['message']?.toString().trim() ?? ''
          : '';
      throw CloudinaryUploadException(
        'http-${streamedResponse.statusCode}',
        serverMessage.isNotEmpty
            ? serverMessage
            : 'Image upload failed (HTTP ${streamedResponse.statusCode}).',
      );
    } on CloudinaryUploadException {
      rethrow;
    } on TimeoutException {
      throw const CloudinaryUploadException(
        'timeout',
        'Upload timed out. Please check your internet connection and try again.',
      );
    } on http.ClientException catch (e) {
      throw CloudinaryUploadException(
        'network-error',
        'Network error while uploading image: ${e.message}',
      );
    } on FormatException {
      throw const CloudinaryUploadException(
        'invalid-response',
        'Received an unexpected response from Cloudinary.',
      );
    } catch (e) {
      if (!kIsWeb && e is SocketException) {
        throw const CloudinaryUploadException(
          'no-internet',
          'No internet connection. Please connect and try again.',
        );
      }
      throw CloudinaryUploadException(
        'upload-error',
        'Could not upload image. Please try again.',
      );
    }
  }

  /// Uploads an [XFile] picked by `image_picker` (works on mobile & web).
  Future<String> uploadXFile({
    required XFile file,
    String folder = 'salon_media',
  }) async {
    final bytes = await file.readAsBytes();
    final safeName = file.name.trim().isNotEmpty
        ? file.name.trim()
        : file.path.replaceAll('\\', '/').split('/').last;
    return uploadImageBytes(
      bytes: bytes,
      folder: folder,
      fileName: safeName.isEmpty ? 'image.jpg' : safeName,
      mimeType: file.mimeType,
    );
  }

  /// Convenience static helper for uploading a [File] directly.
  static Future<String> uploadImage(
    File imageFile, {
    String folder = 'salon_media',
  }) async {
    final bytes = await imageFile.readAsBytes();
    final fileName = imageFile.path.replaceAll('\\', '/').split('/').last;
    return instance.uploadImageBytes(
      bytes: bytes,
      folder: folder,
      fileName: fileName.isEmpty ? 'image.jpg' : fileName,
    );
  }

  /// Returns a clear user-facing error message for upload failures.
  static String describeError(Object error) {
    if (error is CloudinaryUploadException) {
      return 'Upload failed: ${error.message}';
    }
    return 'Upload failed: $error';
  }
}
