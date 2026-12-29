import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunnah/core/widgets/controls.dart';
import 'package:sunnah/core/widgets/screen.dart';
import 'package:sunnah/data/amols.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/prayers.dart';
import 'package:sunnah/data/settings.dart';

import 'pages.dart';
import 'support.dart';

/// Apart from pictures_test.dart and screens_test.dart, so that all three run at the same time.
void main() {
  setUpAll(loadFonts);

  group('nothing overflows', () {
    for (final MapEntry(key: name, value: (path, s)) in pages.entries) {
      for (final (label, size, scale) in [
        ('small phone', const Size(320, 568), 1.0),
        ('large phone', const Size(430, 932), 1.0),
        ('large text', const Size(390, 844), 1.3),
        ('phone on its side', const Size(844, 390), 1.0),
      ]) {
        // The counter does not fit a phone on its side yet.
        if (size.width > size.height && path.startsWith('/count')) continue;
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

  group('the top bar stays while the page scrolls', () {
    for (final MapEntry(key: name, value: (path, s)) in pages.entries) {
      testWidgets(name, (t) async {
        await openApp(t, start: path, settings: s, size: const Size(320, 568));
        final scroll = find.byWidgetPredicate(
          (w) =>
              w is SingleChildScrollView && w.scrollDirection == Axis.vertical,
        );
        final body = find.byType(ScreenBody);
        if (scroll.evaluate().isEmpty) return;
        // "Said" is only an arch and two buttons: it has no top bar.
        if (name == 'said') return;
        final header = body.evaluate().isEmpty
            ? find.byType(PageHeader)
            : find.byWidget(t.widget<ScreenBody>(body.last).header!);
        final before = t.getRect(header);
        final position = t
            .state<ScrollableState>(
              find
                  .descendant(
                    of: scroll.last,
                    matching: find.byType(Scrollable),
                  )
                  .first,
            )
            .position;
        position.jumpTo(position.maxScrollExtent);
        await t.pumpAndSettle();
        expect(t.getRect(header), before);
        expect(t.getRect(scroll.last).top, greaterThanOrEqualTo(before.bottom));
        if (const {'today', 'settings', 'dua', 'location'}.contains(name)) {
          await shoot(t, 'scrolled-$name');
        }
      });
    }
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
        // Also under a dua, when the amol shows its words.
        expect(find.text(a.sources.first), findsWidgets);
        expect(t.takeException(), isNull);
      });
    }
  });

  group('every step of every prayer fits a small phone with large text', () {
    for (final g in prayerGuides) {
      if (g.form case final f?) {
        testWidgets(g.id, (t) async {
          await openApp(
            t,
            start: '/how/${g.id}',
            settings: const Settings(onboarded: true, arabicSize: 4),
            size: const Size(320, 568),
            textScale: 1.3,
          );
          for (final (i, _) in f.steps.indexed) {
            expect(find.text('Step ${i + 1} of ${f.steps.length}'), findsOne);
            expect(t.takeException(), isNull);
            if (i < f.steps.length - 1) {
              await t.tap(find.text('Next'));
              await t.pumpAndSettle();
            }
          }
          expect(find.text(g.fard ? 'Dhikr after it' : 'Done'), findsOne);
        });
      }
    }
  });

  group('every prayer and dua page fits a small phone with large text', () {
    for (final path in [
      for (final g in prayerGuides) '/prayer/${g.id}',
      for (final g in duaGroups)
        for (final d in g.duas) '/dua/${d.id}',
    ]) {
      testWidgets(path, (t) async {
        await openApp(
          t,
          start: path,
          settings: const Settings(onboarded: true, arabicSize: 4),
          size: const Size(320, 568),
          textScale: 1.3,
        );
        expect(t.takeException(), isNull);
      });
    }
  });
}
