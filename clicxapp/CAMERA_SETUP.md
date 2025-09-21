# Camera and Gallery Setup Guide

This guide explains how to set up camera and gallery image picking functionality in your Flutter app using the `image_picker` and `camera` packages.

## 📋 Dependencies Added

The following dependencies have been added to `pubspec.yaml`:

```yaml
dependencies:
  image_picker: ^1.0.4      # For picking images from camera/gallery
  camera: ^0.10.5+5         # For camera functionality
  path_provider: ^2.1.1     # For file path management
  permission_handler: ^11.0.1 # For handling permissions
```

## 🔧 Android Configuration

### 1. Permissions in AndroidManifest.xml

Added the following permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Camera and Storage Permissions -->
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" 
                 android:maxSdkVersion="28" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
```

### 2. File Provider Configuration

Added file provider inside the `<application>` tag in AndroidManifest.xml:

```xml
<!-- File Provider for Camera -->
<provider
    android:name="androidx.core.content.FileProvider"
    android:authorities="${applicationId}.fileprovider"
    android:exported="false"
    android:grantUriPermissions="true">
    <meta-data
        android:name="android.support.FILE_PROVIDER_PATHS"
        android:resource="@xml/provider_paths" />
</provider>
```

### 3. Provider Paths Configuration

Created `android/app/src/main/res/xml/provider_paths.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<paths xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- External storage -->
    <external-path name="external_files" path="."/>
    
    <!-- Internal storage -->
    <files-path name="files" path="."/>
    
    <!-- Cache directory -->
    <cache-path name="cache" path="."/>
    
    <!-- External cache directory -->
    <external-cache-path name="external_cache" path="."/>
    
    <!-- External files directory -->
    <external-files-path name="external_files_path" path="."/>
</paths>
```

## 📱 Usage Examples

### Basic Image Picking

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../services/image_picker_service.dart';

// Pick from camera
Future<void> pickFromCamera() async {
  try {
    final File? image = await ImagePickerService.pickImageFromCamera();
    if (image != null) {
      // Use the image
      print('Image path: ${image.path}');
    }
  } catch (e) {
    print('Camera error: $e');
  }
}

// Pick from gallery
Future<void> pickFromGallery() async {
  try {
    final File? image = await ImagePickerService.pickImageFromGallery();
    if (image != null) {
      // Use the image
      print('Image path: ${image.path}');
    }
  } catch (e) {
    print('Gallery error: $e');
  }
}

// Show source selection dialog
Future<void> showImagePicker(BuildContext context) async {
  final File? image = await ImagePickerService.showImageSourceDialog(context);
  if (image != null) {
    // Use the image
    print('Selected image: ${image.path}');
  }
}
```

### Multiple Image Selection

```dart
// Pick multiple images from gallery
Future<void> pickMultipleImages() async {
  try {
    final List<File> images = await ImagePickerService.pickMultipleImages();
    print('Selected ${images.length} images');
    
    for (File image in images) {
      print('Image path: ${image.path}');
    }
  } catch (e) {
    print('Multiple images error: $e');
  }
}
```

### Permission Management

```dart
// Check if permissions are granted
Future<void> checkPermissions() async {
  final bool hasPermissions = await ImagePickerService.checkPermissions();
  if (hasPermissions) {
    print('All permissions granted');
  } else {
    print('Missing permissions');
  }
}

// Request permissions
Future<void> requestPermissions() async {
  final bool granted = await ImagePickerService.requestPermissions();
  if (granted) {
    print('Permissions granted');
  } else {
    print('Permissions denied');
  }
}
```

## 🎯 Key Features

### ImagePickerService Class

The `ImagePickerService` provides the following methods:

- **`pickImageFromCamera()`** - Capture image using camera
- **`pickImageFromGallery()`** - Select image from gallery
- **`pickMultipleImages()`** - Select multiple images from gallery
- **`showImageSourceDialog()`** - Show dialog to choose camera or gallery
- **`checkPermissions()`** - Check if required permissions are granted
- **`requestPermissions()`** - Request required permissions

### Camera Screen Features

The updated `CameraScreen` includes:

- **Real image capture** using device camera
- **Gallery access** for selecting existing photos
- **Filter preview** with 8 different filters
- **Loading states** during image processing
- **Error handling** with user-friendly messages
- **Image display** with filter overlay
- **Retake/Done options** after capture

## 🔒 Android 10+ Storage Permissions

The setup handles Android 10+ (API 29+) scoped storage:

- Uses `READ_MEDIA_IMAGES` for Android 13+ (API 33+)
- Falls back to `READ_EXTERNAL_STORAGE` for older versions
- `WRITE_EXTERNAL_STORAGE` limited to API 28 and below

## 🚀 Installation Steps

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **For Android development:**
   - All Android configurations are already set up
   - No additional steps required

3. **For iOS development (if needed):**
   - Add camera and photo library usage descriptions to `ios/Runner/Info.plist`:
   ```xml
   <key>NSCameraUsageDescription</key>
   <string>This app needs camera access to take photos</string>
   <key>NSPhotoLibraryUsageDescription</key>
   <string>This app needs photo library access to select images</string>
   ```

## 🧪 Testing

1. **Run the app:**
   ```bash
   flutter run
   ```

2. **Test camera functionality:**
   - Navigate to camera screen
   - Tap capture button
   - Grant camera permission when prompted
   - Take a photo and verify it displays

3. **Test gallery functionality:**
   - Tap gallery button in camera screen
   - Grant storage permission when prompted
   - Select an image and verify it displays

4. **Test filters:**
   - Select different filters
   - Verify filter overlay appears on image

## 📝 Notes

- **Permissions:** The app will automatically request permissions when needed
- **Error Handling:** All methods include proper error handling and user feedback
- **Performance:** Images are automatically compressed to reasonable sizes
- **Compatibility:** Supports Android 6.0+ (API 23+) and iOS 9.0+

## 🔍 Troubleshooting

### Common Issues:

1. **Permission Denied:**
   - Ensure permissions are added to AndroidManifest.xml
   - Check if user granted permissions in device settings

2. **File Provider Error:**
   - Verify provider_paths.xml exists and is properly configured
   - Check file provider authority matches your app's package name

3. **Camera Not Working:**
   - Test on physical device (camera doesn't work in emulator)
   - Ensure camera permission is granted

4. **Gallery Access Issues:**
   - Check storage permissions
   - For Android 13+, ensure READ_MEDIA_IMAGES permission is granted

For more examples, check the `lib/examples/image_picker_example.dart` file which demonstrates all functionality.
