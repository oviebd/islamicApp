import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../theme/layl.dart';

/// The app can be wrong, and an alem has the last word. It stands quietly on the
/// first screen and under Sources, and nowhere else.
class AskAlem extends StatelessWidget {
  const AskAlem({super.key, this.centred = false});
  final bool centred;

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.mayBeWrong,
    textAlign: centred ? TextAlign.center : TextAlign.start,
    style: T.body(13, color: Layl.of(context).muted, height: 1.4),
  );
}
