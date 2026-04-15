class SupportMessage {
  final dynamic id;
  final String? userId;
  final String content;
  final bool isAdmin;
  final DateTime createdAt;

  SupportMessage({
    required this.id,
    this.userId,
    required this.content,
    this.isAdmin = false,
    required this.createdAt,
  });

  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    return SupportMessage(
      id: json['id'],
      userId: json['user_id'] as String?,
      content: json['content'] as String? ?? '',
      isAdmin: json['is_admin'] == true,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      'content': content,
      'is_admin': isAdmin,
      // created_at is usually handled by DB on insert
    };
  }
}
