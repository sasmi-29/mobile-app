import 'package:flutter/material.dart';

import '../core/utils/date_format.dart';
import '../core/utils/id_generator.dart';
import '../data/tevora_store.dart';
import '../models/community_need.dart';

Future<void> showNeedFormSheet(
  BuildContext context,
  TevoraStore store, {
  CommunityNeed? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _NeedFormSheet(store: store, existing: existing),
  );
}

class _NeedFormSheet extends StatefulWidget {
  const _NeedFormSheet({required this.store, this.existing});

  final TevoraStore store;
  final CommunityNeed? existing;

  @override
  State<_NeedFormSheet> createState() => _NeedFormSheetState();
}

class _NeedFormSheetState extends State<_NeedFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _ownerController;
  late NeedPriority _priority;
  late NeedStatus _status;
  String? _linkedTeamId;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    final n = widget.existing;
    _titleController = TextEditingController(text: n?.title ?? '');
    _descriptionController = TextEditingController(text: n?.description ?? '');
    _ownerController = TextEditingController(text: n?.owner ?? '');
    _priority = n?.priority ?? NeedPriority.medium;
    _status = n?.status ?? NeedStatus.open;
    _linkedTeamId = n?.linkedTeamId;
    _dueDate = n?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _ownerController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now.add(const Duration(days: 3)),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final need = CommunityNeed(
      id: widget.existing?.id ?? IdGenerator.next('need'),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      linkedTeamId: _linkedTeamId,
      priority: _priority,
      status: _status,
      owner: _ownerController.text.trim(),
      dueDate: _dueDate,
      updatedAt: DateTime.now(),
    );
    await widget.store.upsertNeed(need);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 4, 16, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                widget.existing == null
                    ? 'Add Community Need'
                    : 'Edit Community Need',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'e.g., Repair court net or refill first-aid kit',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter a short title'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Details'),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: DropdownButtonFormField<NeedPriority>(
                      initialValue: _priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: NeedPriority.values
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _priority = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<NeedStatus>(
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: NeedStatus.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: widget.store.teamById(_linkedTeamId)?.id,
                decoration: const InputDecoration(
                  labelText: 'Linked Team (optional)',
                ),
                items: <DropdownMenuItem<String?>>[
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('None'),
                  ),
                  ...widget.store.teams.map(
                    (t) => DropdownMenuItem<String?>(
                      value: t.id,
                      child: Text(t.name),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _linkedTeamId = v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ownerController,
                decoration: const InputDecoration(
                  labelText: 'Follow-up Owner (optional)',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event_outlined),
                label: Text(
                  _dueDate == null
                      ? 'Set target follow-up date (optional)'
                      : 'Target date: ${SimpleDateFormat.shortDate(_dueDate!)}',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(widget.existing == null ? 'Add Follow-Up' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
