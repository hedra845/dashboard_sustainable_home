
class SdgGoal {
  final int id;
  final String titleEn;
  final String titleAr;
  final String? subtitleEn;
  final String? subtitleAr;
  final String? imageUrl;
  final DateTime createdAt;

  SdgGoal({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    this.subtitleEn,
    this.subtitleAr,
    this.imageUrl,
    required this.createdAt,
  });

  factory SdgGoal.fromJson(Map<String, dynamic> json) {
    return SdgGoal(
      id: json['id'],
      titleEn: json['title_en'],
      titleAr: json['title_ar'],
      subtitleEn: json['subtitle_en'],
      subtitleAr: json['subtitle_ar'],
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title_en': titleEn,
      'title_ar': titleAr,
      'subtitle_en': subtitleEn,
      'subtitle_ar': subtitleAr,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
