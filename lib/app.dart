import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app_clock.dart';
import 'core/router.dart';
import 'core/theme/layl.dart';
import 'core/widgets/moon_disc.dart';
import 'data/city_repository.dart';
import 'data/day_view.dart';
import 'data/location_repository.dart';
import 'data/prayer_repository.dart';
import 'data/reminder_repository.dart';
import 'data/review_repository.dart';
import 'data/settings.dart';
import 'data/share_repository.dart';
import 'data/widget_repository.dart';
import 'l10n/l10n.dart';
import 'features/calendar/calendar_cubit.dart';
import 'features/clock/day_cubit.dart';
import 'features/reminders/reminder_cubit.dart';
import 'features/review/review_cubit.dart';
import 'features/settings/settings_bloc.dart';
import 'features/today/today_bloc.dart';
import 'features/zikr/zikr_bloc.dart';

class SunnahApp extends StatefulWidget {
  const SunnahApp({
    super.key,
    required this.store,
    this.clock = const AppClock(),
    this.start,
    this.cities,
    this.location = const PhoneLocation(),
    this.reminders,
    this.share = const PhoneShare(),
    this.widgets = const PhoneWidgets(),
    this.review = const PhoneReview(),
  });

  final Store store;
  final AppClock clock;
  final CityRepository? cities;
  final LocationRepository location;
  final ReminderRepository? reminders;
  final ShareRepository share;
  final WidgetRepository widgets;
  final ReviewRepository review;

  /// Opens a given screen first. For tests and screenshots.
  final String? start;

  @override
  State<SunnahApp> createState() => _SunnahAppState();
}

class _SunnahAppState extends State<SunnahApp> with WidgetsBindingObserver {
  late final PrayerRepository _prayers = PrayerRepository();
  late final CityRepository _cities = widget.cities ?? CityRepository();
  late final SettingsBloc _settings = _openSettings();
  late final DayCubit _day = DayCubit(widget.clock, _prayers, _settings);
  late final TodayBloc _today = TodayBloc(widget.store)
    ..add(DayOpened(_day.state.dayKey));
  late final ZikrBloc _zikr = ZikrBloc(widget.store)
    ..add(ZikrDayOpened(_day.state.dayKey));
  late final ReminderCubit _reminders = ReminderCubit(
    widget.reminders ?? PhoneReminders(),
    _prayers,
    _settings,
    widget.clock,
  );
  late final ReviewCubit _review = ReviewCubit(widget.store, widget.review);
  late final List<StreamSubscription<Object?>> _subs;
  late final GoRouter _router = buildRouter(_settings, start: widget.start);

  /// The language is set before any other listener hears of a change, so the
  /// reminders and widgets are written in the new one.
  SettingsBloc _openSettings() {
    final bloc = SettingsBloc(SettingsRepository(widget.store));
    _useLanguage(bloc.state);
    bloc.stream.listen(_useLanguage);
    return bloc;
  }

  Locale _localeOf(Settings s) =>
      localeFor(s.language, WidgetsBinding.instance.platformDispatcher.locales);

  void _useLanguage(Settings s) => useLocale(_localeOf(s));

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (_settings.state.language != AppLanguage.phone) return;
    setState(() => _useLanguage(_settings.state));
    _reminders.sync();
    _syncWidgets();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncWidgets();
    _countDay();
    _subs = [
      _settings.stream.listen((_) => _syncWidgets()),
      _today.stream.listen((_) => _syncWidgets()),
    ];
    _reminders.open((path) {
      if (_settings.state.onboarded) _router.go('/today');
      if (_settings.state.onboarded && path != '/today') _router.push(path);
    });
  }

  /// A day of use counts once the first open is done with.
  void _countDay() {
    if (_settings.state.onboarded) _review.used(_day.state.dayKey);
  }

  /// Stars tapped on the home screen first, then what the widgets show next.
  Future<void> _syncWidgets() async {
    for (final t in await widget.widgets.takeTaps()) {
      _today.add(DayTicked(t.day, t.id));
    }
    // Let the ticks above land.
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    await widget.widgets.save(
      widgetData(_day.state, _settings.state, _today.state.done, _prayers),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(moonNight, context);
    precacheImage(moonDay, context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _day.refresh();
      _reminders.sync();
      _syncWidgets();
      _countDay();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final s in _subs) {
      s.cancel();
    }
    _router.dispose();
    _today.close();
    _zikr.close();
    _reminders.close();
    _review.close();
    _day.close();
    _settings.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: _prayers),
      RepositoryProvider.value(value: _cities),
      RepositoryProvider.value(value: widget.location),
      RepositoryProvider.value(value: widget.clock),
      RepositoryProvider.value(value: widget.store),
      RepositoryProvider.value(value: widget.share),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _settings),
        BlocProvider.value(value: _day),
        BlocProvider.value(value: _today),
        BlocProvider.value(value: _zikr),
        BlocProvider.value(value: _reminders),
        BlocProvider.value(value: _review),
        BlocProvider(create: (_) => CalendarCubit()),
      ],
      child: BlocListener<DayCubit, DayView>(
        listenWhen: (a, b) => a.dayKey != b.dayKey,
        listener: (_, v) {
          _today.add(DayOpened(v.dayKey));
          _zikr.add(ZikrDayOpened(v.dayKey));
        },
        child: BlocBuilder<SettingsBloc, Settings>(
          buildWhen: (a, b) => a.look != b.look || a.language != b.language,
          builder: (_, s) => BlocSelector<DayCubit, DayView, bool>(
            selector: (v) => switch (s.look) {
              Look.auto => v.isDaylight,
              Look.day => true,
              Look.night => false,
            },
            builder: (_, day) => MaterialApp.router(
              title: 'SunnahAmal: Prayer Times',
              debugShowCheckedModeBanner: false,
              routerConfig: _router,
              locale: _localeOf(s),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: (day ? Layl.day : Layl.night).theme,
              themeAnimationDuration: const Duration(milliseconds: 700),
            ),
          ),
        ),
      ),
    ),
  );
}
