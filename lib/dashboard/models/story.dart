
class Story {
  final String id;
  final DateTime createdAt;
  final String kind;
  final String imageUrl;
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  final List<String> contentAr;
  final List<String> contentEn;
  final int minutesRead;

  Story({
    required this.id,
    required this.createdAt,
    required this.kind,
    required this.imageUrl,
    required this.titleAr,
    required this.titleEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.contentAr,
    required this.contentEn,
    required this.minutesRead,
  });

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      id: json['id'],
      createdAt: DateTime.parse(json['created_at']),
      kind: json['kind'],
      imageUrl: json['image_url'],
      titleAr: json['title_ar'],
      titleEn: json['title_en'],
      subtitleAr: json['subtitle_ar'],
      subtitleEn: json['subtitle_en'],
      contentAr: List<String>.from(json['content_ar'] ?? []),
      contentEn: List<String>.from(json['content_en'] ?? []),
      minutesRead: json['minutes_read'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'created_at': createdAt.toIso8601String(),
      'kind': kind,
      'image_url': imageUrl,
      'title_ar': titleAr,
      'title_en': titleEn,
      'subtitle_ar': subtitleAr,
      'subtitle_en': subtitleEn,
      'content_ar': contentAr,
      'content_en': contentEn,
      'minutes_read': minutesRead,
    };
  }
}
