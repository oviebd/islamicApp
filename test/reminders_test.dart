import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/core/app_clock.dart';
import 'package:sunnah/data/day_view.dart';
import 'package:sunnah/data/own_amol.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/reminders.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/features/fasting/fasting_screen.dart';
import 'package:sunnah/features/reminders/reminder_cubit.dart';
import 'package:sunnah/features/settings/settings_bloc.dart';

import 'support.dart';

void main() {
  final repo = PrayerRepository();
  List<Reminder> plan(Settings s, [DateTime? now]) =>
      planReminders(now ?? afternoon, s, repo);
  // Friday morning has a reminder of its own; these tests are about evenings.
  List<Reminder> eves(Settings s, [DateTime? now]) =>
      plan(s, now).where((r) => r.title != 'Friday ghusl (full bath)').toList();
  const only = Settings(
    onboarded: true,
    reminders: {
      'evening-before', 'fasting', 'white-days', 'friday', 'shaban', 'ten', //
      'ashura', 'arafah', 'dhul', 'shawwal',
    },
  );

  test('soonest first, all in the future, no more than sixty', () {
    final p = plan(
      const Settings(
        suhoorAlarm: true,
        reminders: {
          'fajr',
          'dhuhr',
          'asr',
          'maghrib',
          'isha',
          'evening-before',
          'morning',
          'evening', //
          'duha', 'witr', 'tahajjud',
        },
      ),
    );
    expect(p, hasLength(60));
    for (var i = 0; i < p.length; i++) {
      expect(p[i].at.isAfter(afternoon), isTrue);
      if (i > 0) expect(p[i].at.isBefore(p[i - 1].at), isFalse);
    }
  });

  group('own amols', () {
    const read = OwnAmol(
      id: 'own-1',
      name: 'Read',
      note: 'secret',
      after: null,
    );
    const walk = OwnAmol(id: 'own-2', name: 'Walk', days: {1, 6});
    const s = Settings(
      onboarded: true,
      mine: ['own-1', 'own-2'],
      own: [read, walk],
      reminders: {'own-1', 'own-2'},
    );
    List<Reminder> of(String name, [Settings set = s, DateTime? now]) =>
        plan(set, now).where((r) => r.title == name).toList();

    test('come at their time, on their days, without the note', () {
      final daily = of('Read');
      expect((daily.first.at.day, hm(daily.first.at)), (21, '9:00\u00A0PM'));
      expect((daily[1].at.day, hm(daily[1].at)), (22, '9:00\u00A0PM'));
      expect(daily.first.opens, '/today');
      expect(
        '${daily.first.body}${daily.first.title}',
        isNot(contains('secret')),
      );
      final some = of('Walk');
      expect({for (final r in some) r.at.weekday}, {1, 6});
      // 20 minutes after Isha on Saturday.
      expect((some.first.at.day, hm(some.first.at)), (23, '6:25\u00A0PM'));
    });

    test('keep their hour when the clocks change', () {
      final r = of('Read', s, DateTime.utc(2027, 3, 26, 12));
      expect({for (final x in r.take(6)) hm(x.at)}, {'9:00\u00A0PM'});
      expect([for (final x in r.take(6)) x.at.day], [26, 27, 28, 29, 30, 31]);
    });

    test('stay quiet when off, retired, or paused', () {
      expect(of('Read', s.copyWith(reminders: {'own-2'})), isEmpty);
      expect(of('Read', s.copyWith(mine: ['own-2'])), isEmpty);
      final paused = s.copyWith(
        pause: () => const Pause(from: '2027-01-21', days: 3),
      );
      expect(of('Read', paused).first.at.day, 24);
    });

    test('never change a fast', () {
      final v = DayView.at(afternoon, s, repo);
      expect((v.facts.isFastDay, v.next.lead), (false, 'Maghrib in'));
      expect(v.facts.has('own-1'), isTrue);
      expect(v.facts.has('own-2'), isFalse);
      expect(nextDayOf('own-2', v.today.date, s)!.weekday, 6);
      final moved = s.copyWith(
        own: [
          walk.copyWith(days: {2}),
        ],
      );
      expect(nextDayOf('own-2', v.today.date, moved)!.weekday, 2);
    });
  });

  test('a prayer reminder comes at its minute, with the adjustment', () {
    final p = plan(
      const Settings(reminders: {'isha'}, adjust: {Prayer.isha: 7}),
    );
    expect(hm(p.first.at), '6:09\u00A0PM');
    expect(p.first.title, 'Isha, 6:09\u00A0PM');
    expect({for (final r in p) r.title.split(',').first}, {'Isha'});
  });

  test('the evening before: 30 minutes after Maghrib, special days only', () {
    final p = eves(only);
    // Thursday 21 January is the 13th, Friday the 14th, Saturday the 15th.
    expect(
      [for (final r in p.take(4)) (r.at.day, hm(r.at), r.title)],
      [
        (21, '5:03\u00A0PM', 'Tomorrow: Second White Day fast'),
        (22, '5:05\u00A0PM', 'Tomorrow: Third White Day fast'),
        (24, '5:08\u00A0PM', 'Tomorrow: Monday fast'),
        (27, '5:14\u00A0PM', 'Tomorrow: Thursday fast'),
      ],
    );
    expect(p.first.body, 'Suhoor ends at 6:14\u00A0AM.');
    final ramadan = p.firstWhere((r) => r.title.contains('Ramadan'));
    expect((ramadan.at.month, ramadan.at.day), (2, 7));
  });

  test('without a fasting amol, Friday is still announced', () {
    final p = eves(only.copyWith(mine: ['witr']));
    expect(p.first.title, 'Tomorrow is Friday');
    expect(
      {for (final r in p.take(4)) r.title},
      {'Tomorrow is Friday', 'Ramadan starts tomorrow'},
    );
  });

  test('both Eids are announced and never as a fast', () {
    for (final eve in [
      DateTime.utc(2027, 3, 8, 12),
      DateTime.utc(2027, 5, 15, 12),
    ]) {
      final p = plan(only.copyWith(suhoorAlarm: true), eve);
      expect(p.first.title, 'Tomorrow is Eid');
    }
  });

  test('the suhoor alarm rings before every fast and on no other day', () {
    final p = plan(const Settings(reminders: {}, suhoorAlarm: true));
    expect([for (final r in p.take(4)) r.at.day], [22, 23, 25, 28]);
    expect(hm(p.first.at), '5:29\u00A0AM');
  });

  test('the great days of the year are told the evening before', () {
    String on(DateTime eve) => plan(only, eve).first.title;
    expect(
      on(DateTime.utc(2027, 5, 13, 12)),
      'The Day of Arafah is in two days',
    );
    expect(on(DateTime.utc(2027, 5, 14, 12)), 'Tomorrow is the Day of Arafah');
    expect(on(DateTime.utc(2027, 6, 14, 12)), 'Tomorrow is Ashura');
    expect(
      on(DateTime.utc(2027, 2, 27, 12)),
      'Tonight is the night of the 21st',
    );
  });

  test('one day can be asked for, or silenced', () {
    final p = eves(
      only.copyWith(days: {'2027-01-22': false, '2027-01-26': true}),
    );
    expect([for (final r in p.take(3)) r.at.day], [22, 24, 25]);
    expect(p[2].title, 'Tomorrow is Tuesday 26 January');
  });

  test('a pause silences fasts and prayer amols, and ends by itself', () {
    const s = Settings(
      reminders: {'witr', 'morning', 'evening'},
      suhoorAlarm: true,
      pause: Pause(from: '2027-01-21', days: 3),
    );
    final p = plan(s);
    final during = p.where((r) => r.at.isBefore(DateTime.utc(2027, 1, 24, 5)));
    expect(
      {for (final r in during) r.title},
      {'Morning adhkar', 'Evening adhkar'},
    );
    expect(p.where((r) => r.title == 'Witr').first.at.day, 24);
    expect(p.where((r) => r.title == 'Suhoor').first.at.day, 25);
  });

  test('pause: which days it covers', () {
    const open = Pause(from: '2027-03-26');
    expect(open.covers('2027-03-25'), isFalse);
    expect(open.covers('2027-12-01'), isTrue);
    const three = Pause(from: '2027-03-27', days: 3);
    expect(
      [
        for (final d in ['27', '28', '29', '30']) three.covers('2027-03-$d'),
      ],
      [true, true, true, false],
    );
    const s = Settings(
      pause: Pause(from: '2027-03-27', days: 7, why: 'Travel'),
    );
    expect(Settings.fromJson(s.toJson()).pause, s.pause);
    expect(Settings.fromJson({'pause': 'x'}).pause, isNull);
  });

  test('next fasts, and the Friday note', () {
    const s = Settings();
    final n = nextFasts(DateTime.utc(2027, 1, 21), s, count: 4);
    expect([for (final x in n) x.$1.day], [22, 23, 25, 28]);
    expect(fridayNote(DateTime.utc(2027, 1, 22), s), contains('Thursday too'));
    expect(fridayNote(DateTime.utc(2027, 1, 23), s), isNull);
  });

  test(
    'ReminderCubit: asks, plans, follows settings, stops when refused',
    () async {
      final settings = SettingsBloc(SettingsRepository(MemoryStore()));
      final phone = FakeReminders();
      final c = ReminderCubit(phone, repo, settings, AppClock(afternoon));
      await c.open((_) {});
      expect(c.state, isFalse);
      expect(phone.planned, isEmpty);
      await c.ask();
      expect(c.state, isTrue);
      expect(phone.planned, isEmpty, reason: 'first open is not finished');
      settings.add(const OnboardingFinished());
      await pumpEventQueue();
      expect(phone.planned, hasLength(60));
      settings.add(const AllPrayerRemindersSet(on: false));
      await pumpEventQueue();
      expect(phone.planned.any((r) => r.kind == ReminderKind.prayer), isFalse);
      phone.allow = false;
      await c.sync();
      expect(c.state, isFalse);
      expect(phone.planned, isEmpty);
      await c.close();
    },
  );
}
