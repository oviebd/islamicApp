import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_clock.dart';
import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/ask_alem.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/star.dart';
import '../../data/amols.dart';
import '../../data/city_repository.dart';
import '../../data/day_view.dart';
import '../../data/location_repository.dart';
import '../../data/prayer_repository.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../prayers/adjust_screen.dart';
import '../prayers/prayers_screen.dart' show prayerIcon;
import '../reminders/reminder_cubit.dart';
import '../settings/hijri_card.dart';
import '../settings/language_picker.dart';
import '../settings/settings_bloc.dart';
import 'place_bloc.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// The six steps, in order.
const onboardingPaths = [
  '/welcome', '/location', '/times-check', '/school', '/pick', '/reminders', //
];

void _next(BuildContext context, String path) {
  // Opened from Settings or Today, a step simply goes back.
  context.read<SettingsBloc>().state.onboarded
      ? context.pop()
      : context.push(path);
}

/// One small arch for each step, lit as far as the person has come. It sits
/// above the pages, so it changes while they move.
class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({super.key, required this.step, required this.arc});

  /// 1 to 5. Welcome has no header.
  final int step;
  final bool arc;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final c = Layl.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, screenTop(context), 20, 0),
      child: Row(
        children: [
          RoundButton(
            icon: LaylIcons.back,
            iconSize: 22,
            label: context.l10n.back,
            onTap: () => context.pop(),
          ),
          if (arc) ...[
            Expanded(
              child: Semantics(
                label: context.l10n.stepOf(digits(step)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      AnimatedOpacity(
                        duration: Duration(milliseconds: still ? 0 : 500),
                        opacity: i <= step ? 1 : .55,
                        child: Container(
                          width: 26,
                          height: 32,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          child: ArchBox(
                            shoulder: 14,
                            radius: 4,
                            inner: 0,
                            lift: false,
                            colors: i <= step
                                ? [c.fill, c.fill]
                                : [c.ring, c.ring],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 44),
          ],
        ],
      ),
    );
  }
}

/// The room [OnboardingHeader] takes, so that the page scrolls below it.
const _headerSpace = SizedBox(height: 50);

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
    value: .5,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context)
        ? _float.stop()
        : _float.repeat(reverse: true);
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), safe = MediaQuery.paddingOf(context);
    final words = <Widget>[
      const SizedBox(height: 24),
      Rise(
        order: 0,
        child: Text(
          context.l10n.welcomeTitle,
          textAlign: TextAlign.center,
          style: T.display(38, color: c.ink, height: 1.12),
        ),
      ),
      const SizedBox(height: 14),
      Rise(
        order: 1,
        child: Text(
          context.l10n.welcomeSub,
          textAlign: TextAlign.center,
          style: T.body(17, color: c.soft, height: 1.45),
        ),
      ),
      const SizedBox(height: 14),
      const Rise(order: 1, child: AskAlem(centred: true)),
      const SizedBox(height: 24),
      Rise(
        order: 2,
        child: GoldButton(
          context.l10n.begin,
          onTap: () => _next(context, '/location'),
        ),
      ),
      const SizedBox(height: 14),
      Rise(
        order: 3,
        child: Text(
          context.l10n.noAccount,
          textAlign: TextAlign.center,
          style: T.body(14, color: c.soft),
        ),
      ),
    ];
    final edge = EdgeInsets.fromLTRB(
      24,
      math.max(54, safe.top + 8),
      24,
      math.max(50, safe.bottom + 18),
    );
    // A phone on its side has no room for the arch, so the words scroll.
    return LayoutBuilder(
      builder: (_, all) => all.maxHeight < 500
          ? SingleChildScrollView(
              padding: edge,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [const LanguagePicker(), ...words],
              ),
            )
          : Padding(
              padding: edge,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LanguagePicker(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (_, box) {
                        final size = math.min(190.0, box.maxHeight * .5);
                        if (size < 80) return const SizedBox();
                        return HeroArch(
                          shoulder: math.min(200, box.maxHeight * .42),
                          star: 40,
                          padding: EdgeInsets.zero,
                          child: CustomPaint(
                            painter: KhatamPainter(
                              c.goldline,
                              radius: size * .68,
                            ),
                            child: SizedBox(
                              height: box.maxHeight,
                              child: Center(
                                child: AnimatedBuilder(
                                  animation: _float,
                                  builder: (_, child) => Transform.translate(
                                    offset: Offset(
                                      0,
                                      5 -
                                          10 *
                                              Curves.easeInOut.transform(
                                                _float.value,
                                              ),
                                    ),
                                    child: child,
                                  ),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: c.glow,
                                          blurRadius: 60,
                                        ),
                                      ],
                                    ),
                                    child: MoonDisc(size: size, pale: c.isDay),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  ...words,
                ],
              ),
            ),
    );
  }
}

/// The star of a choice, filled once it is chosen.
Widget _pickNiche(bool on) =>
    Niche(child: StarMark(value: on ? 1 : 0, size: 22, tick: false));

class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (x) => PlaceBloc(
      x.read<CityRepository>(),
      x.read<LocationRepository>(),
      x.read<AppClock>(),
    ),
    child: BlocConsumer<PlaceBloc, PlaceState>(
      listenWhen: (a, b) => b.here != null && a.here != b.here,
      listener: (x, p) => x.read<SettingsBloc>().add(CityChosen(p.here!)),
      builder: (x, p) => _Location(p),
    ),
  );
}

class _Location extends StatefulWidget {
  const _Location(this.place);
  final PlaceState place;

  @override
  State<_Location> createState() => _LocationState();
}

class _LocationState extends State<_Location> {
  final _text = TextEditingController();

  @override
  void didUpdateWidget(_Location old) {
    super.didUpdateWidget(old);
    if (widget.place.here != old.place.here && widget.place.query.isEmpty) {
      _text.clear();
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
    final repo = context.read<PrayerRepository>();
    final s = context.watch<SettingsBloc>().state;
    final now = context.watch<DayCubit>().state.now;
    final p = widget.place;
    // The chosen city stays in sight when it is not one of the first six.
    final list = [
      if (p.query.trim().isEmpty && !p.found.any((x) => x.id == s.city.id))
        s.city,
      ...p.found,
    ];
    final help = switch (p.finding) {
      Finding.refused => l.locationRefused,
      Finding.refusedForGood => l.locationRefusedForGood,
      Finding.failed => l.locationFailed,
      _ => null,
    };
    return ScreenBody(
      bottom: GoldButton(
        l.continueButton,
        onTap: () => _next(context, '/times-check'),
      ),
      header: _headerSpace,
      children: [
        const SizedBox(height: 16),
        Text(l.whereYouPray, style: T.display(26, color: c.ink)),
        const SizedBox(height: 8),
        Text(l.placeMatters, style: T.body(16, color: c.soft)),
        const SizedBox(height: 16),
        OutlineButton(
          key: const Key('locate'),
          switch (p.finding) {
            Finding.looking => l.findingYou,
            Finding.found => l.youAreNear(p.here!.name.tx),
            _ => l.useLocation,
          },
          icon: LaylIcons.pin,
          onTap: () => context.read<PlaceBloc>().add(const LocationAsked()),
        ),
        if (help != null) ...[
          const SizedBox(height: 10),
          Text(help, style: T.body(15, color: c.soft)),
        ],
        const SizedBox(height: 12),
        Text(l.orFindCity, style: T.body(14, color: c.soft)),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: c.control,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [c.shadow],
          ),
          alignment: Alignment.center,
          child: TextField(
            key: const Key('city-search'),
            controller: _text,
            onChanged: (v) => context.read<PlaceBloc>().add(CitySearched(v)),
            textInputAction: TextInputAction.search,
            autocorrect: false,
            style: T.body(17, color: c.ink),
            cursorColor: c.gold,
            decoration: InputDecoration.collapsed(
              hintText: l.city,
              hintStyle: T.body(17, color: c.muted),
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (final (i, x) in list.indexed)
          Padding(
            key: ValueKey(x.id),
            padding: const EdgeInsets.only(bottom: 6),
            child: Rise(
              order: i,
              child: PickTile(
                key: Key('city-${x.id}'),
                minHeight: 54,
                leading: _pickNiche(s.city.id == x.id),
                title: x.name.tx,
                sub: x.country.tx,
                on: s.city.id == x.id,
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  context.read<SettingsBloc>().add(CityChosen(x));
                },
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(l.nowWord, style: T.body(12, color: c.muted)),
                    Text(
                      hm(repo.inCity(s.copyWith(city: x), now)),
                      style: T.display(18, color: c.ink, height: 1.2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(l.noCity, style: T.body(16, color: c.muted)),
          ),
      ],
    );
  }
}

class TimesCheckScreen extends StatefulWidget {
  const TimesCheckScreen({super.key});

  @override
  State<TimesCheckScreen> createState() => _TimesCheckScreenState();
}

class _TimesCheckScreenState extends State<TimesCheckScreen> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final v = context.watch<DayCubit>().state;
    final d = v.today, hijri = v.hijri;
    return ScreenBody(
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GoldButton(
            context.l10n.theyMatch,
            onTap: () => _next(context, '/school'),
          ),
          if (!_open) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlineButton(
                context.l10n.notQuite,
                onTap: () => setState(() => _open = true),
              ),
            ),
          ],
        ],
      ),
      header: _headerSpace,
      children: [
        const SizedBox(height: 16),
        Text(context.l10n.matchMosque, style: T.display(26, color: c.ink)),
        const SizedBox(height: 8),
        Text(
          context.l10n.cityToday(s.city.name.tx, '$hijri'),
          key: const Key('check-day'),
          style: T.body(16, color: c.soft),
        ),
        const SizedBox(height: 20),
        HeroArch(
          shoulder: 170,
          star: 44,
          padding: const EdgeInsets.fromLTRB(28, 100, 28, 22),
          child: Column(
            children: [
              for (final p in Prayer.values)
                Container(
                  constraints: const BoxConstraints(minHeight: 50),
                  child: Row(
                    children: [
                      LineIcon(prayerIcon(p), size: 22, color: c.gold),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          p.label,
                          style: T.body(
                            17,
                            color: c.ink,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        hm(d.of(p)),
                        key: Key('check-${p.name}'),
                        style: T.number(20, color: c.ink, height: 1.4),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (_open)
          Rise(
            order: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 18),
                Text(
                  context.l10n.tryMethod,
                  style: T.body(15, color: c.ink, weight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                MethodChips(selected: s.method),
                const SizedBox(height: 12),
                Text(
                  context.l10n.minuteApart,
                  style: T.body(14, color: c.soft),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        const HijriCard(),
      ],
    );
  }
}

class SchoolScreen extends StatelessWidget {
  const SchoolScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final d = context.watch<DayCubit>().state.today;
    return ScreenBody(
      bottom: GoldButton(
        context.l10n.continueButton,
        onTap: () => _next(context, '/pick'),
      ),
      header: _headerSpace,
      children: [
        const SizedBox(height: 16),
        Text(context.l10n.whichSchool, style: T.display(26, color: c.ink)),
        const SizedBox(height: 8),
        Text(context.l10n.schoolMeans, style: T.body(16, color: c.soft)),
        const SizedBox(height: 20),
        for (final (i, x) in School.values.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: x == School.notSure ? 0 : 8),
            child: Rise(
              order: i,
              child: PickTile(
                key: Key('school-${x.name}'),
                title: x.label,
                titleSize: 16,
                leading: _pickNiche(s.school == x),
                sub: switch (x) {
                  School.hanafi => context.l10n.laterAsr,
                  School.notSure => context.l10n.allViews,
                  _ => context.l10n.earlierAsr,
                },
                on: s.school == x,
                onTap: () => context.read<SettingsBloc>().add(SchoolChosen(x)),
              ),
            ),
          ),
        const SizedBox(height: 18),
        HeroArch(
          shoulder: 62,
          star: null,
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 16),
          child: Column(
            children: [
              Text(context.l10n.asrToday, style: T.body(14, color: c.ink)),
              Text(
                hm(d.asr),
                key: const Key('asr-today'),
                style: T.number(34, color: c.gold, height: 1.3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PickScreen extends StatelessWidget {
  const PickScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final n = s.mine.length;
    return ScreenBody(
      bottom: GoldButton(
        n == 0 ? context.l10n.skipForNow : context.l10n.continueButton,
        onTap: () => _next(context, '/reminders'),
      ),
      header: _headerSpace,
      children: [
        const SizedBox(height: 16),
        Text(context.l10n.pickAmols, style: T.display(26, color: c.ink)),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            text: context.l10n.amolMeans,
            children: [
              TextSpan(
                text: 'Bukhari 6464'.cite,
                style: TextStyle(color: c.muted),
              ),
            ],
          ),
          style: T.body(16, color: c.soft),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: n > 0 ? 1 : 0),
              duration: const Duration(milliseconds: 350),
              builder: (_, v, _) => StarMark(value: v, tick: false),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                n == 0
                    ? context.l10n.noneChosen
                    : context.l10n.nChosen(digits(n)),
                style: T.body(15, color: c.soft),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final (i, a) in firstAmols.indexed)
          Padding(
            padding: EdgeInsets.only(
              bottom: i == firstAmols.length - 1 ? 0 : 8,
            ),
            child: Rise(
              order: i,
              child: PickTile(
                key: Key('pick-${a.id}'),
                leading: _pickNiche(s.mine.contains(a.id)),
                trailing: s.mine.contains(a.id)
                    ? LineIcon(LaylIcons.check, size: 22, color: c.gold)
                    : null,
                title: a.title,
                sub: a.when.tx,
                on: s.mine.contains(a.id),
                onTap: () =>
                    context.read<SettingsBloc>().add(AmolToggled(a.id)),
              ),
            ),
          ),
      ],
    );
  }
}

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final bloc = context.read<SettingsBloc>();
    final s = context.watch<SettingsBloc>().state;
    final v = context.watch<DayCubit>().state;
    final prayers = Prayer.values.any((p) => s.reminders.contains(p.name));
    final zikr =
        s.reminders.contains('morning') || s.reminders.contains('evening');
    void finish() {
      bloc.add(const OnboardingFinished());
      context.go('/today');
    }

    return ScreenBody(
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GoldButton(
            context.l10n.allowReminders,
            onTap: () async {
              await context.read<ReminderCubit>().ask();
              if (context.mounted) finish();
            },
          ),
          const SizedBox(height: 10),
          TextLink(context.l10n.notNow, onTap: finish),
        ],
      ),
      header: _headerSpace,
      children: [
        const SizedBox(height: 16),
        Text(context.l10n.gentleTitle, style: T.display(26, color: c.ink)),
        const SizedBox(height: 8),
        Text(context.l10n.gentleSub, style: T.body(16, color: c.soft)),
        const SizedBox(height: 22),
        HeroArch(
          shoulder: 76,
          star: null,
          padding: const EdgeInsets.fromLTRB(26, 34, 26, 20),
          child: Column(
            children: [
              const MoonDisc(size: 34),
              const SizedBox(height: 8),
              Text(
                context.l10n.whiteStart,
                textAlign: TextAlign.center,
                style: T.body(18, color: c.ink, weight: FontWeight.w600),
              ),
              Text(
                context.l10n.suhoorAsk(hm(v.today.fajr)),
                textAlign: TextAlign.center,
                style: T.body(15, color: c.ink),
              ),
              const SizedBox(height: 2),
              Text(
                hm(v.today.maghrib.add(const Duration(minutes: 30))),
                style: T.body(13, color: c.gold, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _Switch(
          icon: LaylIcons.moon,
          title: context.l10n.eveningBefore,
          sub: context.l10n.eveningBeforeSub,
          on: s.reminders.contains('evening-before'),
          onTap: () => bloc.add(const ReminderToggled('evening-before')),
        ),
        _Switch(
          icon: LaylIcons.prayer,
          title: context.l10n.prayerTimes,
          sub: context.l10n.atEachPrayer,
          on: prayers,
          onTap: () => bloc.add(AllPrayerRemindersSet(on: !prayers)),
        ),
        _Switch(
          icon: LaylIcons.zikr,
          title: context.l10n.zikrBoth,
          sub: context.l10n.zikrBothSub,
          on: zikr,
          onTap: () => bloc.add(ZikrRemindersSet(on: !zikr)),
        ),
      ],
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({
    required this.icon,
    required this.title,
    required this.sub,
    required this.on,
    required this.onTap,
  });

  final String icon, title, sub;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Group(
      children: [
        LinkRow(
          leading: IconNiche(icon),
          title: title,
          sub: sub,
          trailing: LaylSwitch(on: on, label: title, onTap: onTap),
        ),
      ],
    ),
  );
}
