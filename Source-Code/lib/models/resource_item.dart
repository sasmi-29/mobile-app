enum ResourceCategory {
  venue('Venue'),
  equipment('Equipment'),
  contact('Contact'),
  rules('Rules'),
  safety('Safety'),
  other('Other');

  const ResourceCategory(this.label);
  final String label;

  static ResourceCategory fromName(String? value) {
    return ResourceCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ResourceCategory.other,
    );
  }
}

class ResourceItem {
  const ResourceItem({
    required this.id,
    required this.title,
    this.category = ResourceCategory.other,
    this.summary = '',
    this.contactOrLocation = '',
    this.tags = const <String>[],
    this.isPinned = false,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final ResourceCategory category;
  final String summary;
  final String contactOrLocation;
  final List<String> tags;
  final bool isPinned;
  final DateTime updatedAt;

  ResourceItem copyWith({
    String? id,
    String? title,
    ResourceCategory? category,
    String? summary,
    String? contactOrLocation,
    List<String>? tags,
    bool? isPinned,
    DateTime? updatedAt,
  }) {
    return ResourceItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      summary: summary ?? this.summary,
      contactOrLocation: contactOrLocation ?? this.contactOrLocation,
      tags: tags ?? this.tags,
      isPinned: isPinned ?? this.isPinned,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'category': category.name,
        'summary': summary,
        'contactOrLocation': contactOrLocation,
        'tags': tags,
        'isPinned': isPinned,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ResourceItem.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'] as List<dynamic>? ?? const <dynamic>[];
    return ResourceItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: ResourceCategory.fromName(json['category'] as String?),
      summary: json['summary'] as String? ?? '',
      contactOrLocation: json['contactOrLocation'] as String? ?? '',
      tags: rawTags.map((t) => t.toString()).toList(),
      isPinned: json['isPinned'] as bool? ?? false,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
