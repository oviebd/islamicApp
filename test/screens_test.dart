import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunnah/data/location_repository.dart';
import 'package:sunnah/data/amols.dart';
import 'package:sunnah/data/own_amol.dart';
import 'package:sunnah/data/settings.dart';

import 'support.dart';

void main() {
  setUpAll(loadFonts);

  const first = Settings();
  // A long list, with the longest name and an amol on some days only.
  const many = Settings(
    onboarded: true,
    mine: [
      'fasting', 'own-1', 'evening', 'witr', 'own-2', 'rawatib', 'duha', //
      'after',
    ],
    retired: ['tahajjud', 'own-3'],
    own: [
      OwnAmol(
        id: 'own-1',
        name: 'Read two pages of the book my teacher gave me last spring',
        note: 'Start again from the second chapter, slowly, with a pencil.',
        after: null,
      ),
      OwnAmol(id: 'own-2', name: 'Call my mother', days: {5, 7}),
      OwnAmol(id: 'own-3', name: 'Walk after Fajr', after: Prayer.fajr),
    ],
    reminders: {'own-1', 'own-2', 'maghrib'},
  );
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
    'amol-grades': ('/amol/a067', Settings(onboarded: true)),
    'amol-named-source': ('/amol/a053', Settings(onboarded: true)),
    'amol-note': ('/amol/a086', Settings(onboarded: true)),
    'share-long': ('/share/a034', Settings(onboarded: true)),
    'schools-long': ('/schools?amol=a034', Settings(onboarded: true)),
    'day-ramadan': ('/day/2027-02-28', Settings(onboarded: true)),
    'day-eid': ('/day/2027-05-16', Settings(onboarded: true)),
    'today-dated': ('/today', Settings(onboarded: true, mine: ['witr'])),
    'schools': ('/schools', Settings(onboarded: true)),
    'schools-amol': ('/schools?amol=friday', Settings(onboarded: true)),
    'all': ('/all', Settings(onboarded: true)),
    'own-new': ('/own/new', Settings(onboarded: true)),
    'own-edit': ('/own/own-1', many),
    'own-amol': ('/amol/own-1', many),
    'amol-mine': ('/amol/witr', many),
    'today-many': ('/today', many),
    'you-many': ('/you', many),
    'my-amols-many': ('/my-amols', many),
    'centre-many': ('/centre', many),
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
    await tap(find.byKey(const Key('pick-tahajjud')));
    expect(find.textContaining('5 chosen.'), findsOneWidget);
    await shoot(t, 'day-pick-5');
    await tap(find.byKey(const Key('pick-witr')));
    await tap(find.text('Continue'));
    await tap(find.text('Allow reminders'));
    expect(find.text('Your amols for today'), findsOneWidget);
    expect(find.byKey(const Key('amol-duha')), findsOneWidget);
    expect(find.byKey(const Key('amol-tahajjud')), findsOneWidget);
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
    expect(find.text('Your amols for today'), findsOneWidget);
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

  testWidgets('amols: add, swap, reorder, retire, undo, put back', (t) async {
    final store = MemoryStore();
    await openApp(t, store: store, start: '/all');
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    List<String> mine() => SettingsRepository(store).load().mine;
    await t.enterText(find.byKey(const Key('amol-search')), 'siwak');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('open-witr')), findsNothing);
    await tap(find.byKey(const Key('open-a017')));
    expect(find.byKey(const Key('kept')), findsNothing);
    await tap(find.text('Add to my amols'));
    expect(find.byKey(const Key('kept')), findsOneWidget);
    expect(mine(), ['fasting', 'evening', 'witr', 'a017']);
    expect(find.text('On your list. Take out'), findsOneWidget);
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
    await tap(find.byKey(const Key('up-a017')));
    await tap(find.byKey(const Key('down-fasting')));
    expect(mine(), ['evening', 'fasting', 'a017', 'witr']);

    // Going back from a swap leaves everything as it was.
    await tap(find.text('Swap').at(1));
    expect(
      find.text('What takes the place of Monday and Thursday fast?'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('open-witr')), findsNothing);
    await shoot(t, 'day-swap');
    await tap(find.bySemanticsLabel('Back'));
    expect(mine(), ['evening', 'fasting', 'a017', 'witr']);
    await tap(find.text('Swap').at(1));
    await tap(find.byKey(const Key('add-duha')));
    expect(mine(), ['evening', 'duha', 'a017', 'witr']);
    expect(find.text('My amols'), findsOneWidget);

    await tap(find.text('Retire').first);
    expect(mine(), ['duha', 'a017', 'witr']);
    await shoot(t, 'day-retired');
    await tap(find.bySemanticsLabel('Undo'));
    expect(mine(), ['evening', 'duha', 'a017', 'witr']);
    await tap(find.byKey(const Key('back-fasting')));
    expect(mine().last, 'fasting');
    expect(t.takeException(), isNull);
  });

  testWidgets('dated amols: seen in the calendar and on Today, not picked', (
    t,
  ) async {
    const s = Settings(onboarded: true, mine: ['witr']);
    final store = MemoryStore();
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await openApp(t, store: store, settings: s);
    expect(find.text('Special today'), findsOneWidget);
    expect(find.text('First White Day'), findsOneWidget);
    await shoot(t, 'day-today-special');
    await tap(find.bySemanticsLabel(RegExp('Mark White Days fast.* done')));
    expect(store.read('done:2027-01-21'), '["white-days"]');
    await tap(find.byKey(const Key('amol-white-days')));
    expect(find.text('Tirmidhi 761'), findsOneWidget);
    expect(find.textContaining('Tirmidhi 761: al-Albani'), findsOneWidget);
    expect(find.text('Add to my amols'), findsNothing);
    expect(find.text('Done on 1 day in these four weeks.'), findsOneWidget);
    await tap(find.bySemanticsLabel('Back'));

    await tap(find.text('Calendar'));
    await tap(find.byKey(const Key('day-14')));
    expect(find.text('Tirmidhi 761, Bukhari 1979'), findsOneWidget);
    await shoot(t, 'day-calendar-special');
    await tap(find.byKey(const Key('of-day-white-days')));
    expect(find.text('Shows by itself on its days'), findsOneWidget);
    await tap(find.byKey(const Key('its-day')));
    expect(find.text('Amols of this day'), findsOneWidget);
    expect(find.byKey(const Key('of-day-shaban')), findsOneWidget);

    await openApp(t, settings: s, start: '/all');
    expect(find.byKey(const Key('open-white-days')), findsOneWidget);
    expect(find.byKey(const Key('add-white-days')), findsNothing);
    expect(find.byKey(const Key('add-a058')), findsOneWidget);
    await t.enterText(find.byKey(const Key('amol-search')), 'আশুরা');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('open-ashura')), findsOneWidget);
    expect(find.byKey(const Key('open-witr')), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('one fast with two reasons is marked for both', (t) async {
    final store = MemoryStore();
    await openApp(t, store: store);
    expect(find.text('Special today'), findsNothing);
    final star = find.bySemanticsLabel('Mark Thursday and White Day fast done');
    await t.ensureVisible(star);
    await t.tap(star);
    await t.pumpAndSettle();
    expect(store.read('done:2027-01-21'), '["fasting","white-days"]');
    await t.tap(star);
    await t.pumpAndSettle();
    expect(store.read('done:2027-01-21'), '[]');
  });

  testWidgets('Today in Ramadan shows a few, and all on a tap', (t) async {
    await openApp(t, now: DateTime.utc(2027, 2, 28, 15));
    expect(find.text('Special today'), findsOneWidget);
    await shoot(t, 'day-today-ramadan');
    final more = find.textContaining('Show all');
    await t.ensureVisible(more);
    await t.pumpAndSettle();
    await t.tap(more);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('amol-ramadan')), findsOneWidget);
    await shoot(t, 'day-today-ramadan-all');
    expect(t.takeException(), isNull);
  });

  group('every amol page fits a small phone with large text', () {
    for (final a in amols) {
      testWidgets(a.id, (t) async {
        await openApp(
          t,
          start: '/amol/${a.id}',
          settings: const Settings(onboarded: true),
          size: const Size(320, 568),
          textScale: 1.3,
        );
        expect(find.text(a.sources.first), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  });

  testWidgets('own amol: write, mark, track, change, delete', (t) async {
    final store = MemoryStore();
    final phone = FakeReminders(allow: true);
    await openApp(t, store: store, reminders: phone);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Settings saved() => SettingsRepository(store).load();
    await tap(find.byKey(const Key('add-amol')));
    await tap(find.text('Write your own'));
    await tap(find.text('Add to my amols'));
    expect(saved().own, isEmpty, reason: 'it needs a name');
    await t.enterText(find.byKey(const Key('own-name')), '  Read two pages ');
    await t.enterText(find.byKey(const Key('own-note')), 'Before bed');
    await t.pumpAndSettle();
    await tap(find.byKey(const Key('own-day-4')));
    await tap(find.byKey(const Key('own-day-6')));
    await tap(find.byKey(const Key('own-remind')));
    await tap(find.text('At a time'));
    await tap(find.byKey(const Key('hour-more')));
    await tap(find.byKey(const Key('minute-less')));
    expect(find.text('At 21:55'), findsOneWidget);
    await shoot(t, 'day-own-filled');
    await tap(find.text('Add to my amols'));
    final o = saved().own.single;
    expect((o.id, o.name, o.note), ('own-1', 'Read two pages', 'Before bed'));
    expect(o.days, {4, 6});
    expect((o.after, o.clock), (null, '21:55'));
    expect(saved().mine.last, 'own-1');
    expect(
      phone.planned.where((r) => r.title == 'Read two pages').first.at.day,
      21,
    );

    await tap(find.bySemanticsLabel('Back'));
    await tap(find.bySemanticsLabel('Mark Read two pages done'));
    expect(store.read('done:2027-01-21'), '["own-1"]');
    expect(find.text('Yours. Done today'), findsOneWidget);
    await shoot(t, 'day-today-own');
    await tap(find.byKey(const Key('amol-own-1')));
    expect(find.text('Done on 1 day in these four weeks.'), findsOneWidget);
    expect(find.text('Sources'), findsNothing);
    expect(find.text('Report an error'), findsNothing);
    // Saturday 16 January, then Friday the 15th, which is not one of its days.
    await tap(find.byKey(const Key('past-19')));
    await tap(find.byKey(const Key('past-18')));
    expect(store.read('done:2027-01-16'), '["own-1"]');
    expect(store.read('done:2027-01-15'), isNull);
    expect(find.text('Done on 2 days in these four weeks.'), findsOneWidget);
    await t.ensureVisible(find.bySemanticsLabel('Back'));
    await t.pumpAndSettle();
    await shoot(t, 'day-own-tracked');

    await tap(find.text('Edit'));
    await t.enterText(find.byKey(const Key('own-name')), 'Read');
    await t.pumpAndSettle();
    await tap(find.text('Save'));
    expect(saved().own.single.name, 'Read');
    expect(find.text('Read'), findsOneWidget);
    await tap(find.text('Edit'));
    await tap(find.text('Delete this amol'));
    await shoot(t, 'day-own-delete');
    await tap(find.text('Keep it'));
    expect(saved().mine, contains('own-1'));
    await tap(find.text('Delete this amol'));
    await tap(find.text('Delete'));
    expect(saved().mine, ['fasting', 'evening', 'witr']);
    expect(find.text('My amols'), findsOneWidget);
    expect(phone.planned.any((r) => r.title == 'Read'), isFalse);
    expect(store.read('done:2027-01-16'), '["own-1"]');
    expect(t.takeException(), isNull);
  });

  testWidgets('own amol: a phone that refuses reminders is not hidden', (
    t,
  ) async {
    await openApp(t, start: '/own/new', reminders: FakeReminders(says: false));
    final s = find.byKey(const Key('own-remind'));
    await t.ensureVisible(s);
    await t.tap(s);
    await t.pumpAndSettle();
    expect(find.textContaining('this one will not come'), findsOneWidget);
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
    // Tuesday was missed after a start on Monday, so it counts.
    expect(
      find.text('Witr, 3 of 4 days so far. Small and regular.'),
      findsOneWidget,
    );
    await shoot(t, 'day-you-3');
    await tap(find.byKey(const Key('week-witr-0')));
    expect(store.read('done:2027-01-18'), '[]');
    // Days before the first one are not held against anyone.
    expect(
      find.text('Witr, 2 of 3 days so far. Small and regular.'),
      findsOneWidget,
    );
  });

  testWidgets('home widget: a long list sends three that belong to today', (
    t,
  ) async {
    final store = MemoryStore();
    await store.write('done:2027-01-21', '["fasting"]');
    final w = FakeWidgets();
    await openApp(t, store: store, settings: many, widgets: w);
    final data = jsonDecode(w.saved!) as Map<String, dynamic>;
    expect(
      [for (final a in data['amols'] as List) (a as Map)['id']],
      ['own-1', 'evening', 'witr'],
    );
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
