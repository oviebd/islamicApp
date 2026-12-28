import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/layl.dart';
import 'line_icon.dart';
import '../../l10n/l10n.dart';

/// Shrinks a little while pressed, as in the design.
class Press extends StatefulWidget {
  const Press({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
    this.selected,
    this.excludeChild = false,
  });

  final VoidCallback? onTap;
  final Widget child;
  final String? label;
  final bool? selected;
  final bool excludeChild;

  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    label: widget.label,
    selected: widget.selected,
    excludeSemantics: widget.excludeChild,
    onTap: widget.excludeChild ? widget.onTap : null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? .97 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    ),
  );
}

const _fade = Duration(milliseconds: 350);

class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconSize = 20,
    this.plain = false,
    this.inCard = false,
    this.opacity = 1,
  });

  final String icon, label;
  final VoidCallback? onTap;
  final double iconSize, opacity;
  final bool plain, inCard;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Press(
      onTap: onTap,
      label: label,
      excludeChild: true,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: plain
            ? null
            : BoxDecoration(
                color: inCard ? c.onCard : c.control,
                shape: BoxShape.circle,
              ),
        child: AnimatedOpacity(
          duration: _fade,
          opacity: opacity,
          child: LineIcon(icon, size: iconSize, color: c.ink),
        ),
      ),
    );
  }
}

class GoldButton extends StatelessWidget {
  const GoldButton(this.text, {super.key, required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(
        minHeight: 54,
        minWidth: double.infinity,
      ),
      decoration: BoxDecoration(
        color: Layl.of(context).fill,
        borderRadius: BorderRadius.circular(27),
        boxShadow: [Layl.of(context).shadow],
      ),
      child: Center(
        heightFactor: 1,
        child: Text(
          text,
          style: T.body(17, color: Layl.onFill, weight: FontWeight.w600),
        ),
      ),
    ),
  );
}

class OutlineButton extends StatelessWidget {
  const OutlineButton(
    this.text, {
    super.key,
    required this.onTap,
    this.icon,
    this.pad = 20,
  });

  final double pad;

  final String text;
  final String? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Press(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: EdgeInsets.symmetric(horizontal: pad),
        decoration: BoxDecoration(
          color: c.control,
          borderRadius: BorderRadius.circular(27),
          boxShadow: c.isDay ? [c.shadow] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              LineIcon(icon!, color: c.ink),
              const SizedBox(width: 12),
            ],
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: T.body(16, color: c.ink, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TextLink extends StatelessWidget {
  const TextLink(
    this.text, {
    super.key,
    required this.onTap,
    this.size = 16,
    this.color,
  });

  final Color? color;

  final String text;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Center(
        heightFactor: 1,
        widthFactor: 1,
        child: Text(
          text,
          style: T.body(
            size,
            color: color ?? Layl.of(context).gold,
            weight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

class ChoiceChipButton extends StatelessWidget {
  const ChoiceChipButton(
    this.text, {
    super.key,
    required this.on,
    required this.onTap,
  });

  final String text;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Press(
      onTap: onTap,
      selected: on,
      child: AnimatedContainer(
        duration: _fade,
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: on ? c.fill : c.control,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            text,
            style: T.body(
              15,
              color: on ? Layl.onFill : c.ink,
              weight: on ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class Segments extends StatelessWidget {
  const Segments({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), n = labels.length;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.control,
        borderRadius: BorderRadius.circular(24),
        boxShadow: c.isDay ? [c.shadow] : null,
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 320),
            curve: const Cubic(.3, 1.2, .4, 1),
            alignment: Alignment(n == 1 ? 0 : 2 * index / (n - 1) - 1, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / n,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.fill,
                  borderRadius: BorderRadius.circular(21),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (i, l) in labels.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (i != index) HapticFeedback.selectionClick();
                        onChanged(i);
                      },
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: T.body(
                                15,
                                color: i == index ? Layl.onFill : c.ink,
                                weight: i == index
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                              child: Text(l, maxLines: 1),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class LaylSwitch extends StatelessWidget {
  const LaylSwitch({
    super.key,
    required this.on,
    required this.label,
    required this.onTap,
  });

  final bool on;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Semantics(
      toggled: on,
      label: label,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: SizedBox(
          width: 52,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 52,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: on ? c.fill : c.off,
                borderRadius: BorderRadius.circular(15),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The name of a part of a screen.
class SectionHead extends StatelessWidget {
  const SectionHead(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10, left: 4, right: 4),
    child: Semantics(
      header: true,
      child: Text(text, style: T.display(20, color: Layl.of(context).ink)),
    ),
  );
}

/// Rows that belong together. Each has its own card, or, when [joined], they
/// share one with thin lines between them, as in a list of settings.
class Group extends StatelessWidget {
  const Group({
    super.key,
    required this.children,
    this.footer,
    this.color,
    this.joined = false,
    this.columns = 1,
  });

  final List<Widget> children;

  /// How many cards stand side by side, where there is room for it.
  final int columns;

  /// Another colour, where the group stands on a sheet.
  final Color? color;
  final bool joined;

  /// A short explanation under the card.
  final InlineSpan? footer;

  Widget _card(Layl c, Widget child) => DecoratedBox(
    decoration: c.surface(color: color),
    child: ClipRRect(borderRadius: BorderRadius.circular(20), child: child),
  );

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final footer = this.footer;
    if (children.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (joined)
          _card(
            c,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, row) in children.indexed) ...[
                  if (i > 0)
                    Container(
                      height: .7,
                      margin: const EdgeInsets.only(left: 16),
                      color: c.line,
                    ),
                  row,
                ],
              ],
            ),
          )
        else if (columns > 1)
          for (var i = 0; i < children.length; i += columns) ...[
            if (i > 0) const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var n = i; n < i + columns; n++) ...[
                    if (n > i) const SizedBox(width: 12),
                    Expanded(
                      child: n < children.length
                          ? _card(c, children[n])
                          : const SizedBox(),
                    ),
                  ],
                ],
              ),
            ),
          ]
        else
          for (final (i, row) in children.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            KeyedSubtree(
              // Keeps a row's state with it when the list moves.
              key: row.key == null ? null : ValueKey((row.key,)),
              child: _card(c, row),
            ),
          ],
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text.rich(footer, style: T.body(13, color: c.muted)),
          ),
      ],
    );
  }
}

/// Lights up under the finger and lets go softly, as a row on an iPhone does.
class PressRow extends StatefulWidget {
  const PressRow({super.key, required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  State<PressRow> createState() => _PressRowState();
}

class _PressRowState extends State<PressRow> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    if (widget.onTap == null) return widget.child;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        child: AnimatedContainer(
          duration: Duration(milliseconds: _down ? 0 : 350),
          color: c.ink.withValues(alpha: _down ? .09 : 0),
          child: widget.child,
        ),
      ),
    );
  }
}

/// A row of a [Group]. It opens something, or holds a value or a switch.
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.title,
    this.sub,
    this.value,
    this.onTap,
    this.leading,
    this.trailing,
  });

  final String title;
  final String? sub, value;
  final VoidCallback? onTap;

  final Widget? leading;

  /// Takes the place of the arrow.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return PressRow(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: sub == null ? 54 : 66),
        padding: EdgeInsets.fromLTRB(16, 10, onTap == null ? 16 : 12, 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: T.body(17, color: c.ink, weight: FontWeight.w600),
                  ),
                  if (sub != null) ...[
                    const SizedBox(height: 2),
                    Text(sub!, style: T.body(15, color: c.muted)),
                  ],
                ],
              ),
            ),
            if (value != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    value!,
                    textAlign: TextAlign.right,
                    style: T.body(17, color: c.muted),
                  ),
                ),
              ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ] else if (onTap != null) ...[
              const SizedBox(width: 8),
              const Chevron(),
            ],
          ],
        ),
      ),
    );
  }
}

/// The quiet arrow at the end of a row.
class Chevron extends StatelessWidget {
  const Chevron({super.key});

  @override
  Widget build(BuildContext context) => LineIcon(
    LaylIcons.next,
    size: 17,
    color: Layl.of(context).muted.withValues(alpha: .7),
  );
}

/// A field to search or write in.
class LaylField extends StatelessWidget {
  const LaylField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
    this.icon,
    this.lines = 1,
    this.label,
    this.max,
  });

  final String hint;
  final String? icon, label;
  final TextEditingController? controller;
  final ValueChanged<String> onChanged;
  final int lines;

  /// The most letters it takes.
  final int? max;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: EdgeInsets.symmetric(
        horizontal: 15,
        vertical: lines > 1 ? 13 : 0,
      ),
      decoration: BoxDecoration(
        color: c.control,
        borderRadius: BorderRadius.circular(lines > 1 ? 18 : 23),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            LineIcon(icon!, color: c.ink),
            const SizedBox(width: 11),
          ],
          Expanded(
            child: Semantics(
              label: label,
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                inputFormatters: [
                  if (max != null) LengthLimitingTextInputFormatter(max),
                ],
                minLines: lines,
                maxLines: lines,
                autocorrect: lines > 1,
                style: T.body(17, color: c.ink),
                cursorColor: c.gold,
                decoration: InputDecoration.collapsed(
                  hintText: hint,
                  hintStyle: T.body(17, color: c.muted),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LaylSlider extends StatelessWidget {
  const LaylSlider({
    super.key,
    required this.value,
    required this.max,
    required this.label,
    required this.onChanged,
    this.min = 0,
    this.divisions,
  });

  final double value, min, max;
  final int? divisions;
  final String label;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return SliderTheme(
      data: SliderThemeData(
        trackHeight: 4,
        activeTrackColor: c.fill,
        inactiveTrackColor: c.ring,
        thumbColor: c.fill,
        overlayColor: c.fill.withValues(alpha: .16),
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.transparent,
        thumbShape: const RoundSliderThumbShape(
          enabledThumbRadius: 12,
          elevation: 0,
        ),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
      ),
      child: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        semanticFormatterCallback: (_) => label,
        onChanged: onChanged,
      ),
    );
  }
}

/// A small gold label, for example "Open now".
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: c.cardOn,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: T.body(12, color: c.gold, weight: FontWeight.w600),
      ),
    );
  }
}

/// A soft rounded card.
class LaylCard extends StatelessWidget {
  const LaylCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.shadow,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Container(
      padding: padding,
      decoration: c
          .surface(color: color)
          .copyWith(boxShadow: shadow ?? [c.shadow]),
      child: child,
    );
  }
}

/// A row that can be chosen: title, small line, and something on the right.
class PickTile extends StatelessWidget {
  const PickTile({
    super.key,
    required this.title,
    required this.sub,
    required this.on,
    required this.onTap,
    this.trailing,
    this.leading,
    this.minHeight = 60,
    this.titleSize = 17,
  });

  final String title, sub;
  final bool on;
  final VoidCallback onTap;
  final Widget? trailing, leading;
  final double minHeight, titleSize;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Press(
      onTap: onTap,
      selected: on,
      child: AnimatedContainer(
        duration: _fade,
        constraints: BoxConstraints(minHeight: minHeight),
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: minHeight < 60 ? 6 : 9,
        ),
        decoration: c.surface(on: on),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: T.body(
                      titleSize,
                      color: c.ink,
                      weight: FontWeight.w600,
                    ),
                  ),
                  Text(sub, style: T.body(14, color: c.muted)),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Header of a screen that was opened from another one.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.sub,
    required this.onBack,
    this.action,
    this.titleSize = 24,
  });

  final double titleSize;
  final String title, sub;
  final VoidCallback onBack;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Row(
      children: [
        RoundButton(
          icon: LaylIcons.back,
          iconSize: 22,
          label: context.l10n.back,
          onTap: onBack,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: T.display(titleSize, color: c.ink)),
              Text(sub, style: T.body(14, color: c.soft)),
            ],
          ),
        ),
        if (action != null) ...[const SizedBox(width: 8), action!],
      ],
    );
  }
}

/// Rows rise one after another when a screen opens.
class Rise extends StatefulWidget {
  const Rise({super.key, required this.order, required this.child});

  final int order;
  final Widget child;

  @override
  State<Rise> createState() => _RiseState();
}

class _RiseState extends State<Rise> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 580 + 45 * widget.order.clamp(0, 8)),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.value > 0 || _c.isAnimating) return;
    MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final from = 1 - 500 / _c.duration!.inMilliseconds;
    final a = CurvedAnimation(
      parent: _c,
      curve: Interval(from, 1, curve: const Cubic(.2, .8, .2, 1)),
    );
    return AnimatedBuilder(
      animation: a,
      builder: (_, child) => Opacity(
        opacity: a.value.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - a.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}
