import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The scrolling body every screen uses. [bottom] stays in reach at the end.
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
    final end = tab ? 82.0 + math.max(18, safe.bottom) : math.max(32.0, safe.bottom + 12);
    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(24, top, 24, bottom == null ? end : 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
        if (bottom != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 16, 24, end),
              child: Align(alignment: Alignment.bottomCenter, child: bottom),
            ),
          ),
      ],
    );
  }
}
