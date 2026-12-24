enum NeedPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const NeedPriority(this.label);
  final String label;

  static NeedPriority fromName(String? value) {
    return NeedPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => NeedPriority.medium,
    );
  }
}

enum NeedStatus {
  open('Open'),
  inProgress('In Progress'),
  resolved('Resolved');

  const NeedStatus(this.label);
  final String label;

  static NeedStatus fromName(String? value) {
    return NeedStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => NeedStatus.open,
    );
  }
}

class CommunityNeed {
  const CommunityNeed({
    required this.id,
    required this.title,
    this.description = '',
    this.linkedTeamId,
    this.priority = NeedPriority.medium,
    this.status = NeedStatus.open,
    this.owner = '',
    this.dueDate,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String? linkedTeamId;
  final NeedPriority priority;
  final NeedStatus status;
  final String owner;
  final DateTime? dueDate;
  final DateTime updatedAt;

  CommunityNeed copyWith({
    String? id,
    String? title,
    String? description,
    String? linkedTeamId,
    bool clearLinkedTeam = false,
    NeedPriority? priority,
    NeedStatus? status,
    String? owner,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? updatedAt,
  }) {
    return CommunityNeed(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      linkedTeamId: clearLinkedTeam ? null : (linkedTeamId ?? this.linkedTeamId),
      priority: priority ?? this.priority,
      status: status ?? this.status,
      owner: owner ?? this.owner,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'linkedTeamId': linkedTeamId,
        'priority': priority.name,
        'status': status.name,
        'owner': owner,
        'dueDate': dueDate?.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory CommunityNeed.fromJson(Map<String, dynamic> json) => CommunityNeed(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        linkedTeamId: json['linkedTeamId'] as String?,
        priority: NeedPriority.fromName(json['priority'] as String?),
        status: NeedStatus.fromName(json['status'] as String?),
        owner: json['owner'] as String? ?? '',
        dueDate: json['dueDate'] != null
            ? DateTime.tryParse(json['dueDate'] as String)
            : null,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
