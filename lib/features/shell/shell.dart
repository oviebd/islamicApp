import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/sky.dart';
import '../onboarding/onboarding.dart';
import '../../l10n/l10n.dart';

/// Screens with nothing but the sky and one thing to do.
const _deep = ['/welcome', '/count', '/said', '/free'];

const tabPaths = ['/today', '/prayers', '/dua', '/calendar', '/you'];

/// Zikr is the other half of the Dua tab.
String _tabOf(String path) => path == '/zikr' ? '/dua' : path;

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
    final tabs = tabPaths.contains(_tabOf(path)) && !typing;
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
            Positioned.fill(child: child),
            if (step > 0)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: OnboardingHeader(step: step, arc: !onboarded),
              ),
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

class _TabBar extends StatelessWidget {
  const _TabBar({required this.path});
  final String path;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final tabs = [
      (context.l10n.tabToday, LaylIcons.today),
      (context.l10n.tabPrayer, LaylIcons.prayer),
      (context.l10n.tabDua, LaylIcons.zikr),
      (context.l10n.tabCalendar, LaylIcons.calendar),
      (context.l10n.tabYou, LaylIcons.you),
    ];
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
          for (final (i, (name, icon)) in tabs.indexed)
            Expanded(
              child: Builder(
                builder: (context) {
                  final on = tabPaths[i] == _tabOf(path);
                  final color = on ? c.gold : c.muted;
                  return Semantics(
                    button: true,
                    selected: on,
                    child: GestureDetector(
                      key: Key('tab-${tabPaths[i]}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.go(tabPaths[i]),
                      child: SizedBox(
                        height: 54,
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
                                    milliseconds:
                                        MediaQuery.disableAnimationsOf(context)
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
                                        : const [
                                            Colors.transparent,
                                            Colors.transparent,
                                          ],
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 3),
                                      child: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: LineIcon(
                                          icon,
                                          size: 23,
                                          color: color,
                                        ),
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
                                  weight: on
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
