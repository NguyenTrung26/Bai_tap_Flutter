import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();

  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<bool> requestGalleryPermission() async {
    final status = await Permission.photos.request();
    return status.isGranted || status.isLimited;
  }

  Future<File?> pickFromCamera() async {
    try {
      final hasPermission = await requestCameraPermission();
      if (!hasPermission) {
        print('Camera permission denied');
        return null;
      }

      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (photo == null) return null;

      // Copy to permanent storage
      return await _saveToAppDirectory(File(photo.path));
    } catch (e) {
      print('Error picking from camera: $e');
      return null;
    }
  }

  Future<File?> pickFromGallery() async {
    try {
      final hasPermission = await requestGalleryPermission();
      if (!hasPermission) {
        print('Gallery permission denied');
        return null;
      }

      final XFile? photo = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (photo == null) return null;

      // Copy to permanent storage
      return await _saveToAppDirectory(File(photo.path));
    } catch (e) {
      print('Error picking from gallery: $e');
      return null;
    }
  }

  Future<File> _saveToAppDirectory(File sourceFile) async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String fileName = 'IMG_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final String newPath = '${appDir.path}/$fileName';

    return await sourceFile.copy(newPath);
  }

  Future<bool> deleteImage(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }
}
