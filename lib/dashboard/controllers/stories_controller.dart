import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/story.dart';

class StoriesController extends GetxController {
  final _supabase = Supabase.instance.client;
  var stories = <Story>[].obs;
  var isLoading = true.obs;
  var isUploading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStories();
  }

  Future<void> fetchStories() async {
    isLoading.value = true;
    try {
      final response = await _supabase
          .from('stories')
          .select()
          .order('created_at', ascending: false);

      final List<dynamic> data = response;
      stories.value = data.map((json) => Story.fromJson(json)).toList();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch stories: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> uploadStoryImage(
    String fileName, {
    Uint8List? fileBytes,
    String? filePath,
  }) async {
    isUploading.value = true;
    try {
      if (kIsWeb) {
        if (fileBytes == null || fileBytes.isEmpty) {
          Get.snackbar(
            'Upload Error',
            'Image bytes are not available. Please re-select the image.',
            duration: const Duration(seconds: 5),
          );
          return null;
        }
      } else {
        if (filePath == null || filePath.isEmpty) {
          Get.snackbar(
            'Upload Error',
            'Image path is not available. Please re-select the image.',
            duration: const Duration(seconds: 5),
          );
          return null;
        }
      }

      final uniqueName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final String path = 'story_images/$uniqueName';

      String contentType = 'image/jpeg';
      final lowerName = fileName.toLowerCase();
      if (lowerName.endsWith('.png')) {
        contentType = 'image/png';
      } else if (lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg')) {
        contentType = 'image/jpeg';
      } else if (lowerName.endsWith('.gif')) {
        contentType = 'image/gif';
      } else if (lowerName.endsWith('.webp')) {
        contentType = 'image/webp';
      }

      final options = FileOptions(
        cacheControl: '3600',
        upsert: false,
        contentType: contentType,
      );

      if (kIsWeb) {
        await _supabase.storage.from('videos').uploadBinary(
              path,
              fileBytes!,
              fileOptions: options,
            );
      } else {
        await _supabase.storage.from('videos').upload(
              path,
              File(filePath!),
              fileOptions: options,
            );
      }

      final String publicUrl = _supabase.storage
          .from('videos')
          .getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      String errorMsg = e.toString();
      if (e is StorageException) {
        final dynamic status = e.statusCode;
        final String statusStr = status == null ? '' : '$status';
        errorMsg = statusStr.isEmpty ? e.message : '$statusStr: ${e.message}';
      }

      if (errorMsg.contains('403')) {
        errorMsg = 'Permission Denied (403): Please check Supabase Storage RLS policies for the "videos" bucket.';
      }
      Get.snackbar('Upload Error', 'Failed to upload image: $errorMsg', duration: const Duration(seconds: 5));
      return null;
    } finally {
      isUploading.value = false;
    }
  }

  Future<void> addStory(Story story) async {
    try {
      final data = story.toJson();
      data.remove('id'); // Auto-generated UUID

      await _supabase.from('stories').insert(data);
      await fetchStories();
      Get.snackbar('Success', 'Story added successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to add story: $e');
    }
  }

  Future<void> updateStory(Story story) async {
    try {
      await _supabase.from('stories').update(story.toJson()).eq('id', story.id);

      await fetchStories();
      Get.snackbar('Success', 'Story updated successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update story: $e');
    }
  }

  Future<void> deleteStory(String id) async {
    try {
      await _supabase.from('stories').delete().eq('id', id);
      stories.removeWhere((s) => s.id == id);
      Get.snackbar('Success', 'Story deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete story: $e');
    }
  }
}
