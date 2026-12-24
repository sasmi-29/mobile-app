import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tevora/data/storage_service.dart';
import 'package:tevora/data/tevora_store.dart';
import 'package:tevora/models/community_need.dart';
import 'package:tevora/models/sports_team.dart';

void main() {
  test('TevoraStore seeds data once and persists team + member CRUD', () async {
    final storage = InMemoryStorageService();
    final store = TevoraStore(storage);
    await store.init();

    expect(store.teams.length, 3);
    expect(store.plans.length, 2);
    expect(store.needs.length, 3);
    expect(store.resources.length, 4);

    final newTeam = SportsTeam(
      id: 'team_custom',
      name: 'Cedar Court Hoops',
      sport: 'Basketball',
      area: 'Cedar Block',
      venue: 'Block C Court',
      schedule: 'Fridays, 6:00 PM',
      organizerName: 'Ravi',
      createdAt: DateTime(2026, 12, 24),
      updatedAt: DateTime(2026, 12, 24),
    );
    await store.upsertTeam(newTeam);
    await store.upsertMember(
      'team_custom',
      const TeamMember(id: 'm_ravi', name: 'Ravi', role: 'Captain'),
    );

    final reloaded = TevoraStore(storage);
    await reloaded.init();
    expect(reloaded.teamById('team_custom')?.name, 'Cedar Court Hoops');
    expect(reloaded.teamById('team_custom')?.members.length, 1);
  });

  test('TevoraStore toggles plan steps and duplicates reusable templates', () async {
    final store = TevoraStore(InMemoryStorageService());
    await store.init();

    final firstPlan = store.plans.first;
    final step = firstPlan.steps.firstWhere((s) => !s.isDone);
    final beforeDone = firstPlan.completedCount;

    await store.toggleStep(firstPlan.id, step.id);
    expect(store.planById(firstPlan.id)!.completedCount, beforeDone + 1);

    final copy = await store.duplicatePlan(firstPlan.id);
    expect(copy, isNotNull);
    expect(copy!.isTemplate, isFalse);
    expect(copy.completedCount, 0);
    expect(copy.totalCount, firstPlan.totalCount);
  });

  test('TevoraStore cycles need status and exports/imports JSON backup', () async {
    final store = TevoraStore(InMemoryStorageService());
    await store.init();

    final openNeed = store.needs.firstWhere((n) => n.status == NeedStatus.open);
    await store.cycleNeedStatus(openNeed.id);
    expect(
      store.needs.firstWhere((n) => n.id == openNeed.id).status,
      NeedStatus.inProgress,
    );

    await store.setThemeMode(ThemeMode.dark);
    final bundle = store.exportJsonBundle();

    final freshStore = TevoraStore(InMemoryStorageService());
    await freshStore.init();
    await freshStore.deleteTeam(freshStore.teams.first.id);
    expect(freshStore.teams.length, 2);

    await freshStore.importJsonBundle(bundle);
    expect(freshStore.teams.length, 3);
    expect(freshStore.themeMode, ThemeMode.dark);
  });
}
