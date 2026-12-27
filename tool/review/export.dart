// Writes what the app says about prayer, and every figure, to build/review.
// tool/review/build.py makes the document for the scholar from it.
//
//   flutter test tool/review/export.dart && python3 tool/review/build.py
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sunnah/core/theme/layl.dart';
import 'package:sunnah/core/widgets/pose.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/prayer_way.dart';
import 'package:sunnah/data/prayers.dart';
import 'package:sunnah/data/prayer_poses.dart';

void main() {
  testWidgets('export', (t) async {
    final dir = Directory('build/review');
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync(recursive: true);
    final files = <String, String>{};

    Future<String> draw(Picture p, [int? ms]) async {
      final key = '${p.says} $ms';
      if (files[key] case final f?) return f;
      final f = files[key] = 'p${files.length + 1}.png';
      final n = ms == null ? PosePainter.framesOf(p, still: true) : 1;
      final cols = PosePainter.columnsOf(n);
      final size = Size(200.0 * cols, 170.0 * (n / cols).ceil());
      const k = 2.5;
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec)..scale(k);
      canvas.drawColor(const Color(0xFFFFFFFF), BlendMode.src);
      PosePainter(
        p,
        Layl.day,
        ms: ms,
        back: const Color(0xFFFFFFFF),
      ).paint(canvas, size);
      final img = rec.endRecording().toImageSync(
        (size.width * k).round(),
        (size.height * k).round(),
      );
      await t.runAsync(() async {
        final b = await img.toByteData(format: ui.ImageByteFormat.png);
        File('build/review/$f').writeAsBytesSync(b!.buffer.asUint8List());
      });
      return f;
    }

    Future<List<String>> filesOf(Picture p) async => switch (p) {
      HeadPicture() => [await draw(p, 1100), await draw(p, 5000)],
      // On an earlier "Allah", on "ilaha", on "illa Allah", and near the end.
      HandPicture() => [
        for (final w in [9, 20, 22, 25]) await draw(p, 1100 + w * 620 + 310),
      ],
      _ => [await draw(p)],
    };

    // The moves every prayer shares come first, then the rest as they appear.
    final steps = <PrayerStep>[
      ...PrayerForm.four.steps,
      Moves.thirdRakah,
      Moves.restOfRakah,
    ];
    final shared = steps.length;
    int at(PrayerStep s) {
      final i = steps.indexWhere((x) => identical(x, s));
      if (i >= 0) return i;
      steps.add(s);
      return steps.length - 1;
    }

    final guides = [
      for (final g in prayerGuides)
        {
          'id': g.id,
          'name': g.name,
          'group': g.group.name,
          'about': g.about,
          'when': [g.when.text, g.when.source],
          'rakahs': [
            for (final r in g.rakahs) [r.name, r.count, r.fard],
          ],
          'lines': [
            for (final l in g.lines) [l.text, l.source],
          ],
          'words': g.words,
          'differ': g.differ,
          'unlike': g.unlike,
          'count': g.form?.count,
          'steps': [
            for (final (i, s) in (g.form?.steps ?? const []).indexed)
              [at(s), g.form!.rakahAt(i)],
          ],
        },
    ];

    final out = <Map<String, Object?>>[];
    for (final s in steps) {
      final set = posesFor(s.play, const PrayerWay(), twoSittings: true);
      out.add({
        'name': s.name,
        'act': s.act,
        'source': s.source,
        'words': s.words,
        'differ': s.differ,
        'only': s.only,
        'note': set?.note ?? '',
        'women': set?.women ?? false,
        'pics': [
          for (final v in (set?.views ?? const <String, List<Shown>>{}).entries)
            if (v.key != 'Right hand')
              for (final x in v.value)
                {
                  'view': v.key,
                  'title': x.title,
                  'source': x.source,
                  'files': await filesOf(x.picture),
                  'frames': PosePainter.framesOf(x.picture, still: true),
                },
        ],
      });
    }

    final ways = [
      for (final p in WayPart.values)
        {
          'id': p.name,
          'title': p.title,
          'choices': [
            for (final (c, x) in picturesOf(p))
              {
                'id': c.name,
                'title': c.title,
                'source': c.source,
                'files': await filesOf(x.picture),
              },
          ],
        },
    ];

    final ids = {
      for (final s in steps) ...s.words,
      for (final g in prayerGuides) ...g.words,
    };
    final used = [
      for (final d in prayerWords)
        if (ids.contains(d.id)) d,
      for (final id in ids)
        if (!prayerWords.any((d) => d.id == id)) findDua(id)!,
    ];
    File('build/review/data.json').writeAsStringSync(
      const JsonEncoder.withIndent(' ').convert({
        'shared': shared,
        'steps': out,
        'guides': guides,
        'ways': ways,
        'schools': {
          for (final e in schoolWays.entries) e.key.name: e.value.toJson(),
        },
        'duas': [
          for (final d in used)
            {
              'id': d.id,
              'name': d.name,
              'arabic': d.arabic,
              'meaning': d.meaning,
              'source': d.source,
              'grades': d.grades,
              'note': d.note,
            },
        ],
      }),
    );
  });
}
