import 'package:flutter_test/flutter_test.dart';

import 'pages.dart';
import 'support.dart';

void main() {
  setUpAll(loadFonts);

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
}
