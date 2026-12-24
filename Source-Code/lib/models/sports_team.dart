enum TeamStatus {
  active('Active'),
  forming('Forming'),
  paused('Paused');

  const TeamStatus(this.label);
  final String label;

  static TeamStatus fromName(String? value) {
    return TeamStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TeamStatus.active,
    );
  }
}

class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    this.contact = '',
    this.availability = '',
  });

  final String id;
  final String name;
  final String role;
  final String contact;
  final String availability;

  TeamMember copyWith({
    String? id,
    String? name,
    String? role,
    String? contact,
    String? availability,
  }) {
    return TeamMember(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      contact: contact ?? this.contact,
      availability: availability ?? this.availability,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'role': role,
        'contact': contact,
        'availability': availability,
      };

  factory TeamMember.fromJson(Map<String, dynamic> json) => TeamMember(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        role: json['role'] as String? ?? 'Player',
        contact: json['contact'] as String? ?? '',
        availability: json['availability'] as String? ?? '',
      );
}

class SportsTeam {
  const SportsTeam({
    required this.id,
    required this.name,
    required this.sport,
    required this.area,
    required this.venue,
    required this.schedule,
    required this.organizerName,
    this.organizerContact = '',
    this.status = TeamStatus.active,
    this.notes = '',
    this.members = const <TeamMember>[],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String sport;
  final String area;
  final String venue;
  final String schedule;
  final String organizerName;
  final String organizerContact;
  final TeamStatus status;
  final String notes;
  final List<TeamMember> members;
  final DateTime createdAt;
  final DateTime updatedAt;

  SportsTeam copyWith({
    String? id,
    String? name,
    String? sport,
    String? area,
    String? venue,
    String? schedule,
    String? organizerName,
    String? organizerContact,
    TeamStatus? status,
    String? notes,
    List<TeamMember>? members,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SportsTeam(
      id: id ?? this.id,
      name: name ?? this.name,
      sport: sport ?? this.sport,
      area: area ?? this.area,
      venue: venue ?? this.venue,
      schedule: schedule ?? this.schedule,
      organizerName: organizerName ?? this.organizerName,
      organizerContact: organizerContact ?? this.organizerContact,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      members: members ?? this.members,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'sport': sport,
        'area': area,
        'venue': venue,
        'schedule': schedule,
        'organizerName': organizerName,
        'organizerContact': organizerContact,
        'status': status.name,
        'notes': notes,
        'members': members.map((m) => m.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SportsTeam.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final rawMembers = json['members'] as List<dynamic>? ?? const <dynamic>[];
    return SportsTeam(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      sport: json['sport'] as String? ?? 'Other',
      area: json['area'] as String? ?? '',
      venue: json['venue'] as String? ?? '',
      schedule: json['schedule'] as String? ?? '',
      organizerName: json['organizerName'] as String? ?? '',
      organizerContact: json['organizerContact'] as String? ?? '',
      status: TeamStatus.fromName(json['status'] as String?),
      notes: json['notes'] as String? ?? '',
      members: rawMembers
          .whereType<Map<String, dynamic>>()
          .map(TeamMember.fromJson)
          .toList(),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? now,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? now,
    );
  }
}
