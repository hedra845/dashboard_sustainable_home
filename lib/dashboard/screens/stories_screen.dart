import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../controllers/stories_controller.dart';
import '../models/story.dart';

class StoriesScreen extends StatelessWidget {
  const StoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StoriesController());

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
                  'Manage Stories & News',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showStoryDialog(context, controller),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Story'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.stories.isEmpty) {
                  return const Center(child: Text('No stories found.'));
                }
                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: controller.stories.length,
                  itemBuilder: (context, index) {
                    final story = controller.stories[index];
                    return _buildStoryCard(context, controller, story);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryCard(
    BuildContext context,
    StoriesController controller,
    Story story,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              story.imageUrl,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder:
                  (context, error, stackTrace) => Container(
                    height: 150,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image_not_supported),
                  ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              story.kind == 'news'
                                  ? Colors.orange[50]
                                  : Colors.blue[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          story.kind.toUpperCase(),
                          style: TextStyle(
                            color:
                                story.kind == 'news'
                                    ? Colors.orange[800]
                                    : Colors.blue[800],
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${story.minutesRead} min read',
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    story.titleEn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    story.subtitleEn,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.blue,
                          size: 20,
                        ),
                        onPressed:
                            () => _showStoryDialog(
                              context,
                              controller,
                              story: story,
                            ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 20,
                        ),
                        onPressed: () => controller.deleteStory(story.id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showStoryDialog(
    BuildContext context,
    StoriesController controller, {
    Story? story,
  }) {
    final titleEn = TextEditingController(text: story?.titleEn);
    final titleAr = TextEditingController(text: story?.titleAr);
    final subtitleEn = TextEditingController(text: story?.subtitleEn);
    final subtitleAr = TextEditingController(text: story?.subtitleAr);
    final imgUrlController = TextEditingController(text: story?.imageUrl);
    final minutes = TextEditingController(
      text: story?.minutesRead.toString() ?? '0',
    );
    final kind = (story?.kind ?? 'news').obs;

    final Rx<PlatformFile?> selectedFile = Rx<PlatformFile?>(null);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(story == null ? 'Add Story' : 'Edit Story'),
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
                    controller: subtitleEn,
                    decoration: const InputDecoration(
                      labelText: 'Subtitle (EN)',
                    ),
                  ),
                  TextField(
                    controller: subtitleAr,
                    decoration: const InputDecoration(
                      labelText: 'Subtitle (AR)',
                    ),
                  ),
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
                                    type: FileType.image,
                                    withData: kIsWeb,
                                  );
                              if (result != null && result.files.isNotEmpty) {
                                selectedFile.value = result.files.first;
                                imgUrlController.text =
                                    "File selected: ${selectedFile.value!.name}";
                              }
                            } catch (e) {
                              debugPrint('Error picking file: $e');
                            }
                          },
                          icon: const Icon(Icons.image),
                          label: Text(
                            selectedFile.value == null
                                ? 'Select Story Image'
                                : 'Change Image',
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextField(
                    controller: imgUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Image URL (or upload)',
                    ),
                  ),
                  TextField(
                    controller: minutes,
                    decoration: const InputDecoration(
                      labelText: 'Minutes Read',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () => DropdownButton<String>(
                      value: kind.value,
                      isExpanded: true,
                      items:
                          ['news', 'story']
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e.toUpperCase()),
                                ),
                              )
                              .toList(),
                      onChanged: (v) => kind.value = v ?? 'news',
                    ),
                  ),
                  Obx(
                    () =>
                        controller.isUploading.value
                            ? const Padding(
                              padding: EdgeInsets.only(top: 16.0),
                              child: CircularProgressIndicator(),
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

                  String finalUrl = imgUrlController.text;

                  if (selectedFile.value != null) {
                    final String? uploadedUrl = await controller
                        .uploadStoryImage(
                          selectedFile.value!.name,
                          fileBytes: selectedFile.value!.bytes,
                          filePath: selectedFile.value!.path,
                        );
                    if (uploadedUrl != null) {
                      finalUrl = uploadedUrl;
                    } else {
                      return;
                    }
                  }

                  final newStory = Story(
                    id: story?.id ?? '',
                    titleEn: titleEn.text,
                    titleAr: titleAr.text,
                    subtitleEn: subtitleEn.text,
                    subtitleAr: subtitleAr.text,
                    imageUrl: finalUrl,
                    kind: kind.value,
                    minutesRead: int.tryParse(minutes.text) ?? 0,
                    contentAr: story?.contentAr ?? [],
                    contentEn: story?.contentEn ?? [],
                    createdAt: story?.createdAt ?? DateTime.now(),
                  );

                  if (story == null) {
                    await controller.addStory(newStory);
                  } else {
                    await controller.updateStory(newStory);
                  }
                  Get.back();
                },
                child: Text(story == null ? 'Add' : 'Save'),
              ),
            ],
          ),
    );
  }
}
