import 'dart:convert';

import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/utils/id_generator.dart';
import '../models/app_settings.dart';
import '../models/community_need.dart';
import '../models/plan_checklist.dart';
import '../models/resource_item.dart';
import '../models/sports_team.dart';
import 'seed_data.dart';
import 'storage_service.dart';

class TevoraStore extends ChangeNotifier {
  TevoraStore(this._storage);

  final LocalStorageService _storage;

  List<SportsTeam> _teams = <SportsTeam>[];
  List<PlanChecklist> _plans = <PlanChecklist>[];
  List<CommunityNeed> _needs = <CommunityNeed>[];
  List<ResourceItem> _resources = <ResourceItem>[];
  AppSettings _settings = const AppSettings();
  bool _initialized = false;

  bool get isInitialized => _initialized;
  List<SportsTeam> get teams => List<SportsTeam>.unmodifiable(_teams);
  List<PlanChecklist> get plans => List<PlanChecklist>.unmodifiable(_plans);
  List<CommunityNeed> get needs => List<CommunityNeed>.unmodifiable(_needs);
  List<ResourceItem> get resources => List<ResourceItem>.unmodifiable(_resources);
  AppSettings get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;

  int get openNeedsCount =>
      _needs.where((n) => n.status != NeedStatus.resolved).length;

  int get totalStepsCount =>
      _plans.fold<int>(0, (sum, p) => sum + p.totalCount);

  int get completedStepsCount =>
      _plans.fold<int>(0, (sum, p) => sum + p.completedCount);

  double get overallPlanProgress =>
      totalStepsCount == 0 ? 0 : completedStepsCount / totalStepsCount;

  SportsTeam? teamById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final t in _teams) {
      if (t.id == id) return t;
    }
    return null;
  }

  PlanChecklist? planById(String id) {
    for (final p in _plans) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> init() async {
    final rawSettings = await _storage.readString(AppConstants.settingsStorageKey);
    if (rawSettings != null && rawSettings.isNotEmpty) {
      try {
        _settings = AppSettings.fromJson(
          jsonDecode(rawSettings) as Map<String, dynamic>,
        );
      } catch (_) {
        _settings = const AppSettings();
      }
    }

    if (!_settings.seedInitialized) {
      _teams = SeedData.teams();
      _plans = SeedData.plans();
      _needs = SeedData.needs();
      _resources = SeedData.resources();
      _settings = _settings.copyWith(
        schemaVersion: AppConstants.schemaVersion,
        seedInitialized: true,
      );
      await _persistAll();
    } else {
      _teams = await _readList(
        AppConstants.teamsStorageKey,
        SportsTeam.fromJson,
      );
      _plans = await _readList(
        AppConstants.plansStorageKey,
        PlanChecklist.fromJson,
      );
      _needs = await _readList(
        AppConstants.needsStorageKey,
        CommunityNeed.fromJson,
      );
      _resources = await _readList(
        AppConstants.resourcesStorageKey,
        ResourceItem.fromJson,
      );
    }

    _initialized = true;
    notifyListeners();
  }

  Future<List<T>> _readList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final raw = await _storage.readString(key);
    if (raw == null || raw.isEmpty) return <T>[];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(fromJson)
          .toList();
    } catch (_) {
      return <T>[];
    }
  }

  Future<void> _persistAll() async {
    await Future.wait(<Future<void>>[
      _persistTeams(),
      _persistPlans(),
      _persistNeeds(),
      _persistResources(),
      _persistSettings(),
    ]);
  }

  Future<void> _persistTeams() => _storage.writeString(
        AppConstants.teamsStorageKey,
        jsonEncode(_teams.map((e) => e.toJson()).toList()),
      );

  Future<void> _persistPlans() => _storage.writeString(
        AppConstants.plansStorageKey,
        jsonEncode(_plans.map((e) => e.toJson()).toList()),
      );

  Future<void> _persistNeeds() => _storage.writeString(
        AppConstants.needsStorageKey,
        jsonEncode(_needs.map((e) => e.toJson()).toList()),
      );

  Future<void> _persistResources() => _storage.writeString(
        AppConstants.resourcesStorageKey,
        jsonEncode(_resources.map((e) => e.toJson()).toList()),
      );

  Future<void> _persistSettings() => _storage.writeString(
        AppConstants.settingsStorageKey,
        jsonEncode(_settings.toJson()),
      );

  // ---- Teams CRUD ----
  Future<void> upsertTeam(SportsTeam team) async {
    final idx = _teams.indexWhere((t) => t.id == team.id);
    if (idx >= 0) {
      _teams[idx] = team.copyWith(updatedAt: DateTime.now());
    } else {
      _teams.insert(0, team);
    }
    notifyListeners();
    await _persistTeams();
  }

  Future<void> deleteTeam(String teamId) async {
    _teams.removeWhere((t) => t.id == teamId);
    _needs = _needs
        .map((n) => n.linkedTeamId == teamId ? n.copyWith(clearLinkedTeam: true) : n)
        .toList();
    _plans = _plans
        .map((p) => p.linkedTeamId == teamId ? p.copyWith(clearLinkedTeam: true) : p)
        .toList();
    notifyListeners();
    await Future.wait(<Future<void>>[
      _persistTeams(),
      _persistNeeds(),
      _persistPlans(),
    ]);
  }

  Future<void> upsertMember(String teamId, TeamMember member) async {
    final idx = _teams.indexWhere((t) => t.id == teamId);
    if (idx < 0) return;
    final team = _teams[idx];
    final members = List<TeamMember>.from(team.members);
    final mIdx = members.indexWhere((m) => m.id == member.id);
    if (mIdx >= 0) {
      members[mIdx] = member;
    } else {
      members.add(member);
    }
    _teams[idx] = team.copyWith(members: members, updatedAt: DateTime.now());
    notifyListeners();
    await _persistTeams();
  }

  Future<void> deleteMember(String teamId, String memberId) async {
    final idx = _teams.indexWhere((t) => t.id == teamId);
    if (idx < 0) return;
    final team = _teams[idx];
    final members = team.members.where((m) => m.id != memberId).toList();
    _teams[idx] = team.copyWith(members: members, updatedAt: DateTime.now());
    notifyListeners();
    await _persistTeams();
  }

  // ---- Plans & Interactive Steps CRUD ----
  Future<void> upsertPlan(PlanChecklist plan) async {
    final idx = _plans.indexWhere((p) => p.id == plan.id);
    if (idx >= 0) {
      _plans[idx] = plan.copyWith(updatedAt: DateTime.now());
    } else {
      _plans.insert(0, plan);
    }
    notifyListeners();
    await _persistPlans();
  }

  Future<void> deletePlan(String planId) async {
    _plans.removeWhere((p) => p.id == planId);
    notifyListeners();
    await _persistPlans();
  }

  Future<PlanChecklist?> duplicatePlan(String planId) async {
    final source = planById(planId);
    if (source == null) return null;
    final copy = PlanChecklist(
      id: IdGenerator.next('plan'),
      title: '${source.title} (Copy)',
      category: source.category,
      linkedTeamId: source.linkedTeamId,
      isTemplate: false,
      updatedAt: DateTime.now(),
      steps: source.steps
          .map(
            (s) => PlanStep(
              id: IdGenerator.next('step'),
              title: s.title,
              details: s.details,
              isDone: false,
              order: s.order,
            ),
          )
          .toList(),
    );
    _plans.insert(0, copy);
    notifyListeners();
    await _persistPlans();
    return copy;
  }

  Future<void> toggleStep(String planId, String stepId) async {
    final idx = _plans.indexWhere((p) => p.id == planId);
    if (idx < 0) return;
    final plan = _plans[idx];
    final updatedSteps = plan.steps
        .map((s) => s.id == stepId ? s.copyWith(isDone: !s.isDone) : s)
        .toList();
    _plans[idx] = plan.copyWith(steps: updatedSteps, updatedAt: DateTime.now());
    notifyListeners();
    await _persistPlans();
  }

  Future<void> resetPlanSteps(String planId) async {
    final idx = _plans.indexWhere((p) => p.id == planId);
    if (idx < 0) return;
    final plan = _plans[idx];
    final updatedSteps = plan.steps.map((s) => s.copyWith(isDone: false)).toList();
    _plans[idx] = plan.copyWith(steps: updatedSteps, updatedAt: DateTime.now());
    notifyListeners();
    await _persistPlans();
  }

  Future<void> upsertStep(String planId, PlanStep step) async {
    final idx = _plans.indexWhere((p) => p.id == planId);
    if (idx < 0) return;
    final plan = _plans[idx];
    final steps = List<PlanStep>.from(plan.steps);
    final sIdx = steps.indexWhere((s) => s.id == step.id);
    if (sIdx >= 0) {
      steps[sIdx] = step;
    } else {
      steps.add(step.copyWith(order: steps.length));
    }
    _plans[idx] = plan.copyWith(steps: steps, updatedAt: DateTime.now());
    notifyListeners();
    await _persistPlans();
  }

  Future<void> deleteStep(String planId, String stepId) async {
    final idx = _plans.indexWhere((p) => p.id == planId);
    if (idx < 0) return;
    final plan = _plans[idx];
    final steps = plan.steps.where((s) => s.id != stepId).toList();
    final reindexed = <PlanStep>[
      for (int i = 0; i < steps.length; i++) steps[i].copyWith(order: i),
    ];
    _plans[idx] = plan.copyWith(steps: reindexed, updatedAt: DateTime.now());
    notifyListeners();
    await _persistPlans();
  }

  Future<void> reorderSteps(String planId, int oldIndex, int newIndex) async {
    final idx = _plans.indexWhere((p) => p.id == planId);
    if (idx < 0) return;
    final plan = _plans[idx];
    final steps = List<PlanStep>.from(plan.steps);
    final moved = steps.removeAt(oldIndex);
    steps.insert(newIndex, moved);
    final reindexed = <PlanStep>[
      for (int i = 0; i < steps.length; i++) steps[i].copyWith(order: i),
    ];
    _plans[idx] = plan.copyWith(steps: reindexed, updatedAt: DateTime.now());
    notifyListeners();
    await _persistPlans();
  }

  // ---- Community Needs CRUD ----
  Future<void> upsertNeed(CommunityNeed need) async {
    final idx = _needs.indexWhere((n) => n.id == need.id);
    if (idx >= 0) {
      _needs[idx] = need.copyWith(updatedAt: DateTime.now());
    } else {
      _needs.insert(0, need);
    }
    notifyListeners();
    await _persistNeeds();
  }

  Future<void> cycleNeedStatus(String needId) async {
    final idx = _needs.indexWhere((n) => n.id == needId);
    if (idx < 0) return;
    final current = _needs[idx].status;
    final next = switch (current) {
      NeedStatus.open => NeedStatus.inProgress,
      NeedStatus.inProgress => NeedStatus.resolved,
      NeedStatus.resolved => NeedStatus.open,
    };
    _needs[idx] = _needs[idx].copyWith(status: next, updatedAt: DateTime.now());
    notifyListeners();
    await _persistNeeds();
  }

  Future<void> deleteNeed(String needId) async {
    _needs.removeWhere((n) => n.id == needId);
    notifyListeners();
    await _persistNeeds();
  }

  // ---- Resources CRUD ----
  Future<void> upsertResource(ResourceItem resource) async {
    final idx = _resources.indexWhere((r) => r.id == resource.id);
    if (idx >= 0) {
      _resources[idx] = resource.copyWith(updatedAt: DateTime.now());
    } else {
      _resources.insert(0, resource);
    }
    notifyListeners();
    await _persistResources();
  }

  Future<void> toggleResourcePin(String resourceId) async {
    final idx = _resources.indexWhere((r) => r.id == resourceId);
    if (idx < 0) return;
    _resources[idx] = _resources[idx].copyWith(
      isPinned: !_resources[idx].isPinned,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _persistResources();
  }

  Future<void> deleteResource(String resourceId) async {
    _resources.removeWhere((r) => r.id == resourceId);
    notifyListeners();
    await _persistResources();
  }

  // ---- Settings & Backup ----
  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
    await _persistSettings();
  }

  String exportJsonBundle() {
    final bundle = <String, dynamic>{
      'app': AppConstants.appName,
      'schemaVersion': AppConstants.schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'teams': _teams.map((e) => e.toJson()).toList(),
      'plans': _plans.map((e) => e.toJson()).toList(),
      'needs': _needs.map((e) => e.toJson()).toList(),
      'resources': _resources.map((e) => e.toJson()).toList(),
      'settings': _settings.toJson(),
    };
    return const JsonEncoder.withIndent('  ').convert(bundle);
  }

  Future<void> importJsonBundle(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object backup bundle.');
    }
    final teamsRaw = decoded['teams'];
    final plansRaw = decoded['plans'];
    final needsRaw = decoded['needs'];
    final resourcesRaw = decoded['resources'];

    if (teamsRaw is! List || plansRaw is! List || needsRaw is! List || resourcesRaw is! List) {
      throw const FormatException(
        'Backup must contain teams, plans, needs, and resources lists.',
      );
    }

    _teams = teamsRaw
        .whereType<Map<String, dynamic>>()
        .map(SportsTeam.fromJson)
        .toList();
    _plans = plansRaw
        .whereType<Map<String, dynamic>>()
        .map(PlanChecklist.fromJson)
        .toList();
    _needs = needsRaw
        .whereType<Map<String, dynamic>>()
        .map(CommunityNeed.fromJson)
        .toList();
    _resources = resourcesRaw
        .whereType<Map<String, dynamic>>()
        .map(ResourceItem.fromJson)
        .toList();

    final settingsRaw = decoded['settings'];
    if (settingsRaw is Map<String, dynamic>) {
      _settings = AppSettings.fromJson(settingsRaw).copyWith(
        schemaVersion: AppConstants.schemaVersion,
        seedInitialized: true,
      );
    } else {
      _settings = _settings.copyWith(seedInitialized: true);
    }

    notifyListeners();
    await _persistAll();
  }

  Future<void> resetSampleData() async {
    _teams = SeedData.teams();
    _plans = SeedData.plans();
    _needs = SeedData.needs();
    _resources = SeedData.resources();
    _settings = _settings.copyWith(
      schemaVersion: AppConstants.schemaVersion,
      seedInitialized: true,
    );
    notifyListeners();
    await _persistAll();
  }
}
