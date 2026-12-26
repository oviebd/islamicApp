import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunnah/app.dart';
import 'package:sunnah/core/app_clock.dart';
import 'package:sunnah/data/settings.dart';

/// Runs on a real Android emulator and iPhone simulator, and takes pictures.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('from first open to prayer times', (t) async {
    await t.pumpWidget(
      SunnahApp(
        store: MemoryStore(),
        clock: AppClock(DateTime.utc(2027, 1, 21, 15, 5)),
      ),
    );
    var ready = false;
    Future<void> settle([int ms = 1800]) async {
      final end = DateTime.now().add(Duration(milliseconds: ms));
      while (DateTime.now().isBefore(end)) {
        await t.pump(const Duration(milliseconds: 16));
      }
    }

    Future<void> shot(String name) async {
      if (!ready && Theme.of(t.element(find.byType(Scaffold))).platform == TargetPlatform.android) {
        await binding.convertFlutterSurfaceToImage();
      }
      ready = true;
      await settle(300);
      await binding.takeScreenshot(name);
    }

    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await settle();
    }

    await settle(3000);
    await shot('01-welcome');
    await tap(find.text('Begin'));
    await shot('02-location');
    await tap(find.text('Continue'));
    await shot('03-times-check');
    await tap(find.text('They match'));
    await shot('04-school');
    await tap(find.text('Continue'));
    await shot('05-pick');
    await tap(find.text('Continue'));
    await shot('06-reminders');
    await tap(find.text('Allow reminders'));
    await shot('07-today');
    await tap(find.bySemanticsLabel('Mark Evening adhkar done'));
    await tap(find.byKey(const Key('look')));
    await shot('08-today-night');
    await tap(find.byKey(const Key('countdown')));
    await shot('09-prayer-times');
    await tap(find.text('Adjust'));
    await shot('10-adjust');
    expect(find.text('As calculated'), findsNWidgets(5));
  });
}
