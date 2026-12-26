import 'package:material_ui/material_ui.dart';

import '../theme/layl.dart';

/// A short word at the foot of the screen, gone by itself.
void say(BuildContext context, String text) {
  final c = Layl.of(context);
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: Colors.transparent,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 84),
        padding: EdgeInsets.zero,
        duration: const Duration(milliseconds: 2400),
        content: Center(
          heightFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            decoration: BoxDecoration(
              color: c.ink,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: T.body(14, color: c.bg, weight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
}
