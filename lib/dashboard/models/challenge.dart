class Challenge {
  final String id;
  final String titleEn;
  final String titleAr;
  final String? bodyEn;
  final String? bodyAr;
  final double impactCo2Delta;
  final double impactWasteDelta;
  final bool active;
  final int sortOrder;
  final DateTime createdAt;

  Challenge({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    this.bodyEn,
    this.bodyAr,
    required this.impactCo2Delta,
    required this.impactWasteDelta,
    required this.active,
    required this.sortOrder,
    required this.createdAt,
  });

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id'],
      titleEn: json['title_en'],
      titleAr: json['title_ar'],
      bodyEn: json['body_en'],
      bodyAr: json['body_ar'],
      impactCo2Delta: (json['impact_co2_delta'] as num).toDouble(),
      impactWasteDelta: (json['impact_waste_delta'] as num).toDouble(),
      active: json['active'] ?? true,
      sortOrder: json['sort_order'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title_en': titleEn,
      'title_ar': titleAr,
      'body_en': bodyEn,
      'body_ar': bodyAr,
      'impact_co2_delta': impactCo2Delta,
      'impact_waste_delta': impactWasteDelta,
      'active': active,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
