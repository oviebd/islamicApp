import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/pose.dart';
import '../../data/duas.dart';
import '../../data/prayer_poses.dart';
import '../dua/arabic_words.dart';
import '../settings/settings_bloc.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// Stands on every prayer and cannot be switched off.
class LearnFromTeacher extends StatelessWidget {
  const LearnFromTeacher({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return LaylCard(
      color: c.cardOn,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Niche(child: LineIcon(LaylIcons.people, color: c.gold, size: 22)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.learnFromTeacher,
                  style: T.body(17, color: c.ink, weight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.onlyFirstIdea,
                  style: T.body(15, color: c.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The moving pictures of one step. They play once and stop.
class PoseCard extends StatefulWidget {
  const PoseCard(this.set, {super.key});
  final PoseSet set;

  @override
  State<PoseCard> createState() => _PoseCardState();
}

class _PoseCardState extends State<PoseCard> {
  int _view = 0;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final set = widget.set, names = set.views.keys.toList();
    final shown = set.views[names[_view]]!;
    final note = [
      if (set.note.isNotEmpty) set.note.tx,
      if (set.women) context.l10n.womenDiffer,
    ].join(' ');
    return LaylCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (names.length > 1) ...[
            Segments(
              labels: [for (final n in names) n.tx],
              index: _view,
              onChanged: (i) => setState(() => _view = i),
            ),
            const SizedBox(height: 12),
          ],
          PoseGrid(key: ValueKey(_view), shown: shown),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(note, style: T.body(14, color: c.muted)),
            ),
          ],
          if (set.choice)
            _Link(context.l10n.chooseWay, onTap: () => context.push('/way')),
        ],
      ),
    );
  }
}

/// Pictures beside each other, all the same size, moving in time.
class PoseGrid extends StatefulWidget {
  const PoseGrid({
    super.key,
    required this.shown,
    this.auto = true,
    this.selected,
    this.onPick,
  });

  final List<Shown> shown;

  /// Starts by itself.
  final bool auto;

  /// Where the pictures are there to choose from.
  final int? selected;
  final ValueChanged<int>? onPick;

  @override
  State<PoseGrid> createState() => _PoseGridState();
}

class _PoseGridState extends State<PoseGrid>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(vsync: this);
  bool _started = false, _still = false;

  int get _length => widget.shown
      .map((s) => poseLength(s.picture))
      .reduce((a, b) => a > b ? a : b);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _run.stop();
    } else if (widget.auto && !_started) {
      _play();
    }
  }

  @override
  void didUpdateWidget(PoseGrid old) {
    super.didUpdateWidget(old);
    // Another way was chosen while this page was open.
    if (_started && !_still && old.shown.length != widget.shown.length) _play();
  }

  void _play() {
    if (_length == 0) return;
    _started = true;
    _run
      ..duration = Duration(milliseconds: _length)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final shown = widget.shown;
    final still = _still || !_started;
    final hands = shown.any((s) => s.picture is HandPicture);
    // A row of small postures needs the whole width.
    final wide =
        shown.length == 1 ||
        (still || widget.onPick != null) &&
            shown.any((s) => PosePainter.framesOf(s.picture, still: true) > 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Above the pictures, so that both are seen together.
        if (hands && widget.onPick == null) ...[
          _Tashahhud(_run, still: still, length: _length),
          const SizedBox(height: 8),
        ],
        for (var i = 0; i < shown.length; i += wide ? 1 : 2) ...[
          if (i > 0) const SizedBox(height: 10),
          if (wide)
            _cell(c, i, still)
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _cell(c, i, still)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: i + 1 < shown.length
                        ? _cell(c, i + 1, still)
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
        ],
        if (!_still && _length > 0)
          _Link(
            _started ? context.l10n.playAgain : context.l10n.play,
            onTap: () => setState(_play),
          ),
      ],
    );
  }

  Widget _cell(Layl c, int i, bool still) {
    final s = widget.shown[i], on = widget.selected == i;
    final pick = widget.onPick;
    final cell = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: s.picture.says,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ColoredBox(
              color: c.onCard,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: AspectRatio(
                    // One picture alone would fill the page.
                    aspectRatio: widget.shown.length == 1 && !still
                        ? 1.5
                        // Playing must not push the choices around.
                        : PosePainter.ratio(
                            s.picture,
                            still: still || pick != null,
                          ),
                    child: FittedBox(
                      child: SizedBox.fromSize(
                        size: Size(
                          200,
                          200 / PosePainter.ratio(s.picture, still: still),
                        ),
                        child: AnimatedBuilder(
                          animation: _run,
                          builder: (_, _) => CustomPaint(
                            painter: PosePainter(
                              s.picture,
                              c,
                              ms: still ? null : (_run.value * _length).round(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (s.title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(
              s.title.tx,
              style: T.body(15, color: c.ink, weight: FontWeight.w600),
            ),
          ),
        if (s.source.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
            child: Text(s.source.tx.cite, style: T.body(14, color: c.muted)),
          ),
      ],
    );
    if (pick == null) return cell;
    return Press(
      onTap: () => pick(i),
      selected: on,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: c
            .surface(on: on)
            .copyWith(
              border: Border.all(
                color: on ? c.fill : Colors.transparent,
                width: 2,
              ),
            ),
        child: cell,
      ),
    );
  }
}

/// A link that begins where the text above it begins.
class _Link extends StatelessWidget {
  const _Link(this.text, {required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Transform.translate(
      offset: const Offset(-8, 0),
      child: TextLink(text, onTap: onTap),
    ),
  );
}

/// The line of the tashahhud that is said while the finger moves. Cut from the
/// text the app has, never typed again.
class _Tashahhud extends StatelessWidget {
  const _Tashahhud(this.run, {required this.still, required this.length});
  final AnimationController run;
  final bool still;
  final int length;

  static const _ends = [4, 11, 17, 23, tashahhudWords];

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final size = context.select<SettingsBloc, int>((b) => b.state.arabicSize);
    final words = findDua('p-tashahhud')!.arabic.split(' ');
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: run,
        builder: (_, _) {
          final at = still ? -1 : wordAt((run.value * length).round()).floor();
          final row = still
              ? 3
              : _ends.indexWhere((e) => at < e).clamp(0, _ends.length - 1);
          // Every part takes the room of the longest, so nothing jumps.
          return IndexedStack(
            index: row,
            alignment: Alignment.center,
            children: [
              for (var r = 0; r < _ends.length; r++)
                Text.rich(
                  TextSpan(
                    children: [
                      for (var i = r == 0 ? 0 : _ends[r - 1]; i < _ends[r]; i++)
                        TextSpan(
                          text: '${words[i]} ',
                          style: TextStyle(color: i == at ? c.gold : c.ink),
                        ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  locale: const Locale('ar'),
                  style: T.arabic(
                    arabicPoints(size),
                    color: c.ink,
                    height: 1.9,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
