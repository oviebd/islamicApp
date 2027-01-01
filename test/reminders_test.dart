import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/core/app_clock.dart';
import 'package:sunnah/data/day_view.dart';
import 'package:sunnah/data/jamaah.dart';
import 'package:sunnah/data/own_amol.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/reminders.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/data/waits.dart';
import 'package:sunnah/features/fasting/fasting_screen.dart';
import 'package:sunnah/features/reminders/reminder_cubit.dart';
import 'package:sunnah/features/settings/settings_bloc.dart';

import 'support.dart';

void main() {
  final repo = PrayerRepository();
  List<Reminder> plan(Settings s, [DateTime? now]) =>
      planReminders(now ?? afternoon, s, repo);
  // The note of a special morning and the duas have times of their own; these
  // tests are about evenings.
  List<Reminder> eves(Settings s, [DateTime? now]) => plan(s, now)
      .where(
        (r) =>
            r.title != "Today's special amols" && !r.opens.startsWith('/dua'),
      )
      .toList();
  const only = Settings(
    onboarded: true,
    reminders: {'evening-before', 'fasting', 'special'},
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

  group('before a prayer', () {
    const nb = '\u00A0';
    List<(int, String, String)> of(List<Reminder> p, int n) => [
      for (final r in p.take(n)) (r.at.day, hm(r.at), r.title),
    ];

    test('comes ahead by the chosen minutes, for the chosen ones only', () {
      const s = Settings(
        mine: [],
        reminders: {'before-sunrise', 'before-maghrib'},
      );
      expect(of(plan(s), 3), [
        (21, '4:13${nb}PM', 'Maghrib in 20 min'),
        (22, '7:33${nb}AM', 'Sunrise in 20 min'),
        (22, '4:15${nb}PM', 'Maghrib in 20 min'),
      ]);
      expect(plan(s)[1].body, 'Fajr time ends at 7:53${nb}AM');
      expect(hm(plan(s.copyWith(earlyLead: 45)).first.at), '3:48${nb}PM');
    });

    test('on a fast day it names suhoor and iftar', () {
      const s = Settings(reminders: {'before-fajr', 'before-maghrib'});
      final p = plan(s);
      expect(p[0].body, 'Iftar at 4:33${nb}PM');
      expect(p[1].body, 'Suhoor ends at 6:14${nb}AM');
    });

    test('follows the adjustment, and is silent when nothing is on', () {
      expect(
        hm(
          plan(
            const Settings(
              reminders: {'before-isha'},
              adjust: {Prayer.isha: 7},
            ),
          ).first.at,
        ),
        '5:49${nb}PM',
      );
      expect(plan(const Settings(reminders: {})), isEmpty);
    });

    test('jamaah: needs a time and its switch', () {
      const on = Settings(reminders: {'jamaah-isha'});
      expect(plan(on), isEmpty);
      const time = {Gathering.isha: Jamaah.at(19 * 60 + 30)};
      expect(plan(const Settings(reminders: {}, jamaah: time)), isEmpty);
      final p = plan(on.copyWith(jamaah: time));
      expect(of(p, 1), [(21, '7:10${nb}PM', 'Isha jamaah in 20 min')]);
      expect(p.first.body, 'Starts at 7:30${nb}PM');
    });

    test('jamaah: Jumuah on Friday, Dhuhr on the other days', () {
      final p = plan(
        const Settings(
          reminders: {'jamaah-dhuhr', 'jamaah-jumuah'},
          jamaah: {
            Gathering.dhuhr: Jamaah.at(13 * 60),
            Gathering.jumuah: Jamaah.at(13 * 60 + 30),
          },
        ),
      );
      expect(of(p, 2), [
        (22, '1:10${nb}PM', 'Jumuah in 20 min'),
        (23, '12:40${nb}PM', 'Dhuhr jamaah in 20 min'),
      ]);
    });

    test('two within ten minutes are said once', () {
      const s = Settings(
        mine: [],
        reminders: {'before-maghrib', 'jamaah-maghrib'},
        jamaah: {Gathering.maghrib: Jamaah.after(5)},
      );
      final p = plan(s);
      expect(of(p, 2), [
        (21, '4:13${nb}PM', 'Maghrib at 4:33${nb}PM, jamaah at 4:38${nb}PM'),
        (22, '4:15${nb}PM', 'Maghrib at 4:35${nb}PM, jamaah at 4:40${nb}PM'),
      ]);
      expect(p.first.body, 'Maghrib starts in 20 min');
      final apart = plan(
        s.copyWith(jamaah: {Gathering.maghrib: const Jamaah.after(15)}),
      );
      expect(
        [for (final r in apart.take(2)) r.title],
        ['Maghrib in 20 min', 'Maghrib jamaah in 20 min'],
      );
    });

    test('jamaah at the minute of the prayer joins its reminder', () {
      final p = plan(
        const Settings(
          reminders: {'fajr', 'jamaah-fajr'},
          jamaah: {Gathering.fajr: Jamaah.after(20)},
        ),
      );
      expect([for (final r in p.take(2)) r.at.day], [22, 23]);
      expect(p.first.body, 'Prayer time in London. Jamaah at 6:34${nb}AM');
    });

    test('a fixed time out of season is left out, and comes back', () {
      const s = Settings(
        reminders: {'jamaah-asr'},
        jamaah: {Gathering.asr: Jamaah.at(17 * 60)},
      );
      // Maghrib in London passes 5 PM early in February.
      final p = plan(s);
      expect(p.first.at.month, 2);
      expect(hm(p.first.at), '4:40${nb}PM');
    });

    test('Isha after midnight belongs to the night before', () {
      final june = DateTime.utc(2027, 6, 20, 12);
      final d = repo.day(const Settings(), 2027, 6, 20);
      final next = repo.day(const Settings(), 2027, 6, 21);
      final at = const Jamaah.at(15).on(d, Prayer.isha, next.fajr);
      expect((at!.day, hm(at)), (21, '12:15${nb}AM'));
      final p = plan(
        const Settings(
          reminders: {'jamaah-isha'},
          jamaah: {Gathering.isha: Jamaah.at(15)},
        ),
        june,
      );
      expect((p.first.at.day, hm(p.first.at)), (20, '11:55${nb}PM'));
    });

    test('a fixed time keeps its hour when the clocks change', () {
      final p = plan(
        const Settings(
          reminders: {'jamaah-dhuhr'},
          jamaah: {Gathering.dhuhr: Jamaah.at(13 * 60 + 30)},
        ),
        DateTime.utc(2027, 3, 26, 15),
      );
      expect({for (final r in p.take(6)) hm(r.at)}, {'1:10${nb}PM'});
    });

    test('a full phone ends with a word to open the app', () {
      final all = Settings(
        reminders: {
          for (final p in Prayer.values) ...[p.name, earlyId(p)],
          earlyId(null),
        },
      );
      final p = plan(all);
      expect(p, hasLength(60));
      expect(p.last.title, 'Open the app to keep your reminders coming');
      expect(p.last.at.isAfter(p[58].at), isTrue);
      expect(planReminders(afternoon, all, repo, limit: 300), hasLength(300));
      expect(
        plan(const Settings(reminders: {'isha'})).last.title,
        startsWith('Isha'),
      );
    });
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
      final p = eves(only.copyWith(suhoorAlarm: true), eve);
      expect(p.first.title, 'Tomorrow is Eid');
    }
  });

  test('the suhoor alarm rings before every fast and on no other day', () {
    final p = plan(const Settings(reminders: {}, suhoorAlarm: true));
    expect([for (final r in p.take(4)) r.at.day], [22, 23, 25, 28]);
    expect(hm(p.first.at), '5:29\u00A0AM');
  });

  test('the great days of the year are told the evening before', () {
    String on(DateTime eve) => eves(only, eve).first.title;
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

  group('special days', () {
    List<Reminder> notes(Settings s, [DateTime? now]) =>
        plan(s, now).where((r) => r.title == "Today's special amols").toList();

    test('are told in one note on the morning of the day', () {
      final p = notes(only);
      // The White Days from the 13th, and Friday with all that it brings.
      expect((p[0].at.day, p[0].opens), (22, '/today'));
      expect(p[0].body, endsWith('and 5 more'));
      expect(p[1].at.day, 23);
      expect(p.map((r) => r.at.day).toSet(), hasLength(p.length));
    });

    test('a month of fasting is told on its first day only', () {
      // Sha’ban began on 9 January; its 13th is today.
      expect(
        notes(only).where((r) => r.body.contains('Fasting in Sha’ban')),
        isEmpty,
      );
    });

    test('have one switch', () {
      expect(notes(only.copyWith(reminders: {'evening-before'})), isEmpty);
    });

    test('the switches of before become that one', () {
      final s = Settings.fromJson({
        'reminders': ['isha', 'friday', 'ashura', 'dua-now'],
      });
      expect(s.reminders, {'isha', 'special'});
      final off = Settings.fromJson({
        'reminders': ['isha'],
      });
      expect(off.reminders, {'isha'});
    });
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
      {'Morning dhikr', 'Evening dhikr'},
    );
    expect(p.where((r) => r.title == 'Witr').first.at.day, 24);
    expect(p.where((r) => r.title == 'Suhoor').first.at.day, 25);
  });

  test('no voluntary prayer is announced while it waits', () {
    const s = Settings(reminders: {'duha', 'ishraq', 'witr', 'tahajjud'});
    final repo = PrayerRepository();
    for (final r in planReminders(
      DateTime.utc(2027, 1, 1),
      s,
      repo,
      limit: 2000,
    )) {
      expect(
        waitAt(repo.day(s, r.at.year, r.at.month, r.at.day), r.at),
        isNull,
      );
    }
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
