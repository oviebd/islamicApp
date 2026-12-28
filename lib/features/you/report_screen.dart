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
        'Sunnah app, error report',
        'About: ${a?.name ?? 'The app'}',
        if (a != null) 'Sources: ${a.sources}',
        'What looks wrong: $_kind',
        if (_note.trim().isNotEmpty) _note.trim(),
      ].join('\n'),
      subject: 'Sunnah app: ${a?.name ?? 'error report'}',
    );
    if (ok && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final a = widget.about;
    TextStyle head() => T.body(16, color: c.ink, weight: FontWeight.w600);
    final header = PageHeader(
      title: 'Report an error',
      sub: 'It goes to a person',
      onBack: () => context.pop(),
    );
    if (_sent) {
      return ScreenBody(
        bottom: OutlineButton('Back', onTap: () => context.pop()),
        header: header,
        children: [
          const SizedBox(height: 110),
          const Center(child: StarMark(value: 1, size: 96)),
          const SizedBox(height: 20),
          Text(
            'Thank you',
            textAlign: TextAlign.center,
            style: T.display(26, color: c.ink),
          ),
          const SizedBox(height: 8),
          Text(
            'A person checks it against the source. If it is wrong, the next update fixes it.',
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
        child: GoldButton('Send', onTap: _kind.isEmpty ? null : _send),
      ),
      header: header,
      children: [
        const SizedBox(height: 20),
        LaylCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('About', style: T.body(14, color: c.muted)),
              const SizedBox(height: 2),
              Text(
                a?.name ?? 'The app',
                style: T.body(17, color: c.ink, weight: FontWeight.w600),
              ),
              if (a != null) ...[
                const SizedBox(height: 2),
                Text(a.sources, style: T.body(14, color: c.muted)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('What looks wrong?', style: head()),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in _kinds)
              ChoiceChipButton(
                k,
                on: _kind == k,
                onTap: () => setState(() => _kind = k),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Tell us more, if you like', style: head()),
        const SizedBox(height: 8),
        LaylField(
          key: const Key('note'),
          hint: '',
          label: 'Tell us more',
          lines: 4,
          onChanged: (v) => _note = v,
        ),
        const SizedBox(height: 10),
        Text(
          'Your phone asks which app should send it.',
          style: T.body(14, color: c.muted),
        ),
      ],
    );
  }
}
