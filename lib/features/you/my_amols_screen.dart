import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/say.dart';
import '../../core/widgets/screen.dart';
import '../../data/amols.dart';
import '../settings/settings_bloc.dart';

class MyAmolsScreen extends StatelessWidget {
  const MyAmolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final three = context.watch<SettingsBloc>().state.three;
    final bloc = context.read<SettingsBloc>();
    return ScreenBody(
      children: [
        PageHeader(
          title: 'My amols',
          sub: 'Your one to three',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 22),
        for (final (i, id) in three.indexed)
          Padding(
            key: ValueKey(id),
            padding: const EdgeInsets.only(bottom: 10),
            child: Rise(
              order: i,
              child: LaylCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                amolById(id).name,
                                style: T.body(
                                  16,
                                  color: c.ink,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                amolById(id).when,
                                style: T.body(13, color: c.muted),
                              ),
                            ],
                          ),
                        ),
                        if (i > 0)
                          RoundButton(
                            key: Key('up-$id'),
                            icon: LaylIcons.up,
                            label: 'Move ${amolById(id).name} up',
                            onTap: () => bloc.add(AmolMovedUp(id)),
                          )
                        else
                          const SizedBox(height: 44),
                      ],
                    ),
                    Transform.translate(
                      offset: const Offset(-12, 0),
                      child: Row(
                        children: [
                          TextLink(
                            'Open',
                            size: 14,
                            onTap: () => context.push('/amol/$id'),
                          ),
                          TextLink(
                            'Swap',
                            size: 14,
                            onTap: () {
                              bloc.add(AmolToggled(id));
                              say(context, 'Choose what takes its place');
                              context.push('/all');
                            },
                          ),
                          TextLink(
                            'Retire',
                            size: 14,
                            color: c.muted,
                            onTap: () {
                              bloc.add(AmolToggled(id));
                              say(context, 'Retired. Its history is kept.');
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (three.length < 3)
          OutlineButton(
            'Add an amol',
            icon: LaylIcons.plus,
            onTap: () => context.push('/all'),
          ),
        const SizedBox(height: 18),
        Text(
          'Three is the most the app will show in a day. Retired amols keep their history.',
          style: T.body(14, color: c.muted),
        ),
      ],
    );
  }
}
