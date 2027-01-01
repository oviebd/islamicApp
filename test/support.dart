import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunnah/core/theme/layl.dart';
import 'package:sunnah/app.dart';
import 'package:sunnah/core/app_clock.dart';
import 'package:sunnah/core/widgets/moon_disc.dart';
import 'package:sunnah/data/city_repository.dart';
import 'package:sunnah/data/location_repository.dart';
import 'package:sunnah/data/reminder_repository.dart';
import 'package:sunnah/data/reminders.dart';
import 'package:sunnah/data/review_repository.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/data/share_repository.dart';
import 'package:sunnah/data/widget_repository.dart';

final afternoon = DateTime.utc(2027, 1, 21, 15, 5);
final evening = DateTime.utc(2027, 1, 21, 20, 30);
const shotKey = Key('shot');

final cityIndex = CityIndex.parse(
  File('assets/data/cities.txt').readAsStringSync(),
);

class FakeReminders implements ReminderRepository {
  FakeReminders({this.says = true, this.allow = false});

  /// What the person answers when asked.
  final bool says;
  bool allow;
  List<Reminder> planned = [];
  void Function(String path)? tapped;

  @override
  int get limit => 60;

  @override
  Future<bool> allowed() async => allow;

  @override
  Future<bool> ask() async => allow = says;

  @override
  Future<void> open(void Function(String path) onOpen) async => tapped = onOpen;

  int tests = 0;
  @override
  Future<void> test() async => tests++;

  @override
  Future<void> replace(List<Reminder> list) async => planned = list;
}

class FakeShare implements ShareRepository {
  final sent = <String>[];
  int bytes = 0;

  @override
  Future<bool> text(String text, {String? subject}) async {
    sent.add(text);
    return true;
  }

  @override
  Future<bool> picture(
    Uint8List png, {
    required String name,
    required String text,
  }) async {
    sent.add(name);
    bytes = png.length;
    return true;
  }
}

class FakeWidgets implements WidgetRepository {
  FakeWidgets([this.taps = const []]);
  List<WidgetTap> taps;
  String? saved;

  @override
  Future<void> save(String json) async => saved = json;

  @override
  Future<List<WidgetTap>> takeTaps() async {
    final t = taps;
    taps = const [];
    return t;
  }
}

class FakeReview implements ReviewRepository {
  FakeReview({this.canOpenStore = true, this.can = true});

  @override
  final bool canOpenStore;

  /// Whether the phone has a rating box.
  final bool can;
  int asked = 0, opened = 0;

  @override
  Future<bool> ask() async {
    if (can) asked++;
    return can;
  }

  @override
  Future<void> openStore() async => opened++;
}

class FakeLocation implements LocationRepository {
  const FakeLocation(this.place);
  final Place place;

  @override
  Future<Place> find() async => place;
}

/// The app uses the letters of the phone. On a Mac the tests borrow San
/// Francisco, which is what an iPhone shows. Elsewhere Figtree stands in.
Future<void> loadFonts() async {
  final apple = File('/System/Library/Fonts/SFNS.ttf');
  final own = apple.existsSync()
      ? [apple]
      : [
          for (final w in [400, 500, 600]) File('test/fonts/Figtree-$w.ttf'),
        ];
  T.asApple = true;
  for (final (family, files) in [
    ('IndoPak', [File('assets/fonts/DigitalKhattIndoPak.otf')]),
    ('Amiri', [File('assets/fonts/Amiri.ttf')]),
    ('CupertinoSystemText', own),
    ('CupertinoSystemDisplay', own),
    ('Roboto', own),
  ]) {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(f.readAsBytes().then(ByteData.sublistView));
    }
    await l.load();
  }
}

/// Opens the whole app at the size of the design, with nothing moving.
Future<void> openApp(
  WidgetTester t, {
  String? start,
  DateTime? now,
  Duration? phoneOffset,
  Settings settings = const Settings(onboarded: true),
  Size size = const Size(390, 844),
  double textScale = 1,
  Store? store,
  FakeReminders? reminders,
  FakeShare? share,
  FakeWidgets? widgets,
  FakeReview? review,
  Place place = const PlaceFound(23.7461, 90.3742),
}) async {
  t.view.devicePixelRatio = 2;
  t.view.physicalSize = size * 2;
  addTearDown(t.view.reset);
  t.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.platformDispatcher.clearAllTestValues);
  // Tests draw shadows as solid blocks unless told not to.
  debugDisableShadows = false;
  final s = store ?? MemoryStore();
  await SettingsRepository(s).save(settings);
  // A second opening in one test starts from nothing, as a restart does.
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(
    RepaintBoundary(
      key: shotKey,
      child: SunnahApp(
        store: s,
        clock: AppClock(now ?? afternoon, phoneOffset),
        start: start,
        cities: CityRepository.ready(cityIndex),
        location: FakeLocation(place),
        reminders: reminders ?? FakeReminders(allow: true),
        share: share ?? FakeShare(),
        widgets: widgets ?? FakeWidgets(),
        review: review ?? FakeReview(),
      ),
    ),
  );
  await t.runAsync(() async {
    final e = t.element(find.byType(MaterialApp));
    await precacheImage(moonNight, e);
    await precacheImage(moonDay, e);
  });
  await t.pumpAndSettle();
  debugDisableShadows = true;
}

Future<void> shoot(WidgetTester t, String name) async {
  final box = t.renderObject<RenderRepaintBoundary>(find.byKey(shotKey));
  await t.runAsync(() async {
    final image = await box.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final f = File('build/shots/$name.png')..createSync(recursive: true);
    f.writeAsBytesSync(data!.buffer.asUint8List());
  });
}
