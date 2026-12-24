/// Lightweight member summary nested inside a StudyGroup response.
class GroupMember {
  final String id;
  final String name;
  final String department;

  const GroupMember({
    required this.id,
    required this.name,
    this.department = '',
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? 'Student').toString(),
      department: (json['department'] ?? '').toString(),
    );
  }
}

/// Core StudyGroup model mapped directly to the REST API JSON contract.
class StudyGroup {
  final String id;
  final String title;
  final String course;
  final String description;
  final String schedule;
  final String location;
  final int maxMembers;
  final int memberCount;
  final String ownerId;
  final String ownerName;
  final List<String> memberIds;
  final List<GroupMember> members;
  final bool isMember;
  final bool isOwner;
  final DateTime? createdAt;

  const StudyGroup({
    required this.id,
    required this.title,
    required this.course,
    required this.description,
    required this.schedule,
    this.location = 'Online',
    this.maxMembers = 5,
    this.memberCount = 1,
    this.ownerId = '',
    this.ownerName = 'Unknown',
    this.memberIds = const [],
    this.members = const [],
    this.isMember = false,
    this.isOwner = false,
    this.createdAt,
  });

  bool get isFull => memberCount >= maxMembers;

  double get fillRatio {
    if (maxMembers <= 0) return 0;
    return (memberCount / maxMembers).clamp(0.0, 1.0);
  }

  factory StudyGroup.fromJson(Map<String, dynamic> json) {
    final rawMemberIds = (json['memberIds'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    final rawMembers = (json['members'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(GroupMember.fromJson)
        .toList();

    return StudyGroup(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      course: (json['course'] ?? 'Programming').toString(),
      description: (json['description'] ?? '').toString(),
      schedule: (json['schedule'] ?? '').toString(),
      location: (json['location'] ?? 'Online').toString(),
      maxMembers: (json['maxMembers'] as num?)?.toInt() ?? 5,
      memberCount: (json['memberCount'] as num?)?.toInt() ?? rawMemberIds.length,
      ownerId: (json['ownerId'] ?? '').toString(),
      ownerName: (json['ownerName'] ?? 'Unknown').toString(),
      memberIds: rawMemberIds,
      members: rawMembers,
      isMember: json['isMember'] == true,
      isOwner: json['isOwner'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'title': title,
      'course': course,
      'description': description,
      'schedule': schedule,
      'location': location,
      'maxMembers': maxMembers,
    };
  }

  StudyGroup copyWith({
    String? id,
    String? title,
    String? course,
    String? description,
    String? schedule,
    String? location,
    int? maxMembers,
    int? memberCount,
    String? ownerId,
    String? ownerName,
    List<String>? memberIds,
    List<GroupMember>? members,
    bool? isMember,
    bool? isOwner,
    DateTime? createdAt,
  }) {
    return StudyGroup(
      id: id ?? this.id,
      title: title ?? this.title,
      course: course ?? this.course,
      description: description ?? this.description,
      schedule: schedule ?? this.schedule,
      location: location ?? this.location,
      maxMembers: maxMembers ?? this.maxMembers,
      memberCount: memberCount ?? this.memberCount,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      memberIds: memberIds ?? this.memberIds,
      members: members ?? this.members,
      isMember: isMember ?? this.isMember,
      isOwner: isOwner ?? this.isOwner,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
