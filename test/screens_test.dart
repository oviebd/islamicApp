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
          await openApp(t, start: path, settings: s, size: size, textScale: scale);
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

  testWidgets('Today: tick, alarm, look, prayer times, adjust, back', (t) async {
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
