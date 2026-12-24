import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/id_generator.dart';
import '../data/tevora_store.dart';
import '../models/plan_checklist.dart';
import '../widgets/checklist_progress_bar.dart';
import '../widgets/empty_state.dart';

class PlanDetailScreen extends StatelessWidget {
  const PlanDetailScreen({
    super.key,
    required this.store,
    required this.planId,
  });

  final TevoraStore store;
  final String planId;

  Future<void> _showStepDialog(
    BuildContext context,
    PlanChecklist plan, {
    PlanStep? existing,
  }) async {
    final titleController = TextEditingController(text: existing?.title ?? '');
    final detailsController =
        TextEditingController(text: existing?.details ?? '');
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add Step' : 'Edit Step'),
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
                    labelText: 'Step Title *',
                    hintText: 'e.g., Book court slot for Sunday',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter a step title'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: detailsController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes / Tips (optional)',
                  ),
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
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await store.upsertStep(
        plan.id,
        PlanStep(
          id: existing?.id ?? IdGenerator.next('step'),
          title: titleController.text.trim(),
          details: detailsController.text.trim(),
          isDone: existing?.isDone ?? false,
          order: existing?.order ?? plan.steps.length,
        ),
      );
    }
    titleController.dispose();
    detailsController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final plan = store.planById(planId);
        if (plan == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Checklist')),
            body: const Center(child: Text('Checklist not found.')),
          );
        }
        final scheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(plan.title),
            actions: <Widget>[
              IconButton(
                tooltip: 'Duplicate as reusable copy',
                icon: const Icon(Icons.copy_all_outlined),
                onPressed: () async {
                  final copy = await store.duplicatePlan(plan.id);
                  if (copy != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Created "${copy.title}"')),
                    );
                  }
                },
              ),
              IconButton(
                tooltip: 'Reset all steps',
                icon: const Icon(Icons.restart_alt_rounded),
                onPressed: () => store.resetPlanSteps(plan.id),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showStepDialog(context, plan),
            icon: const Icon(Icons.add),
            label: const Text('Add Step'),
          ),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pagePadding,
                  10,
                  AppTheme.pagePadding,
                  10,
                ),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ChecklistProgressBar(
                          completed: plan.completedCount,
                          total: plan.totalCount,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap to check off steps or drag handles to reorder.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: plan.steps.isEmpty
                    ? EmptyState(
                        icon: Icons.format_list_bulleted_add,
                        title: 'No steps yet',
                        message: 'Add interactive steps to build your reusable plan.',
                        actionLabel: 'Add First Step',
                        onAction: () => _showStepDialog(context, plan),
                      )
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          AppTheme.pagePadding,
                          4,
                          AppTheme.pagePadding,
                          96,
                        ),
                        itemCount: plan.steps.length,
                        onReorderItem: (oldIndex, newIndex) =>
                            store.reorderSteps(plan.id, oldIndex, newIndex),
                        itemBuilder: (context, index) {
                          final step = plan.steps[index];
                          return Padding(
                            key: ValueKey<String>(step.id),
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                leading: Checkbox(
                                  value: step.isDone,
                                  onChanged: (_) =>
                                      store.toggleStep(plan.id, step.id),
                                ),
                                title: Text(
                                  step.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    decoration: step.isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                subtitle: step.details.isNotEmpty
                                    ? Text(step.details)
                                    : null,
                                onTap: () => store.toggleStep(plan.id, step.id),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _showStepDialog(
                                            context,
                                            plan,
                                            existing: step,
                                          );
                                        } else if (value == 'delete') {
                                          store.deleteStep(plan.id, step.id);
                                        }
                                      },
                                      itemBuilder: (context) =>
                                          const <PopupMenuEntry<String>>[
                                        PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Edit'),
                                        ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Delete'),
                                        ),
                                      ],
                                    ),
                                    ReorderableDragStartListener(
                                      index: index,
                                      child: const Padding(
                                        padding: EdgeInsets.only(right: 6),
                                        child: Icon(Icons.drag_handle_rounded),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
