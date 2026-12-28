import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'room.dart';

/// Where the top bar starts. A phone on its side has no height to spare.
double screenTop(BuildContext context) {
  final safe = MediaQuery.paddingOf(context).top + 8;
  if (Room.of(context).isTablet) return math.max(36, safe);
  return MediaQuery.sizeOf(context).height < 480 ? safe : math.max(54, safe);
}

/// How far the last thing of a screen stays from its foot.
double _screenEnd(BuildContext context, {required bool tab}) {
  final safe = MediaQuery.paddingOf(context).bottom;
  return tab && !Room.of(context).isTablet
      ? 82.0 + math.max(18, safe)
      : math.max(32.0, safe + 12);
}

/// A scrolling column that fades out at the ends where something stays.
class _Scroll extends StatelessWidget {
  const _Scroll({
    super.key,
    required this.children,
    required this.padding,
    this.fadeTop = true,
    this.fadeEnd = false,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final bool fadeTop, fadeEnd;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (r) {
      final h = math.max(r.height, 33.0);
      const clear = Color(0x00FFFFFF);
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fadeTop ? clear : Colors.white,
          Colors.white,
          Colors.white,
          fadeEnd ? clear : Colors.white,
        ],
        stops: [0, 10 / h, 1 - 22 / h, 1],
      ).createShader(r);
    },
    child: SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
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
    this.wide = false,
  });

  final List<Widget> children;
  final Widget? header;
  final bool tab;
  final Widget? bottom;

  /// A new key starts the scrolling part at its top again.
  final Key? scrollKey;

  /// Laid out for the whole width of a tablet. Without it the screen stays one
  /// column of a readable width there, in the middle.
  final bool wide;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final room = Room.of(context);
      final side = room.isTablet && !wide
          ? math.max(room.margin, (box.maxWidth - columnWidth) / 2)
          : room.margin;
      final top = screenTop(context), end = _screenEnd(context, tab: tab);
      final header = this.header, bottom = this.bottom;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null)
            Padding(
              padding: EdgeInsets.fromLTRB(side, top, side, 0),
              child: header,
            ),
          Expanded(
            child: _Scroll(
              key: scrollKey,
              fadeTop: header != null,
              fadeEnd: bottom != null,
              padding: EdgeInsets.fromLTRB(
                side,
                header == null ? top : 0,
                side,
                bottom == null ? end : 22,
              ),
              children: children,
            ),
          ),
          if (bottom != null)
            Padding(
              padding: EdgeInsets.fromLTRB(side, 6, side, end),
              child: bottom,
            ),
        ],
      );
    },
  );
}

/// Two columns under one [header], each scrolling on its own.
class TwoPanes extends StatelessWidget {
  const TwoPanes({
    super.key,
    required this.header,
    required this.left,
    required this.right,
    this.leftFlex = 3,
    this.rightFlex = 4,
    this.rightKey,
  });

  final Widget header;

  /// The first of each is the space under the header, at least 10 high.
  final List<Widget> left, right;
  final int leftFlex, rightFlex;

  /// A new key starts the right column at its top again.
  final Key? rightKey;

  /// Room for the shadows of the cards, which the columns would cut off.
  static const _shade = 14.0;

  @override
  Widget build(BuildContext context) {
    final side = Room.of(context).margin, end = _screenEnd(context, tab: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(side, screenTop(context), side, 0),
          child: header,
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: leftFlex,
                child: _Scroll(
                  key: const Key('left-pane'),
                  padding: EdgeInsets.fromLTRB(side, 0, _shade, end),
                  children: left,
                ),
              ),
              Expanded(
                flex: rightFlex,
                child: _Scroll(
                  key: rightKey ?? const Key('right-pane'),
                  padding: EdgeInsets.fromLTRB(_shade, 0, side, end),
                  children: right,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
