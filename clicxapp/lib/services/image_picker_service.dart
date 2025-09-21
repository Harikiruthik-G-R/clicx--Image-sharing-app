import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ImagePickerService {
  static final ImagePicker _picker = ImagePicker();

  /// Pick image from camera
  static Future<File?> pickImageFromCamera() async {
    try {
      // Request camera permission
      final cameraPermission = await Permission.camera.request();
      
      if (cameraPermission.isDenied) {
        throw Exception('Camera permission denied');
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('Error picking image from camera: $e');
      rethrow;
    }
  }

  /// Pick image from gallery
  static Future<File?> pickImageFromGallery() async {
    try {
      // Request storage permission for Android
      PermissionStatus permission;
      
      if (Platform.isAndroid) {
        // For Android 13+ (API 33+)
        if (await _isAndroid13OrHigher()) {
          permission = await Permission.photos.request();
        } else {
          // For Android 12 and below
          permission = await Permission.storage.request();
        }
      } else {
        // For iOS
        permission = await Permission.photos.request();
      }

      if (permission.isDenied) {
        throw Exception('Storage permission denied');
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('Error picking image from gallery: $e');
      rethrow;
    }
  }

  /// Pick multiple images from gallery
  static Future<List<File>> pickMultipleImages() async {
    try {
      // Request storage permission
      PermissionStatus permission;
      
      if (Platform.isAndroid) {
        if (await _isAndroid13OrHigher()) {
          permission = await Permission.photos.request();
        } else {
          permission = await Permission.storage.request();
        }
      } else {
        permission = await Permission.photos.request();
      }

      if (permission.isDenied) {
        throw Exception('Storage permission denied');
      }

      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      return images.map((xFile) => File(xFile.path)).toList();
    } catch (e) {
      debugPrint('Error picking multiple images: $e');
      rethrow;
    }
  }

  /// Show image source selection dialog
  static Future<File?> showImageSourceDialog(BuildContext context) async {
    return showModalBottomSheet<File?>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('Camera'),
              subtitle: const Text('Take a new photo'),
              onTap: () async {
                Navigator.pop(context);
                try {
                  final file = await pickImageFromCamera();
                  if (context.mounted) {
                    Navigator.pop(context, file);
                  }
                } catch (e) {
                  if (context.mounted) {
                    _showErrorDialog(context, 'Camera Error', e.toString());
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('Gallery'),
              subtitle: const Text('Choose from gallery'),
              onTap: () async {
                Navigator.pop(context);
                try {
                  final file = await pickImageFromGallery();
                  if (context.mounted) {
                    Navigator.pop(context, file);
                  }
                } catch (e) {
                  if (context.mounted) {
                    _showErrorDialog(context, 'Gallery Error', e.toString());
                  }
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// Check if Android version is 13 or higher
  static Future<bool> _isAndroid13OrHigher() async {
    if (Platform.isAndroid) {
      final androidInfo = await _getAndroidVersion();
      return androidInfo >= 33; // Android 13 is API level 33
    }
    return false;
  }

  /// Get Android SDK version
  static Future<int> _getAndroidVersion() async {
    // This is a simplified version. In a real app, you might want to use
    // device_info_plus package for more accurate device information
    return 33; // Assume modern Android for this example
  }

  /// Show error dialog
  static void _showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Check and request permissions
  static Future<bool> checkPermissions() async {
    if (Platform.isAndroid) {
      final cameraStatus = await Permission.camera.status;
      final storageStatus = await _isAndroid13OrHigher()
          ? await Permission.photos.status
          : await Permission.storage.status;

      return cameraStatus.isGranted && storageStatus.isGranted;
    } else if (Platform.isIOS) {
      final cameraStatus = await Permission.camera.status;
      final photosStatus = await Permission.photos.status;

      return cameraStatus.isGranted && photosStatus.isGranted;
    }
    return false;
  }

  /// Request all required permissions
  static Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final Map<Permission, PermissionStatus> permissions = await [
        Permission.camera,
        await _isAndroid13OrHigher() ? Permission.photos : Permission.storage,
      ].request();

      return permissions.values.every((status) => status.isGranted);
    } else if (Platform.isIOS) {
      final Map<Permission, PermissionStatus> permissions = await [
        Permission.camera,
        Permission.photos,
      ].request();

      return permissions.values.every((status) => status.isGranted);
    }
    return false;
  }
}
