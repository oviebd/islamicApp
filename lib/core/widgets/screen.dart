import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Where the top bar starts. A phone on its side has no height to spare.
double screenTop(BuildContext context) {
  final safe = MediaQuery.paddingOf(context).top + 8;
  return MediaQuery.sizeOf(context).height < 480 ? safe : math.max(54, safe);
}

/// The scrolling body every screen uses. [header] and [bottom] stay where they
/// are, and what scrolls fades out beside them. The first of the [children] is
/// the space under the header, at least 10 high.
class ScreenBody extends StatelessWidget {
  const ScreenBody({
    super.key,
    required this.children,
    this.header,
    this.tab = false,
    this.bottom,
    this.scrollKey,
  });

  final List<Widget> children;
  final Widget? header;
  final bool tab;
  final Widget? bottom;

  /// A new key starts the scrolling part at its top again.
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final top = screenTop(context);
    final end = tab
        ? 82.0 + math.max(18, safe.bottom)
        : math.max(32.0, safe.bottom + 12);
    final header = this.header, bottom = this.bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(padding: EdgeInsets.fromLTRB(20, top, 20, 0), child: header),
        Expanded(
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) {
              final h = math.max(r.height, 33.0);
              const clear = Color(0x00FFFFFF);
              return LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  header == null ? Colors.white : clear,
                  Colors.white,
                  Colors.white,
                  bottom == null ? Colors.white : clear,
                ],
                stops: [0, 10 / h, 1 - 22 / h, 1],
              ).createShader(r);
            },
            child: SingleChildScrollView(
              key: scrollKey,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                20,
                header == null ? top : 0,
                20,
                bottom == null ? end : 22,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
        if (bottom != null)
          Padding(padding: EdgeInsets.fromLTRB(20, 6, 20, end), child: bottom),
      ],
    );
  }
}
