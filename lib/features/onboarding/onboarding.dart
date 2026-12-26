import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_clock.dart';
import '../../core/theme/layl.dart';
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
import '../reminders/reminder_cubit.dart';
import '../settings/settings_bloc.dart';
import 'place_bloc.dart';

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

/// The sun climbs its arc, one step at a time. It sits above the pages, so it
/// travels while they change.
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
      padding: EdgeInsets.fromLTRB(
        24,
        math.max(54, MediaQuery.paddingOf(context).top + 8),
        24,
        0,
      ),
      child: Row(
        children: [
          RoundButton(
            icon: LaylIcons.back,
            iconSize: 22,
            label: 'Back',
            onTap: () => context.pop(),
          ),
          const SizedBox(width: 20),
          if (arc)
            Flexible(
              child: Semantics(
                label: 'Step $step of 5',
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: step / 6),
                  duration: Duration(milliseconds: still ? 0 : 800),
                  curve: const Cubic(.4, 0, .2, 1),
                  builder: (_, t, _) => CustomPaint(
                    size: const Size(250, 44),
                    painter: _ArcPainter(t, c),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.t, this.c);
  final double t;
  final Layl c;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 250, 1);
    final path = Path()
      ..moveTo(6, 40)
      ..quadraticBezierTo(118, -16, 230, 40);
    Paint p(Color color, double w) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, p(c.ring, 2)..strokeCap = StrokeCap.butt);
    final x = 6 + 224 * t;
    final y = (1 - t) * (1 - t) * 40 + 2 * t * (1 - t) * -16 + t * t * 40;
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(-4, -10, x, 60));
    canvas.drawPath(path, p(c.fill, 3));
    canvas.restore();
    canvas.drawCircle(
      Offset(x, y),
      9,
      Paint()..color = const Color(0xFFF2AE2E),
    );
    canvas.drawCircle(Offset(x, y), 9, p(Colors.white, 3));
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.t != t || old.c != c;
}

const _headerSpace = SizedBox(height: 66);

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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        math.max(54, safe.top + 8),
        24,
        math.max(50, safe.bottom + 18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) {
                final size = math.min(236.0, box.maxHeight - 60);
                if (size < 80) return const SizedBox();
                return Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 44),
                    child: AnimatedBuilder(
                      animation: _float,
                      builder: (_, child) => Transform.translate(
                        offset: Offset(
                          0,
                          5 - 10 * Curves.easeInOut.transform(_float.value),
                        ),
                        child: child,
                      ),
                      child: SizedBox.square(
                        dimension: size,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              left: -34,
                              top: -34,
                              right: -34,
                              bottom: -34,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    radius: .707,
                                    colors: [
                                      c.glow,
                                      c.glow.withValues(alpha: 0),
                                    ],
                                    stops: const [.4, .7],
                                  ),
                                ),
                              ),
                            ),
                            MoonDisc(size: size, pale: c.isDay),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Rise(
            order: 0,
            child: Text(
              'The Sunnah,\non time',
              style: T.display(42, color: c.ink, height: 1.08),
            ),
          ),
          const SizedBox(height: 14),
          Rise(
            order: 1,
            child: Text(
              'Prayer times, three small amols, and a quiet word the evening '
              'before a special day.',
              style: T.body(17, color: c.soft, height: 1.5),
            ),
          ),
          const SizedBox(height: 30),
          Rise(
            order: 2,
            child: GoldButton(
              'Begin',
              onTap: () => _next(context, '/location'),
            ),
          ),
          const SizedBox(height: 14),
          Rise(
            order: 3,
            child: Text(
              'No account. What you do stays on your phone.',
              textAlign: TextAlign.center,
              style: T.body(13, color: c.soft),
            ),
          ),
        ],
      ),
    );
  }
}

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
    final c = Layl.of(context);
    final repo = context.read<PrayerRepository>();
    final s = context.watch<SettingsBloc>().state;
    final d = context.watch<DayCubit>().state.today.date;
    final p = widget.place;
    // The chosen city stays in sight when it is not one of the first six.
    final list = [
      if (p.query.trim().isEmpty && !p.found.any((x) => x.id == s.city.id))
        s.city,
      ...p.found,
    ];
    final help = switch (p.finding) {
      Finding.refused => 'No problem. Pick your city below.',
      Finding.refusedForGood => 'Location is off for this app. Pick your city below, or allow it in the phone settings.',
      Finding.failed =>
        'Your phone could not find itself. Pick your city below.',
      _ => null,
    };
    return ScreenBody(
      bottom: GoldButton(
        'Continue',
        onTap: () => _next(context, '/times-check'),
      ),
      children: [
        _headerSpace,
        Text('Where do you pray?', style: T.display(26, color: c.ink)),
        const SizedBox(height: 8),
        Text(
          'Prayer times and the moon depend on it.',
          style: T.body(15, color: c.soft),
        ),
        const SizedBox(height: 16),
        OutlineButton(
          key: const Key('locate'),
          switch (p.finding) {
            Finding.looking => 'Finding you',
            Finding.found => 'You are near ${p.here!.name}',
            _ => 'Use my location',
          },
          icon: LaylIcons.pin,
          onTap: () => context.read<PlaceBloc>().add(const LocationAsked()),
        ),
        if (help != null) ...[
          const SizedBox(height: 10),
          Text(help, style: T.body(14, color: c.soft)),
        ],
        const SizedBox(height: 12),
        Text('Or find a city', style: T.body(13, color: c.soft)),
        const SizedBox(height: 6),
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: c.edge),
          ),
          alignment: Alignment.center,
          child: TextField(
            key: const Key('city-search'),
            controller: _text,
            onChanged: (v) => context.read<PlaceBloc>().add(CitySearched(v)),
            textInputAction: TextInputAction.search,
            autocorrect: false,
            style: T.body(16, color: c.ink),
            cursorColor: c.gold,
            decoration: InputDecoration.collapsed(
              hintText: 'City',
              hintStyle: T.body(16, color: c.muted),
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
                title: x.name,
                sub: x.country,
                on: s.city.id == x.id,
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  context.read<SettingsBloc>().add(CityChosen(x));
                },
                trailing: Text(
                  hm(
                    repo
                        .day(s.copyWith(city: x), d.year, d.month, d.day)
                        .maghrib,
                  ),
                  semanticsLabel: 'Maghrib today',
                  style: T.display(18, color: c.ink, height: 1.4),
                ),
              ),
            ),
          ),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'No place by that name. Try the nearest larger town.',
              style: T.body(15, color: c.muted),
            ),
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
    final d = context.watch<DayCubit>().state.today;
    return ScreenBody(
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GoldButton('They match', onTap: () => _next(context, '/school')),
          if (!_open) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlineButton(
                'Not quite',
                onTap: () => setState(() => _open = true),
              ),
            ),
          ],
        ],
      ),
      children: [
        _headerSpace,
        Text('Do these match your mosque?', style: T.display(26, color: c.ink)),
        const SizedBox(height: 8),
        Text('${s.city.name}, today', style: T.body(15, color: c.soft)),
        const SizedBox(height: 20),
        LaylCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          child: Column(
            children: [
              for (final p in Prayer.values)
                Container(
                  height: 50,
                  decoration: p == Prayer.fajr
                      ? null
                      : BoxDecoration(
                          border: Border(top: BorderSide(color: c.line)),
                        ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(p.label, style: T.body(16, color: c.ink)),
                      ),
                      Text(
                        hm(d.of(p)),
                        key: Key('check-${p.name}'),
                        style: T.display(24, color: c.ink, height: 1.4),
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
                  'Try another method',
                  style: T.body(14, color: c.ink, weight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                MethodChips(selected: s.method),
                const SizedBox(height: 12),
                Text(
                  'A minute or two apart is normal. You can fix each prayer '
                  'later.',
                  style: T.body(13, color: c.soft),
                ),
              ],
            ),
          ),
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
      bottom: GoldButton('Continue', onTap: () => _next(context, '/pick')),
      children: [
        _headerSpace,
        Text('Which school do you follow?', style: T.display(26, color: c.ink)),
        const SizedBox(height: 8),
        Text(
          'It sets your Asr time, and which view you see first.',
          style: T.body(15, color: c.soft),
        ),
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
                sub: switch (x) {
                  School.hanafi => 'Later Asr',
                  School.notSure => 'We show all four views equally',
                  _ => 'Earlier Asr',
                },
                on: s.school == x,
                onTap: () => context.read<SettingsBloc>().add(SchoolChosen(x)),
              ),
            ),
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text('Asr today', style: T.body(15, color: c.soft)),
            ),
            Text(
              hm(d.asr),
              key: const Key('asr-today'),
              style: T.display(32, color: c.gold, height: 1.4),
            ),
          ],
        ),
      ],
    );
  }
}

class PickScreen extends StatefulWidget {
  const PickScreen({super.key});

  @override
  State<PickScreen> createState() => _PickScreenState();
}

class _PickScreenState extends State<PickScreen>
    with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  bool _full = false;

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final n = s.three.length;
    return ScreenBody(
      bottom: GoldButton(
        n == 0 ? 'Skip for now' : 'Continue',
        onTap: () => _next(context, '/reminders'),
      ),
      children: [
        _headerSpace,
        Text('Pick your three', style: T.display(26, color: c.ink)),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            text:
                'One is enough. The most beloved deeds are the regular ones. ',
            children: [
              TextSpan(
                text: 'Bukhari 6464',
                style: TextStyle(color: c.muted),
              ),
            ],
          ),
          style: T.body(15, color: c.soft),
        ),
        const SizedBox(height: 16),
        AnimatedBuilder(
          animation: _shake,
          builder: (_, child) => Transform.translate(
            offset: Offset(
              7 * math.sin(_shake.value * 3 * math.pi) * (1 - _shake.value),
              0,
            ),
            child: child,
          ),
          child: Row(
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: i < n ? 1 : 0),
                    duration: const Duration(milliseconds: 350),
                    builder: (_, v, _) => StarMark(value: v, tick: false),
                  ),
                ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _full && n == 3
                      ? 'Three is plenty. Drop one to change.'
                      : '$n of 3 chosen',
                  style: T.body(14, color: c.soft),
                ),
              ),
            ],
          ),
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
                title: a.name,
                sub: a.when,
                on: s.three.contains(a.id),
                onTap: () {
                  final refused = !s.three.contains(a.id) && n == 3;
                  setState(() => _full = refused);
                  if (refused) {
                    _shake.forward(from: 0);
                  } else {
                    context.read<SettingsBloc>().add(AmolToggled(a.id));
                  }
                },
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
            'Allow reminders',
            onTap: () async {
              await context.read<ReminderCubit>().ask();
              if (context.mounted) finish();
            },
          ),
          const SizedBox(height: 10),
          TextLink('Not now', onTap: finish),
        ],
      ),
      children: [
        _headerSpace,
        Text(
          'A quiet word, the evening before',
          style: T.display(26, color: c.ink),
        ),
        const SizedBox(height: 8),
        Text(
          'So a special day never passes by unnoticed.',
          style: T.body(15, color: c.soft),
        ),
        const SizedBox(height: 22),
        LaylCard(
          color: c.sheet,
          shadow: const [
            BoxShadow(
              color: Color.fromRGBO(11, 16, 38, .18),
              blurRadius: 34,
              offset: Offset(0, 14),
            ),
          ],
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MoonDisc(size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'White Days start tomorrow',
                            style: T.body(
                              15,
                              color: c.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          hm(v.today.maghrib.add(const Duration(minutes: 30))),
                          style: T.body(12, color: c.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Suhoor ends at ${hm(v.today.fajr)}. Shall I wake you?',
                      style: T.body(14, color: c.soft),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _Switch(
          title: 'The evening before',
          sub: 'Fasts, White Days, Friday, special nights',
          on: s.reminders.contains('evening-before'),
          onTap: () => bloc.add(const ReminderToggled('evening-before')),
        ),
        _Switch(
          title: 'Prayer times',
          sub: 'At each prayer',
          on: prayers,
          onTap: () => bloc.add(AllPrayerRemindersSet(on: !prayers)),
        ),
        _Switch(
          title: 'Morning and evening zikr',
          sub: 'After Fajr and after Asr',
          on: zikr,
          onTap: () => bloc.add(ZikrRemindersSet(on: !zikr)),
        ),
      ],
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({
    required this.title,
    required this.sub,
    required this.on,
    required this.onTap,
  });

  final String title, sub;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: T.body(15, color: c.ink, weight: FontWeight.w600),
                ),
                Text(sub, style: T.body(13, color: c.muted)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          LaylSwitch(on: on, label: title, onTap: onTap),
        ],
      ),
    );
  }
}
