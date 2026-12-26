import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The scrolling body every screen uses. [bottom] is always in reach.
class ScreenBody extends StatelessWidget {
  const ScreenBody({
    super.key,
    required this.children,
    this.tab = false,
    this.bottom,
  });

  final List<Widget> children;
  final bool tab;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final top = math.max(54.0, safe.top + 8);
    final end = tab
        ? 82.0 + math.max(18, safe.bottom)
        : math.max(32.0, safe.bottom + 12);
    final bottom = this.bottom;
    final body = SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(24, top, 24, bottom == null ? end : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    if (bottom == null) return body;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          // What scrolls fades out above the button.
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: const [Colors.white, Color(0x00FFFFFF)],
              stops: [1 - 22 / math.max(r.height, 23), 1],
            ).createShader(r),
            child: body,
          ),
        ),
        Padding(padding: EdgeInsets.fromLTRB(24, 6, 24, end), child: bottom),
      ],
    );
  }
}
