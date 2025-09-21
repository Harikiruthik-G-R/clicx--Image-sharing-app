import 'dart:io';
import 'package:flutter/material.dart';
import '../services/image_picker_service.dart';
import '../theme/theme_provider.dart';

/// Example widget demonstrating how to use the ImagePickerService
/// This shows all the different ways to pick images in your app
class ImagePickerExample extends StatefulWidget {
  const ImagePickerExample({super.key});

  @override
  State<ImagePickerExample> createState() => _ImagePickerExampleState();
}

class _ImagePickerExampleState extends State<ImagePickerExample> {
  File? selectedImage;
  List<File> multipleImages = [];
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Picker Examples'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: ThemeProvider.blueGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.camera_alt,
                    size: 48,
                    color: Colors.white,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Image Picker Demo',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Choose from camera or gallery',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Single Image Selection
            _buildSectionTitle('Single Image Selection'),
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.camera_alt,
                    label: 'Camera',
                    color: Colors.blue,
                    onTap: _pickFromCamera,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.photo_library,
                    label: 'Gallery',
                    color: Colors.green,
                    onTap: _pickFromGallery,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Show Image Source Dialog Button
            _buildActionButton(
              icon: Icons.add_photo_alternate,
              label: 'Show Source Dialog',
              color: Colors.purple,
              onTap: _showSourceDialog,
            ),

            const SizedBox(height: 24),

            // Multiple Images Selection
            _buildSectionTitle('Multiple Images Selection'),
            const SizedBox(height: 12),
            
            _buildActionButton(
              icon: Icons.photo_library_outlined,
              label: 'Pick Multiple Images',
              color: Colors.orange,
              onTap: _pickMultipleImages,
            ),

            const SizedBox(height: 24),

            // Permission Management
            _buildSectionTitle('Permission Management'),
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.security,
                    label: 'Check Permissions',
                    color: Colors.teal,
                    onTap: _checkPermissions,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.settings,
                    label: 'Request Permissions',
                    color: Colors.indigo,
                    onTap: _requestPermissions,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Display Selected Image
            if (selectedImage != null) ...[
              _buildSectionTitle('Selected Image'),
              const SizedBox(height: 12),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    selectedImage!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                icon: Icons.delete,
                label: 'Clear Image',
                color: Colors.red,
                onTap: () {
                  setState(() {
                    selectedImage = null;
                  });
                },
              ),
            ],

            // Display Multiple Images
            if (multipleImages.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildSectionTitle('Multiple Images (${multipleImages.length})'),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: multipleImages.length,
                itemBuilder: (context, index) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        multipleImages[index],
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                icon: Icons.clear_all,
                label: 'Clear All Images',
                color: Colors.red,
                onTap: () {
                  setState(() {
                    multipleImages.clear();
                  });
                },
              ),
            ],

            // Loading Indicator
            if (isLoading) ...[
              const SizedBox(height: 24),
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Processing...'),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      label: Text(
        label,
        style: const TextStyle(color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  // Image Picker Methods
  Future<void> _pickFromCamera() async {
    setState(() {
      isLoading = true;
    });

    try {
      final File? image = await ImagePickerService.pickImageFromCamera();
      if (image != null) {
        setState(() {
          selectedImage = image;
        });
        _showSuccessMessage('Image captured from camera!');
      }
    } catch (e) {
      _showErrorMessage('Camera error: ${e.toString()}');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _pickFromGallery() async {
    setState(() {
      isLoading = true;
    });

    try {
      final File? image = await ImagePickerService.pickImageFromGallery();
      if (image != null) {
        setState(() {
          selectedImage = image;
        });
        _showSuccessMessage('Image selected from gallery!');
      }
    } catch (e) {
      _showErrorMessage('Gallery error: ${e.toString()}');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _showSourceDialog() async {
    final File? image = await ImagePickerService.showImageSourceDialog(context);
    if (image != null) {
      setState(() {
        selectedImage = image;
      });
      _showSuccessMessage('Image selected successfully!');
    }
  }

  Future<void> _pickMultipleImages() async {
    setState(() {
      isLoading = true;
    });

    try {
      final List<File> images = await ImagePickerService.pickMultipleImages();
      if (images.isNotEmpty) {
        setState(() {
          multipleImages = images;
        });
        _showSuccessMessage('${images.length} images selected!');
      }
    } catch (e) {
      _showErrorMessage('Multiple images error: ${e.toString()}');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _checkPermissions() async {
    final bool hasPermissions = await ImagePickerService.checkPermissions();
    
    if (hasPermissions) {
      _showSuccessMessage('All permissions are granted!');
    } else {
      _showErrorMessage('Some permissions are missing. Please grant them.');
    }
  }

  Future<void> _requestPermissions() async {
    final bool granted = await ImagePickerService.requestPermissions();
    
    if (granted) {
      _showSuccessMessage('All permissions granted successfully!');
    } else {
      _showErrorMessage('Permission request denied. Please enable them in settings.');
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
