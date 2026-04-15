
class EducationalVideo {
  final String id;
  final int? sdgGoalId;
  final String titleAr;
  final String titleEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String videoUrl;
  final String? thumbnailUrl;
  final String category;
  final DateTime createdAt;

  EducationalVideo({
    required this.id,
    this.sdgGoalId,
    required this.titleAr,
    required this.titleEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.videoUrl,
    this.thumbnailUrl,
    required this.category,
    required this.createdAt,
  });

  factory EducationalVideo.fromJson(Map<String, dynamic> json) {
    return EducationalVideo(
      id: json['id'],
      sdgGoalId: json['sdg_goal_id'],
      titleAr: json['title_ar'],
      titleEn: json['title_en'],
      descriptionAr: json['description_ar'],
      descriptionEn: json['description_en'],
      videoUrl: json['video_url'],
      thumbnailUrl: json['thumbnail_url'],
      category: json['category'] ?? 'general',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sdg_goal_id': sdgGoalId,
      'title_ar': titleAr,
      'title_en': titleEn,
      'description_ar': descriptionAr,
      'description_en': descriptionEn,
      'video_url': videoUrl,
      'thumbnail_url': thumbnailUrl,
      'category': category,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
