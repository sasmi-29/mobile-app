import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/id_generator.dart';
import '../data/tevora_store.dart';
import '../models/sports_team.dart';

class TeamFormScreen extends StatefulWidget {
  const TeamFormScreen({
    super.key,
    required this.store,
    this.existingTeam,
  });

  final TevoraStore store;
  final SportsTeam? existingTeam;

  @override
  State<TeamFormScreen> createState() => _TeamFormScreenState();
}

class _TeamFormScreenState extends State<TeamFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _areaController;
  late final TextEditingController _venueController;
  late final TextEditingController _scheduleController;
  late final TextEditingController _organizerNameController;
  late final TextEditingController _organizerContactController;
  late final TextEditingController _notesController;

  late String _sport;
  late TeamStatus _status;

  bool get _isEditing => widget.existingTeam != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTeam;
    _nameController = TextEditingController(text: t?.name ?? '');
    _areaController = TextEditingController(text: t?.area ?? '');
    _venueController = TextEditingController(text: t?.venue ?? '');
    _scheduleController = TextEditingController(text: t?.schedule ?? '');
    _organizerNameController = TextEditingController(text: t?.organizerName ?? '');
    _organizerContactController =
        TextEditingController(text: t?.organizerContact ?? '');
    _notesController = TextEditingController(text: t?.notes ?? '');
    _sport = t?.sport ?? AppConstants.sports.first;
    _status = t?.status ?? TeamStatus.active;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _venueController.dispose();
    _scheduleController.dispose();
    _organizerNameController.dispose();
    _organizerContactController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final existing = widget.existingTeam;

    final team = SportsTeam(
      id: existing?.id ?? IdGenerator.next('team'),
      name: _nameController.text.trim(),
      sport: _sport,
      area: _areaController.text.trim(),
      venue: _venueController.text.trim(),
      schedule: _scheduleController.text.trim(),
      organizerName: _organizerNameController.text.trim(),
      organizerContact: _organizerContactController.text.trim(),
      status: _status,
      notes: _notesController.text.trim(),
      members: existing?.members ?? const <TeamMember>[],
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await widget.store.upsertTeam(team);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Team' : 'Add Sports Team'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          children: <Widget>[
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Team Name *',
                hintText: 'e.g., Green Park Strikers',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a team name' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: AppConstants.sports.contains(_sport)
                  ? _sport
                  : AppConstants.sports.last,
              decoration: const InputDecoration(labelText: 'Sport'),
              items: AppConstants.sports
                  .map(
                    (sport) => DropdownMenuItem<String>(
                      value: sport,
                      child: Text(sport),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _sport = value);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<TeamStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: TeamStatus.values
                  .map(
                    (s) => DropdownMenuItem<TeamStatus>(
                      value: s,
                      child: Text(s.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _areaController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Neighbourhood / Area *',
                hintText: 'e.g., Sector 4 · Lakeview',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter the neighbourhood or area'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _venueController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Ground / Court Venue *',
                hintText: 'e.g., Community Hall Court 2',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter the ground or court'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _scheduleController,
              decoration: const InputDecoration(
                labelText: 'Schedule *',
                hintText: 'e.g., Sat & Sun, 6:30 AM',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter a regular schedule'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _organizerNameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Coordinator / Organizer Name *',
                hintText: 'e.g., Arjun Nair',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter the organizer name'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _organizerContactController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Contact Phone / Handle',
                hintText: 'Optional — stored locally on device',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes & Equipment Reminders',
                hintText: 'Age range, bring-your-own gear, parking, etc.',
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_isEditing ? 'Save Changes' : 'Create Team'),
            ),
          ],
        ),
      ),
    );
  }
}
