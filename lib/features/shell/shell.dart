import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/room.dart';
import '../../core/widgets/sky.dart';
import '../onboarding/onboarding.dart';
import '../settings/look_button.dart';
import '../../l10n/l10n.dart';

/// Screens with nothing but the sky and one thing to do.
const _deep = ['/welcome', '/count', '/said', '/free'];

const tabPaths = ['/today', '/prayers', '/dua', '/calendar', '/you'];

/// Zikr is the other half of the Dua tab.
String _tabOf(String path) => path == '/zikr' ? '/dua' : path;

/// The tab a deeper screen belongs to, for the rail of a tablet.
String _railTabOf(String path) => switch (path.split('/')[1]) {
  'today' || 'fasting' => '/today',
  'prayers' ||
  'prayer' ||
  'guides' ||
  'how' ||
  'words' ||
  'voluntary' ||
  'adjust' => '/prayers',
  'dua' || 'duas' || 'zikr' => '/dua',
  'calendar' || 'day' || 'all' || 'amol' || 'share' || 'schools' => '/calendar',
  _ => '/you',
};

/// Nothing beside the one thing to do: the first steps, counting and the moon.
bool _alone(String path) =>
    onboardingPaths.contains(path) ||
    path == '/moon' ||
    _deep.any(path.startsWith);

/// The still parts of the app: sky, first-open header and tab bar. Screens pass
/// between them.
class Shell extends StatelessWidget {
  const Shell({
    super.key,
    required this.path,
    required this.onboarded,
    required this.child,
  });

  final String path;
  final bool onboarded;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final step = onboardingPaths.indexOf(path);
    // The keyboard needs the room more than the tabs do.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final tablet = Room.of(context).isTablet;
    final tabs = tabPaths.contains(_tabOf(path)) && !typing && !tablet;
    final rail = tablet && !_alone(path);
    final notch = MediaQuery.paddingOf(context).left;
    final still = MediaQuery.disableAnimationsOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (c.isDay ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
          .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarContrastEnforced: false,
            systemNavigationBarIconBrightness: c.isDay
                ? Brightness.dark
                : Brightness.light,
          ),
      child: Scaffold(
        backgroundColor: c.bg,
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            Positioned.fill(child: Sky(deep: _deep.any(path.startsWith))),
            TweenAnimationBuilder<double>(
              tween: Tween(end: rail ? 1 : 0),
              duration: Duration(milliseconds: still ? 0 : 400),
              curve: const Cubic(.2, .8, .2, 1),
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: rail,
                child: child,
              ),
              builder: (context, open, child) => Positioned.fill(
                left: (railWidth + notch) * open,
                child: child!,
              ),
            ),
            if (tablet)
              AnimatedPositioned(
                duration: Duration(milliseconds: still ? 0 : 400),
                curve: const Cubic(.2, .8, .2, 1),
                left: rail ? 0 : -railWidth - notch,
                top: 0,
                bottom: 0,
                width: railWidth + notch,
                child: ExcludeSemantics(
                  excluding: !rail,
                  child: _Rail(path: path),
                ),
              ),
            if (step > 0)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: OnboardingHeader(step: step, arc: !onboarded),
              ),
            if (!tablet)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedSlide(
                  // At once under a keyboard, or the tabs would ride up on it.
                  duration: Duration(milliseconds: typing ? 0 : 400),
                  curve: const Cubic(.2, .8, .2, 1),
                  // Far down while typing: iOS keyboards let through what is behind.
                  offset: Offset(
                    0,
                    tabs
                        ? 0
                        : typing
                        ? 6
                        : 1.1,
                  ),
                  child: ExcludeSemantics(
                    excluding: !tabs,
                    child: _TabBar(path: path),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

List<(String, String)> _tabs(BuildContext context) => [
  (context.l10n.tabToday, LaylIcons.today),
  (context.l10n.tabPrayer, LaylIcons.prayer),
  (context.l10n.tabDua, LaylIcons.zikr),
  (context.l10n.tabCalendar, LaylIcons.calendar),
  (context.l10n.tabYou, LaylIcons.you),
];

class _TabBar extends StatelessWidget {
  const _TabBar({required this.path});
  final String path;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        10,
        8,
        10,
        math.max(17, MediaQuery.paddingOf(context).bottom),
      ),
      decoration: BoxDecoration(
        color: c.nav,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          for (final (i, (name, icon)) in _tabs(context).indexed)
            Expanded(
              child: _Tab(
                to: tabPaths[i],
                name: name,
                icon: icon,
                on: tabPaths[i] == _tabOf(path),
              ),
            ),
        ],
      ),
    );
  }
}

/// The tabs of a tablet, with the reminders and the look at the foot.
class _Rail extends StatelessWidget {
  const _Rail({required this.path});
  final String path;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), safe = MediaQuery.paddingOf(context);
    return Container(
      key: const Key('rail'),
      padding: EdgeInsets.fromLTRB(
        safe.left,
        math.max(36, safe.top + 8),
        0,
        math.max(20, safe.bottom + 8),
      ),
      decoration: BoxDecoration(
        color: c.nav,
        border: Border(right: BorderSide(color: c.line)),
      ),
      child: Column(
        children: [
          Expanded(
            child: Column(
              children: [
                // The tabs give way first in a low window.
                for (final (i, (name, icon)) in _tabs(context).indexed)
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 82),
                      child: Center(
                        child: _Tab(
                          to: tabPaths[i],
                          name: name,
                          icon: icon,
                          // Nothing is lit while the rail slides away.
                          on: !_alone(path) && tabPaths[i] == _railTabOf(path),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          RoundButton(
            key: const Key('rail-bell'),
            icon: LaylIcons.bell,
            inCard: true,
            label: context.l10n.reminders,
            onTap: path == '/centre' ? null : () => context.push('/centre'),
          ),
          const SizedBox(height: 10),
          const LookButton(inRail: true),
        ],
      ),
    );
  }
}

/// One tab, in the bar or in the rail.
class _Tab extends StatelessWidget {
  const _Tab({
    required this.to,
    required this.name,
    required this.icon,
    required this.on,
  });

  final String to, name, icon;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), color = on ? c.gold : c.muted;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        key: Key('tab-$to'),
        behavior: HitTestBehavior.opaque,
        onTap: () => context.go(to),
        child: SizedBox(
          height: 54,
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 46,
                  height: 32,
                  child: AnimatedSwitcher(
                    duration: Duration(
                      milliseconds: MediaQuery.disableAnimationsOf(context)
                          ? 0
                          : 250,
                    ),
                    child: ArchBox(
                      key: ValueKey(on),
                      shoulder: 16,
                      radius: 6,
                      inner: 0,
                      lift: false,
                      colors: on
                          ? [c.cardOn, c.cardOn]
                          : const [Colors.transparent, Colors.transparent],
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: LineIcon(icon, size: 23, color: color),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  name,
                  style: T.body(
                    12,
                    color: color,
                    weight: on ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
