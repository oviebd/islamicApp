import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunnah/app.dart';
import 'package:sunnah/core/app_clock.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/reminder_repository.dart';
import 'package:sunnah/data/reminders.dart';
import 'package:sunnah/data/day_view.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/data/widget_repository.dart';

/// Answers for the phone, so no system question covers the walk.
class _Quiet implements ReminderRepository {
  @override
  int get limit => 60;
  @override
  Future<bool> allowed() async => false;
  @override
  Future<bool> ask() async => false;
  @override
  Future<void> open(void Function(String path) onOpen) async {}
  @override
  Future<void> replace(List<Reminder> list) async {}
  @override
  Future<void> test() async {}
}

/// Runs on a real Android emulator and iPhone simulator, and takes pictures.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('from first open to prayer times', (t) async {
    await t.pumpWidget(
      SunnahApp(
        store: MemoryStore(),
        clock: AppClock(DateTime.utc(2027, 1, 21, 15, 5)),
        reminders: _Quiet(),
      ),
    );
    var ready = false;
    Future<void> settle([int ms = 1800]) async {
      final end = DateTime.now().add(Duration(milliseconds: ms));
      // An emulator can draw slowly, so ask for some frames as well as time.
      for (var n = 0; n < 10 || DateTime.now().isBefore(end); n++) {
        await t.pump(const Duration(milliseconds: 16));
      }
    }

    Future<void> shot(String name) async {
      if (!ready &&
          Theme.of(t.element(find.byType(Scaffold))).platform ==
              TargetPlatform.android) {
        await binding.convertFlutterSurfaceToImage();
      }
      ready = true;
      await settle(300);
      await binding.takeScreenshot(name);
    }

    Future<void> tap(Finder f) async {
      // The screen before stays until its move has ended.
      final limit = DateTime.now().add(const Duration(seconds: 40));
      while (f.evaluate().length != 1 && DateTime.now().isBefore(limit)) {
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.ensureVisible(f);
      await t.tap(f);
      await settle();
    }

    await settle(3000);
    await shot('01-welcome');
    await tap(find.text('Begin'));
    await shot('02-location');
    await t.enterText(find.byKey(const Key('city-search')), 'birming');
    await settle();
    await shot('02-location-search');
    await t.enterText(find.byKey(const Key('city-search')), '');
    await settle();
    FocusManager.instance.primaryFocus?.unfocus();
    await settle();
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
    await tap(find.bySemanticsLabel('Mark Evening dhikr done'));
    await tap(find.byKey(const Key('look')));
    await shot('08-today-night');
    await tap(find.byKey(const Key('countdown')));
    await shot('09-prayer-times');
    await tap(find.text('Adjust times'));
    await shot('10-adjust');
    expect(find.text('As calculated'), findsNWidgets(5));

    Future<void> back() => tap(find.bySemanticsLabel('Back'));
    await back();
    await tap(find.text('Tonight'));
    await shot('11-voluntary');
    await back();
    await tap(find.byKey(const Key('guides-occasion')));
    await tap(find.byKey(const Key('guide-istikhara')));
    await shot('11-prayer-istikhara');
    await back();
    await back();
    await tap(find.byKey(const Key('learn-prayer')));
    await tap(find.text('Next'));
    await tap(find.text('Next'));
    await shot('11-how');
    await back();
    await tap(find.byKey(const Key('tab-/today')));
    await tap(find.text('Thursday and White Day fast'));
    await shot('12-fasting');
    await back();
    await tap(find.byKey(const Key('tab-/dua')));
    await shot('13-dua');
    await tap(find.text('Dhikr'));
    await shot('13-zikr');
    await tap(find.byKey(const Key('set-after')));
    for (var i = 0; i < 2; i++) {
      await tap(find.byKey(const Key('count-one')));
    }
    await shot('14-counter');
    await back();
    await tap(find.byKey(const Key('free')));
    for (var i = 0; i < 5; i++) {
      await tap(find.byKey(const Key('beads')));
    }
    await shot('15-free');
    await back();
    await tap(find.text('Calendar'));
    await shot('18-calendar');
    await tap(find.text('Open this day'));
    await shot('19-day');
    await back();
    await tap(find.byKey(const Key('to-moon')));
    await shot('20-moon');
    await tap(find.byKey(const Key('play')));
    await settle(3000);
    await shot('21-moon-moving');
    await back();
    await tap(find.byKey(const Key('all-amols')));
    await shot('22-all-amols');
    await tap(find.byKey(const Key('open-white-days')));
    await shot('23-amol');
    await tap(find.bySemanticsLabel('Share'));
    await shot('24-share');
    await back();
    await tap(find.text('Your school'));
    await tap(find.text('Asr time'));
    await shot('25-schools');
    await back();
    await back();
    await back();
    await tap(find.text('You'));
    await shot('26-you');
    await tap(find.text('Settings'));
    await shot('27-settings');
    await back();
    await tap(find.text('Reminders'));
    await shot('28-reminders');
    await back();
    await tap(find.text('Pause'));
    await shot('16-pause');
    await tap(find.text('Start pause'));
    await shot('17-paused');
  });

  testWidgets('home widgets draw themselves', (t) async {
    if (!Platform.isAndroid) return;
    const phone = PhoneWidgets();
    final repo = PrayerRepository();
    const s = Settings(onboarded: true);
    final v = DayView.at(DateTime.now(), s, repo);
    await phone.save(widgetData(v, s, {'witr'}, repo));
    final pictures = <String, String>{};
    for (final name in ['small', 'wide']) {
      final png = await PhoneWidgets.channel.invokeMethod<Uint8List>(
        'preview',
        name,
      );
      expect(png!.length, greaterThan(2000));
      pictures[name] = base64Encode(png);
    }
    binding.reportData = {...?binding.reportData, 'widgets': pictures};
    expect(await phone.takeTaps(), isEmpty);
  });

  testWidgets('the phone takes the whole plan of reminders', (t) async {
    final phone = PhoneReminders();
    await phone.open((_) {});
    final plan = planReminders(
      DateTime.now(),
      const Settings(onboarded: true, suhoorAlarm: true),
      PrayerRepository(),
    );
    expect(plan, hasLength(60));
    await phone.replace(plan);
    expect(await phone.planned(), 60);
    await phone.replace(plan.take(3).toList());
    expect(await phone.planned(), 3);
    await phone.replace(const []);
  });
}
