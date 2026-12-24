class PlanStep {
  const PlanStep({
    required this.id,
    required this.title,
    this.details = '',
    this.isDone = false,
    required this.order,
  });

  final String id;
  final String title;
  final String details;
  final bool isDone;
  final int order;

  PlanStep copyWith({
    String? id,
    String? title,
    String? details,
    bool? isDone,
    int? order,
  }) {
    return PlanStep(
      id: id ?? this.id,
      title: title ?? this.title,
      details: details ?? this.details,
      isDone: isDone ?? this.isDone,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'details': details,
        'isDone': isDone,
        'order': order,
      };

  factory PlanStep.fromJson(Map<String, dynamic> json) => PlanStep(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        details: json['details'] as String? ?? '',
        isDone: json['isDone'] as bool? ?? false,
        order: json['order'] as int? ?? 0,
      );
}

class PlanChecklist {
  const PlanChecklist({
    required this.id,
    required this.title,
    required this.category,
    this.linkedTeamId,
    this.isTemplate = false,
    this.steps = const <PlanStep>[],
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String category;
  final String? linkedTeamId;
  final bool isTemplate;
  final List<PlanStep> steps;
  final DateTime updatedAt;

  int get completedCount => steps.where((s) => s.isDone).length;
  int get totalCount => steps.length;
  double get progress => totalCount == 0 ? 0 : completedCount / totalCount;

  PlanChecklist copyWith({
    String? id,
    String? title,
    String? category,
    String? linkedTeamId,
    bool clearLinkedTeam = false,
    bool? isTemplate,
    List<PlanStep>? steps,
    DateTime? updatedAt,
  }) {
    return PlanChecklist(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      linkedTeamId: clearLinkedTeam ? null : (linkedTeamId ?? this.linkedTeamId),
      isTemplate: isTemplate ?? this.isTemplate,
      steps: steps ?? this.steps,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'category': category,
        'linkedTeamId': linkedTeamId,
        'isTemplate': isTemplate,
        'steps': steps.map((s) => s.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory PlanChecklist.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['steps'] as List<dynamic>? ?? const <dynamic>[];
    final parsed = rawSteps
        .whereType<Map<String, dynamic>>()
        .map(PlanStep.fromJson)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return PlanChecklist(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'Team Setup',
      linkedTeamId: json['linkedTeamId'] as String?,
      isTemplate: json['isTemplate'] as bool? ?? false,
      steps: parsed,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
