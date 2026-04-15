class ChatProfile {
  final String id;
  final String fullName;
  final String? avatarUrl;

  ChatProfile({
    required this.id,
    required this.fullName,
    this.avatarUrl,
  });

  factory ChatProfile.fromJson(Map<String, dynamic> json) {
    return ChatProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? 'Unknown User',
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}
