import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tevora/models/app_settings.dart';
import 'package:tevora/models/community_need.dart';
import 'package:tevora/models/plan_checklist.dart';
import 'package:tevora/models/resource_item.dart';
import 'package:tevora/models/sports_team.dart';

void main() {
  test('SportsTeam JSON round-trip preserves members and status', () {
    final now = DateTime(2026, 12, 24, 10, 0);
    final team = SportsTeam(
      id: 't1',
      name: 'Westside Runners',
      sport: 'Running',
      area: 'Westside',
      venue: 'Canal Track',
      schedule: 'Mon & Wed, 6:00 AM',
      organizerName: 'Asha',
      organizerContact: '9999900000',
      status: TeamStatus.forming,
      notes: 'All paces welcome',
      members: const <TeamMember>[
        TeamMember(
          id: 'm1',
          name: 'Asha',
          role: 'Coordinator',
          contact: '9999900000',
          availability: 'Mornings',
        ),
      ],
      createdAt: now,
      updatedAt: now,
    );

    final decoded = SportsTeam.fromJson(team.toJson());
    expect(decoded.id, 't1');
    expect(decoded.status, TeamStatus.forming);
    expect(decoded.members.length, 1);
    expect(decoded.members.first.name, 'Asha');
    expect(decoded.notes, 'All paces welcome');
  });

  test('PlanChecklist JSON round-trip sorts steps and computes progress', () {
    final plan = PlanChecklist(
      id: 'p1',
      title: 'Match Prep',
      category: 'Match Day',
      isTemplate: true,
      updatedAt: DateTime(2026, 12, 24),
      steps: const <PlanStep>[
        PlanStep(id: 's2', title: 'Second', isDone: false, order: 1),
        PlanStep(id: 's1', title: 'First', isDone: true, order: 0),
      ],
    );

    final decoded = PlanChecklist.fromJson(plan.toJson());
    expect(decoded.steps.first.id, 's1');
    expect(decoded.completedCount, 1);
    expect(decoded.totalCount, 2);
    expect(decoded.progress, 0.5);
  });

  test('CommunityNeed, ResourceItem, and AppSettings round-trip cleanly', () {
    final need = CommunityNeed(
      id: 'n1',
      title: 'Fix floodlight',
      priority: NeedPriority.high,
      status: NeedStatus.inProgress,
      owner: 'Sam',
      dueDate: DateTime(2026, 12, 31),
      updatedAt: DateTime(2026, 12, 24),
    );
    final decodedNeed = CommunityNeed.fromJson(need.toJson());
    expect(decodedNeed.priority, NeedPriority.high);
    expect(decodedNeed.status, NeedStatus.inProgress);
    expect(decodedNeed.dueDate?.day, 31);

    final res = ResourceItem(
      id: 'r1',
      title: 'Court Booking',
      category: ResourceCategory.venue,
      tags: const <String>['court', 'hours'],
      isPinned: true,
      updatedAt: DateTime(2026, 12, 24),
    );
    final decodedRes = ResourceItem.fromJson(res.toJson());
    expect(decodedRes.category, ResourceCategory.venue);
    expect(decodedRes.isPinned, isTrue);
    expect(decodedRes.tags, <String>['court', 'hours']);

    const settings = AppSettings(
      themeMode: ThemeMode.dark,
      schemaVersion: 1,
      seedInitialized: true,
    );
    final decodedSettings = AppSettings.fromJson(settings.toJson());
    expect(decodedSettings.themeMode, ThemeMode.dark);
    expect(decodedSettings.seedInitialized, isTrue);
  });
}
