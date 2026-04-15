import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../controllers/educational_videos_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../models/educational_video.dart';

class EducationalVideosScreen extends StatelessWidget {
  const EducationalVideosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EducationalVideosController());

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Educational Videos',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Refresh',
                      onPressed: controller.fetchVideos,
                      icon: const Icon(Icons.refresh),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _showVideoDialog(context, controller),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Video'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.videos.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.fetchError.value == null
                              ? 'No videos found.'
                              : 'Failed to load videos.',
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: controller.fetchVideos,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: controller.videos.length,
                  itemBuilder: (context, index) {
                    final video = controller.videos[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        leading:
                            video.thumbnailUrl != null
                                ? Image.network(
                                  video.thumbnailUrl!,
                                  width: 100,
                                  fit: BoxFit.cover,
                                )
                                : const Icon(Icons.video_library, size: 50),
                        title: Text(video.titleEn),
                        subtitle: Text(video.videoUrl),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed:
                                  () => _showVideoDialog(
                                    context,
                                    controller,
                                    video: video,
                                  ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => controller.deleteVideo(video.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  void _showVideoDialog(
    BuildContext context,
    EducationalVideosController controller, {
    EducationalVideo? video,
  }) {
    final titleEn = TextEditingController(text: video?.titleEn);
    final titleAr = TextEditingController(text: video?.titleAr);
    final descEn = TextEditingController(text: video?.descriptionEn);
    final descAr = TextEditingController(text: video?.descriptionAr);
    final urlController = TextEditingController(text: video?.videoUrl);
    final thumb = TextEditingController(text: video?.thumbnailUrl);
    final category = TextEditingController(text: video?.category ?? 'general');

    final Rx<PlatformFile?> selectedFile = Rx<PlatformFile?>(null);
    final Rx<PlatformFile?> selectedThumb = Rx<PlatformFile?>(null);
    final RxnInt selectedSdgGoalId = RxnInt(video?.sdgGoalId);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(video == null ? 'Add Video' : 'Edit Video'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleEn,
                    decoration: const InputDecoration(labelText: 'Title (EN)'),
                  ),
                  TextField(
                    controller: titleAr,
                    decoration: const InputDecoration(labelText: 'Title (AR)'),
                  ),
                  TextField(
                    controller: descEn,
                    decoration: const InputDecoration(
                      labelText: 'Description (EN)',
                    ),
                    maxLines: 3,
                  ),
                  TextField(
                    controller: descAr,
                    decoration: const InputDecoration(
                      labelText: 'Description (AR)',
                    ),
                    maxLines: 3,
                  ),
                  Obx(() {
                    final goals = controller.sdgGoals;
                    final dash = Get.find<DashboardController>();
                    final languageCode = dash.uiLanguage.value;
                    return DropdownButtonFormField<int?>(
                      value: selectedSdgGoalId.value,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'SDG Goal'),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('None'),
                        ),
                        ...goals.map(
                          (g) => DropdownMenuItem<int?>(
                            value: g.id,
                            child: Text(g.labelFor(languageCode)),
                          ),
                        ),
                      ],
                      onChanged: (v) => selectedSdgGoalId.value = v,
                    );
                  }),
                  const SizedBox(height: 16),
                  Obx(
                    () => Column(
                      children: [
                        if (selectedFile.value != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Text(
                              'Selected: ${selectedFile.value!.name}',
                              style: const TextStyle(color: Colors.green),
                            ),
                          ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              FilePickerResult? result = await FilePicker
                                  .platform
                                  .pickFiles(
                                    type: FileType.video,
                                    withData: kIsWeb,
                                  );
                              if (result != null && result.files.isNotEmpty) {
                                selectedFile.value = result.files.first;
                                urlController.text =
                                    "File selected: ${selectedFile.value!.name}";
                              }
                            } catch (e) {
                              debugPrint('Error picking file: $e');
                            }
                          },
                          icon: const Icon(Icons.file_upload),
                          label: Text(
                            selectedFile.value == null
                                ? 'Select Video File'
                                : 'Change Video File',
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextField(
                    controller: urlController,
                    decoration: const InputDecoration(
                      labelText: 'Video URL (or upload file)',
                      hintText: 'Enter URL if not uploading a file',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () => Column(
                      children: [
                        if (selectedThumb.value != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Text(
                              'Selected Thumbnail: ${selectedThumb.value!.name}',
                              style: const TextStyle(color: Colors.green),
                            ),
                          ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              FilePickerResult? result = await FilePicker
                                  .platform
                                  .pickFiles(
                                    type: FileType.image,
                                    withData: kIsWeb,
                                  );
                              if (result != null && result.files.isNotEmpty) {
                                selectedThumb.value = result.files.first;
                                thumb.text =
                                    "File selected: ${selectedThumb.value!.name}";
                              }
                            } catch (e) {
                              debugPrint('Error picking thumbnail: $e');
                            }
                          },
                          icon: const Icon(Icons.image),
                          label: Text(
                            selectedThumb.value == null
                                ? 'Select Thumbnail Image'
                                : 'Change Thumbnail Image',
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextField(
                    controller: thumb,
                    decoration: const InputDecoration(
                      labelText: 'Thumbnail URL (or upload image)',
                      hintText: 'Enter URL if not uploading an image',
                    ),
                  ),
                  TextField(
                    controller: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                  Obx(
                    () =>
                        controller.isUploading.value
                            ? const Padding(
                              padding: EdgeInsets.only(top: 16.0),
                              child: Column(
                                children: [
                                  CircularProgressIndicator(),
                                  SizedBox(height: 8),
                                  Text('Uploading video... Please wait.'),
                                ],
                              ),
                            )
                            : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (controller.isUploading.value) return;

                  String finalUrl = urlController.text;

                  if (selectedThumb.value != null) {
                    final String? uploadedThumbUrl = await controller
                        .uploadThumbnailImage(
                          selectedThumb.value!.name,
                          fileBytes: selectedThumb.value!.bytes,
                          filePath: selectedThumb.value!.path,
                        );
                    if (uploadedThumbUrl != null) {
                      thumb.text = uploadedThumbUrl;
                    } else {
                      return; // Stop if upload failed
                    }
                  }

                  if (selectedFile.value != null) {
                    // Check file size (e.g., limit to 50MB for stability/Supabase free tier)
                    final double sizeInMb =
                        selectedFile.value!.size / (1024 * 1024);
                    if (sizeInMb > 50) {
                      Get.snackbar(
                        'File Too Large',
                        'Video size ( ${sizeInMb.toStringAsFixed(2)} MB) exceeds the 50MB limit.',
                      );
                      return;
                    }

                    final String? uploadedUrl = await controller
                        .uploadVideoFile(
                          selectedFile.value!.name,
                          fileBytes: selectedFile.value!.bytes,
                          filePath: selectedFile.value!.path,
                        );
                    if (uploadedUrl != null) {
                      finalUrl = uploadedUrl;
                    } else {
                      return; // Stop if upload failed
                    }
                  }

                  if (finalUrl.isEmpty) {
                    Get.snackbar(
                      'Error',
                      'Please provide a video URL or upload a file.',
                    );
                    return;
                  }

                  final newVideo = EducationalVideo(
                    id: video?.id ?? '',
                    sdgGoalId: selectedSdgGoalId.value,
                    titleEn: titleEn.text,
                    titleAr: titleAr.text,
                    descriptionEn: descEn.text.isEmpty ? null : descEn.text,
                    descriptionAr: descAr.text.isEmpty ? null : descAr.text,
                    videoUrl: finalUrl,
                    thumbnailUrl: thumb.text.isEmpty ? null : thumb.text,
                    category: category.text,
                    createdAt: video?.createdAt ?? DateTime.now(),
                  );

                  if (video == null) {
                    await controller.addVideo(newVideo);
                  } else {
                    await controller.updateVideo(newVideo);
                  }
                  Get.back();
                },
                child: Text(video == null ? 'Add' : 'Save'),
              ),
            ],
          ),
    );
  }
}
