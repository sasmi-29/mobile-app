import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/id_generator.dart';
import '../data/tevora_store.dart';
import '../models/plan_checklist.dart';
import '../widgets/checklist_progress_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';
import 'plan_detail_screen.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.store});

  final TevoraStore store;

  Future<void> _createPlanDialog(BuildContext context) async {
    final titleController = TextEditingController();
    var category = AppConstants.planCategories.first;
    String? linkedTeamId;
    var isTemplate = false;
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('New Planning Checklist'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextFormField(
                    controller: titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Checklist Title *',
                      hintText: 'e.g., Monsoon Tournament Prep',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter a title'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: AppConstants.planCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => category = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: linkedTeamId,
                    decoration: const InputDecoration(
                      labelText: 'Linked Team (optional)',
                    ),
                    items: <DropdownMenuItem<String?>>[
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('None'),
                      ),
                      ...store.teams.map(
                        (t) => DropdownMenuItem<String?>(
                          value: t.id,
                          child: Text(t.name),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => linkedTeamId = v),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mark as reusable template'),
                    value: isTemplate,
                    onChanged: (v) => setState(() => isTemplate = v),
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(context).pop(true);
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final newPlan = PlanChecklist(
        id: IdGenerator.next('plan'),
        title: titleController.text.trim(),
        category: category,
        linkedTeamId: linkedTeamId,
        isTemplate: isTemplate,
        updatedAt: DateTime.now(),
        steps: const <PlanStep>[],
      );
      await store.upsertPlan(newPlan);
      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PlanDetailScreen(store: store, planId: newPlan.id),
          ),
        );
      }
    }
    titleController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final plans = store.plans;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Plan & Checklists',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_plan',
        onPressed: () => _createPlanDialog(context),
        icon: const Icon(Icons.add_task),
        label: const Text('New Plan'),
      ),
      body: plans.isEmpty
          ? EmptyState(
              icon: Icons.checklist_rounded,
              title: 'No checklists yet',
              message:
                  'Build interactive step-by-step plans for launching teams, match days, or equipment drives.',
              actionLabel: 'Create Plan',
              onAction: () => _createPlanDialog(context),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pagePadding,
                AppTheme.pagePadding,
                AppTheme.pagePadding,
                96,
              ),
              itemCount: plans.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final plan = plans[index];
                final teamName = store.teamById(plan.linkedTeamId)?.name;
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              PlanDetailScreen(store: store, planId: plan.id),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      plan.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: <Widget>[
                                        StatusBadge(
                                          label: plan.category,
                                          color: scheme.primary,
                                        ),
                                        if (plan.isTemplate)
                                          const StatusBadge(
                                            label: 'Reusable template',
                                            color: Color(0xFFD97706),
                                            icon: Icons.copy_all_outlined,
                                          ),
                                        if (teamName != null)
                                          StatusBadge(
                                            label: teamName,
                                            color: const Color(0xFF0369A1),
                                            icon: Icons.groups_outlined,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'duplicate') {
                                    await store.duplicatePlan(plan.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Duplicated checklist as a fresh copy',
                                          ),
                                        ),
                                      );
                                    }
                                  } else if (value == 'reset') {
                                    await store.resetPlanSteps(plan.id);
                                  } else if (value == 'delete') {
                                    await store.deletePlan(plan.id);
                                  }
                                },
                                itemBuilder: (context) =>
                                    const <PopupMenuEntry<String>>[
                                  PopupMenuItem(
                                    value: 'duplicate',
                                    child: Text('Duplicate template'),
                                  ),
                                  PopupMenuItem(
                                    value: 'reset',
                                    child: Text('Reset checkmarks'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ChecklistProgressBar(
                            completed: plan.completedCount,
                            total: plan.totalCount,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
