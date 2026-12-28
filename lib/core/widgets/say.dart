import 'package:material_ui/material_ui.dart';

import '../theme/layl.dart';
import 'controls.dart';
import '../../l10n/l10n.dart';

/// A short word at the foot of the screen, gone by itself. With [undo] it can
/// be taken back while it is there.
void say(BuildContext context, String text, {VoidCallback? undo}) {
  final c = Layl.of(context);
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: Colors.transparent,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 84),
        padding: EdgeInsets.zero,
        duration: Duration(milliseconds: undo == null ? 2400 : 5000),
        content: Center(
          heightFactor: 1,
          child: Container(
            padding: undo == null
                ? const EdgeInsets.symmetric(horizontal: 18, vertical: 11)
                : const EdgeInsets.only(left: 18, right: 6),
            decoration: BoxDecoration(
              color: c.ink,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: T.body(15, color: c.bg, weight: FontWeight.w600),
                  ),
                ),
                if (undo != null)
                  // A button of its own for a screen reader.
                  Semantics(
                    container: true,
                    child: TextLink(
                      context.l10n.undo,
                      size: 14,
                      color: c.bg,
                      onTap: () {
                        messenger.removeCurrentSnackBar();
                        undo();
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
}
