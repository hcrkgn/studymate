/// Represents a collaborative study note or task inside a StudyGroup.
class StudyNote {
  final String id;
  final String groupId;
  final String authorId;
  final String authorName;
  final String title;
  final String content;
  final bool isCompleted;
  final DateTime? createdAt;

  const StudyNote({
    required this.id,
    required this.groupId,
    required this.authorId,
    required this.authorName,
    required this.title,
    this.content = '',
    this.isCompleted = false,
    this.createdAt,
  });

  factory StudyNote.fromJson(Map<String, dynamic> json) {
    return StudyNote(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      groupId: (json['groupId'] ?? '').toString(),
      authorId: (json['authorId'] ?? '').toString(),
      authorName: (json['authorName'] ?? 'Student').toString(),
      title: (json['title'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      isCompleted: json['isCompleted'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  StudyNote copyWith({
    String? title,
    String? content,
    bool? isCompleted,
  }) {
    return StudyNote(
      id: id,
      groupId: groupId,
      authorId: authorId,
      authorName: authorName,
      title: title ?? this.title,
      content: content ?? this.content,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
    );
  }
}
