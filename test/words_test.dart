import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/amols.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/prayer_poses.dart';
import 'package:sunnah/data/prayer_way.dart';
import 'package:sunnah/data/prayers.dart';
import 'package:sunnah/data/quran.dart';
import 'package:sunnah/data/zikr.dart';
import 'package:sunnah/l10n/content_bn.dart';

Map<String, dynamic> _arb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) => {
  for (final k in arb.keys)
    if (!k.startsWith('@')) k,
};

void main() {
  test('every word of the app is there in every language', () {
    expect(_keys(_arb('bn')), _keys(_arb('en')));
  });

  test('every religious text has its Bangla', () {
    final all = <String>[
      for (final a in amols) ...[a.name, a.when, a.what, a.why, a.remind],
      for (final a in amols) a.group,
      for (final set in zikrSets) ...[
        set.name,
        set.when,
        for (final d in set.duas) ...[d.said, d.meaning],
      ],
      for (final p in freePhrases) p.$1,
      for (final g in [...duaGroups, ...prayerDuaGroups]) ...[
        g.name,
        for (final d in g.duas) ...[d.name, d.when, d.meaning, d.note],
      ],
      for (final g in prayerGuides) ...[
        g.name,
        g.about,
        g.unlike,
        g.when.text,
        g.differ,
        for (final r in g.rakahs) ...[r.count, r.name],
        for (final l in g.lines) l.text,
        for (final s in g.form?.steps ?? const <PrayerStep>[]) ...[
          s.name,
          s.act,
          s.differ,
        ],
      ],
      for (final p in WayPart.values) ...[
        p.title,
        for (final c in p.choices) ...[c.title, c.source],
      ],
      for (final p in Pose.values) p.says,
      for (final s in quls) s.name,
    ];
    expect({
      for (final s in all)
        if (s.isNotEmpty && !contentBn.containsKey(s)) s,
    }, isEmpty);
  });
}
