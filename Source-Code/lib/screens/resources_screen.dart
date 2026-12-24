import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/tevora_store.dart';
import '../models/community_need.dart';
import '../widgets/empty_state.dart';
import '../widgets/need_tile.dart';
import '../widgets/resource_card.dart';
import 'need_form_sheet.dart';
import 'resource_form_sheet.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key, required this.store});

  final TevoraStore store;

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  int _segment = 0; // 0 = Needs & Follow-ups, 1 = Organized Resources
  final TextEditingController _searchController = TextEditingController();
  NeedStatus? _statusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();

    final filteredNeeds = widget.store.needs.where((n) {
      if (_statusFilter != null && n.status != _statusFilter) return false;
      if (query.isEmpty) return true;
      return n.title.toLowerCase().contains(query) ||
          n.description.toLowerCase().contains(query) ||
          n.owner.toLowerCase().contains(query);
    }).toList();

    final filteredResources = widget.store.resources.where((r) {
      if (query.isEmpty) return true;
      return r.title.toLowerCase().contains(query) ||
          r.summary.toLowerCase().contains(query) ||
          r.contactOrLocation.toLowerCase().contains(query) ||
          r.tags.any((t) => t.toLowerCase().contains(query));
    }).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Needs & Resources',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_resources',
        onPressed: () {
          if (_segment == 0) {
            showNeedFormSheet(context, widget.store);
          } else {
            showResourceFormSheet(context, widget.store);
          }
        },
        icon: const Icon(Icons.add),
        label: Text(_segment == 0 ? 'Add Need' : 'Add Resource'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pagePadding,
              6,
              AppTheme.pagePadding,
              10,
            ),
            child: SegmentedButton<int>(
              segments: <ButtonSegment<int>>[
                ButtonSegment<int>(
                  value: 0,
                  icon: const Icon(Icons.assignment_outlined),
                  label: Text('Needs (${widget.store.openNeedsCount})'),
                ),
                ButtonSegment<int>(
                  value: 1,
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text('Resources (${widget.store.resources.length})'),
                ),
              ],
              selected: <int>{_segment},
              onSelectionChanged: (selection) {
                setState(() => _segment = selection.first);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.pagePadding),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: _segment == 0
                    ? 'Search community follow-ups'
                    : 'Search venues, contacts, rules, or #tags',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          if (_segment == 0) ...<Widget>[
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppTheme.pagePadding),
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  FilterChip(
                    label: const Text('All'),
                    selected: _statusFilter == null,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                  const SizedBox(width: 8),
                  for (final status in NeedStatus.values) ...<Widget>[
                    FilterChip(
                      label: Text(status.label),
                      selected: _statusFilter == status,
                      onSelected: (_) => setState(() => _statusFilter = status),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Expanded(
            child: _segment == 0
                ? filteredNeeds.isEmpty
                    ? EmptyState(
                        icon: Icons.assignment_turned_in_outlined,
                        title: 'No follow-ups here',
                        message:
                            'Log repairs, equipment requests, or resident coordination tasks.',
                        actionLabel: 'Add Need',
                        onAction: () =>
                            showNeedFormSheet(context, widget.store),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppTheme.pagePadding,
                          4,
                          AppTheme.pagePadding,
                          96,
                        ),
                        itemCount: filteredNeeds.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final need = filteredNeeds[index];
                          final teamName =
                              widget.store.teamById(need.linkedTeamId)?.name;
                          return NeedTile(
                            need: need,
                            teamName: teamName,
                            onCycleStatus: () =>
                                widget.store.cycleNeedStatus(need.id),
                            onEdit: () => showNeedFormSheet(
                              context,
                              widget.store,
                              existing: need,
                            ),
                            onDelete: () => widget.store.deleteNeed(need.id),
                          );
                        },
                      )
                : filteredResources.isEmpty
                    ? EmptyState(
                        icon: Icons.menu_book_outlined,
                        title: 'No resources found',
                        message:
                            'Save ground booking numbers, emergency info, kit lists, and park rules.',
                        actionLabel: 'Add Resource',
                        onAction: () =>
                            showResourceFormSheet(context, widget.store),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppTheme.pagePadding,
                          4,
                          AppTheme.pagePadding,
                          96,
                        ),
                        itemCount: filteredResources.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final res = filteredResources[index];
                          return ResourceCard(
                            resource: res,
                            onTogglePin: () =>
                                widget.store.toggleResourcePin(res.id),
                            onEdit: () => showResourceFormSheet(
                              context,
                              widget.store,
                              existing: res,
                            ),
                            onDelete: () => widget.store.deleteResource(res.id),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
