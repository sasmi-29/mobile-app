class AppConstants {
  AppConstants._();

  static const String appName = 'Tevora';
  static const String appTagline = 'Neighbourhood sports coordination & planner';

  static const int schemaVersion = 1;

  static const String teamsStorageKey = 'tevora_v1_teams';
  static const String plansStorageKey = 'tevora_v1_plans';
  static const String needsStorageKey = 'tevora_v1_needs';
  static const String resourcesStorageKey = 'tevora_v1_resources';
  static const String settingsStorageKey = 'tevora_v1_settings';

  static const List<String> sports = <String>[
    'Football',
    'Cricket',
    'Badminton',
    'Basketball',
    'Volleyball',
    'Running',
    'Table Tennis',
    'Other',
  ];

  static const List<String> memberRoles = <String>[
    'Captain',
    'Coordinator',
    'Player',
    'Coach',
    'First-Aid',
    'Volunteer',
  ];

  static const List<String> planCategories = <String>[
    'Team Setup',
    'Match Day',
    'Safety',
    'Equipment',
    'Event',
  ];
}
