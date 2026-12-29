// Takes the screens for the store pictures from the real app into build/store,
// with the words of the reminders the app itself plans.
// tool/store/build.py puts the headline and the frame around them.
//
//   flutter test tool/store/capture.dart && python3 tool/store/build.py
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/own_amol.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/reminders.dart';
import 'package:sunnah/data/settings.dart';

import '../../test/support.dart';

/// Name, size, pixels for each point, and what the clock and the home bar take.
/// The iPad lies on its side.
const devices = [
  ('iphone', Size(440, 956), 3.0, 62.0, 34.0),
  ('ipad', Size(1194, 834), 2.0, 24.0, 20.0),
];

/// Someone with a few daily amols, one of them their own.
final sample = Settings(
  onboarded: true,
  mine: const ['morning', 'duha', 'evening', 'own-1', 'witr', 'after'],
  own: const [
    OwnAmol(id: 'own-1', name: 'Call my parents', after: null, at: 13 * 60),
  ],
  reminders: {...const Settings().reminders, 'duha', 'witr', 'own-1'},
);

/// The reminders on the pictures: a title the app uses, and the day it comes.
final said = {
  'daily': [
    ('Evening dhikr', DateTime.utc(2027, 1, 21)),
    ('Call my parents', DateTime.utc(2027, 1, 21)),
    ('Duha (chasht)', DateTime.utc(2027, 1, 21)),
    ('Morning dhikr', DateTime.utc(2027, 1, 21)),
  ],
  'special': [
    ('Tomorrow is Friday', DateTime.utc(2027, 1, 28)),
    ('Tonight is the night of the 27th', DateTime.utc(2027, 3, 5)),
    ('Tomorrow is the Day of Arafah', DateTime.utc(2027, 5, 14)),
    ('Ramadan starts tomorrow', DateTime.utc(2027, 2, 7)),
  ],
};

void main() {
  setUpAll(loadFonts);

  for (final (device, size, ratio, top, bottom) in devices) {
    Future<void> screen(
      WidgetTester t,
      String name,
      String path,
      DateTime now, [
      Future<void> Function(Future<void> Function(Finder))? walk,
    ]) async {
      // openApp draws two pixels for each point.
      t.view.padding = FakeViewPadding(top: top * 2, bottom: bottom * 2);
      t.view.viewPadding = t.view.padding;
      final store = MemoryStore();
      await store.write('done:2027-01-21', '["morning","duha"]');
      await openApp(
        t,
        start: path,
        now: now,
        settings: sample,
        size: size,
        store: store,
      );
      debugDisableShadows = false;
      await walk?.call((f) async {
        await t.tap(f);
        await t.pump(const Duration(milliseconds: 50));
      });
      await t.pumpAndSettle();
      final box = t.renderObject<RenderRepaintBoundary>(find.byKey(shotKey));
      await t.runAsync(() async {
        final image = await box.toImage(pixelRatio: ratio);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/store/$device/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(data!.buffer.asUint8List());
      });
      debugDisableShadows = true;
      expect(t.takeException(), isNull);
    }

    group(device, () {
      testWidgets(
        '1 daily amols',
        (t) => screen(t, '1', '/today', afternoon, (_) async {
          if (device == 'ipad') return;
          // The list under the reminders that lie on the picture.
          final list = find.text('Your amols for today');
          await t.dragFrom(
            const Offset(220, 600),
            Offset(0, 440 - t.getTopLeft(list).dy),
          );
        }),
      );
      testWidgets(
        '2 special days',
        (t) => screen(t, '2', '/calendar', evening),
      );
      testWidgets('3 prayer now', (t) => screen(t, '3', '/today', afternoon));
      // A Friday with nothing else on it.
      testWidgets(
        '4 plan of a day',
        (t) => screen(t, '4', '/day/2027-01-29', afternoon),
      );
      testWidgets(
        '5 counter',
        (t) => screen(t, '5', '/count/evening', evening, (tap) async {
          for (var i = 0; i < 5; i++) {
            await tap(find.text('Next'));
            await t.pumpAndSettle();
          }
          for (var i = 0; i < 67; i++) {
            await tap(find.byKey(const Key('moon')));
          }
        }),
      );
      testWidgets('6 dua', (t) => screen(t, '6', '/dua/sick-heal', afternoon));
      // Step 9 is the one that shows its words whole.
      testWidgets(
        '7 step',
        (t) => screen(t, '7', '/how/asr', afternoon, (tap) async {
          for (var i = 1; i < 9; i++) {
            await tap(find.text('Next'));
            await t.pumpAndSettle();
          }
          expect(find.text('Step 9 of 14'), findsOne);
        }),
      );
      testWidgets('8 amols', (t) => screen(t, '8', '/all', afternoon));
    });
  }

  test('the words of the reminders', () {
    final repo = PrayerRepository();
    File('build/store/reminders.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        jsonEncode({
          for (final MapEntry(:key, :value) in said.entries)
            key: [
              for (final (title, day) in value)
                if (planReminders(
                      day,
                      sample,
                      repo,
                    ).firstWhere((r) => r.title == title)
                    case final r)
                  {
                    'title': r.title,
                    'body': r.body,
                    'at': r.at.toIso8601String(),
                  },
            ],
        }),
      );
  });
}
