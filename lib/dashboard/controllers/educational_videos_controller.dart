import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/educational_video.dart';

class EducationalVideosController extends GetxController {
  final _supabase = Supabase.instance.client;
  var videos = <EducationalVideo>[].obs;
  var sdgGoals = <SdgGoalOption>[].obs;
  var isLoading = true.obs;
  var fetchError = RxnString(null);
  var uploadProgress = 0.0.obs;
  var isUploading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSdgGoals();
    fetchVideos();
  }

  Future<void> fetchSdgGoals() async {
    try {
      final response = await _withRetry(
        () => _supabase
            .from('sdg_goals')
            .select('id,title_en,title_ar')
            .order('id'),
      );
      final List<dynamic> data = response;
      sdgGoals.value = data
          .whereType<Map<String, dynamic>>()
          .map((row) => SdgGoalOption.fromRow(row))
          .whereType<SdgGoalOption>()
          .toList(growable: false);
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch SDG goals: $e');
    }
  }

  Future<T> _withRetry<T>(
    Future<T> Function() operation, {
    int attempts = 3,
    Duration timeout = const Duration(seconds: 25),
  }) async {
    Object? lastError;
    for (int i = 0; i < attempts; i++) {
      try {
        return await operation().timeout(timeout);
      } catch (e) {
        lastError = e;
        if (i < attempts - 1) {
          await Future.delayed(Duration(milliseconds: 600 * (i + 1)));
        }
      }
    }
    throw lastError!;
  }

  Future<void> fetchVideos() async {
    isLoading.value = true;
    fetchError.value = null;
    try {
      final response = await _withRetry(
        () => _supabase
            .from('educational_videos')
            .select()
            .order('created_at', ascending: false),
      );

      final List<dynamic> data = response;
      videos.value =
          data.map((json) => EducationalVideo.fromJson(json)).toList();
    } catch (e) {
      fetchError.value = e.toString();
      final msg =
          e is TimeoutException
              ? 'Network timeout while fetching videos. Please try again.'
              : 'Failed to fetch videos: $e';
      Get.snackbar('Error', msg, duration: const Duration(seconds: 5));
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> uploadVideoFile(
    String fileName, {
    Uint8List? fileBytes,
    String? filePath,
  }) async {
    isUploading.value = true;
    uploadProgress.value = 0.0;
    try {
      if (kIsWeb) {
        if (fileBytes == null || fileBytes.isEmpty) {
          Get.snackbar(
            'Upload Error',
            'File bytes are not available. Please re-select the video file.',
            duration: const Duration(seconds: 5),
          );
          return null;
        }
      } else {
        if (filePath == null || filePath.isEmpty) {
          Get.snackbar(
            'Upload Error',
            'File path is not available. Please re-select the video file.',
            duration: const Duration(seconds: 5),
          );
          return null;
        }
      }

      // Use a unique name to avoid conflicts
      final uniqueName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final String path = 'educational_videos/$uniqueName';

      String contentType = 'video/mp4';
      final lowerName = fileName.toLowerCase();
      if (lowerName.endsWith('.mov')) {
        contentType = 'video/quicktime';
      } else if (lowerName.endsWith('.avi')) {
        contentType = 'video/x-msvideo';
      } else if (lowerName.endsWith('.mkv')) {
        contentType = 'video/x-matroska';
      } else if (lowerName.endsWith('.webm')) {
        contentType = 'video/webm';
      }

      final options = FileOptions(
        cacheControl: '3600',
        upsert: false,
        contentType: contentType,
      );

      if (kIsWeb) {
        await _supabase.storage
            .from('videos')
            .uploadBinary(path, fileBytes!, fileOptions: options);
      } else {
        await _supabase.storage
            .from('videos')
            .upload(path, File(filePath!), fileOptions: options);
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
        errorMsg =
            'Permission Denied (403): Please check Supabase Storage RLS policies for the "videos" bucket.';
      }
      Get.snackbar(
        'Upload Error',
        'Failed to upload video: $errorMsg',
        duration: const Duration(seconds: 5),
      );
      return null;
    } finally {
      isUploading.value = false;
    }
  }

  Future<String?> uploadThumbnailImage(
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
            'Thumbnail bytes are not available. Please re-select the thumbnail image.',
            duration: const Duration(seconds: 5),
          );
          return null;
        }
      } else {
        if (filePath == null || filePath.isEmpty) {
          Get.snackbar(
            'Upload Error',
            'Thumbnail path is not available. Please re-select the thumbnail image.',
            duration: const Duration(seconds: 5),
          );
          return null;
        }
      }

      final uniqueName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final String path = 'educational_videos_thumbs/$uniqueName';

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
        await _supabase.storage
            .from('videos')
            .uploadBinary(path, fileBytes!, fileOptions: options);
      } else {
        await _supabase.storage
            .from('videos')
            .upload(path, File(filePath!), fileOptions: options);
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
        errorMsg =
            'Permission Denied (403): Please check Supabase Storage RLS policies for the "videos" bucket.';
      }
      Get.snackbar(
        'Upload Error',
        'Failed to upload thumbnail: $errorMsg',
        duration: const Duration(seconds: 5),
      );
      return null;
    } finally {
      isUploading.value = false;
    }
  }

  Future<void> addVideo(EducationalVideo video) async {
    try {
      final data = video.toJson();
      data.remove('id');
      await _supabase.from('educational_videos').insert(data);
      await fetchVideos();
      Get.snackbar('Success', 'Video added successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to add video: $e');
    }
  }

  Future<void> updateVideo(EducationalVideo video) async {
    try {
      await _supabase
          .from('educational_videos')
          .update(video.toJson())
          .eq('id', video.id);

      await fetchVideos();
      Get.snackbar('Success', 'Video updated successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update video: $e');
    }
  }

  Future<void> deleteVideo(String id) async {
    try {
      await _supabase.from('educational_videos').delete().eq('id', id);
      videos.removeWhere((v) => v.id == id);
      Get.snackbar('Success', 'Video deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete video: $e');
    }
  }
}

class SdgGoalOption {
  final int id;
  final String? titleEn;
  final String? titleAr;

  const SdgGoalOption({required this.id, this.titleEn, this.titleAr});

  String labelFor(String languageCode) {
    final preferred = languageCode == 'ar' ? titleAr : titleEn;
    final fallback = languageCode == 'ar' ? titleEn : titleAr;
    final t = (preferred ?? fallback ?? '').trim();
    return t.isEmpty ? '$id' : '$id - $t';
  }

  static SdgGoalOption? fromRow(Map<String, dynamic> row) {
    final dynamic rawId = row['id'];
    final int? id =
        rawId is int
            ? rawId
            : (rawId is num ? rawId.toInt() : int.tryParse(rawId.toString()));
    if (id == null) return null;
    return SdgGoalOption(
      id: id,
      titleEn: row['title_en']?.toString(),
      titleAr: row['title_ar']?.toString(),
    );
  }
}
