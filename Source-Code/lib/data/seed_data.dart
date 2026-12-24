import '../models/community_need.dart';
import '../models/plan_checklist.dart';
import '../models/resource_item.dart';
import '../models/sports_team.dart';

class SeedData {
  SeedData._();

  static final DateTime _base = DateTime(2026, 12, 24, 9, 0);

  static List<SportsTeam> teams() => <SportsTeam>[
        SportsTeam(
          id: 'team_green_park',
          name: 'Green Park Strikers',
          sport: 'Football',
          area: 'Green Park · Sector 4',
          venue: 'Green Park Community Field',
          schedule: 'Sat & Sun, 6:30 AM',
          organizerName: 'Arjun Nair',
          organizerContact: '+91 98765 41022',
          status: TeamStatus.active,
          notes: 'Bring shin guards and a water bottle. Mixed-age friendly pickup.',
          members: const <TeamMember>[
            TeamMember(
              id: 'mem_1',
              name: 'Arjun Nair',
              role: 'Captain',
              contact: '+91 98765 41022',
              availability: 'Weekends',
            ),
            TeamMember(
              id: 'mem_2',
              name: 'Priya Menon',
              role: 'Coordinator',
              contact: '+91 98450 22319',
              availability: 'Sat mornings',
            ),
            TeamMember(
              id: 'mem_3',
              name: 'Rohan Das',
              role: 'First-Aid',
              contact: '+91 97410 88201',
              availability: 'Weekends',
            ),
            TeamMember(
              id: 'mem_4',
              name: 'Kavya Rao',
              role: 'Player',
              contact: '',
              availability: 'Sun mornings',
            ),
          ],
          createdAt: _base,
          updatedAt: _base,
        ),
        SportsTeam(
          id: 'team_lakeview_shuttle',
          name: 'Lakeview Shuttle Club',
          sport: 'Badminton',
          area: 'Lakeview Layout',
          venue: 'Ward 12 Indoor Court 2',
          schedule: 'Tue & Thu, 7:00 PM',
          organizerName: 'Meera Iyer',
          organizerContact: '+91 99001 55210',
          status: TeamStatus.active,
          notes: 'Feather shuttles shared weekly. Court booking renews every Monday.',
          members: const <TeamMember>[
            TeamMember(
              id: 'mem_5',
              name: 'Meera Iyer',
              role: 'Coordinator',
              contact: '+91 99001 55210',
              availability: 'Weekday evenings',
            ),
            TeamMember(
              id: 'mem_6',
              name: 'Karthik S.',
              role: 'Player',
              contact: '+91 98802 66431',
              availability: 'Tue & Thu',
            ),
          ],
          createdAt: _base,
          updatedAt: _base,
        ),
        SportsTeam(
          id: 'team_maple_eleven',
          name: 'Maple Street Eleven',
          sport: 'Cricket',
          area: 'Maple Street · Block B',
          venue: 'East School Playground',
          schedule: 'Sundays, 7:00 AM',
          organizerName: 'Vikram Patel',
          organizerContact: '+91 98200 77812',
          status: TeamStatus.forming,
          notes: 'Looking for 4 more residents to complete two rotating squads.',
          members: const <TeamMember>[
            TeamMember(
              id: 'mem_7',
              name: 'Vikram Patel',
              role: 'Captain',
              contact: '+91 98200 77812',
              availability: 'Sundays',
            ),
            TeamMember(
              id: 'mem_8',
              name: 'Neha Kulkarni',
              role: 'Volunteer',
              contact: '',
              availability: 'Flexible',
            ),
          ],
          createdAt: _base,
          updatedAt: _base,
        ),
      ];

  static List<PlanChecklist> plans() => <PlanChecklist>[
        PlanChecklist(
          id: 'plan_start_team',
          title: 'Launch a Neighbourhood Team',
          category: 'Team Setup',
          isTemplate: true,
          updatedAt: _base,
          steps: const <PlanStep>[
            PlanStep(
              id: 'step_1',
              title: 'Confirm ground or court availability',
              details: 'Check timing rules, lighting hours, and weekend slots with the ward office.',
              isDone: true,
              order: 0,
            ),
            PlanStep(
              id: 'step_2',
              title: 'List a coordinator and backup contact',
              details: 'Record phone numbers in Teams so residents know who handles updates.',
              isDone: true,
              order: 1,
            ),
            PlanStep(
              id: 'step_3',
              title: 'Gather minimum starter players',
              details: 'Aim for at least 6–8 regulars before locking a recurring weekly schedule.',
              isDone: false,
              order: 2,
            ),
            PlanStep(
              id: 'step_4',
              title: 'Prepare shared kit and first-aid basics',
              details: 'Track bibs, balls/shuttles, cones, bandages, and hydration reminder.',
              isDone: false,
              order: 3,
            ),
            PlanStep(
              id: 'step_5',
              title: 'Share meeting rules and code of play',
              details: 'Post start time, age friendliness, cleanup duty, and rain cancellation plan.',
              isDone: false,
              order: 4,
            ),
          ],
        ),
        PlanChecklist(
          id: 'plan_match_day',
          title: 'Weekend Friendly Match Day',
          category: 'Match Day',
          linkedTeamId: 'team_green_park',
          isTemplate: true,
          updatedAt: _base,
          steps: const <PlanStep>[
            PlanStep(
              id: 'step_6',
              title: 'Confirm headcount 24 hours ahead',
              details: 'Verify goalkeeper/subs and note late arrivals in team notes.',
              isDone: true,
              order: 0,
            ),
            PlanStep(
              id: 'step_7',
              title: 'Check pitch surface and corner flags',
              details: 'Walk the field 15 minutes early to clear litter or puddles.',
              isDone: false,
              order: 1,
            ),
            PlanStep(
              id: 'step_8',
              title: 'Pack water jug and first-aid pouch',
              details: 'Include ice pack, antiseptic wipes, and elastic wrap.',
              isDone: false,
              order: 2,
            ),
            PlanStep(
              id: 'step_9',
              title: 'Log follow-up needs after the game',
              details: 'Capture torn nets, missing cones, or new player requests in Resources.',
              isDone: false,
              order: 3,
            ),
          ],
        ),
      ];

  static List<CommunityNeed> needs() => <CommunityNeed>[
        CommunityNeed(
          id: 'need_1',
          title: 'Replace frayed net on Court 2',
          description: 'Middle seam is sagging after weekday doubles sessions.',
          linkedTeamId: 'team_lakeview_shuttle',
          priority: NeedPriority.high,
          status: NeedStatus.open,
          owner: 'Meera Iyer',
          dueDate: DateTime(2026, 12, 30),
          updatedAt: _base,
        ),
        CommunityNeed(
          id: 'need_2',
          title: 'Refill shared first-aid pouch',
          description: 'Need extra bandages, antiseptic wipes, and cold spray.',
          linkedTeamId: 'team_green_park',
          priority: NeedPriority.medium,
          status: NeedStatus.inProgress,
          owner: 'Rohan Das',
          dueDate: DateTime(2026, 12, 28),
          updatedAt: _base,
        ),
        CommunityNeed(
          id: 'need_3',
          title: 'Collect spare practice cones',
          description: 'Ask Block B households for unused cones or boundary markers.',
          linkedTeamId: 'team_maple_eleven',
          priority: NeedPriority.low,
          status: NeedStatus.resolved,
          owner: 'Vikram Patel',
          updatedAt: _base,
        ),
      ];

  static List<ResourceItem> resources() => <ResourceItem>[
        ResourceItem(
          id: 'res_1',
          title: 'Ward 12 Court Booking Office',
          category: ResourceCategory.venue,
          summary: 'Open Mon–Sat, 9:00 AM – 5:00 PM. Weekly passes issued every Monday.',
          contactOrLocation: 'Community Hall, Gate 1 · +91 80 2345 6780',
          tags: const <String>['booking', 'court', 'badminton', 'hours'],
          isPinned: true,
          updatedAt: _base,
        ),
        ResourceItem(
          id: 'res_2',
          title: 'Neighbourhood First-Aid & Emergency',
          category: ResourceCategory.safety,
          summary: 'Nearest clinic is 600 m from Green Park. Keep emergency number pinned.',
          contactOrLocation: 'Green Care Clinic · Emergency: 108',
          tags: const <String>['emergency', 'clinic', 'safety'],
          isPinned: true,
          updatedAt: _base,
        ),
        ResourceItem(
          id: 'res_3',
          title: 'Shared Equipment Locker List',
          category: ResourceCategory.equipment,
          summary: '2 footballs, 12 training cones, 8 bibs, 1 cricket kit bag, 1 hand pump.',
          contactOrLocation: 'Sector 4 Sports Shed (Key with Arjun Nair)',
          tags: const <String>['gear', 'locker', 'balls', 'cones'],
          isPinned: false,
          updatedAt: _base,
        ),
        ResourceItem(
          id: 'res_4',
          title: 'Fair-Play & Park Etiquette Guide',
          category: ResourceCategory.rules,
          summary: 'Quiet hours after 9:30 PM, clear bottles before leaving, rotate teams every 15 min.',
          contactOrLocation: 'Green Park Residents Association Noticeboard',
          tags: const <String>['rules', 'etiquette', 'schedule'],
          isPinned: false,
          updatedAt: _base,
        ),
      ];
}
