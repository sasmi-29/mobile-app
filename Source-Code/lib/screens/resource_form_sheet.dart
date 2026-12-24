import 'package:flutter/material.dart';

import '../core/utils/id_generator.dart';
import '../data/tevora_store.dart';
import '../models/resource_item.dart';

Future<void> showResourceFormSheet(
  BuildContext context,
  TevoraStore store, {
  ResourceItem? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _ResourceFormSheet(store: store, existing: existing),
  );
}

class _ResourceFormSheet extends StatefulWidget {
  const _ResourceFormSheet({required this.store, this.existing});

  final TevoraStore store;
  final ResourceItem? existing;

  @override
  State<_ResourceFormSheet> createState() => _ResourceFormSheetState();
}

class _ResourceFormSheetState extends State<_ResourceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _summaryController;
  late final TextEditingController _contactController;
  late final TextEditingController _tagsController;
  late ResourceCategory _category;
  late bool _isPinned;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    _titleController = TextEditingController(text: r?.title ?? '');
    _summaryController = TextEditingController(text: r?.summary ?? '');
    _contactController = TextEditingController(text: r?.contactOrLocation ?? '');
    _tagsController = TextEditingController(text: r?.tags.join(', ') ?? '');
    _category = r?.category ?? ResourceCategory.venue;
    _isPinned = r?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _contactController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final tags = _tagsController.text
        .split(',')
        .map((t) => t.trim().toLowerCase())
        .where((t) => t.isNotEmpty)
        .toList();

    final item = ResourceItem(
      id: widget.existing?.id ?? IdGenerator.next('res'),
      title: _titleController.text.trim(),
      category: _category,
      summary: _summaryController.text.trim(),
      contactOrLocation: _contactController.text.trim(),
      tags: tags,
      isPinned: _isPinned,
      updatedAt: DateTime.now(),
    );
    await widget.store.upsertResource(item);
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
                widget.existing == null ? 'Add Resource' : 'Edit Resource',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'e.g., Ward 12 Court Booking Office',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter a resource title'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ResourceCategory>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ResourceCategory.values
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _summaryController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Summary / Rules / Hours',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactController,
                decoration: const InputDecoration(
                  labelText: 'Location / Phone / Link',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tagsController,
                decoration: const InputDecoration(
                  labelText: 'Tags (comma-separated)',
                  hintText: 'e.g., booking, court, emergency',
                ),
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Pin to top of reference list'),
                value: _isPinned,
                onChanged: (v) => setState(() => _isPinned = v),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(widget.existing == null ? 'Save Resource' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
