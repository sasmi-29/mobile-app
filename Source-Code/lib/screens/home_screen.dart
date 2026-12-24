import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme/app_theme.dart';
import '../data/tevora_store.dart';
import '../models/community_need.dart';
import '../widgets/checklist_progress_bar.dart';
import '../widgets/summary_stat_card.dart';
import 'plan_detail_screen.dart';
import 'settings_screen.dart';
import 'team_detail_screen.dart';
import 'team_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onNavigateTab,
  });

  final TevoraStore store;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final openNeeds = store.needs
        .where((n) => n.status != NeedStatus.resolved)
        .take(3)
        .toList();
    final teams = store.teams.take(3).toList();
    final progressPct = (store.overallPlanProgress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              AppConstants.appName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              AppConstants.appTagline,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings & backup',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(store: store),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.pagePadding),
        children: <Widget>[
          // Welcome Hero Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  scheme.primary,
                  scheme.primary.withValues(alpha: 0.82),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.sports_handball_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your Neighbourhood Sports Hub',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Keep local team details, contacts, community follow-ups, and reusable planning checklists in one offline-ready reference.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: scheme.primary,
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TeamFormScreen(store: store),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Team'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.6)),
                      ),
                      onPressed: () => onNavigateTab(2),
                      icon: const Icon(Icons.checklist),
                      label: const Text('Open Plans'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Summary grid
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 560;
              final cards = <Widget>[
                SummaryStatCard(
                  title: 'Sports Teams',
                  value: '${store.teams.length}',
                  subtitle:
                      '${store.teams.fold<int>(0, (s, t) => s + t.members.length)} residents listed',
                  icon: Icons.groups_rounded,
                  onTap: () => onNavigateTab(1),
                ),
                SummaryStatCard(
                  title: 'Open Needs',
                  value: '${store.openNeedsCount}',
                  subtitle: 'Community follow-ups',
                  icon: Icons.assignment_late_outlined,
                  accentColor: const Color(0xFFD97706),
                  onTap: () => onNavigateTab(3),
                ),
                SummaryStatCard(
                  title: 'Plan Progress',
                  value: '$progressPct%',
                  subtitle:
                      '${store.completedStepsCount}/${store.totalStepsCount} steps done',
                  icon: Icons.checklist_rounded,
                  accentColor: const Color(0xFF0369A1),
                  onTap: () => onNavigateTab(2),
                ),
                SummaryStatCard(
                  title: 'Resources',
                  value: '${store.resources.length}',
                  subtitle:
                      '${store.resources.where((r) => r.isPinned).length} pinned guides',
                  icon: Icons.menu_book_rounded,
                  accentColor: const Color(0xFF15803D),
                  onTap: () => onNavigateTab(3),
                ),
              ];

              if (isWide) {
                return Row(
                  children: <Widget>[
                    for (int i = 0; i < cards.length; i++) ...<Widget>[
                      Expanded(child: cards[i]),
                      if (i != cards.length - 1) const SizedBox(width: 12),
                    ],
                  ],
                );
              }
              return Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(child: cards[0]),
                      const SizedBox(width: 12),
                      Expanded(child: cards[1]),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(child: cards[2]),
                      const SizedBox(width: 12),
                      Expanded(child: cards[3]),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // Active Planning Progress
          Row(
            children: <Widget>[
              Text(
                'Planning Checklists',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onNavigateTab(2),
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (store.plans.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'No planning checklists yet. Create one in the Plan tab.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < store.plans.take(2).length; i++) ...<Widget>[
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          final plan = store.plans[i];
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PlanDetailScreen(
                                store: store,
                                planId: plan.id,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      store.plans[i].title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ChecklistProgressBar(
                                completed: store.plans[i].completedCount,
                                total: store.plans[i].totalCount,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (i == 0 && store.plans.length > 1)
                        const Divider(height: 20),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),

          // Open follow-ups
          Row(
            children: <Widget>[
              Text(
                'Community Follow-Ups',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onNavigateTab(3),
                child: const Text('Manage'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (openNeeds.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'All community follow-ups are resolved.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < openNeeds.length; i++) ...<Widget>[
                    ListTile(
                      leading: Icon(
                        openNeeds[i].status == NeedStatus.inProgress
                            ? Icons.timelapse_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: openNeeds[i].status == NeedStatus.inProgress
                            ? const Color(0xFF0369A1)
                            : const Color(0xFFD97706),
                      ),
                      title: Text(openNeeds[i].title),
                      subtitle: Text(
                        [
                          openNeeds[i].status.label,
                          if (openNeeds[i].owner.isNotEmpty) openNeeds[i].owner,
                        ].join(' · '),
                      ),
                      trailing: IconButton(
                        tooltip: 'Advance status',
                        icon: const Icon(Icons.check_circle_outline),
                        onPressed: () => store.cycleNeedStatus(openNeeds[i].id),
                      ),
                    ),
                    if (i != openNeeds.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 20),

          // Quick teams list
          Row(
            children: <Widget>[
              Text(
                'Neighbourhood Teams',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onNavigateTab(1),
                child: const Text('See directory'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (teams.isNotEmpty)
            Card(
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < teams.length; i++) ...<Widget>[
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: scheme.primaryContainer,
                        child: Text(
                          teams[i].name.isNotEmpty
                              ? teams[i].name[0].toUpperCase()
                              : 'T',
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      title: Text(teams[i].name),
                      subtitle: Text('${teams[i].sport} · ${teams[i].schedule}'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TeamDetailScreen(
                              store: store,
                              teamId: teams[i].id,
                            ),
                          ),
                        );
                      },
                    ),
                    if (i != teams.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
