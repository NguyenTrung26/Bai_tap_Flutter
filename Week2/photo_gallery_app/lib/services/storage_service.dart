import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/photo_item.dart';

class StorageService {
  static const String _photosKey = 'gallery_photos';

  Future<List<PhotoItem>> loadPhotos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? photosJson = prefs.getString(_photosKey);

      if (photosJson == null) return [];

      final List<dynamic> decoded = jsonDecode(photosJson);
      return decoded.map((json) => PhotoItem.fromJson(json)).toList();
    } catch (e) {
      print('Error loading photos: $e');
      return [];
    }
  }

  Future<bool> savePhotos(List<PhotoItem> photos) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> jsonList = photos
          .map((photo) => photo.toJson())
          .toList();
      final String encoded = jsonEncode(jsonList);
      return await prefs.setString(_photosKey, encoded);
    } catch (e) {
      print('Error saving photos: $e');
      return false;
    }
  }

  Future<bool> clearPhotos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_photosKey);
    } catch (e) {
      print('Error clearing photos: $e');
      return false;
    }
  }
}
