import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/app_clock.dart';
import 'data/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    SunnahApp(
      store: await PrefsStore.open(),
      clock: AppClock.fromEnvironment(),
    ),
  );
}
