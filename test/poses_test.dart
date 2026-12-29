import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunnah/core/theme/layl.dart';
import 'package:sunnah/core/widgets/pose.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/prayer_poses.dart';
import 'package:sunnah/data/prayer_way.dart';
import 'package:sunnah/data/prayers.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/features/prayers/pose_view.dart';

import 'support.dart';

final _school = RegExp('hanafi|maliki|shafi|hanbali', caseSensitive: false);

/// Every way there is, and one with nothing chosen.
final _ways = [
  const PrayerWay(),
  ...schoolWays.values,
  for (final h in Hands.values)
    for (final s in Sitting.values)
      PrayerWay({WayPart.hands: h, WayPart.sitting: s}),
];

List<Shown> _all(PoseSet s) => [for (final v in s.views.values) ...v];

void main() {
  setUpAll(loadFonts);

  group('ways', () {
    test('sitting in prayers of 2, 3 and 4 rakahs', () {
      // first sitting, last of a long prayer, last of a short one
      List<bool> hips(Sitting s) => [
        s.hip(last: false, twoSittings: true),
        s.hip(last: true, twoSittings: true),
        s.hip(last: true, twoSittings: false),
      ];
      expect(hips(Sitting.onFoot), [false, false, false]);
      expect(hips(Sitting.hipWhenLong), [false, true, false]);
      expect(hips(Sitting.hipAtEnd), [false, true, true]);
      expect(hips(Sitting.onHip), [true, true, true]);
    });

    test('the hands are raised as often as the way says', () {
      int raised(PrayerWay w, Play play) => [
        for (final s in _all(posesFor(play, w, twoSittings: true)!))
          if (s.picture case BodyPicture(:final poses))
            poses.where((p) => p == Pose.shoulders || p == Pose.ears).length,
      ].reduce((a, b) => a + b);
      for (final (r, bow, rakah, third) in [
        (Raise.opening, 0, 0, 0),
        (Raise.bowing, 1, 2, 0),
        (Raise.bowingAndThird, 1, 2, 1),
      ]) {
        final w = PrayerWay({WayPart.raise: r});
        expect(raised(w, Play.bow), bow, reason: r.name);
        expect(raised(w, Play.rise), bow, reason: r.name);
        expect(raised(w, Play.rakah), rakah, reason: r.name);
        expect(raised(w, Play.standForThird), third, reason: r.name);
      }
    });

    test('nothing is chosen in silence', () {
      const open = PrayerWay();
      int count(Play p, [String view = '']) =>
          posesFor(p, open, twoSittings: true)!.views[view]!.length;
      expect(const Settings().way, open);
      expect(count(Play.takbir), 2);
      expect(count(Play.standing), 4);
      expect(count(Play.bow), 2);
      expect(count(Play.rise), 2);
      expect(count(Play.standForThird), 2);
      expect(count(Play.lastSitting, 'Body'), 2);
      expect(count(Play.lastSitting, 'Feet'), 2);
      expect(count(Play.lastSitting, 'Right hand'), 4);
      for (final p in WayPart.values) {
        for (final c in p.choices) {
          expect(open.choose(p, c).chosen, {p: c});
          expect(open.choose(p, c).choose(p, null), open);
        }
      }
    });

    test('the choices are kept, and unknown ones are left open', () {
      for (final w in _ways) {
        final s = const Settings().copyWith(way: w, poses: false);
        final back = Settings.fromJson(
          jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
        );
        expect(back, s);
      }
      expect(
        PrayerWay.fromJson(const {'hands': 'elsewhere', 'raise': 3}),
        const PrayerWay(),
      );
      expect(Settings.fromJson(const {}).poses, isTrue);
    });

    test('no school is named, and every source is written down', () {
      expect(signedBy, isEmpty);
      final content = File('docs/content/prayers.md').readAsStringSync();
      for (final part in WayPart.values) {
        for (final c in part.choices) {
          expect(
            '${part.title} ${c.title} ${c.source}',
            isNot(matches(_school)),
          );
          for (final n in RegExp(r'\d+').allMatches(c.source)) {
            expect(
              content,
              contains(RegExp('\\b${n[0]}\\b')),
              reason: c.source,
            );
          }
          expect(c.source, isNotEmpty);
        }
      }
    });
  });

  group('poses', () {
    test('every step that has a figure says what it shows', () {
      for (final g in prayerGuides) {
        for (final s in g.form?.steps ?? const <PrayerStep>[]) {
          for (final w in _ways) {
            final set = posesFor(s.play, w, twoSittings: g.form!.count > 2);
            for (final x in set == null ? const <Shown>[] : _all(set)) {
              expect(x.picture.says, isNotEmpty);
              expect(
                '${x.title}${x.source}${set!.note}',
                isNot(matches(_school)),
              );
            }
          }
        }
      }
    });

    test('the figures of the occasional prayers', () {
      Iterable<Pose> poses(PrayerForm f) sync* {
        for (final s in f.steps) {
          final set = posesFor(
            s.play,
            schoolWays[School.shafii]!,
            twoSittings: false,
          );
          for (final x in set?.views.values.first ?? const <Shown>[]) {
            if (x.picture case BodyPicture(:final poses)) yield* poses;
          }
        }
      }

      final janazah = poses(PrayerForm.janazah);
      expect(janazah, isNotEmpty);
      for (final p in [Pose.bow, Pose.sujud, Pose.foot, Pose.hip]) {
        expect(janazah, isNot(contains(p)));
      }
      final second = posesFor(
        Play.rakahOfTwoBowings,
        const PrayerWay(),
        twoSittings: false,
      )!;
      final p = (_all(second).single.picture as BodyPicture).poses;
      expect(p.where((x) => x == Pose.bow), hasLength(2));
      expect(poses(PrayerForm.rain), contains(Pose.dua));
      // Raising the hands in these takbirs is still to be asked.
      for (final s in [...PrayerForm.eid.steps, ...PrayerForm.janazah.steps]) {
        if (s.name.contains('takbirs')) expect(s.play, Play.none);
      }
    });

    test('the finger moves with the words of the tashahhud', () {
      String bare(String s) =>
          s.replaceAll(RegExp('[\u064B-\u0652\u0670،]'), '');
      final words = findDua('p-tashahhud')!.arabic.split(' ');
      expect(words, hasLength(tashahhudWords));
      for (final i in [1, 9, 15, 22]) {
        expect(bare(words[i]), endsWith('له'));
      }
      expect(bare(words[19]), 'لا');
      expect(bare(words[21]), 'إلا');
    });

    testWidgets('they play once and stop, and can be played again', (t) async {
      await openApp(t, start: '/how/asr');
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      Future<void> wait(int ms) async {
        for (var i = 0; i < ms; i += 100) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      int? at() => t
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((p) => p.painter)
          .whereType<PosePainter>()
          .first
          .ms;
      Future<void> next() async {
        await t.tap(find.text('Next'));
        await wait(100);
      }

      await wait(100);
      await next();
      await next();
      await next();
      await next();
      expect(find.text('Bowing'), findsWidgets);
      await wait(1000);
      expect(at(), inInclusiveRange(800, 1300));
      await shoot(t, 'day-pose-moving');
      await wait(5000);
      final end = at();
      await wait(1000);
      expect(at(), end);
      await t.ensureVisible(find.text('Play again'));
      await t.tap(find.text('Play again'));
      await wait(300);
      expect(at(), lessThan(600));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('all of them, day and night', (t) async {
      t.view.devicePixelRatio = 2;
      t.view.physicalSize = const Size(1640, 2400);
      addTearDown(t.view.reset);
      final pictures = <(Picture, int?)>[
        for (final p in Pose.values) (BodyPicture([p]), 0),
        for (final h in [false, true]) ...[
          (FeetPicture(hip: h), 500),
          (FeetPicture(hip: h), 1100),
        ],
        (const HeadPicture(), 1100),
        (const HeadPicture(), 5000),
        for (final f in Finger.values)
          for (final w in [6, 20, 22, 25])
            (HandPicture(f), 1100 + w * 620 + 310),
      ];
      for (final (name, c) in [('day', Layl.day), ('night', Layl.night)]) {
        await t.pumpWidget(
          RepaintBoundary(
            key: shotKey,
            child: ColoredBox(
              color: c.onCard,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Wrap(
                  children: [
                    for (final (p, ms) in pictures)
                      CustomPaint(
                        size: PosePainter.size0,
                        painter: PosePainter(p, c, ms: ms),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(t.takeException(), isNull);
        await shoot(t, '$name-poses');
      }
    });
  });

  group('screens', () {
    testWidgets('the notice stands on every prayer and first step', (t) async {
      const notice = 'Learn to pray from a scholar or a teacher.';
      for (final g in prayerGuides) {
        await openApp(t, start: '/prayer/${g.id}');
        expect(find.text(notice), findsOneWidget, reason: g.id);
        if (g.form == null) continue;
        await openApp(
          t,
          start: '/how/${g.id}',
          settings: const Settings(onboarded: true, poses: false),
        );
        expect(find.text(notice), findsOneWidget, reason: g.id);
        await t.tap(find.text('Next'));
        await t.pumpAndSettle();
        expect(find.byType(PoseCard), findsNothing);
        expect(find.textContaining('Learn it from a teacher.'), findsOneWidget);
      }
    });

    testWidgets('choosing a way changes the walk', (t) async {
      await openApp(t, start: '/how/fajr');
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap(find.text('Next'));
      await tap(find.text('Next'));
      expect(find.byType(PoseCard), findsOneWidget);
      for (final h in Hands.values) {
        expect(find.text(h.title), findsOneWidget);
      }
      await tap(find.text('Choose your way of praying'));
      expect(find.textContaining('which way to follow'), findsOneWidget);
      expect(find.textContaining(_school), findsNothing);
      await tap(find.text(Hands.onChest.title));
      await tap(find.text(Sitting.hipAtEnd.title));
      await tap(find.text(Finger.sideToSide.title));
      await tap(find.text(Raise.bowing.title));
      await shoot(t, 'day-way-chosen');
      await tap(find.bySemanticsLabel('Back'));
      expect(find.text('Step 3 of 12'), findsOneWidget);
      expect(find.text('On the chest'), findsOneWidget);
      expect(find.text('Below the navel'), findsNothing);
      while (find.text('Last sitting').evaluate().isEmpty) {
        await tap(find.text('Next'));
      }
      expect(find.text('On the left hip'), findsOneWidget);
      expect(find.text('On the left foot'), findsNothing);
      await tap(find.text('Feet'));
      await shoot(t, 'day-sitting-feet');
      await tap(find.text('Right hand'));
      expect(find.text(Finger.sideToSide.title), findsOneWidget);
      await shoot(t, 'day-sitting-hand');
      expect(t.takeException(), isNull);
    });

    testWidgets('sitting, with nothing chosen, on a small phone', (t) async {
      await openApp(
        t,
        start: '/how/asr',
        settings: const Settings(
          onboarded: true,
          arabicSize: 4,
          look: Look.night,
        ),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      while (find.text('Last sitting').evaluate().isEmpty) {
        await t.tap(find.text('Next'));
        await t.pumpAndSettle();
      }
      for (final v in ['Body', 'Feet', 'Right hand']) {
        await t.ensureVisible(find.text(v));
        await t.pumpAndSettle();
        await t.tap(find.text(v));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        await shoot(t, 'night-small-${v.toLowerCase().replaceAll(' ', '-')}');
      }
    });

    testWidgets('Settings turns the figures off and on', (t) async {
      final store = MemoryStore();
      await openApp(t, start: '/settings', store: store);
      await t.ensureVisible(find.byKey(const Key('poses')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('poses')));
      await t.pumpAndSettle();
      expect(SettingsRepository(store).load().poses, isFalse);
    });
  });
}
