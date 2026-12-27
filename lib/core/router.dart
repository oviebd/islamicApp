import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/amol/all_screen.dart';
import '../features/amol/amol_screen.dart';
import '../features/amol/own_amol_screen.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/calendar/day_screen.dart';
import '../features/fasting/fasting_screen.dart';
import '../features/moon/moon_screen.dart';
import '../features/onboarding/onboarding.dart';
import '../features/pause/pause_screen.dart';
import '../features/prayers/adjust_screen.dart';
import '../features/prayers/prayers_screen.dart';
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

/// Content slides 28 px and fades. The sky behind it stays still.
Page<void> _page(GoRouterState state, Widget child, {bool tab = false}) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      opaque: false,
      transitionDuration: Duration(milliseconds: tab ? 340 : 400),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      child: child,
      transitionsBuilder: (context, inn, out, child) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return Offstage(offstage: out.value > 0, child: child);
        }
        const ease = Cubic(.2, .8, .2, 1);
        final enter = CurvedAnimation(
          parent: inn,
          curve: const Interval(.12, 1, curve: ease),
          reverseCurve: const Interval(.5, 1, curve: Curves.easeIn),
        );
        final leave = CurvedAnimation(
          parent: out,
          curve: const Interval(0, .4, curve: Curves.easeIn),
          reverseCurve: const Interval(0, .75, curve: Curves.easeOut),
        );
        return AnimatedBuilder(
          animation: Listenable.merge([inn, out]),
          // The pages see through to the sky, so a covered page has to be taken
          // off the stage here.
          builder: (_, child) => Offstage(
            offstage: out.value == 1,
            child: IgnorePointer(
              ignoring: out.value > 0,
              child: Opacity(
                opacity: (enter.value * (1 - leave.value)).clamp(0, 1),
                child: Transform.translate(
                  offset: tab
                      ? Offset(0, 12 * (1 - enter.value))
                      : Offset(28 * (1 - enter.value) - 28 * leave.value, 0),
                  child: child,
                ),
              ),
            ),
          ),
          child: child,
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
          with_('/day/:id', (s) => DayScreen(day: s.pathParameters['id']!)),
          with_('/amol/:id', (s) => AmolScreen(id: s.pathParameters['id']!)),
          with_('/share/:id', (s) => ShareScreen(id: s.pathParameters['id']!)),
          with_(
            '/schools',
            (s) => SchoolsScreen(amol: s.uri.queryParameters['amol']),
          ),
          with_(
            '/report',
            (s) => ReportScreen(amol: s.uri.queryParameters['amol']),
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
          page('/prayers', const PrayersScreen()),
          page('/adjust', const AdjustScreen()),
        ],
      ),
    ],
  );
}
