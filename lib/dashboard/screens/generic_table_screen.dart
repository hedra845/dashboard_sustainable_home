import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import '../controllers/dashboard_controller.dart';

class GenericTableScreen extends StatefulWidget {
  final String tableName;
  final String title;
  final bool readOnly;
  final List<String>? explicitColumns;
  final String? customSelect;

  const GenericTableScreen({
    super.key,
    required this.tableName,
    required this.title,
    this.readOnly = false,
    this.explicitColumns,
    this.customSelect,
  });

  @override
  State<GenericTableScreen> createState() => _GenericTableScreenState();
}

class _GenericTableScreenState extends State<GenericTableScreen> {
  final _supabase = Supabase.instance.client;
  List<dynamic> _data = [];
  bool _isLoading = true;
  final _isUploading = false.obs;
  final RxList<_SdgGoalOption> _sdgGoalOptions = <_SdgGoalOption>[].obs;
  final _isSdgGoalsLoading = false.obs;

  void _disposeLater(void Function() action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      action();
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchData();
    if (widget.tableName == 'sdg_articles') {
      _ensureSdgGoalsLoaded();
    }
  }

  @override
  void didUpdateWidget(GenericTableScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tableName != widget.tableName) {
      _fetchData();
      if (widget.tableName == 'sdg_articles') {
        _ensureSdgGoalsLoaded();
      }
    }
  }

  Future<void> _ensureSdgGoalsLoaded() async {
    if (_isSdgGoalsLoading.value) return;
    if (_sdgGoalOptions.isNotEmpty) return;
    _isSdgGoalsLoading.value = true;
    try {
      final List<dynamic> response = await _supabase
          .from('sdg_goals')
          .select('id,title_en,title_ar')
          .order('id');
      _sdgGoalOptions.value = response
          .whereType<Map<String, dynamic>>()
          .map(_SdgGoalOption.fromRow)
          .whereType<_SdgGoalOption>()
          .toList(growable: false);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load SDG goals: $e');
    } finally {
      _isSdgGoalsLoading.value = false;
    }
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final response = await _supabase
          .from(widget.tableName)
          .select(widget.customSelect ?? '*');
      setState(() {
        _data = response;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching data: $e');
      setState(() => _isLoading = false);
      Get.snackbar('Error', 'Failed to load data: $e');
    }
  }

  Future<String?> _uploadImage(PlatformFile file) async {
    try {
      _isUploading.value = true;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';

      // Determine content type based on extension
      String getContentType(String name) {
        final lowerName = name.toLowerCase();
        if (lowerName.endsWith('.png')) return 'image/png';
        if (lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg')) {
          return 'image/jpeg';
        }
        if (lowerName.endsWith('.webp')) return 'image/webp';
        if (lowerName.endsWith('.gif')) return 'image/gif';
        if (lowerName.endsWith('.mp4')) return 'video/mp4';
        return 'application/octet-stream';
      }

      final String contentType = getContentType(file.name);

      // Using 'videos' bucket as it seems to be the one with active policies
      // based on other controllers in the project.
      final String path = 'generic_uploads/$fileName';

      if (kIsWeb) {
        if (file.bytes == null) throw Exception("Wait! File bytes missing.");
        await _supabase.storage
            .from('videos')
            .uploadBinary(
              path,
              file.bytes!,
              fileOptions: FileOptions(
                cacheControl: '3600',
                upsert: false,
                contentType: contentType,
              ),
            );
      } else {
        if (file.path == null) throw Exception("Wait! File path missing.");
        await _supabase.storage
            .from('videos')
            .upload(
              path,
              File(file.path!),
              fileOptions: FileOptions(
                cacheControl: '3600',
                upsert: false,
                contentType: contentType,
              ),
            );
      }

      final String publicUrl = _supabase.storage
          .from('videos')
          .getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      debugPrint('Upload error: $e');
      String errorMsg = e.toString();
      if (errorMsg.contains('403')) {
        errorMsg =
            'Permission Denied (403): Please check Supabase Storage RLS policies for the "videos" bucket.';
      }
      Get.snackbar(
        'Upload Error',
        errorMsg,
        duration: const Duration(seconds: 5),
      );
      return null;
    } finally {
      _isUploading.value = false;
    }
  }

  Future<void> _deleteItem(Map<String, dynamic> row) async {
    try {
      if (row.containsKey('id') && row['id'] != null) {
        await _supabase.from(widget.tableName).delete().eq('id', row['id']);
      } else {
        final matchRow = <String, Object>{};
        row.forEach((k, v) {
          if (v != null) matchRow[k] = v;
        });
        await _supabase.from(widget.tableName).delete().match(matchRow);
      }
      Get.snackbar('Success', 'Item deleted successfully');
      _fetchData();
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete item: $e');
    }
  }

  void _showSdgArticlesDialog(int goalId) {
    final DashboardController? dashboardController =
        Get.isRegistered<DashboardController>()
            ? Get.find<DashboardController>()
            : null;
    final RxString locale = (dashboardController?.uiLanguage.value ?? 'en').obs;
    final summaryController = TextEditingController();
    final RxList<_ArticleSectionDraft> sections = <_ArticleSectionDraft>[].obs;
    final isLoading = false.obs;
    final isSaving = false.obs;
    final hasExisting = false.obs;

    Future<void> load() async {
      isLoading.value = true;
      try {
        final List<dynamic> response = await _supabase
            .from('sdg_articles')
            .select()
            .eq('goal_id', goalId)
            .eq('locale', locale.value)
            .limit(1);

        if (response.isEmpty) {
          hasExisting.value = false;
          summaryController.text = '';
          final old = sections.toList(growable: false);
          sections.clear();
          _disposeLater(() {
            for (final s in old) {
              s.dispose();
            }
          });
        } else {
          hasExisting.value = true;
          final row = response.first as Map<String, dynamic>;
          summaryController.text = (row['summary'] ?? '').toString();
          final dynamic rawSections = row['sections'];
          final old = sections.toList(growable: false);
          sections.value = _ArticleSectionDraft.fromDynamic(rawSections);
          _disposeLater(() {
            for (final s in old) {
              s.dispose();
            }
          });
        }
      } catch (e) {
        Get.snackbar('Error', 'Failed to load SDG article: $e');
      } finally {
        isLoading.value = false;
      }
    }

    Future<void> save() async {
      isSaving.value = true;
      try {
        final sectionsJson = sections
            .map((s) => s.toJson())
            .where(
              (m) =>
                  (m['title'] as String).trim().isNotEmpty ||
                  (m['body'] as String).trim().isNotEmpty ||
                  (m['bullets'] as List).isNotEmpty,
            )
            .toList(growable: false);

        final payload = <String, dynamic>{
          'goal_id': goalId,
          'locale': locale.value,
          'summary': summaryController.text,
          'sections': sectionsJson,
        };

        if (hasExisting.value) {
          await _supabase.from('sdg_articles').update(payload).match({
            'goal_id': goalId,
            'locale': locale.value,
          });
        } else {
          await _supabase.from('sdg_articles').insert(payload);
          hasExisting.value = true;
        }

        Get.snackbar('Success', 'Article saved');
      } catch (e) {
        Get.snackbar('Error', 'Failed to save article: $e');
      } finally {
        isSaving.value = false;
      }
    }

    Future<void> delete() async {
      isSaving.value = true;
      try {
        await _supabase.from('sdg_articles').delete().match({
          'goal_id': goalId,
          'locale': locale.value,
        });
        hasExisting.value = false;
        summaryController.text = '';
        final old = sections.toList(growable: false);
        sections.clear();
        _disposeLater(() {
          for (final s in old) {
            s.dispose();
          }
        });
        Get.snackbar('Success', 'Article deleted');
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete article: $e');
      } finally {
        isSaving.value = false;
      }
    }

    load();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('SDG Articles (Goal $goalId)'),
            content: SizedBox(
              width: 520,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.7,
                ),
                child: SingleChildScrollView(
                  child: Obx(
                    () => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          value: locale.value,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Locale',
                          ),
                          items: const [
                            DropdownMenuItem(value: 'en', child: Text('EN')),
                            DropdownMenuItem(value: 'ar', child: Text('AR')),
                          ],
                          onChanged: (v) {
                            locale.value = v ?? 'en';
                            load();
                          },
                        ),
                        const SizedBox(height: 12),
                        if (isLoading.value)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: CircularProgressIndicator(),
                          )
                        else ...[
                          TextField(
                            controller: summaryController,
                            decoration: const InputDecoration(
                              labelText: 'Summary',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 12),
                          _ArticleSectionsEditor(sections: sections),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
              Obx(
                () => TextButton(
                  onPressed:
                      (isSaving.value || isLoading.value || !hasExisting.value)
                          ? null
                          : delete,
                  child: const Text('Delete'),
                ),
              ),
              Obx(
                () => ElevatedButton(
                  onPressed: (isSaving.value || isLoading.value) ? null : save,
                  child:
                      isSaving.value
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Text('Save'),
                ),
              ),
            ],
          ),
    ).then((_) {
      _disposeLater(() {
        summaryController.dispose();
        for (final s in sections) {
          s.dispose();
        }
      });
    });
  }

  void _showEditDialog([Map<String, dynamic>? row]) {
    final isEditing = row != null;
    final isSdgGoals = widget.tableName == 'sdg_goals';
    final isSdgArticles = widget.tableName == 'sdg_articles';
    final List<String> columns =
        isSdgArticles
            ? ['summary']
            : isSdgGoals
            ? [
              'title_en',
              'title_ar',
              'subtitle_en',
              'subtitle_ar',
              'image_url',
            ]
            : (isEditing
                ? row.keys.where((k) => k != 'created_at').toList()
                : (_data.isNotEmpty
                    ? (_data.first as Map<String, dynamic>).keys
                        .where((k) => k != 'created_at' && k != 'id')
                        .toList()
                    : (widget.explicitColumns
                            ?.where((k) => k != 'created_at' && k != 'id')
                            .toList() ??
                        [])));

    final Map<String, TextEditingController> controllers = {
      for (var col in columns)
        col: TextEditingController(text: isEditing ? row[col]?.toString() : ''),
    };

    final Rx<PlatformFile?> selectedImage = Rx<PlatformFile?>(null);
    final DashboardController? dashboardController =
        Get.isRegistered<DashboardController>()
            ? Get.find<DashboardController>()
            : null;
    final RxString articleLocale =
        (dashboardController?.uiLanguage.value ?? 'en').obs;
    final articleSummaryEnController = TextEditingController();
    final articleSummaryArController = TextEditingController();
    final RxList<_ArticleSectionDraft> articleSectionsEn =
        <_ArticleSectionDraft>[].obs;
    final RxList<_ArticleSectionDraft> articleSectionsAr =
        <_ArticleSectionDraft>[].obs;
    final articleIsLoading = false.obs;

    int? parseGoalId(dynamic raw) {
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      return int.tryParse(raw.toString());
    }

    final RxnInt selectedSdgArticleGoalId = RxnInt(
      isSdgArticles && isEditing ? parseGoalId(row['goal_id']) : null,
    );
    final RxString selectedSdgArticleLocale = RxString(
      isSdgArticles && isEditing ? (row['locale'] ?? 'en').toString() : 'en',
    );
    final sdgArticleSummaryController = TextEditingController(
      text: isSdgArticles && isEditing ? (row['summary'] ?? '').toString() : '',
    );
    final RxList<_ArticleSectionDraft> sdgArticleSections =
        (isSdgArticles && isEditing)
            ? _ArticleSectionDraft.fromDynamic(row['sections']).obs
            : <_ArticleSectionDraft>[].obs;
    final int? originalSdgArticleGoalId =
        isSdgArticles && isEditing ? parseGoalId(row['goal_id']) : null;
    final String originalSdgArticleLocale =
        isSdgArticles && isEditing ? (row['locale'] ?? 'en').toString() : 'en';

    final int? existingGoalId =
        isSdgGoals && isEditing ? parseGoalId(row['id']) : null;

    final existingGoalIds =
        isSdgGoals
            ? _data
                .whereType<Map<String, dynamic>>()
                .map((r) => parseGoalId(r['id']))
                .whereType<int>()
                .toSet()
            : <int>{};
    final allGoalIds = List<int>.generate(17, (i) => i + 1);
    final availableGoalIds =
        allGoalIds.where((id) => !existingGoalIds.contains(id)).toList();
    final RxnInt selectedGoalId = RxnInt(
      isEditing
          ? existingGoalId
          : (availableGoalIds.isNotEmpty ? availableGoalIds.first : null),
    );
    if (isSdgGoals && !isEditing && availableGoalIds.isEmpty) {
      Get.snackbar('Error', 'All SDG Goal IDs (1-17) already exist.');
      return;
    }

    Future<void> loadArticles() async {
      if (!isSdgGoals || !isEditing) return;
      final int? goalId = parseGoalId(row['id']);
      if (goalId == null) return;

      articleIsLoading.value = true;
      try {
        Future<void> loadLocale(
          String localeCode,
          TextEditingController summaryController,
          RxList<_ArticleSectionDraft> sectionsList,
        ) async {
          final List<dynamic> response = await _supabase
              .from('sdg_articles')
              .select()
              .eq('goal_id', goalId)
              .eq('locale', localeCode)
              .limit(1);

          if (response.isEmpty) {
            summaryController.text = '';
            final old = sectionsList.toList(growable: false);
            sectionsList.clear();
            _disposeLater(() {
              for (final s in old) {
                s.dispose();
              }
            });
          } else {
            final map = response.first as Map<String, dynamic>;
            summaryController.text = (map['summary'] ?? '').toString();
            final old = sectionsList.toList(growable: false);
            sectionsList.value = _ArticleSectionDraft.fromDynamic(
              map['sections'],
            );
            _disposeLater(() {
              for (final s in old) {
                s.dispose();
              }
            });
          }
        }

        await Future.wait([
          loadLocale('en', articleSummaryEnController, articleSectionsEn),
          loadLocale('ar', articleSummaryArController, articleSectionsAr),
        ]);
      } catch (e) {
        Get.snackbar('Error', 'Failed to load SDG article: $e');
      } finally {
        articleIsLoading.value = false;
      }
    }

    loadArticles();
    if (isSdgArticles) {
      _ensureSdgGoalsLoaded().then((_) {
        if (selectedSdgArticleGoalId.value == null &&
            _sdgGoalOptions.isNotEmpty) {
          selectedSdgArticleGoalId.value = _sdgGoalOptions.first.id;
        }
      });
    }

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              isEditing ? 'Edit ${widget.title}' : 'Add New ${widget.title}',
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSdgArticles) ...[
                    Obx(() {
                      if (_isSdgGoalsLoading.value) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: CircularProgressIndicator(),
                        );
                      }
                      final dash =
                          Get.isRegistered<DashboardController>()
                              ? Get.find<DashboardController>()
                              : null;
                      final lang = dash?.uiLanguage.value ?? 'en';
                      return DropdownButtonFormField<int>(
                        value: selectedSdgArticleGoalId.value,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Goal ID',
                          border: OutlineInputBorder(),
                        ),
                        items:
                            _sdgGoalOptions
                                .map(
                                  (g) => DropdownMenuItem<int>(
                                    value: g.id,
                                    child: Text(g.labelFor(lang)),
                                  ),
                                )
                                .toList(),
                        onChanged: (v) => selectedSdgArticleGoalId.value = v,
                      );
                    }),
                    const SizedBox(height: 8),
                    Obx(
                      () => DropdownButtonFormField<String>(
                        value: selectedSdgArticleLocale.value,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Locale',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text('EN')),
                          DropdownMenuItem(value: 'ar', child: Text('AR')),
                        ],
                        onChanged: (v) {
                          selectedSdgArticleLocale.value = v ?? 'en';
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: sdgArticleSummaryController,
                      decoration: const InputDecoration(
                        labelText: 'Summary',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 8),
                    _ArticleSectionsEditor(sections: sdgArticleSections),
                    const SizedBox(height: 12),
                  ],
                  if (isSdgGoals) ...[
                    if (isEditing)
                      TextFormField(
                        initialValue: '${existingGoalId ?? ''}',
                        decoration: const InputDecoration(
                          labelText: 'ID',
                          border: OutlineInputBorder(),
                        ),
                        enabled: false,
                      )
                    else
                      Obx(
                        () => DropdownButtonFormField<int>(
                          value: selectedGoalId.value,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'ID',
                            border: OutlineInputBorder(),
                          ),
                          items:
                              availableGoalIds
                                  .map(
                                    (id) => DropdownMenuItem<int>(
                                      value: id,
                                      child: Text('$id'),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) => selectedGoalId.value = v,
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                  if (isSdgGoals)
                    Column(
                      children: [
                        TextField(
                          controller: controllers['title_en'],
                          decoration: const InputDecoration(
                            labelText: 'Title (EN)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: controllers['title_ar'],
                          decoration: const InputDecoration(
                            labelText: 'Title (AR)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: controllers['subtitle_en'],
                          decoration: const InputDecoration(
                            labelText: 'Subtitle (EN)',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: controllers['subtitle_ar'],
                          decoration: const InputDecoration(
                            labelText: 'Subtitle (AR)',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        Column(
                          children: [
                            Obx(
                              () =>
                                  selectedImage.value != null
                                      ? Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8.0,
                                        ),
                                        child: Text(
                                          'Selected: ${selectedImage.value!.name}',
                                          style: const TextStyle(
                                            color: Colors.green,
                                          ),
                                        ),
                                      )
                                      : isEditing && row['image_url'] != null
                                      ? Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8.0,
                                        ),
                                        child: Image.network(
                                          row['image_url'],
                                          height: 100,
                                          errorBuilder:
                                              (_, __, ___) => const Icon(
                                                Icons.broken_image,
                                              ),
                                        ),
                                      )
                                      : const SizedBox.shrink(),
                            ),
                            ElevatedButton.icon(
                              onPressed: () async {
                                final result = await FilePicker.platform
                                    .pickFiles(
                                      type: FileType.image,
                                      withData: kIsWeb,
                                    );
                                if (result != null) {
                                  selectedImage.value = result.files.first;
                                }
                              },
                              icon: const Icon(Icons.image),
                              label: const Text('Pick Image'),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ],
                    )
                  else if (!isSdgArticles)
                    ...columns.map((col) {
                      if (col == 'id' && !isEditing && !isSdgGoals) {
                        return const SizedBox.shrink();
                      }

                      if (col.toLowerCase().contains('image') ||
                          col.toLowerCase().contains('img')) {
                        return Column(
                          children: [
                            Obx(
                              () =>
                                  selectedImage.value != null
                                      ? Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8.0,
                                        ),
                                        child: Text(
                                          'Selected: ${selectedImage.value!.name}',
                                          style: const TextStyle(
                                            color: Colors.green,
                                          ),
                                        ),
                                      )
                                      : isEditing && row[col] != null
                                      ? Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8.0,
                                        ),
                                        child: Image.network(
                                          row[col],
                                          height: 100,
                                          errorBuilder:
                                              (_, __, ___) => const Icon(
                                                Icons.broken_image,
                                              ),
                                        ),
                                      )
                                      : const SizedBox.shrink(),
                            ),
                            ElevatedButton.icon(
                              onPressed: () async {
                                final result = await FilePicker.platform
                                    .pickFiles(
                                      type: FileType.image,
                                      withData: kIsWeb,
                                    );
                                if (result != null) {
                                  selectedImage.value = result.files.first;
                                }
                              },
                              icon: const Icon(Icons.image),
                              label: const Text('Pick Image'),
                            ),
                            const SizedBox(height: 16),
                          ],
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: TextField(
                          controller: controllers[col],
                          decoration: InputDecoration(
                            labelText: col.replaceAll('_', ' ').toUpperCase(),
                            border: const OutlineInputBorder(),
                            enabled: col != 'id',
                          ),
                        ),
                      );
                    }),
                  if (isSdgGoals) ...[
                    const SizedBox(height: 12),
                    Obx(
                      () => DropdownButtonFormField<String>(
                        value: articleLocale.value,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Article Locale',
                        ),
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text('EN')),
                          DropdownMenuItem(value: 'ar', child: Text('AR')),
                        ],
                        onChanged: (v) => articleLocale.value = v ?? 'en',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () =>
                          articleIsLoading.value
                              ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: CircularProgressIndicator(),
                              )
                              : Column(
                                children: [
                                  TextField(
                                    controller:
                                        articleLocale.value == 'ar'
                                            ? articleSummaryArController
                                            : articleSummaryEnController,
                                    decoration: const InputDecoration(
                                      labelText: 'Article Summary',
                                      border: OutlineInputBorder(),
                                    ),
                                    maxLines: 3,
                                  ),
                                  const SizedBox(height: 8),
                                  _ArticleSectionsEditor(
                                    sections:
                                        articleLocale.value == 'ar'
                                            ? articleSectionsAr
                                            : articleSectionsEn,
                                  ),
                                ],
                              ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              Obx(
                () =>
                    _isUploading.value
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                          onPressed: () async {
                            if (isSdgArticles) {
                              final int? goalId =
                                  selectedSdgArticleGoalId.value;
                              if (goalId == null) {
                                Get.snackbar('Error', 'Goal ID is required.');
                                return;
                              }

                              final payload = <String, dynamic>{
                                'goal_id': goalId,
                                'locale': selectedSdgArticleLocale.value,
                                'summary': sdgArticleSummaryController.text,
                                'sections': sdgArticleSections
                                    .map((s) => s.toJson())
                                    .where(
                                      (m) =>
                                          (m['title'] as String)
                                              .trim()
                                              .isNotEmpty ||
                                          (m['body'] as String)
                                              .trim()
                                              .isNotEmpty ||
                                          (m['bullets'] as List).isNotEmpty,
                                    )
                                    .toList(growable: false),
                              };

                              try {
                                if (isEditing) {
                                  await _supabase
                                      .from('sdg_articles')
                                      .update(payload)
                                      .match({
                                        'goal_id':
                                            originalSdgArticleGoalId ?? goalId,
                                        'locale': originalSdgArticleLocale,
                                      });
                                  Get.snackbar(
                                    'Success',
                                    'Updated successfully',
                                  );
                                } else {
                                  await _supabase
                                      .from('sdg_articles')
                                      .insert(payload);
                                  Get.snackbar('Success', 'Added successfully');
                                }
                                Navigator.pop(context);
                                _fetchData();
                              } catch (e) {
                                Get.snackbar('Error', 'Operation failed: $e');
                              }
                              return;
                            }

                            final Map<String, dynamic> newData = {};
                            if (isSdgGoals && !isEditing) {
                              final int? id = selectedGoalId.value;
                              if (id == null) {
                                Get.snackbar(
                                  'Error',
                                  'SDG Goal ID is required.',
                                );
                                return;
                              }
                              newData['id'] = id;
                            }

                            if (isSdgGoals) {
                              final titleEn =
                                  (controllers['title_en']?.text ?? '').trim();
                              final titleAr =
                                  (controllers['title_ar']?.text ?? '').trim();
                              if (titleEn.isEmpty || titleAr.isEmpty) {
                                Get.snackbar(
                                  'Error',
                                  'Please fill Title (EN) and Title (AR).',
                                );
                                return;
                              }
                            }

                            // Handle regular fields
                            controllers.forEach((key, controller) {
                              if (key != 'id' &&
                                  !key.toLowerCase().contains('image') &&
                                  !key.toLowerCase().contains('img')) {
                                final val = controller.text.trim();
                                final int? asInt = int.tryParse(val);
                                if (asInt != null) {
                                  newData[key] = asInt;
                                  return;
                                }

                                final double? asDouble = double.tryParse(val);
                                if (asDouble != null) {
                                  if (asDouble % 1 == 0) {
                                    newData[key] = asDouble.toInt();
                                  } else {
                                    newData[key] = asDouble;
                                  }
                                  return;
                                }

                                newData[key] = val;
                              }
                            });

                            // Handle Image Upload
                            for (var col in columns) {
                              if (col.toLowerCase().contains('image') ||
                                  col.toLowerCase().contains('img')) {
                                if (selectedImage.value != null) {
                                  final url = await _uploadImage(
                                    selectedImage.value!,
                                  );
                                  if (url != null) {
                                    newData[col] = url;
                                  } else {
                                    return; // Stop if upload failed
                                  }
                                } else if (isEditing) {
                                  // Keep old URL if no new image selected
                                  newData[col] = row[col];
                                }
                              }
                            }

                            try {
                              int? goalId;
                              if (isEditing) {
                                if (row.containsKey('id') &&
                                    row['id'] != null) {
                                  goalId = parseGoalId(row['id']);
                                  await _supabase
                                      .from(widget.tableName)
                                      .update(newData)
                                      .eq('id', row['id']);
                                } else {
                                  final matchRow = <String, Object>{};
                                  row.forEach((k, v) {
                                    if (v != null) matchRow[k] = v;
                                  });
                                  await _supabase
                                      .from(widget.tableName)
                                      .update(newData)
                                      .match(matchRow);
                                }
                                if (isSdgGoals && goalId != null) {
                                  final int goalIdValue = goalId;
                                  Future<void> upsertLocale(
                                    String localeCode,
                                    TextEditingController summaryController,
                                    RxList<_ArticleSectionDraft> sectionsList,
                                  ) async {
                                    final sectionsJson = sectionsList
                                        .map((s) => s.toJson())
                                        .where(
                                          (m) =>
                                              (m['title'] as String)
                                                  .trim()
                                                  .isNotEmpty ||
                                              (m['body'] as String)
                                                  .trim()
                                                  .isNotEmpty ||
                                              (m['bullets'] as List).isNotEmpty,
                                        )
                                        .toList(growable: false);
                                    final String summary =
                                        summaryController.text.trim();
                                    final bool hasContent =
                                        summary.isNotEmpty ||
                                        sectionsJson.isNotEmpty;
                                    if (!hasContent) return;

                                    final payload = <String, dynamic>{
                                      'goal_id': goalIdValue,
                                      'locale': localeCode,
                                      'summary': summary,
                                      'sections': sectionsJson,
                                    };
                                    final List<dynamic> existing =
                                        await _supabase
                                            .from('sdg_articles')
                                            .select('goal_id')
                                            .eq('goal_id', goalIdValue)
                                            .eq('locale', localeCode)
                                            .limit(1);
                                    if (existing.isEmpty) {
                                      await _supabase
                                          .from('sdg_articles')
                                          .insert(payload);
                                    } else {
                                      await _supabase
                                          .from('sdg_articles')
                                          .update(payload)
                                          .match({
                                            'goal_id': goalIdValue,
                                            'locale': localeCode,
                                          });
                                    }
                                  }

                                  await upsertLocale(
                                    'en',
                                    articleSummaryEnController,
                                    articleSectionsEn,
                                  );
                                  await upsertLocale(
                                    'ar',
                                    articleSummaryArController,
                                    articleSectionsAr,
                                  );
                                }

                                Get.snackbar('Success', 'Updated successfully');
                              } else {
                                if (isSdgGoals) {
                                  final List<dynamic> inserted = await _supabase
                                      .from(widget.tableName)
                                      .insert(newData)
                                      .select('id');
                                  if (inserted.isNotEmpty) {
                                    goalId = parseGoalId(
                                      (inserted.first
                                          as Map<String, dynamic>)['id'],
                                    );
                                  }

                                  if (goalId != null) {
                                    final int goalIdValue = goalId;
                                    Future<void> insertLocale(
                                      String localeCode,
                                      TextEditingController summaryController,
                                      RxList<_ArticleSectionDraft> sectionsList,
                                    ) async {
                                      final sectionsJson = sectionsList
                                          .map((s) => s.toJson())
                                          .where(
                                            (m) =>
                                                (m['title'] as String)
                                                    .trim()
                                                    .isNotEmpty ||
                                                (m['body'] as String)
                                                    .trim()
                                                    .isNotEmpty ||
                                                (m['bullets'] as List)
                                                    .isNotEmpty,
                                          )
                                          .toList(growable: false);
                                      final String summary =
                                          summaryController.text.trim();
                                      final bool hasContent =
                                          summary.isNotEmpty ||
                                          sectionsJson.isNotEmpty;
                                      if (!hasContent) return;
                                      await _supabase
                                          .from('sdg_articles')
                                          .insert({
                                            'goal_id': goalIdValue,
                                            'locale': localeCode,
                                            'summary': summary,
                                            'sections': sectionsJson,
                                          });
                                    }

                                    await insertLocale(
                                      'en',
                                      articleSummaryEnController,
                                      articleSectionsEn,
                                    );
                                    await insertLocale(
                                      'ar',
                                      articleSummaryArController,
                                      articleSectionsAr,
                                    );
                                  } else {
                                    Get.snackbar(
                                      'Error',
                                      'Failed to get generated ID from database.',
                                    );
                                    return;
                                  }
                                } else {
                                  await _supabase
                                      .from(widget.tableName)
                                      .insert(newData);
                                }
                                Get.snackbar('Success', 'Added successfully');
                              }
                              Navigator.pop(context);
                              _fetchData();
                            } catch (e) {
                              final msg = e.toString();
                              if (isSdgGoals &&
                                  !isEditing &&
                                  (msg.contains('23502') ||
                                      msg.toLowerCase().contains('not-null')) &&
                                  msg.toLowerCase().contains('id')) {
                                Get.snackbar(
                                  'Error',
                                  'Database did not generate ID. Set sdg_goals.id as identity/serial or add a default in Supabase.',
                                );
                                return;
                              }
                              Get.snackbar('Error', 'Operation failed: $e');
                            }
                          },
                          child: Text(isEditing ? 'Save' : 'Add'),
                        ),
              ),
            ],
          ),
    ).then((_) {
      _disposeLater(() {
        if (isSdgArticles) {
          sdgArticleSummaryController.dispose();
          for (final s in sdgArticleSections) {
            s.dispose();
          }
        }
        articleSummaryEnController.dispose();
        articleSummaryArController.dispose();
        for (final s in articleSectionsEn) {
          s.dispose();
        }
        for (final s in articleSectionsAr) {
          s.dispose();
        }
        for (final c in controllers.values) {
          c.dispose();
        }
      });
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _getFormattedValue(Map<String, dynamic> row, String column) {
    if (column.contains('.')) {
      final parts = column.split('.');
      dynamic current = row;
      for (final part in parts) {
        if (current is Map) {
          current = current[part];
        } else if (current is List && current.isNotEmpty) {
          current = (current.first as Map)[part];
        } else {
          return '';
        }
      }
      return current?.toString() ?? '';
    }
    return row[column]?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    final List<String> columns =
        widget.explicitColumns ??
        (_data.isNotEmpty
            ? (_data.first as Map<String, dynamic>).keys.toList()
            : []);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (!widget.readOnly)
                  ElevatedButton.icon(
                    onPressed: () => _showEditDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add New'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child:
                  _data.isEmpty
                      ? Center(
                        child: Text('No data found in ${widget.tableName}'),
                      )
                      : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SingleChildScrollView(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(
                                Colors.grey[50],
                              ),
                              columns: [
                                ...columns.map<DataColumn>(
                                  (c) =>
                                      DataColumn(label: Text(c.toUpperCase())),
                                ),
                                if (!widget.readOnly)
                                  const DataColumn(label: Text('ACTIONS')),
                              ],
                              rows:
                                  _data.map<DataRow>((row) {
                                    final rowMap = row as Map<String, dynamic>;
                                    return DataRow(
                                      cells: [
                                        ...columns.map<DataCell>((col) {
                                          if ((col.toLowerCase().contains(
                                                    'image',
                                                  ) ||
                                                  col.toLowerCase().contains(
                                                    'img',
                                                  )) &&
                                              rowMap[col] != null) {
                                            return DataCell(
                                              Padding(
                                                padding: const EdgeInsets.all(
                                                  4.0,
                                                ),
                                                child: Image.network(
                                                  rowMap[col],
                                                  height: 40,
                                                  width: 40,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (_, __, ___) =>
                                                          const Icon(
                                                            Icons.broken_image,
                                                          ),
                                                ),
                                              ),
                                            );
                                          }
                                          return DataCell(
                                            Text(
                                              _getFormattedValue(rowMap, col),
                                            ),
                                          );
                                        }),
                                        if (!widget.readOnly)
                                          DataCell(
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (widget.tableName ==
                                                        'sdg_goals' &&
                                                    rowMap['id'] != null)
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.article_outlined,
                                                      color: Colors.deepPurple,
                                                    ),
                                                    onPressed: () {
                                                      final dynamic rawId =
                                                          rowMap['id'];
                                                      final int? goalId =
                                                          rawId is int
                                                              ? rawId
                                                              : (rawId is num
                                                                  ? rawId
                                                                      .toInt()
                                                                  : int.tryParse(
                                                                    rawId
                                                                        .toString(),
                                                                  ));
                                                      if (goalId == null) {
                                                        Get.snackbar(
                                                          'Error',
                                                          'Invalid SDG goal id',
                                                        );
                                                        return;
                                                      }
                                                      _showSdgArticlesDialog(
                                                        goalId,
                                                      );
                                                    },
                                                  ),
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.edit,
                                                    color: Colors.blue,
                                                  ),
                                                  onPressed:
                                                      () => _showEditDialog(
                                                        rowMap,
                                                      ),
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.delete,
                                                    color: Colors.red,
                                                  ),
                                                  onPressed:
                                                      () => _deleteItem(rowMap),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    );
                                  }).toList(),
                            ),
                          ),
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SdgGoalOption {
  final int id;
  final String? titleEn;
  final String? titleAr;

  const _SdgGoalOption({required this.id, this.titleEn, this.titleAr});

  String labelFor(String languageCode) {
    final preferred = languageCode == 'ar' ? titleAr : titleEn;
    final fallback = languageCode == 'ar' ? titleEn : titleAr;
    final t = (preferred ?? fallback ?? '').trim();
    return t.isEmpty ? '$id' : '$id - $t';
  }

  static _SdgGoalOption? fromRow(Map<String, dynamic> row) {
    final dynamic rawId = row['id'];
    final int? id =
        rawId is int
            ? rawId
            : (rawId is num ? rawId.toInt() : int.tryParse(rawId.toString()));
    if (id == null) return null;
    return _SdgGoalOption(
      id: id,
      titleEn: row['title_en']?.toString(),
      titleAr: row['title_ar']?.toString(),
    );
  }
}

class _ArticleSectionDraft {
  final TextEditingController titleController;
  final TextEditingController bodyController;
  final RxList<TextEditingController> bulletControllers;

  _ArticleSectionDraft({
    String title = '',
    String body = '',
    List<String> bullets = const [],
  }) : titleController = TextEditingController(text: title),
       bodyController = TextEditingController(text: body),
       bulletControllers =
           bullets.map((b) => TextEditingController(text: b)).toList().obs;

  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    for (final b in bulletControllers) {
      b.dispose();
    }
  }

  Map<String, dynamic> toJson() {
    final bullets =
        bulletControllers
            .map((c) => c.text.trim())
            .where((b) => b.isNotEmpty)
            .toList();
    return {
      'title': titleController.text.trim(),
      'body': bodyController.text.trim(),
      'bullets': bullets,
    };
  }

  static List<_ArticleSectionDraft> fromDynamic(dynamic raw) {
    if (raw == null) return <_ArticleSectionDraft>[];
    if (raw is! List) return <_ArticleSectionDraft>[];
    return raw.map((e) {
      if (e is! Map) return _ArticleSectionDraft();
      final title = (e['title'] ?? '').toString();
      final body = (e['body'] ?? '').toString();
      final bulletsRaw = e['bullets'];
      final bullets =
          bulletsRaw is List
              ? bulletsRaw.map((b) => b.toString()).toList()
              : <String>[];
      return _ArticleSectionDraft(title: title, body: body, bullets: bullets);
    }).toList();
  }
}

class _ArticleSectionsEditor extends StatelessWidget {
  final RxList<_ArticleSectionDraft> sections;

  const _ArticleSectionsEditor({required this.sections});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = sections.toList(growable: false);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Article Sections'),
              TextButton(
                onPressed: () {
                  sections.add(_ArticleSectionDraft());
                },
                child: const Text('Add Section'),
              ),
            ],
          ),
          if (items.isEmpty)
            const Text('No sections yet.')
          else
            ...items.asMap().entries.map((entry) {
              final index = entry.key;
              final section = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text('Section ${index + 1}')),
                          IconButton(
                            onPressed: () {
                              final removed = sections.removeAt(index);
                              removed.dispose();
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: section.titleController,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: section.bodyController,
                        decoration: const InputDecoration(
                          labelText: 'Body',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 8),
                      Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Bullets'),
                                TextButton(
                                  onPressed: () {
                                    section.bulletControllers.add(
                                      TextEditingController(),
                                    );
                                  },
                                  child: const Text('Add Bullet'),
                                ),
                              ],
                            ),
                            if (section.bulletControllers.isEmpty)
                              const Text('No bullets.')
                            else
                              ...section.bulletControllers.asMap().entries.map((
                                bulletEntry,
                              ) {
                                final bulletIndex = bulletEntry.key;
                                final bulletController = bulletEntry.value;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: bulletController,
                                          decoration: InputDecoration(
                                            labelText:
                                                'Bullet ${bulletIndex + 1}',
                                            border: const OutlineInputBorder(),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        onPressed: () {
                                          final removed = section
                                              .bulletControllers
                                              .removeAt(bulletIndex);
                                          removed.dispose();
                                        },
                                        icon: const Icon(
                                          Icons.close,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      );
    });
  }
}
