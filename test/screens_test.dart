import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunnah/data/location_repository.dart';
import 'package:sunnah/data/settings.dart';

import 'support.dart';

void main() {
  setUpAll(loadFonts);

  const first = Settings();
  const pages = <String, (String, Settings)>{
    'welcome': ('/welcome', first),
    'location': ('/location', first),
    'timecheck': ('/times-check', first),
    'school': ('/school', first),
    'pick': ('/pick', first),
    'reminders': ('/reminders', first),
    'today': ('/today', Settings(onboarded: true)),
    'prayers': ('/prayers', Settings(onboarded: true)),
    'adjust': ('/adjust', Settings(onboarded: true)),
    'fasting': ('/fasting', Settings(onboarded: true)),
    'voluntary': ('/voluntary', Settings(onboarded: true)),
    'pause': ('/pause', Settings(onboarded: true)),
    'paused': (
      '/today',
      Settings(onboarded: true, pause: Pause(from: '2027-01-21')),
    ),
    'calendar': ('/calendar', Settings(onboarded: true)),
    'day': ('/day/2027-01-22', Settings(onboarded: true)),
    'amol': ('/amol/white-days', Settings(onboarded: true)),
    'amol-long': ('/amol/salawat', Settings(onboarded: true)),
    'schools': ('/schools', Settings(onboarded: true)),
    'schools-amol': ('/schools?amol=friday', Settings(onboarded: true)),
    'all': ('/all', Settings(onboarded: true)),
    'moon': ('/moon', Settings(onboarded: true)),
    'you': ('/you', Settings(onboarded: true)),
    'my-amols': ('/my-amols', Settings(onboarded: true)),
    'centre': ('/centre', Settings(onboarded: true)),
    'settings': ('/settings', Settings(onboarded: true)),
    'sources': ('/sources', Settings(onboarded: true)),
    'report': ('/report?amol=witr', Settings(onboarded: true)),
    'share': ('/share/white-days', Settings(onboarded: true)),
    'sets': ('/zikr', Settings(onboarded: true)),
    'counter': ('/count/evening', Settings(onboarded: true)),
    'counter-long': ('/count/sleep', Settings(onboarded: true)),
    'said': ('/said/evening', Settings(onboarded: true)),
    'free': ('/free', Settings(onboarded: true)),
  };

  group('pictures at the size of the design', () {
    for (final MapEntry(key: name, value: (path, s)) in pages.entries) {
      for (final (look, now) in [('day', afternoon), ('night', evening)]) {
        testWidgets('$name, $look', (t) async {
          await openApp(t, start: path, now: now, settings: s);
          await shoot(t, '$look-$name');
          expect(t.takeException(), isNull);
        });
      }
    }
  });

  group('nothing overflows', () {
    for (final MapEntry(key: name, value: (path, s)) in pages.entries) {
      for (final (label, size, scale) in [
        ('small phone', const Size(320, 568), 1.0),
        ('large phone', const Size(430, 932), 1.0),
        ('large text', const Size(390, 844), 1.3),
      ]) {
        testWidgets('$name on a $label', (t) async {
          await openApp(
            t,
            start: path,
            settings: s,
            size: size,
            textScale: scale,
          );
          expect(t.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('first open leads to Today and is not shown again', (t) async {
    final store = MemoryStore();
    await openApp(t, settings: first, store: store);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    expect(find.text('The Sunnah,\non time'), findsOneWidget);
    await tap(find.text('Begin'));
    await t.enterText(find.byKey(const Key('city-search')), 'dha');
    await t.pumpAndSettle();
    await shoot(t, 'day-location-search');
    expect(find.text('London'), findsNothing);
    await tap(find.byKey(const Key('city-dhaka')));
    await tap(find.text('Continue'));
    expect(find.text('Dhaka, today'), findsOneWidget);
    final before = t.widget<Text>(find.byKey(const Key('check-fajr'))).data;
    await tap(find.text('Not quite'));
    await tap(find.text('North America'));
    expect(
      t.widget<Text>(find.byKey(const Key('check-fajr'))).data,
      isNot(before),
    );
    await tap(find.text('They match'));
    final early = t.widget<Text>(find.byKey(const Key('asr-today'))).data!;
    await tap(find.byKey(const Key('school-hanafi')));
    final late = t.widget<Text>(find.byKey(const Key('asr-today'))).data!;
    expect(late.compareTo(early), greaterThan(0));
    await tap(find.text('Continue'));
    await tap(find.byKey(const Key('pick-duha')));
    expect(find.text('Three is plenty. Drop one to change.'), findsOneWidget);
    await tap(find.byKey(const Key('pick-witr')));
    await tap(find.byKey(const Key('pick-duha')));
    await tap(find.text('Continue'));
    await tap(find.text('Allow reminders'));
    expect(find.text('Your three for today'), findsOneWidget);
    expect(find.byKey(const Key('amol-duha')), findsOneWidget);
    expect(find.byKey(const Key('amol-witr')), findsNothing);
    final saved = SettingsRepository(store).load();
    expect(saved.onboarded, isTrue);
    expect(saved.city.id, 'dhaka');
  });

  testWidgets('location: found', (t) async {
    await openApp(t, settings: first, start: '/location');
    await t.tap(find.byKey(const Key('locate')));
    await t.pumpAndSettle();
    expect(find.textContaining('You are near'), findsOneWidget);
    await shoot(t, 'day-location-found');
  });

  testWidgets('location: refused', (t) async {
    await openApp(
      t,
      settings: first,
      start: '/location',
      place: const PlaceRefused(),
    );
    await t.tap(find.byKey(const Key('locate')));
    await t.pumpAndSettle();
    expect(find.text('No problem. Pick your city below.'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('zikr: count, undo, move on, finish, marked on Today', (t) async {
    final store = MemoryStore();
    await openApp(t, store: store);
    Future<void> tap(Finder f) async {
      await t.tap(f);
      await t.pumpAndSettle();
    }

    String count() => t.widget<Text>(find.byKey(const Key('count'))).data!;

    await tap(find.text('Evening adhkar'));
    expect(find.text('1 of 6'), findsOneWidget);
    await tap(find.byKey(const Key('moon')));
    expect(find.text('Full'), findsOneWidget);
    // Full moves on by itself.
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('2 of 6'), findsOneWidget);
    await tap(find.text('Next'));
    await tap(find.byKey(const Key('moon')));
    expect(count(), '1');
    expect(find.text('2 more'), findsOneWidget);
    await tap(find.text('Undo one'));
    expect(count(), '0');
    await tap(find.byKey(const Key('moon')));
    // Leaving keeps the count.
    await tap(find.bySemanticsLabel('Back'));
    expect(find.text('2 of 6 said, carry on'), findsOneWidget);
    await tap(find.text('Evening adhkar'));
    expect(count(), '1');
    for (var i = 0; i < 3; i++) {
      await tap(find.text('Next'));
    }
    for (var i = 0; i < 42; i++) {
      await t.tap(find.byKey(const Key('moon')));
      await t.pump();
    }
    await t.pumpAndSettle();
    expect(find.text('58 more'), findsOneWidget);
    await shoot(t, 'day-counter-42');
    await tap(find.text('Finish'));
    expect(find.text('Evening adhkar, said'), findsOneWidget);
    await tap(find.text('Back to Today'));
    expect(find.text('Said for today'), findsOneWidget);
    await tap(find.text('Zikr'));
    expect(find.text('Say it again'), findsOneWidget);
    await shoot(t, 'day-sets-done');
    await tap(find.byKey(const Key('free')));
    for (var i = 0; i < 12; i++) {
      await t.tap(find.byKey(const Key('beads')));
      await t.pump();
    }
    await t.pumpAndSettle();
    expect(find.text('12 today'), findsOneWidget);
    await shoot(t, 'day-free-12');
    expect(t.takeException(), isNull);
  });

  testWidgets('fasting: keep it, alarm, and the reminders follow', (t) async {
    final phone = FakeReminders(allow: true);
    final store = MemoryStore();
    await openApp(t, store: store, reminders: phone);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    expect(phone.planned.first.title, 'Maghrib, 16:33');
    expect(phone.planned.first.body, 'Time to break your fast');
    expect(phone.planned.any((r) => r.title == 'Suhoor'), isFalse);
    await tap(find.text('Thursday and White Day fast'));
    expect(find.text('Thursday and White Day'), findsOneWidget);
    await tap(find.byKey(const Key('keep')));
    await tap(find.byKey(const Key('suhoor')));
    await tap(find.text('60'));
    final suhoor = phone.planned.firstWhere((r) => r.title == 'Suhoor');
    expect((suhoor.at.day, suhoor.at.hour, suhoor.at.minute), (22, 5, 14));
    await tap(find.bySemanticsLabel('Back'));
    expect(find.text('Kept today, both days counted'), findsOneWidget);
    // A tapped reminder opens its screen, with Today behind it.
    phone.tapped!('/count/evening');
    await t.pumpAndSettle();
    expect(find.text('1 of 6'), findsOneWidget);
    await tap(find.bySemanticsLabel('Back'));
    expect(find.text('Your three for today'), findsOneWidget);
  });

  testWidgets('pause: fasts and prayers rest, zikr stays, one tap ends it', (
    t,
  ) async {
    final phone = FakeReminders(allow: true);
    await openApp(t, reminders: phone);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.text('You'));
    await tap(find.text('Pause'));
    await tap(find.text('Travel'));
    await tap(find.text('3 days'));
    await tap(find.text('Start pause'));
    expect(find.text('Resting while you are paused'), findsNWidgets(2));
    expect(find.text('Maghrib in'), findsOneWidget);
    await tap(find.bySemanticsLabel('Mark Witr done'));
    expect(find.text('Resting while you are paused'), findsNWidgets(2));
    expect(
      phone.planned.where((r) => r.at.day == 21 && r.body.contains('fast')),
      isEmpty,
    );
    await tap(find.text('End pause'));
    expect(find.text('Iftar in'), findsOneWidget);
  });

  testWidgets('calendar: choose, silence, open, walk the days', (t) async {
    final phone = FakeReminders(allow: true);
    await openApp(t, start: '/calendar', reminders: phone);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    expect(find.text('Sha’ban 1448'), findsOneWidget);
    expect(find.text('Ramadan from 8 February'), findsOneWidget);
    expect(find.text('Thursday and White Day fast'), findsOneWidget);
    await tap(find.byKey(const Key('day-14')));
    expect(find.text('White Day fast and Friday'), findsOneWidget);
    bool eve() => phone.planned.any((r) => r.at.day == 21 && r.at.hour == 17);
    expect(eve(), isTrue);
    await tap(find.byKey(const Key('day-remind')));
    expect(eve(), isFalse);
    await tap(find.bySemanticsLabel('Next month'));
    expect(find.text('Ramadan 1448'), findsOneWidget);
    expect(find.text('Ramadan, day 1'), findsOneWidget);
    await shoot(t, 'day-calendar-ramadan');
    await tap(find.bySemanticsLabel('Next month'));
    expect(find.text('Eid al-Fitr'), findsOneWidget);
    await tap(find.text('Open this day'));
    expect(find.text('Iftar'), findsNothing);
    await shoot(t, 'day-day-eid');
    await tap(find.bySemanticsLabel('Previous day'));
    expect(find.text('Iftar'), findsOneWidget);
    await tap(find.bySemanticsLabel('Back'));
    expect(find.text('Ramadan 1448'), findsOneWidget);
    await tap(find.text('Coming up'));
    expect(find.text('Thursday and White Day fast'), findsOneWidget);
    await shoot(t, 'day-coming-up');
    expect(t.takeException(), isNull);
  });

  testWidgets('amols: find one, swap it in, reorder, retire', (t) async {
    final store = MemoryStore();
    await openApp(t, store: store, start: '/all');
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    List<String> three() => SettingsRepository(store).load().three;
    await t.enterText(find.byKey(const Key('amol-search')), 'arafah');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('open-witr')), findsNothing);
    await tap(find.byKey(const Key('open-arafah')));
    await tap(find.text('Add to my three'));
    expect(find.text('Which one rests?'), findsOneWidget);
    await shoot(t, 'day-swap');
    await tap(find.byKey(const Key('rest-witr')));
    expect(three(), ['fasting', 'evening', 'arafah']);
    expect(find.text('In your three. Take out'), findsOneWidget);
    await tap(find.bySemanticsLabel('Back'));
    await t.enterText(find.byKey(const Key('amol-search')), 'zzz');
    await t.pumpAndSettle();
    await tap(find.text('Clear the search'));
    expect(find.byKey(const Key('open-evening')), findsOneWidget);

    await openApp(
      t,
      store: store,
      settings: SettingsRepository(store).load(),
      start: '/my-amols',
    );
    await tap(find.byKey(const Key('up-arafah')));
    expect(three(), ['fasting', 'arafah', 'evening']);
    await tap(find.text('Retire').first);
    expect(three(), ['arafah', 'evening']);
    expect(find.text('Add an amol'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('settings change what they should', (t) async {
    final store = MemoryStore();
    await openApp(t, store: store, start: '/settings');
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    expect(find.text('Today is 13 Sha’ban'), findsOneWidget);
    await tap(find.byKey(const Key('hijri-less')));
    expect(find.text('Today is 12 Sha’ban'), findsOneWidget);
    await tap(find.byKey(const Key('hijri-less')));
    expect(find.text('−1'), findsOneWidget);
    await tap(find.byKey(const Key('vibrate')));
    await tap(find.text('Night'));
    final s = SettingsRepository(store).load();
    expect((s.hijriShift, s.vibrate, s.look), (-1, false, Look.night));
    await tap(find.text('City'));
    await tap(find.byKey(const Key('city-dhaka')));
    await tap(find.text('Continue'));
    expect(find.text('Dhaka'), findsOneWidget);
  });

  testWidgets('week: stars of past days can be corrected', (t) async {
    final store = MemoryStore();
    await openApp(t, store: store, start: '/you');
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    expect(find.text('18 to 24 January'), findsOneWidget);
    expect(find.text('A new week. One small thing is enough.'), findsOneWidget);
    for (final i in [0, 1, 3]) {
      await tap(find.byKey(Key('week-witr-$i')));
    }
    // Friday has not come yet, and Tuesday is no fasting day.
    await tap(find.byKey(const Key('week-witr-4')));
    await tap(find.byKey(const Key('week-fasting-1')));
    expect(store.read('done:2027-01-22'), isNull);
    expect(store.read('done:2027-01-18'), '["witr"]');
    expect(store.read('done:2027-01-21'), '["witr"]');
    expect(
      find.text('Witr, 3 of 4 days so far. Small and regular.'),
      findsOneWidget,
    );
    await shoot(t, 'day-you-3');
    await tap(find.byKey(const Key('week-witr-0')));
    expect(store.read('done:2027-01-18'), '[]');
  });

  testWidgets('reminder centre: next one, test, and a phone that refuses', (
    t,
  ) async {
    final phone = FakeReminders(allow: true);
    await openApp(t, start: '/centre', reminders: phone);
    expect(find.text('Maghrib, 16:33'), findsOneWidget);
    await t.tap(find.text('Send a test'));
    await t.pumpAndSettle();
    expect(phone.tests, 1);
    await openApp(t, start: '/centre', reminders: FakeReminders());
    expect(
      find.text('Your phone does not allow reminders yet'),
      findsOneWidget,
    );
    await t.tap(find.text('Allow reminders'));
    await t.pumpAndSettle();
    expect(find.text('Send a test'), findsOneWidget);
  });

  testWidgets('schools: the shadow lights the times one by one', (t) async {
    await openApp(t, start: '/schools');
    expect(find.text('14:10'), findsNWidgets(4));
    final slider = find.byType(Slider);
    await t.drag(slider, const Offset(-300, 0));
    await t.pumpAndSettle();
    expect(find.text('14:10'), findsNWidgets(3));
    await t.drag(slider, const Offset(400, 0));
    await t.pumpAndSettle();
    await shoot(t, 'day-schools-late');
    expect(t.takeException(), isNull);
  });

  testWidgets('moon: move the night, and play it', (t) async {
    await openApp(t, start: '/moon', now: evening);
    expect(t.widget<Text>(find.byKey(const Key('moon-clock'))).data, '20:30');
    await t.drag(find.byType(Slider), const Offset(300, 0));
    await t.pumpAndSettle();
    await shoot(t, 'night-moon-late');
    final late = t.widget<Text>(find.byKey(const Key('moon-clock'))).data;
    expect(late, isNot('20:30'));
    await t.tap(find.byKey(const Key('play')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('report and share go to the phone', (t) async {
    final share = FakeShare();
    await openApp(t, start: '/report?amol=witr', share: share);
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect(share.sent, isEmpty, reason: 'nothing chosen yet');
    await t.tap(find.text('The time'));
    await t.pumpAndSettle();
    await t.tap(find.text('Send'));
    await t.pumpAndSettle();
    expect(find.text('Thank you'), findsOneWidget);
    expect(share.sent.single, contains('About: Witr'));
    expect(share.sent.single, contains('Bukhari 998'));
  });

  testWidgets('home widget: a tapped star arrives, and new data goes out', (
    t,
  ) async {
    final store = MemoryStore();
    await store.write('done:2027-01-20', '["witr"]');
    final w = FakeWidgets([
      (day: '2027-01-21', id: 'witr'),
      (day: '2027-01-20', id: 'evening'),
    ]);
    await openApp(t, store: store, widgets: w);
    expect(find.text('Prayed. Sleep well'), findsOneWidget);
    expect(store.read('done:2027-01-20'), '["witr","evening"]');
    Map<String, dynamic> data() => jsonDecode(w.saved!) as Map<String, dynamic>;
    final events = (data()['events'] as List).cast<Map<String, dynamic>>();
    expect(events, hasLength(24));
    expect(
      [
        for (final e in events.take(4))
          (e['lead'], e['name'], e['hijri'], e['light']),
      ],
      [
        ('Iftar in', 'Maghrib 16:33', '13 Sha’ban', true),
        ('Isha in', 'Isha 18:02', '14 Sha’ban', false),
        ('Suhoor ends in', 'Fajr 06:14', '14 Sha’ban', false),
        ('Sunrise in', 'Sunrise 07:53', '14 Sha’ban', false),
      ],
    );
    expect(
      [for (final a in data()['amols'] as List) (a as Map)['done']],
      [false, false, true],
    );
    await t.tap(find.bySemanticsLabel('Mark Evening adhkar done'));
    await t.pumpAndSettle();
    expect(
      [for (final a in data()['amols'] as List) (a as Map)['done']],
      [false, true, true],
    );
  });

  testWidgets('Today: tick, alarm, look, prayer times, adjust, back', (
    t,
  ) async {
    await openApp(t);
    Future<void> tap(Finder f) async {
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.bySemanticsLabel('Mark Evening adhkar done'));
    expect(find.text('Said for today'), findsOneWidget);
    await tap(find.byKey(const Key('alarm')));
    expect(find.text('Alarm 05:29'), findsOneWidget);
    await tap(find.byKey(const Key('look')));
    await shoot(t, 'night-today-afternoon');
    await tap(find.byKey(const Key('countdown')));
    expect(find.text('Prayer times'), findsOneWidget);
    await tap(find.text('Adjust'));
    await tap(find.byKey(const Key('fajr-more')));
    await tap(find.byKey(const Key('fajr-more')));
    expect(find.text('+2 min from 06:15'), findsOneWidget);
    await tap(find.bySemanticsLabel('Back').last);
    expect(find.text('06:17'), findsOneWidget);
    await tap(find.text('Month'));
    await shoot(t, 'night-prayers-month');
    await tap(find.bySemanticsLabel('Back').last);
    // The alarm and tomorrow's suhoor follow the adjusted Fajr.
    expect(find.text('Alarm 05:31'), findsOneWidget);
  });
}
