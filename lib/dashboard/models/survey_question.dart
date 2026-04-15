
class SurveyQuestion {
  final String id;
  final String questionAr;
  final String questionEn;
  final String type;
  final List<String> optionsAr;
  final List<String> optionsEn;
  final bool required;
  final int sortOrder;
  final DateTime createdAt;

  SurveyQuestion({
    required this.id,
    required this.questionAr,
    required this.questionEn,
    required this.type,
    required this.optionsAr,
    required this.optionsEn,
    required this.required,
    required this.sortOrder,
    required this.createdAt,
  });

  SurveyQuestion copyWith({
    String? id,
    String? questionAr,
    String? questionEn,
    String? type,
    List<String>? optionsAr,
    List<String>? optionsEn,
    bool? required,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return SurveyQuestion(
      id: id ?? this.id,
      questionAr: questionAr ?? this.questionAr,
      questionEn: questionEn ?? this.questionEn,
      type: type ?? this.type,
      optionsAr: optionsAr ?? this.optionsAr,
      optionsEn: optionsEn ?? this.optionsEn,
      required: required ?? this.required,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory SurveyQuestion.fromJson(Map<String, dynamic> json) {
    return SurveyQuestion(
      id: json['id'],
      questionAr: json['question_ar'],
      questionEn: json['question_en'],
      type: json['type'] ?? 'radio',
      optionsAr: List<String>.from(json['options_ar'] ?? []),
      optionsEn: List<String>.from(json['options_en'] ?? []),
      required: json['required'] ?? true,
      sortOrder: json['sort_order'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_ar': questionAr,
      'question_en': questionEn,
      'type': type,
      'options_ar': optionsAr,
      'options_en': optionsEn,
      'required': required,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
