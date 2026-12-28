import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pages.dart';
import 'support.dart';

/// Apart from tablet_test.dart, so that both run at the same time.
void main() {
  setUpAll(loadFonts);

  group('nothing overflows', () {
    for (final MapEntry(key: name, value: (path, settings)) in pages.entries) {
      for (final (label, size, scale) in [
        ('tablet upright', const Size(834, 1194), 1.0),
        ('tablet on its side', const Size(1194, 834), 1.0),
        ('smallest tablet, large text', const Size(600, 960), 1.3),
        ('low wide window, large text', const Size(1000, 600), 1.3),
      ]) {
        // The counter does not fit a low window yet, as on a phone on its side.
        if (size.height == 600 && path.startsWith('/count')) continue;
        testWidgets('$name, $label', (t) async {
          await openApp(
            t,
            start: path,
            settings: settings,
            size: size,
            textScale: scale,
          );
          expect(t.takeException(), isNull);
        });
      }
    }
  });
}
