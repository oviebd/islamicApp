import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/star.dart';
import '../../data/amols.dart';
import '../../data/duas.dart';
import '../../data/prayers.dart';
import '../../data/share_repository.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// Writes the report and hands it to the phone to send. There is no server.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, this.amol, this.dua, this.prayer});
  final String? amol, dua, prayer;

  /// What it is about and its sources, or null for the app itself.
  ({String name, String sources})? get about {
    if (amol case final id?) {
      final a = amolById(id);
      return (name: a.name, sources: a.sources.join(', '));
    }
    if (dua case final id?) {
      if (findDua(id) case final d?) return (name: d.name, sources: d.source);
    }
    if (prayer case final id?) {
      if (findGuide(id) case final g?) {
        return (name: g.name, sources: g.sources.join(', '));
      }
    }
    return null;
  }

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  /// The report itself stays in English, for the person who reads it.
  static const _kinds = [
    'The reference', 'The translation', 'The time', 'The ruling', //
    'Something else',
  ];
  String _kind = '', _note = '';
  bool _sent = false;

  Future<void> _send() async {
    final a = widget.about;
    final ok = await context.read<ShareRepository>().text(
      [
        'Sunnah Amol, error report',
        'About: ${a?.name ?? 'The app'}',
        if (a != null) 'Sources: ${a.sources}',
        'What looks wrong: $_kind',
        if (_note.trim().isNotEmpty) _note.trim(),
      ].join('\n'),
      subject: 'Sunnah Amol: ${a?.name ?? 'error report'}',
    );
    if (ok && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
    final a = widget.about;
    final kinds = [
      l.kindReference,
      l.kindTranslation,
      l.kindTime,
      l.kindRuling,
      l.kindElse,
    ];
    TextStyle head() => T.body(16, color: c.ink, weight: FontWeight.w600);
    final header = PageHeader(
      title: l.reportError,
      sub: l.itGoes,
      onBack: () => context.pop(),
    );
    if (_sent) {
      return ScreenBody(
        bottom: OutlineButton(l.back, onTap: () => context.pop()),
        header: header,
        children: [
          const SizedBox(height: 110),
          const Center(child: StarMark(value: 1, size: 96)),
          const SizedBox(height: 20),
          Text(
            l.thankYou,
            textAlign: TextAlign.center,
            style: T.display(26, color: c.ink),
          ),
          const SizedBox(height: 8),
          Text(
            l.personChecks,
            textAlign: TextAlign.center,
            style: T.body(16, color: c.soft),
          ),
        ],
      );
    }
    return ScreenBody(
      bottom: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: _kind.isEmpty ? .45 : 1,
        child: GoldButton(l.send, onTap: _kind.isEmpty ? null : _send),
      ),
      header: header,
      children: [
        const SizedBox(height: 20),
        LaylCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.aboutHead, style: T.body(14, color: c.muted)),
              const SizedBox(height: 2),
              Text(
                a == null ? l.theApp : a.name.tx,
                style: T.body(17, color: c.ink, weight: FontWeight.w600),
              ),
              if (a != null) ...[
                const SizedBox(height: 2),
                Text(a.sources.cite, style: T.body(14, color: c.muted)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(l.whatWrong, style: head()),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, k) in _kinds.indexed)
              ChoiceChipButton(
                kinds[i],
                on: _kind == k,
                onTap: () => setState(() => _kind = k),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(l.tellMore, style: head()),
        const SizedBox(height: 8),
        LaylField(
          key: const Key('note'),
          hint: '',
          label: l.tellMoreLabel,
          lines: 4,
          onChanged: (v) => _note = v,
        ),
        const SizedBox(height: 10),
        Text(l.phoneAsks, style: T.body(14, color: c.muted)),
      ],
    );
  }
}
