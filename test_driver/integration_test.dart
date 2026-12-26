import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

void _save(String name, List<int> bytes) => File('build/device/$name.png')
  ..createSync(recursive: true)
  ..writeAsBytesSync(bytes);

Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    _save(name, bytes);
    return true;
  },
  responseDataCallback: (data) async {
    final widgets = data?['widgets'] as Map<String, dynamic>? ?? const {};
    widgets.forEach(
      (name, png) => _save('widget-$name', base64Decode(png as String)),
    );
  },
);
