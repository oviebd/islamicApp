import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoRouteTransitionMixin;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/amol/all_screen.dart';
import '../features/amol/amol_screen.dart';
import '../features/amol/own_amol_screen.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/calendar/day_screen.dart';
import '../features/dua/dua_page.dart';
import '../features/dua/dua_screen.dart';
import '../features/fasting/fasting_screen.dart';
import '../features/moon/moon_screen.dart';
import '../features/onboarding/onboarding.dart';
import '../features/pause/pause_screen.dart';
import '../features/prayers/adjust_screen.dart';
import '../features/prayers/how_screen.dart';
import '../features/prayers/prayer_page.dart';
import '../features/prayers/prayers_screen.dart';
import '../features/prayers/way_screen.dart';
import '../features/reminders/centre_screen.dart';
import '../features/schools/schools_screen.dart';
import '../features/settings/settings_bloc.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/shell.dart';
import '../features/share/share_screen.dart';
import '../features/today/today_screen.dart';
import '../features/voluntary/voluntary_screen.dart';
import '../features/zikr/counter_screen.dart';
import '../features/zikr/free_screen.dart';
import '../features/zikr/said_screen.dart';
import '../features/you/my_amols_screen.dart';
import '../features/you/report_screen.dart';
import '../features/you/sources_screen.dart';
import '../features/you/you_screen.dart';
import '../features/zikr/sets_screen.dart';

/// A page comes in from the right and can be drawn back from the left edge, as
/// on an iPhone. Tabs change with a short fade. The sky behind them stays still,
/// so the page below has to fade: the one above sees through to it.
Page<void> _page(GoRouterState state, Widget child, {bool tab = false}) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      opaque: false,
      transitionDuration: Duration(milliseconds: tab ? 220 : 480),
      reverseTransitionDuration: Duration(milliseconds: tab ? 220 : 420),
      child: child,
      transitionsBuilder: (context, inn, out, child) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return Offstage(offstage: out.value > 0, child: child);
        }
        final page = AnimatedBuilder(
          animation: out,
          builder: (_, child) => Offstage(
            offstage: out.value == 1,
            child: IgnorePointer(
              ignoring: out.value > 0,
              child: Opacity(
                opacity: 1 - const Interval(0, .7).transform(out.value),
                child: child,
              ),
            ),
          ),
          child: child,
        );
        if (tab) {
          return FadeTransition(
            opacity: inn,
            child: SlideTransition(
              position: Tween(
                begin: Offset.zero,
                end: const Offset(-1 / 3, 0),
              ).animate(CurvedAnimation(parent: out, curve: Curves.easeOut)),
              child: page,
            ),
          );
        }
        return CupertinoRouteTransitionMixin.buildPageTransitions<void>(
          ModalRoute.of(context)! as PageRoute<void>,
          context,
          inn,
          out,
          page,
        );
      },
    );

GoRouter buildRouter(SettingsBloc settings, {String? start}) {
  GoRoute page(String path, Widget child) =>
      GoRoute(path: path, pageBuilder: (_, s) => _page(s, child));
  GoRoute tab(String path, Widget child) =>
      GoRoute(path: path, pageBuilder: (_, s) => _page(s, child, tab: true));
  GoRoute with_(String path, Widget Function(GoRouterState s) child) =>
      GoRoute(path: path, pageBuilder: (_, s) => _page(s, child(s)));
  return GoRouter(
    initialLocation:
        start ?? (settings.state.onboarded ? '/today' : '/welcome'),
    routes: [
      ShellRoute(
        builder: (_, state, child) => Shell(
          path: state.uri.path,
          onboarded: settings.state.onboarded,
          child: child,
        ),
        routes: [
          page('/welcome', const WelcomeScreen()),
          page('/location', const LocationScreen()),
          page('/times-check', const TimesCheckScreen()),
          page('/school', const SchoolScreen()),
          page('/pick', const PickScreen()),
          page('/reminders', const RemindersScreen()),
          tab('/today', const TodayScreen()),
          tab('/prayers', const PrayersScreen()),
          tab('/dua', const DuaScreen()),
          tab('/calendar', const CalendarScreen()),
          tab('/zikr', const SetsScreen()),
          tab('/you', const YouScreen()),
          GoRoute(
            path: '/count/:slot',
            pageBuilder: (_, s) =>
                _page(s, CounterScreen(slot: s.pathParameters['slot']!)),
          ),
          GoRoute(
            path: '/said/:slot',
            pageBuilder: (_, s) =>
                _page(s, SaidScreen(slot: s.pathParameters['slot']!)),
          ),
          page('/free', const FreeScreen()),
          page('/fasting', const FastingScreen()),
          page('/pause', const PauseScreen()),
          page('/moon', const MoonScreen()),
          with_('/all', (s) => AllScreen(swap: s.uri.queryParameters['swap'])),
          // Before /own/:id, which would take "new" for an id.
          with_(
            '/own/new',
            (s) => OwnAmolScreen(swap: s.uri.queryParameters['swap']),
          ),
          with_('/own/:id', (s) => OwnAmolScreen(id: s.pathParameters['id'])),
          page('/my-amols', const MyAmolsScreen()),
          page('/centre', const CentreScreen()),
          page('/settings', const SettingsScreen()),
          page('/sources', const SourcesScreen()),
          with_('/dua/:id', (s) => DuaPage(id: s.pathParameters['id']!)),
          with_(
            '/duas/:id',
            (s) => DuaGroupScreen(id: s.pathParameters['id']!),
          ),
          with_('/prayer/:id', (s) => PrayerPage(id: s.pathParameters['id']!)),
          page('/words', const WordsScreen()),
          page('/guides', const AllGuidesScreen()),
          page('/way', const WayScreen()),
          with_(
            '/guides/:id',
            (s) => GuidesScreen(group: s.pathParameters['id']!),
          ),
          with_('/how/:id', (s) => HowScreen(id: s.pathParameters['id']!)),
          with_('/day/:id', (s) => DayScreen(day: s.pathParameters['id']!)),
          with_('/amol/:id', (s) => AmolScreen(id: s.pathParameters['id']!)),
          with_('/share/:id', (s) => ShareScreen(id: s.pathParameters['id']!)),
          with_(
            '/schools',
            (s) => SchoolsScreen(amol: s.uri.queryParameters['amol']),
          ),
          with_(
            '/report',
            (s) => ReportScreen(
              amol: s.uri.queryParameters['amol'],
              dua: s.uri.queryParameters['dua'],
              prayer: s.uri.queryParameters['prayer'],
            ),
          ),
          GoRoute(
            path: '/voluntary',
            pageBuilder: (_, s) => _page(
              s,
              VoluntaryScreen(
                open: s.uri.queryParameters['open'] ?? 'tahajjud',
              ),
            ),
          ),
          with_(
            '/adjust',
            (s) =>
                AdjustScreen(jamaah: s.uri.queryParameters['tab'] == 'jamaah'),
          ),
        ],
      ),
    ],
  );
}
