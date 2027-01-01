import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunnah/core/widgets/room.dart';
import 'package:sunnah/core/widgets/screen.dart';
import 'package:sunnah/data/settings.dart';

import 'pages.dart';
import 'support.dart';

const upright = Size(834, 1194), side = Size(1194, 834);
const s = Settings(onboarded: true);

/// The layout for iPad and Android tablets.
void main() {
  setUpAll(loadFonts);
  final rail = find.byKey(const Key('rail'));

  group('pictures', () {
    for (final name in const ['today', 'today-many', 'prayers', 'calendar']) {
      final (path, settings) = pages[name]!;
      for (final (hold, size) in [('upright', upright), ('side', side)]) {
        for (final (look, now) in [('day', afternoon), ('night', evening)]) {
          testWidgets('$name, $hold, $look', (t) async {
            await openApp(
              t,
              start: path,
              now: now,
              settings: settings,
              size: size,
            );
            await shoot(t, 'tablet-$hold-$look-$name');
            expect(t.takeException(), isNull);
          });
        }
      }
    }
  });

  testWidgets('the window decides: phone, upright, side', (t) async {
    for (final (size, room) in const [
      (Size(599, 1000), Room.phone),
      (Size(844, 390), Room.phone),
      (Size(600, 1000), Room.upright),
      (Size(999, 700), Room.upright),
      (Size(1000, 700), Room.side),
    ]) {
      await openApp(t, size: size);
      expect(rail, room.isTablet ? findsOne : findsNothing, reason: '$size');
      expect(
        find.byType(TwoPanes),
        room == Room.side ? findsOne : findsNothing,
        reason: '$size',
      );
      // Never two of the same button.
      expect(find.byKey(const Key('look')), findsOne);
      expect(find.byKey(const Key('tab-/today')), findsOne);
    }
  });

  testWidgets('the rail changes tabs, stays on pages, leaves the counter', (
    t,
  ) async {
    await openApp(t, size: side);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    bool lit(String tab) => t
        .widget<Semantics>(
          find
              .ancestor(
                of: find.byKey(Key('tab-$tab')),
                matching: find.byType(Semantics),
              )
              .first,
        )
        .properties
        .selected!;

    const tabs = ['/today', '/prayers', '/dua', '/calendar', '/you'];
    expect(lit('/today'), isTrue);
    await tap(find.byKey(const Key('tab-/prayers')));
    expect(find.byKey(const Key('now')), findsOne);
    expect(lit('/prayers'), isTrue);
    await tap(find.text('Adjust times'));
    expect(t.getRect(rail).left, 0);
    expect(lit('/prayers'), isTrue);
    await tap(find.bySemanticsLabel('Back'));
    await tap(find.byKey(const Key('rail-bell')));
    expect(find.text('Send a test'), findsOne);
    expect(lit('/you'), isTrue);
    await tap(find.byKey(const Key('tab-/today')));
    await tap(find.byKey(const Key('look')));
    await tap(find.byKey(const Key('now-dhikr')));
    expect(find.byKey(const Key('count-one')), findsOne);
    expect(t.getRect(rail).right, 0);
    expect(tabs.any(lit), isFalse);
    await tap(find.bySemanticsLabel('Back'));
    expect(t.getRect(rail).left, 0);
    expect(t.takeException(), isNull);
  });

  testWidgets('today on its side: the ring stays while the amols scroll', (
    t,
  ) async {
    await openApp(t, settings: many, size: side);
    final ring = find.byKey(const Key('countdown'));
    final before = t.getRect(ring);
    await t.drag(find.byKey(const Key('right-pane')), const Offset(0, -300));
    await t.pumpAndSettle();
    expect(t.getRect(ring), before);
  });

  testWidgets('prayer: day beside now, month on the whole width upright', (
    t,
  ) async {
    await openApp(t, start: '/prayers', size: upright);
    expect(
      t.getRect(find.byKey(const Key('day'))).left,
      greaterThan(t.getRect(find.byKey(const Key('now'))).right),
    );
    await t.tap(find.text('Month'));
    await t.pumpAndSettle();
    expect(t.getSize(find.byKey(const Key('month'))).width, 834 - 92 - 56);
    await shoot(t, 'tablet-upright-day-prayers-month');
    await openApp(t, start: '/prayers', size: side);
    await t.tap(find.text('Month'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('now')), findsOne);
    await shoot(t, 'tablet-side-day-prayers-month');
    expect(t.takeException(), isNull);
  });

  testWidgets('rows of chips stay in their column', (t) async {
    for (final path in ['/adjust', '/all', '/free']) {
      await openApp(t, start: path, size: side);
      final row = t.getRect(find.byType(ChipRow));
      expect(row.width, columnWidth, reason: path);
    }
  });

  testWidgets('turning the tablet keeps the chosen half', (t) async {
    await openApp(t, start: '/prayers', size: side);
    await t.tap(find.text('Month'));
    await t.pumpAndSettle();
    t.view.physicalSize = upright * 2;
    await t.pumpAndSettle();
    expect(find.byKey(const Key('month')), findsOne);
    expect(t.takeException(), isNull);
  });
}
