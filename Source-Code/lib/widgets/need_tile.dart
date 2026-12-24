import 'package:flutter/material.dart';

import '../core/utils/date_format.dart';
import '../models/community_need.dart';
import 'status_badge.dart';

class NeedTile extends StatelessWidget {
  const NeedTile({
    super.key,
    required this.need,
    this.teamName,
    required this.onCycleStatus,
    required this.onEdit,
    required this.onDelete,
  });

  final CommunityNeed need;
  final String? teamName;
  final VoidCallback onCycleStatus;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  Color _statusColor() {
    return switch (need.status) {
      NeedStatus.open => const Color(0xFFB45309),
      NeedStatus.inProgress => const Color(0xFF0369A1),
      NeedStatus.resolved => const Color(0xFF15803D),
    };
  }

  Color _priorityColor(BuildContext context) {
    return switch (need.priority) {
      NeedPriority.high => Theme.of(context).colorScheme.error,
      NeedPriority.medium => const Color(0xFFD97706),
      NeedPriority.low => const Color(0xFF475569),
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final resolved = need.status == NeedStatus.resolved;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                InkWell(
                  onTap: onCycleStatus,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10, top: 2),
                    child: Icon(
                      resolved
                          ? Icons.check_circle_rounded
                          : need.status == NeedStatus.inProgress
                              ? Icons.timelapse_rounded
                              : Icons.radio_button_unchecked_rounded,
                      color: _statusColor(),
                      size: 24,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        need.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              decoration:
                                  resolved ? TextDecoration.lineThrough : null,
                            ),
                      ),
                      if (need.description.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          need.description,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'status') onCycleStatus();
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const <PopupMenuEntry<String>>[
                    PopupMenuItem(value: 'status', child: Text('Advance status')),
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                StatusBadge(label: need.status.label, color: _statusColor()),
                StatusBadge(
                  label: '${need.priority.label} priority',
                  color: _priorityColor(context),
                ),
                if (teamName != null && teamName!.isNotEmpty)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    avatar: const Icon(Icons.groups_outlined, size: 14),
                    label: Text(teamName!, style: const TextStyle(fontSize: 11)),
                  ),
                if (need.owner.isNotEmpty)
                  Text(
                    'Owner: ${need.owner}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                if (need.dueDate != null)
                  Text(
                    'Due ${SimpleDateFormat.dayMonth(need.dueDate!)}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
