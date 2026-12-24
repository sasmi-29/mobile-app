import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/id_generator.dart';
import '../data/tevora_store.dart';
import '../models/sports_team.dart';
import '../widgets/status_badge.dart';
import 'team_form_screen.dart';

class TeamDetailScreen extends StatelessWidget {
  const TeamDetailScreen({
    super.key,
    required this.store,
    required this.teamId,
  });

  final TevoraStore store;
  final String teamId;

  Future<void> _showMemberDialog(
    BuildContext context,
    SportsTeam team, {
    TeamMember? existing,
  }) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final contactController = TextEditingController(text: existing?.contact ?? '');
    final availabilityController =
        TextEditingController(text: existing?.availability ?? '');
    var role = existing?.role ?? AppConstants.memberRoles.first;
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(existing == null ? 'Add Member' : 'Edit Member'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextFormField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Name *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter a name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: AppConstants.memberRoles.contains(role)
                        ? role
                        : AppConstants.memberRoles.first,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: AppConstants.memberRoles
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => role = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: contactController,
                    decoration: const InputDecoration(
                      labelText: 'Contact (optional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: availabilityController,
                    decoration: const InputDecoration(
                      labelText: 'Availability',
                      hintText: 'e.g., Weekends, Tue evenings',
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
      ),
    );

    if (saved == true) {
      await store.upsertMember(
        team.id,
        TeamMember(
          id: existing?.id ?? IdGenerator.next('mem'),
          name: nameController.text.trim(),
          role: role,
          contact: contactController.text.trim(),
          availability: availabilityController.text.trim(),
        ),
      );
    }
    nameController.dispose();
    contactController.dispose();
    availabilityController.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, SportsTeam team) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete team?'),
        content: Text('Remove "${team.name}" from your local directory?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await store.deleteTeam(team.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final team = store.teamById(teamId);
        if (team == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Team Details')),
            body: const Center(child: Text('Team not found.')),
          );
        }
        final scheme = Theme.of(context).colorScheme;
        final linkedNeeds =
            store.needs.where((n) => n.linkedTeamId == team.id).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(team.name),
            actions: <Widget>[
              IconButton(
                tooltip: 'Edit team',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TeamFormScreen(
                        store: store,
                        existingTeam: team,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Delete team',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, team),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showMemberDialog(context, team),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add Member'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pagePadding,
              AppTheme.pagePadding,
              AppTheme.pagePadding,
              96,
            ),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          StatusBadge(label: team.sport, color: scheme.primary),
                          StatusBadge(
                            label: team.status.label,
                            color: team.status == TeamStatus.active
                                ? const Color(0xFF15803D)
                                : team.status == TeamStatus.forming
                                    ? const Color(0xFFD97706)
                                    : scheme.error,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _InfoRow(
                        icon: Icons.location_city_outlined,
                        label: 'Area',
                        value: team.area,
                      ),
                      _InfoRow(
                        icon: Icons.place_outlined,
                        label: 'Venue',
                        value: team.venue,
                      ),
                      _InfoRow(
                        icon: Icons.schedule_outlined,
                        label: 'Schedule',
                        value: team.schedule,
                      ),
                      _InfoRow(
                        icon: Icons.person_outline,
                        label: 'Coordinator',
                        value: team.organizerName,
                        trailing: team.organizerContact.isNotEmpty
                            ? IconButton(
                                tooltip: 'Copy organizer contact',
                                icon: const Icon(Icons.copy_rounded, size: 18),
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: team.organizerContact),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Copied ${team.organizerContact}',
                                      ),
                                    ),
                                  );
                                },
                              )
                            : null,
                      ),
                      if (team.organizerContact.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 32, bottom: 8),
                          child: Text(
                            team.organizerContact,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      if (team.notes.isNotEmpty) ...<Widget>[
                        const Divider(height: 20),
                        Text(
                          'Notes',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(team.notes),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Member Roster (${team.members.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              if (team.members.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No residents added yet. Tap "Add Member" to record players, captains, or volunteers.',
                    ),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < team.members.length; i++) ...<Widget>[
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.primaryContainer,
                            child: Text(
                              team.members[i].name.isNotEmpty
                                  ? team.members[i].name[0].toUpperCase()
                                  : 'M',
                              style: TextStyle(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          title: Text(team.members[i].name),
                          subtitle: Text(
                            [
                              team.members[i].role,
                              if (team.members[i].availability.isNotEmpty)
                                team.members[i].availability,
                              if (team.members[i].contact.isNotEmpty)
                                team.members[i].contact,
                            ].join(' · '),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              final member = team.members[i];
                              if (value == 'copy' && member.contact.isNotEmpty) {
                                Clipboard.setData(
                                  ClipboardData(text: member.contact),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Copied ${member.contact}'),
                                  ),
                                );
                              } else if (value == 'edit') {
                                _showMemberDialog(
                                  context,
                                  team,
                                  existing: member,
                                );
                              } else if (value == 'delete') {
                                store.deleteMember(team.id, member.id);
                              }
                            },
                            itemBuilder: (context) => <PopupMenuEntry<String>>[
                              if (team.members[i].contact.isNotEmpty)
                                const PopupMenuItem(
                                  value: 'copy',
                                  child: Text('Copy contact'),
                                ),
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Remove'),
                              ),
                            ],
                          ),
                        ),
                        if (i != team.members.length - 1)
                          const Divider(height: 1),
                      ],
                    ],
                  ),
                ),

              if (linkedNeeds.isNotEmpty) ...<Widget>[
                const SizedBox(height: 20),
                Text(
                  'Linked Community Needs (${linkedNeeds.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < linkedNeeds.length; i++) ...<Widget>[
                        ListTile(
                          leading: const Icon(Icons.assignment_outlined),
                          title: Text(linkedNeeds[i].title),
                          subtitle: Text(
                            '${linkedNeeds[i].status.label} · ${linkedNeeds[i].priority.label} priority',
                          ),
                          trailing: IconButton(
                            tooltip: 'Advance status',
                            icon: const Icon(Icons.autorenew_rounded),
                            onPressed: () =>
                                store.cycleNeedStatus(linkedNeeds[i].id),
                          ),
                        ),
                        if (i != linkedNeeds.length - 1)
                          const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodyMedium,
                children: <TextSpan>[
                  TextSpan(
                    text: '$label: ',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  TextSpan(
                    text: value,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
