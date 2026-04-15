
class QuizQuestion {
  final String id;
  final DateTime createdAt;
  final String questionAr;
  final String questionEn;
  final List<String> optionsAr;
  final List<String> optionsEn;
  final int correctIndex;
  final String? hintAr;
  final String? hintEn;
  final int sortOrder;

  QuizQuestion({
    required this.id,
    required this.createdAt,
    required this.questionAr,
    required this.questionEn,
    required this.optionsAr,
    required this.optionsEn,
    required this.correctIndex,
    this.hintAr,
    this.hintEn,
    required this.sortOrder,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'],
      createdAt: DateTime.parse(json['created_at']),
      questionAr: json['question_ar'],
      questionEn: json['question_en'],
      optionsAr: List<String>.from(json['options_ar'] ?? []),
      optionsEn: List<String>.from(json['options_en'] ?? []),
      correctIndex: json['correct_index'] ?? 0,
      hintAr: json['hint_ar'],
      hintEn: json['hint_en'],
      sortOrder: json['sort_order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'created_at': createdAt.toIso8601String(),
      'question_ar': questionAr,
      'question_en': questionEn,
      'options_ar': optionsAr,
      'options_en': optionsEn,
      'correct_index': correctIndex,
      'hint_ar': hintAr,
      'hint_en': hintEn,
      'sort_order': sortOrder,
    };
  }
}
