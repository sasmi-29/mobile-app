import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme/app_theme.dart';
import '../data/tevora_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/team_card.dart';
import 'team_detail_screen.dart';
import 'team_form_screen.dart';

class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key, required this.store});

  final TevoraStore store;

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedSport = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.store.teams.where((team) {
      final matchesSport =
          _selectedSport == 'All' || team.sport == _selectedSport;
      if (!matchesSport) return false;
      if (query.isEmpty) return true;
      return team.name.toLowerCase().contains(query) ||
          team.area.toLowerCase().contains(query) ||
          team.venue.toLowerCase().contains(query) ||
          team.sport.toLowerCase().contains(query) ||
          team.organizerName.toLowerCase().contains(query);
    }).toList();

    final filterSports = <String>['All', ...AppConstants.sports];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Teams',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_teams',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TeamFormScreen(store: widget.store),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Team'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pagePadding,
              4,
              AppTheme.pagePadding,
              8,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search teams, areas, grounds, or organizers',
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
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.pagePadding),
              scrollDirection: Axis.horizontal,
              itemCount: filterSports.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final sport = filterSports[index];
                final selected = _selectedSport == sport;
                return FilterChip(
                  label: Text(sport),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedSport = sport),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.groups_outlined,
                    title: 'No matching teams',
                    message: widget.store.teams.isEmpty
                        ? 'Add your first neighbourhood sports team to start coordinating schedules and contacts.'
                        : 'Try clearing your search or choosing a different sport filter.',
                    actionLabel: 'Add Team',
                    onAction: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TeamFormScreen(store: widget.store),
                        ),
                      );
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pagePadding,
                      4,
                      AppTheme.pagePadding,
                      96,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final team = filtered[index];
                      return TeamCard(
                        team: team,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => TeamDetailScreen(
                                store: widget.store,
                                teamId: team.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
