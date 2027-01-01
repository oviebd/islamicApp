import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunnah/data/cities.dart';
import 'package:sunnah/data/location_repository.dart';
import 'package:sunnah/data/prayers.dart';
import 'package:sunnah/data/reminders.dart';
import 'package:sunnah/data/quran.dart';
import 'package:sunnah/data/settings.dart';

import 'pages.dart';
import 'support.dart';

void main() {
  setUpAll(loadFonts);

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
    expect(find.text('Dhaka, today, 13 Sha’ban 1448'), findsOneWidget);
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
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    String count() => t.widget<Text>(find.byKey(const Key('count'))).data!;

    await tap(
      find.descendant(
        of: find.byKey(const Key('amol-evening')),
        matching: find.text('Evening dhikr'),
      ),
    );
    expect(find.text('1 of 8'), findsOneWidget);
    await tap(find.byKey(const Key('count-one')));
    expect(find.text('Full'), findsOneWidget);
    // Full moves on by itself.
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('2 of 8'), findsOneWidget);
    // Back to the one before, still full, and forward again.
    await tap(find.byKey(const Key('previous')));
    expect(find.text('1 of 8'), findsOneWidget);
    expect(count(), '1');
    expect(find.byKey(const Key('previous')), findsNothing);
    await tap(find.text('Next'));
    await tap(find.text('Next'));
    await tap(find.byKey(const Key('count-one')));
    expect(count(), '1');
    await tap(find.text('Undo one'));
    expect(count(), '0');
    await tap(find.byKey(const Key('count-one')));
    // Leaving keeps the count.
    await tap(find.bySemanticsLabel('Back'));
    expect(find.text('2 of 8 said, carry on'), findsOneWidget);
    await tap(
      find.descendant(
        of: find.byKey(const Key('amol-evening')),
        matching: find.text('Evening dhikr'),
      ),
    );
    expect(count(), '1');
    for (var i = 0; i < 5; i++) {
      await tap(find.text('Next'));
    }
    for (var i = 0; i < 42; i++) {
      await t.tap(find.byKey(const Key('count-one')));
      await t.pump();
    }
    await t.pumpAndSettle();
    expect(find.text('58 more'), findsOneWidget);
    await shoot(t, 'day-counter-42');
    await tap(find.text('Finish'));
    expect(find.text('Evening dhikr completed'), findsOneWidget);
    await tap(find.text('Back to Today'));
    expect(find.text('Said for today'), findsOneWidget);
    await tap(find.byKey(const Key('tab-/dua')));
    await tap(find.text('Dhikr'));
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

    expect(phone.planned.first.title, 'Maghrib, 4:33\u00A0PM');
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
    expect(find.text('1 of 8'), findsOneWidget);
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
    expect(find.text('Paused for now'), findsNWidgets(2));
    expect(find.textContaining('Maghrib in'), findsOneWidget);
    await tap(find.bySemanticsLabel('Mark Witr done'));
    expect(find.text('Paused for now'), findsNWidgets(2));
    expect(
      phone.planned.where((r) => r.at.day == 21 && r.body.contains('fast')),
      isEmpty,
    );
    await tap(find.text('End pause'));
    expect(find.textContaining('Iftar in'), findsOneWidget);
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
    // The chosen day, and the list of the month.
    expect(find.text('Eid al-Fitr'), findsNWidgets(2));
    expect(find.text('Special in Shawwal'), findsOneWidget);
    await tap(find.text('Open this day'));
    expect(find.text('Iftar'), findsNothing);
    await shoot(t, 'day-day-eid');
    await tap(find.bySemanticsLabel('Previous day'));
    // In the card, and in the plan of a fast day.
    expect(find.text('Iftar'), findsNWidgets(2));
    await tap(find.bySemanticsLabel('Back'));
    expect(find.text('Ramadan 1448'), findsOneWidget);
    await tap(find.text('Coming up'));
    // Only the special days, until the weekly ones are asked for.
    expect(find.text('Monday fast'), findsNothing);
    expect(find.textContaining('White Days fast'), findsWidgets);
    await shoot(t, 'day-coming-up');
    await tap(find.byKey(const Key('weekly-too')));
    expect(find.text('Monday fast'), findsWidgets);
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
    expect(find.text('On your list. Remove'), findsOneWidget);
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
    await tap(find.text('Replace').at(1));
    expect(
      find.text('Choose what replaces Monday and Thursday fast'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('open-witr')), findsNothing);
    await shoot(t, 'day-swap');
    await tap(find.bySemanticsLabel('Back'));
    expect(mine(), ['evening', 'fasting', 'a017', 'witr']);
    await tap(find.text('Replace').at(1));
    await tap(find.byKey(const Key('add-duha')));
    expect(mine(), ['evening', 'duha', 'a017', 'witr']);
    expect(find.text('My amols'), findsOneWidget);

    await tap(find.text('Remove').first);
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
    expect(find.textContaining('Special · First White Day'), findsOneWidget);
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
    expect(find.byKey(const Key('add-a058')), findsNothing);
    expect(find.byKey(const Key('add-a008')), findsOneWidget);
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
    expect(find.textContaining('Special · '), findsWidgets);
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
    expect(find.text('At 9:55\u00A0PM'), findsOneWidget);
    await shoot(t, 'day-own-filled');
    await tap(find.text('Add to my amols'));
    final o = saved().own.single;
    expect((o.id, o.name, o.note), ('own-1', 'Read two pages', 'Before bed'));
    expect(o.days, {4, 6});
    expect((o.after, o.clock), (null, '9:55\u00A0PM'));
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

  testWidgets('the first open shows the Hijri date and lets it be set', (
    t,
  ) async {
    final store = MemoryStore();
    final dhaka = cities.firstWhere((c) => c.id == 'dhaka');
    await openApp(
      t,
      store: store,
      start: '/times-check',
      settings: Settings(city: dhaka),
    );
    final before = t.widget<Text>(find.byKey(const Key('hijri-today'))).data;
    final more = find.byKey(const Key('hijri-more'));
    await t.ensureVisible(more);
    await t.tap(more);
    await t.pumpAndSettle();
    final after = t.widget<Text>(find.byKey(const Key('hijri-today'))).data;
    expect(after, isNot(before));
    expect(SettingsRepository(store).load().hijriShift, 0);
  });

  testWidgets('settings change what they should', (t) async {
    final store = MemoryStore();
    await openApp(t, store: store, start: '/settings');
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    expect(find.text('13 Sha’ban 1448'), findsOneWidget);
    await tap(find.byKey(const Key('hijri-less')));
    expect(find.text('12 Sha’ban 1448'), findsOneWidget);
    await tap(find.byKey(const Key('hijri-less')));
    // One day is the limit.
    expect(find.text('12 Sha’ban 1448'), findsOneWidget);
    await tap(find.byKey(const Key('vibrate')));
    await tap(find.text('Night'));
    final s = SettingsRepository(store).load();
    expect((s.hijriShift, s.vibrate, s.look), (-1, false, Look.night));
    await tap(find.text('City'));
    await tap(find.byKey(const Key('city-dhaka')));
    await tap(find.text('Continue'));
    expect(find.text('Dhaka'), findsOneWidget);
  });

  testWidgets('language: chosen at the first open, and changed on You', (
    t,
  ) async {
    final store = MemoryStore();
    await openApp(t, settings: first, store: store);
    await t.tap(find.text('বাংলা'));
    await t.pumpAndSettle();
    expect(find.text('The Sunnah,\non time'), findsNothing);
    expect(SettingsRepository(store).load().language, AppLanguage.bangla);

    await openApp(t, store: store, start: '/you');
    await t.ensureVisible(find.text('English'));
    await t.tap(find.text('English'));
    await t.pumpAndSettle();
    expect(SettingsRepository(store).load().language, AppLanguage.english);
    expect(find.text('This week'), findsOneWidget);

    await openApp(t, store: store, start: '/settings');
    expect(find.text('Language'), findsNothing);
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
    expect(find.text('Maghrib, 4:33\u00A0PM'), findsOneWidget);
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

  testWidgets('jamaah: from Reminders to a time, and back to its switch', (
    t,
  ) async {
    final phone = FakeReminders(allow: true), store = MemoryStore();
    await openApp(
      t,
      start: '/centre',
      reminders: phone,
      store: store,
      settings: const Settings(onboarded: true, reminders: {}),
    );
    Future<void> tap(String key) async {
      final f = find.byKey(Key(key));
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('remind-before-asr');
    expect(phone.planned.first.title, 'Asr in 20 min');
    await tap('early-lead-30');
    expect(phone.planned.first.title, 'Asr in 30 min');
    await tap('remind-before-asr');
    expect(phone.planned, isEmpty);

    await tap('set-jamaah-isha');
    await tap('jamaah-isha-fixed');
    expect(phone.planned.first.title, 'Isha jamaah in 20 min');
    final before = phone.planned.first.at;
    await tap('jamaah-isha-more');
    expect(phone.planned.first.at.difference(before).inMinutes, 5);
    await tap('jamaah-asr-fixed');
    for (var i = 0; i < 40; i++) {
      await tap('jamaah-asr-more');
    }
    expect(find.textContaining('Outside the time of Asr'), findsOneWidget);
    await shoot(t, 'day-adjust-jamaah-late');
    await tap('jamaah-asr-none');
    final back = find.bySemanticsLabel('Back').last;
    await t.ensureVisible(back);
    await t.pumpAndSettle();
    await t.tap(back);
    await t.pumpAndSettle();
    await shoot(t, 'day-centre-early');
    await tap('jamaah-lead-10');
    expect(phone.planned.first.title, 'Isha jamaah in 10 min');
    expect(
      t.widget<Text>(find.byKey(const Key('next-reminder'))).data,
      startsWith('At 6:'),
    );
    await shoot(t, 'day-centre-leads');
    await tap('remind-jamaah-isha');
    expect(phone.planned, isEmpty);
    expect(SettingsRepository(store).load().jamaah.keys.single.name, 'isha');
  });

  testWidgets('suhoor and iftar stand on Today and on every day', (t) async {
    final card = find.byKey(const Key('fast-times'));
    Finder inCard(String s) =>
        find.descendant(of: card, matching: find.text(s, findRichText: true));
    // Without any fast on the list.
    const s = Settings(onboarded: true, mine: ['witr']);
    await openApp(t, settings: s);
    expect(inCard('6:15\u00A0AM'), findsOneWidget);
    expect(inCard('4:33\u00A0PM'), findsOneWidget);
    expect(inCard('Tomorrow'), findsNothing);
    await openApp(t, settings: s, now: evening);
    expect(inCard('Tomorrow'), findsOneWidget);
    expect(inCard('6:14\u00A0AM'), findsOneWidget);
    expect(inCard('4:35\u00A0PM'), findsOneWidget);
    // After midnight the coming day is today.
    await openApp(t, settings: s, now: DateTime.utc(2027, 1, 22, 2));
    expect(inCard('Tomorrow'), findsNothing);
    expect(inCard('6:14\u00A0AM'), findsOneWidget);
    // Eid al-Adha, from the evening before.
    await openApp(t, settings: s, now: DateTime.utc(2027, 5, 15, 22));
    expect(inCard('No fasting tomorrow'), findsOneWidget);
    await openApp(t, settings: s, now: DateTime.utc(2027, 5, 16, 12));
    expect(inCard('No fasting today'), findsOneWidget);
    await openApp(t, settings: s, start: '/day/2027-05-16');
    expect(inCard('No fasting on this day'), findsOneWidget);
    await openApp(t, settings: s, start: '/day/2027-01-22');
    expect(inCard('6:14\u00A0AM'), findsOneWidget);
    // A pause hides fasting.
    await openApp(
      t,
      settings: s.copyWith(pause: () => const Pause(from: '2027-01-21')),
    );
    expect(card, findsNothing);
  });

  testWidgets('schools: the shadow lights the times one by one', (t) async {
    await openApp(t, start: '/schools');
    expect(find.text('2:10\u00A0PM'), findsNWidgets(4));
    final slider = find.byType(Slider);
    await t.drag(slider, const Offset(-300, 0));
    await t.pumpAndSettle();
    expect(find.text('2:10\u00A0PM'), findsNWidgets(3));
    await t.drag(slider, const Offset(400, 0));
    await t.pumpAndSettle();
    await shoot(t, 'day-schools-late');
    expect(t.takeException(), isNull);
  });

  testWidgets('moon: move the night, and play it', (t) async {
    await openApp(t, start: '/moon', now: evening);
    expect(
      t.widget<Text>(find.byKey(const Key('moon-clock'))).data,
      '8:30\u00A0PM',
    );
    await t.drag(find.byType(Slider), const Offset(300, 0));
    await t.pumpAndSettle();
    await shoot(t, 'night-moon-late');
    final late = t.widget<Text>(find.byKey(const Key('moon-clock'))).data;
    expect(late, isNot('8:30\u00A0PM'));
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
    expect(find.text('Witr prayed'), findsOneWidget);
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
        ('Iftar in', 'Maghrib 4:33\u00A0PM', '13 Sha’ban', true),
        ('Isha in', 'Isha 6:02\u00A0PM', '14 Sha’ban', false),
        ('Suhoor ends in', 'Fajr 6:14\u00A0AM', '14 Sha’ban', false),
        ('Sunrise in', 'Sunrise 7:53\u00A0AM', '14 Sha’ban', false),
      ],
    );
    expect(
      [for (final a in data()['amols'] as List) (a as Map)['done']],
      [false, false, true],
    );
    await t.ensureVisible(find.bySemanticsLabel('Mark Evening dhikr done'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Mark Evening dhikr done'));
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
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.bySemanticsLabel('Mark Evening dhikr done'));
    expect(find.text('Said for today'), findsOneWidget);
    await tap(find.byKey(const Key('alarm')));
    expect(find.text('Alarm 5:29\u00A0AM'), findsOneWidget);
    await tap(find.byKey(const Key('look')));
    await shoot(t, 'night-today-afternoon');
    await tap(find.byKey(const Key('countdown')));
    expect(t.widget<Text>(find.byKey(const Key('now'))).data, 'Asr');
    await t.ensureVisible(find.text('Adjust times'));
    await t.pumpAndSettle();
    await tap(find.text('Adjust times'));
    await tap(find.byKey(const Key('fajr-more')));
    await tap(find.byKey(const Key('fajr-more')));
    expect(find.text('+2 min from 6:15\u00A0AM'), findsOneWidget);
    await tap(find.bySemanticsLabel('Back').last);
    // In the list, and in the suhoor card above it.
    expect(find.text('6:17\u00A0AM'), findsNWidgets(2));
    await t.ensureVisible(find.text('Month'));
    await t.pumpAndSettle();
    await tap(find.text('Month'));
    await shoot(t, 'night-prayers-month');
    await tap(find.byKey(const Key('tab-/today')));
    // The alarm and tomorrow's suhoor follow the adjusted Fajr.
    expect(find.text('Alarm 5:31\u00A0AM'), findsOneWidget);
  });

  testWidgets('calendar: Ramadan is named in Sha’ban, not in Rajab', (t) async {
    await openApp(t, start: '/calendar', now: DateTime.utc(2026, 12, 21, 12));
    expect(find.text('Rajab 1448'), findsOneWidget);
    expect(find.textContaining('Ramadan'), findsNothing);
    expect(find.text('10 December to 8 January'), findsOneWidget);
  });

  testWidgets('calendar: the day turns at Maghrib, as on Today', (t) async {
    // In London on this day Maghrib is at 4:33 PM.
    for (final (now, day, line) in [
      (afternoon, '13 Sha’ban', 'Thursday 21 January'),
      (evening, '14 Sha’ban', 'Thursday night, 21 January'),
      // After midnight and before Fajr, the plain date has caught up.
      (DateTime.utc(2027, 1, 22, 2), '14 Sha’ban', 'Friday 22 January'),
    ]) {
      await openApp(t, now: now);
      expect(find.text('$day 1448'), findsOneWidget);
      await openApp(t, start: '/calendar', now: now);
      expect(find.text(day), findsOneWidget, reason: '$now');
      expect(find.text(line), findsOneWidget, reason: '$now');
    }
    // On the last evening of a month, the next month is shown.
    await openApp(t, start: '/calendar', now: DateTime.utc(2027, 2, 7, 20, 30));
    expect(find.text('Ramadan 1448'), findsOneWidget);
    // The plain list still says tomorrow.
    await t.tap(find.text('Coming up'));
    await t.pumpAndSettle();
    expect(find.textContaining('Tomorrow'), findsWidgets);
  });

  testWidgets('an amol shows the words to say, and how often', (t) async {
    await openApp(t, start: '/amol/a041');
    expect(find.text('What to say'), findsOneWidget);
    expect(find.text('Subhan Allah · 33 times'), findsOneWidget);
    expect(find.text('Allahu akbar · 34 times'), findsOneWidget);
    expect(find.textContaining('no fixed words'), findsNothing);

    await openApp(t, start: '/amol/hour');
    expect(find.textContaining('no fixed words'), findsOneWidget);
    expect(find.text('Good in both worlds'), findsOneWidget);

    // Nothing to say belongs to this one.
    await openApp(t, start: '/amol/a017');
    expect(find.text('What to say'), findsNothing);
  });

  testWidgets('prayer duas are in the Dua tab and its search', (t) async {
    await openApp(t, start: '/dua');
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.byKey(const Key('group-in-the-prayer')));
    expect(find.text('18 duas'), findsOneWidget);
    await tap(find.byKey(const Key('dua-q-fatiha')));
    expect(find.textContaining(ayahMark(7)), findsOneWidget);
    await shoot(t, 'day-dua-fatiha');
    await tap(find.bySemanticsLabel('Back'));
    await tap(find.bySemanticsLabel('Back'));
    await t.enterText(find.byKey(const Key('dua-search')), 'tashahhud');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('dua-p-tashahhud')), findsOneWidget);
  });

  testWidgets('dua: search, read, save, share, find it again', (t) async {
    final store = MemoryStore(), share = FakeShare();
    await openApp(t, store: store, share: share);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.byKey(const Key('tab-/dua')));
    expect(find.text('Dua of the day'), findsOneWidget);
    expect(find.text('Saved'), findsNothing);
    await t.enterText(find.byKey(const Key('dua-search')), 'rain');
    await t.pumpAndSettle();
    await shoot(t, 'day-dua-search');
    await tap(find.byKey(const Key('dua-rain')));
    expect(find.text('Bukhari 1032'), findsOneWidget);
    expect(find.textContaining('ask an alem'), findsNothing);
    await tap(find.text('Save'));
    expect(find.text('Saved. Remove'), findsOneWidget);
    expect(SettingsRepository(store).load().savedDuas, ['rain']);
    await tap(find.bySemanticsLabel('Share'));
    expect(share.sent.single, contains('Bukhari 1032'));
    await tap(find.bySemanticsLabel('Back'));
    await t.enterText(find.byKey(const Key('dua-search')), '');
    await t.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    await tap(find.byKey(const Key('dua-rain')));
    await tap(find.text('Saved. Remove'));
    expect(SettingsRepository(store).load().savedDuas, isEmpty);
    await tap(find.text('Report an error'));
    await tap(find.text('The translation'));
    await tap(find.text('Send'));
    expect(share.sent.last, contains('About: When it rains'));
  });

  testWidgets('the tabs make room for the keyboard', (t) async {
    await openApp(t, start: '/dua');
    final tab = find.byKey(const Key('tab-/today'));
    double screen() => t.view.physicalSize.height / t.view.devicePixelRatio;
    expect(t.getBottomLeft(tab).dy, lessThan(screen()));

    t.view.viewInsets = FakeViewPadding(bottom: 300 * t.view.devicePixelRatio);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    expect(t.getTopLeft(tab).dy, greaterThanOrEqualTo(screen() - 300));

    t.view.resetViewInsets();
    await t.pumpAndSettle();
    await t.tap(tab);
    await t.pumpAndSettle();
    expect(find.text('Your amols for today'), findsOneWidget);
  });

  testWidgets('prayer: from now to the last step and the dhikr', (t) async {
    await openApp(t, start: '/prayers');
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.text('How to pray Asr'));
    expect(find.text('2:10\u00A0PM to 4:33\u00A0PM'), findsOneWidget);
    await tap(find.text('Show me step by step'));
    expect(find.text('Step 1 of 14'), findsOneWidget);
    for (var i = 2; i <= 14; i++) {
      await tap(find.text('Next'));
      expect(find.text('Step $i of 14'), findsOneWidget);
      await shoot(t, 'day-how-$i');
    }
    expect(find.text('Next'), findsNothing);
    await tap(find.text('Previous'));
    expect(find.text('Step 13 of 14'), findsOneWidget);
    await tap(find.text('Next'));
    await tap(find.text('Dhikr after it'));
    expect(find.text('1 of 6'), findsOneWidget);
    await tap(find.bySemanticsLabel('Back'));
    expect(find.text('Show me step by step'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('prayer: finding one by its name', (t) async {
    await openApp(t, start: '/prayers');
    await t.ensureVisible(find.byKey(const Key('all-prayers')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('all-prayers')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('guide-fajr')), findsOneWidget);
    expect(find.byKey(const Key('guide-forgetting')), findsOneWidget);
    final field = find.byKey(const Key('prayer-search'));
    Future<void> type(String s) async {
      await t.enterText(
        find.descendant(of: field, matching: find.byType(TextField)),
        s,
      );
      await t.pumpAndSettle();
    }

    await type('zzz');
    expect(find.textContaining('Nothing found.'), findsOneWidget);
    await type('funeral');
    expect(find.byKey(const Key('guide-janazah')), findsOneWidget);
    expect(find.byKey(const Key('guide-fajr')), findsNothing);
    await shoot(t, 'day-guides-found');
    await t.tap(find.byKey(const Key('guide-absent')));
    await t.pumpAndSettle();
    expect(find.text('Show me step by step'), findsOneWidget);
    expect(find.text('Takbirs'), findsWidgets);
    await t.tap(find.bySemanticsLabel('Back'));
    await t.pumpAndSettle();
    // The search is still there on the way back.
    expect(find.byKey(const Key('guide-janazah')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('prayer: the walk through every other prayer', (t) async {
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    for (final id in [
      'eid', 'janazah', 'eclipse', 'rain', 'sajdah', 'travel', 'istikhara', //
      'repentance', 'witr', 'tahajjud', 'tarawih', 'duha', 'ishraq', //
      'mosque', 'after-wudu', 'between', 'absent', 'ill', 'forgetting',
    ]) {
      final steps = findGuide(id)!.form!.steps;
      await openApp(t, start: '/prayer/$id');
      expect(find.text('What is different'), findsOneWidget);
      await tap(find.text('Show me step by step'));
      for (final (i, s) in steps.indexed) {
        expect(find.text('Step ${i + 1} of ${steps.length}'), findsOneWidget);
        expect(find.text(s.name), findsWidgets);
        expect(
          find.text('Only in this prayer'),
          s.only ? findsOneWidget : findsNothing,
        );
        await shoot(t, 'day-walk-$id-${i + 1}');
        if (i < steps.length - 1) await tap(find.text('Next'));
      }
      if (id == 'travel') {
        expect(find.text('Dhikr after it'), findsOneWidget);
      } else {
        await tap(find.text('Done'));
        expect(find.text('Show me step by step'), findsOneWidget);
      }
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('prayer: Friday, and the morning between prayers', (t) async {
    String now() => t.widget<Text>(find.byKey(const Key('now'))).data!;
    await openApp(t, start: '/prayers', now: DateTime.utc(2027, 1, 22, 10));
    expect(now(), 'Duha (chasht)');
    expect(find.text('How to pray Duha'), findsOneWidget);
    expect(find.byKey(const Key('today-jumuah')), findsOneWidget);
    await shoot(t, 'day-prayers-friday');
    await openApp(t, start: '/prayers', now: DateTime.utc(2027, 1, 22, 13));
    expect(now(), 'Jumuah');
  });

  testWidgets('prayer: waiting moments and the voluntary list', (t) async {
    // Seven minutes before sunset in London.
    await openApp(t, start: '/prayers', now: DateTime.utc(2027, 1, 21, 16, 26));
    expect(find.byKey(const Key('wait')), findsOneWidget);
    expect(find.text('Sun rising, no voluntary prayer'), findsOneWidget);
    expect(
      find.text('Sun at its highest, no voluntary prayer'),
      findsOneWidget,
    );
    expect(find.text('Sun setting, no voluntary prayer'), findsOneWidget);
    await shoot(t, 'day-prayers-wait');
    for (final id in ['ishraq', 'duha', 'rawatib', 'witr', 'tahajjud']) {
      expect(find.byKey(Key('nafl-$id')), findsOneWidget);
    }
    await t.ensureVisible(find.byKey(const Key('nafl-bell-ishraq')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('nafl-bell-ishraq')));
    await t.pumpAndSettle();
    expect(
      find.bySemanticsLabel('After sunrise (ishraq) reminder, on'),
      findsOneWidget,
    );
    await shoot(t, 'day-prayers-voluntary');
  });

  testWidgets('Today: the card of now, and its reminders', (t) async {
    final phone = FakeReminders(allow: true);
    await openApp(t, reminders: phone);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    expect(find.byKey(const Key('now-prayer')), findsOneWidget);
    expect(find.byKey(const Key('now-dhikr')), findsOneWidget);
    await shoot(t, 'day-today-now');
    expect(phone.planned.any((r) => r.kind == ReminderKind.dhikr), isFalse);
    await openApp(t, reminders: phone, start: '/centre');
    await tap(find.byKey(const Key('dhikr-times-2')));
    expect(phone.planned.any((r) => r.kind == ReminderKind.dhikr), isTrue);
    expect(phone.planned.any((r) => r.title == 'Dua at iftar'), isTrue);
    await tap(find.byKey(const Key('remind-special')));
    expect(phone.planned.any((r) => r.title == 'Dua at iftar'), isFalse);
    await shoot(t, 'day-centre-now');
  });

  testWidgets('Today names the city when the phone is somewhere else', (
    t,
  ) async {
    await openApp(t);
    expect(find.text('in London'), findsNothing);
    await openApp(t, phoneOffset: const Duration(hours: 6));
    expect(find.text('in London'), findsOneWidget);
    await shoot(t, 'day-today-elsewhere');
  });

  testWidgets('a page is drawn back from the left edge', (t) async {
    await openApp(t, start: '/prayers');
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await t.pump();
    // The stars never rest, so settle by the clock.
    Future<void> wait() async {
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.tap(find.text('How to pray Asr'));
    await wait();
    expect(find.text('Show me step by step'), findsOneWidget);
    await t.dragFrom(const Offset(4, 400), const Offset(320, 0));
    await wait();
    expect(find.text('Show me step by step'), findsNothing);
    expect(find.text('How to pray Asr'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('you: the rating row opens the store', (t) async {
    final review = FakeReview();
    await openApp(t, start: '/you', review: review);
    await t.ensureVisible(find.text('Rate the app'));
    await t.pumpAndSettle();
    await shoot(t, 'day-you-rate');
    await t.tap(find.text('Rate the app'));
    await t.pumpAndSettle();
    expect(review.opened, 1);
    expect(review.asked, 0);
  });

  testWidgets('you: no rating row without a store page', (t) async {
    await openApp(t, start: '/you', review: FakeReview(canOpenStore: false));
    expect(find.text('Rate the app'), findsNothing);
  });

  testWidgets('you: the rating box comes on the tenth day of use', (t) async {
    final store = MemoryStore(), review = FakeReview();
    for (var i = 0; i < 9; i++) {
      await openApp(
        t,
        store: store,
        review: review,
        now: afternoon.add(Duration(days: i)),
      );
    }
    expect(review.asked, 0);
    await openApp(
      t,
      store: store,
      review: review,
      now: afternoon.add(const Duration(days: 9)),
    );
    // Not on Today, only when You is opened.
    expect(review.asked, 0);
    await t.tap(find.text('You'));
    await t.pumpAndSettle();
    expect(review.asked, 1);
  });
}
