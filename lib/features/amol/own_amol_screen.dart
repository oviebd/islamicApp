import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/say.dart';
import '../../core/widgets/screen.dart';
import '../../data/own_amol.dart';
import '../../data/settings.dart';
import '../reminders/reminder_cubit.dart';
import '../settings/settings_bloc.dart';

/// Writes a new amol of the person's own, or changes the one with [id].
class OwnAmolScreen extends StatefulWidget {
  const OwnAmolScreen({super.key, this.id, this.swap});
  final String? id;

  /// The amol a new one takes the place of.
  final String? swap;

  @override
  State<OwnAmolScreen> createState() => _OwnAmolScreenState();
}

class _OwnAmolScreenState extends State<OwnAmolScreen> {
  late OwnAmol _a;
  late bool _remind;

  /// The phone is asking right now, so there is no answer yet.
  bool _asking = false;
  late final TextEditingController _name, _note;

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsBloc>().state;
    final old = widget.id == null ? null : s.ownOf(widget.id!);
    _a = old ?? const OwnAmol(name: '');
    _remind = old != null && s.reminders.contains(old.id);
    _name = TextEditingController(text: _a.name);
    _note = TextEditingController(text: _a.note);
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _fresh => _a.id.isEmpty;

  /// From every day, the first tap picks that day alone.
  void _day(int d) => setState(() {
    final next = _a.isDaily
        ? {d}
        : _a.days.contains(d)
        ? _a.days.difference({d})
        : {..._a.days, d};
    _a = _a.copyWith(days: next.isEmpty ? everyDay : next);
  });

  void _clock(int by) =>
      setState(() => _a = _a.copyWith(at: (_a.at + by) % (24 * 60)));

  Future<void> _toggleRemind() async {
    setState(() => _remind = !_remind);
    final phone = context.read<ReminderCubit>();
    if (!_remind || phone.state != false) return;
    setState(() => _asking = true);
    await phone.ask();
    if (mounted) setState(() => _asking = false);
  }

  void _save() {
    context.read<SettingsBloc>().add(
      OwnAmolSaved(
        _a.copyWith(name: _name.text.trim(), note: _note.text.trim()),
        remind: _remind,
        out: widget.swap,
      ),
    );
    say(context, _fresh ? 'Added to your amols' : 'Saved');
    // A swap began on the list of all amols, which has done its work.
    context.pop();
    if (widget.swap != null && context.canPop()) context.pop();
  }

  Future<void> _delete() async {
    final c = Layl.of(context), bloc = context.read<SettingsBloc>();
    final yes = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: c.sheet,
      barrierColor: const Color(0x8C0B1026),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (x) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Delete this amol?', style: T.display(24, color: c.ink)),
              const SizedBox(height: 6),
              Text(
                'It leaves your lists and its reminder stops. This cannot be '
                'undone. To stop it for a while, remove it from your list instead.',
                style: T.body(16, color: c.soft),
              ),
              const SizedBox(height: 18),
              GoldButton('Keep it', onTap: () => Navigator.of(x).pop(false)),
              const SizedBox(height: 10),
              OutlineButton('Delete', onTap: () => Navigator.of(x).pop(true)),
            ],
          ),
        ),
      ),
    );
    if (yes != true || !mounted) return;
    bloc.add(OwnAmolDeleted(_a.id));
    say(context, 'Deleted');
    // Its own page may be underneath, and has nothing left to show.
    context.go('/today');
    context.push('/my-amols');
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final refused = context.watch<ReminderCubit>().state == false;
    Widget head(String text) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(
        text,
        style: T.body(16, color: c.ink, weight: FontWeight.w600),
      ),
    );
    Widget step(String label, String value, int by, String key) => Row(
      children: [
        Expanded(
          child: Text(label, style: T.body(16, color: c.soft)),
        ),
        RoundButton(
          key: Key('$key-less'),
          icon: LaylIcons.minus,
          label: '$label, less',
          onTap: () => _clock(-by),
        ),
        SizedBox(
          width: 72,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: T.display(22, color: c.ink),
          ),
        ),
        RoundButton(
          key: Key('$key-more'),
          icon: LaylIcons.plus,
          label: '$label, more',
          onTap: () => _clock(by),
        ),
      ],
    );

    return ScreenBody(
      bottom: GoldButton(
        _fresh ? 'Add to my amols' : 'Save',
        onTap: _name.text.trim().isEmpty ? null : _save,
      ),
      children: [
        PageHeader(
          title: _fresh ? 'Write your own' : 'Edit your amol',
          sub: 'Kept on this phone',
          onBack: () => context.pop(),
        ),
        head('What do you want to do?'),
        LaylField(
          key: const Key('own-name'),
          hint: 'A few words',
          label: 'Name of your amol',
          controller: _name,
          max: OwnAmol.maxName,
          onChanged: (_) => setState(() {}),
        ),
        head('On which days?'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChipButton(
              'Every day',
              on: _a.isDaily,
              onTap: () => setState(() => _a = _a.copyWith(days: everyDay)),
            ),
            for (var d = 1; d <= 7; d++)
              ChoiceChipButton(
                shortDays[d - 1],
                key: Key('own-day-$d'),
                on: !_a.isDaily && _a.days.contains(d),
                onTap: () => _day(d),
              ),
          ],
        ),
        head('A note to yourself, if you like'),
        LaylField(
          key: const Key('own-note'),
          hint: '',
          label: 'A note to yourself',
          lines: 3,
          controller: _note,
          max: OwnAmol.maxNote,
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        Group(
          children: [
            LinkRow(
              title: 'Remind me',
              sub: _remind ? _a.remindLine : 'Off',
              trailing: LaylSwitch(
                key: const Key('own-remind'),
                on: _remind,
                label: 'Remind me',
                onTap: _toggleRemind,
              ),
            ),
          ],
        ),
        if (_remind) ...[
          if (refused && !_asking) ...[
            const SizedBox(height: 10),
            Text(
              'Your phone does not allow reminders yet, so this one will not '
              'come. Turn on notifications for Sunnah in the phone settings.',
              style: T.body(15, color: c.gold, weight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 14),
          Segments(
            labels: const ['After a prayer', 'At a time'],
            index: _a.after == null ? 1 : 0,
            onChanged: (i) => setState(
              () => _a = _a.copyWith(after: () => i == 0 ? Prayer.isha : null),
            ),
          ),
          const SizedBox(height: 14),
          if (_a.after != null)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in Prayer.values)
                  ChoiceChipButton(
                    p.label,
                    key: Key('own-after-${p.name}'),
                    on: _a.after == p,
                    onTap: () =>
                        setState(() => _a = _a.copyWith(after: () => p)),
                  ),
              ],
            )
          else ...[
            step(
              'Hour',
              _a.clock.replaceFirst(RegExp(r':\d+'), ''),
              60,
              'hour',
            ),
            const SizedBox(height: 10),
            step(
              'Minutes',
              (_a.at % 60).toString().padLeft(2, '0'),
              5,
              'minute',
            ),
          ],
        ],
        const SizedBox(height: 20),
        Text(
          'This is yours. The app gives it no source and no reward.',
          style: T.body(14, color: c.muted),
        ),
        if (!_fresh) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Transform.translate(
              offset: const Offset(-12, 0),
              child: TextLink(
                'Delete this amol',
                size: 14,
                color: c.muted,
                onTap: _delete,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
