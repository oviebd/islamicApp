// Makes docs/content/dua-review.pdf: every Arabic text of the app with how it
// sounds, its meaning and its source, for a scholar to tick. Needs Chrome on a
// Mac.
//
//   flutter test tool/review/duas.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/pronounce.dart';
import 'package:sunnah/data/quran.dart';
import 'package:sunnah/l10n/content_bn.dart';

/// What we know is open about a text, by its id.
const _open = {
  'p-istikhara': 'হাদিসে বর্ণনাকারী একটি অংশে সন্দেহ করে দুটি পাঠ বলেছেন। আমরা আরবিতে প্রথম পাঠ রেখেছি, আর “أَوْ قَالَ” অংশটি বাদ দিয়ে note-এ অনুবাদে লিখেছি। ঠিক আছে?',
  'evening-open': 'মুসলিম ২৭২৩-এ মাঝখানে বর্ণনাকারীর কথা “قَالَ أُرَاهُ قَالَ فِيهِنَّ” আছে। আমরা সেটি বাদ দিয়ে দুই অংশ জোড়া দিয়েছি। ঠিক আছে?',
  'tahajjud-2': 'দুআর আরবির ভেতরে “وَمُحَمَّدٌ صلى الله عليه وسلم حَقٌّ” আছে। দরূদের অংশটি সম্ভবত বর্ণনাকারীর যোগ করা। দুআর অংশ হিসেবে থাকবে, নাকি বাদ যাবে?',
  'takbir': 'ইবনে আবি শাইবাহ ৫৭৬৯ আমরা যাচাই করতে পারিনি, আর হরকত অন্য হাদিসের লেখা থেকে মিলিয়ে বসানো। মূল কিতাবের সাথে মিলিয়ে দেখুন।',
};

void main() {
  test('dua review', () async {
    const e = HtmlEscape();
    String ar(DailyDua d) =>
        e.convert(markedArabic(d.arabic, d.ayat)).replaceAll('\n', '<br>');
    String lines(String s) => e.convert(s).replaceAll('\n', '<br>');

    final texts = [
      for (final g in duaGroups)
        for (final d in g.duas) (g.name, d),
      for (final d in prayerWords) ('Words of prayer', d),
    ];

    var n = 0;
    var group = '';
    final body = StringBuffer();
    for (final (g, d) in texts) {
      n++;
      if (g != group) {
        group = g;
        body.write(
          '<h2>${e.convert(g)} · ${e.convert(contentBn[g] ?? '')}</h2>',
        );
      }
      final flag = _open[d.id];
      body.write('''
<section>
<h3><b>D$n</b> ${e.convert(d.name)} · ${e.convert(contentBn[d.name] ?? '')}</h3>
${flag == null ? '' : '<p class="flag">$flag</p>'}
<p class="ar" dir="rtl" lang="ar">${ar(d)}</p>
<p class="said">${lines(soundOf(d.arabic, d.ayat, bangla: true))}</p>
<p class="said">${lines(soundOf(d.arabic, d.ayat))}</p>
<p>${e.convert(contentBn[d.meaning] ?? '')}</p>
<p class="en">${e.convert(d.meaning)}</p>
<p class="src">${e.convert(d.source)}${d.grades.isEmpty ? '' : ' · ${e.convert(d.grades)}'}</p>
<div class="tick"><span>☐ আরবি ঠিক</span><span>☐ উচ্চারণ ঠিক</span><span>☐ অর্থ ঠিক</span><span>☐ বদলাতে হবে:</span><i></i></div>
</section>''');
    }

    final font = File('assets/fonts/DigitalKhattIndoPak.otf').absolute.uri;
    final html =
        '''
<!doctype html><html lang="bn"><meta charset="utf-8"><title>দুআ ও সূরা: আলেমের পর্যালোচনার জন্য</title>
<style>
@font-face{font-family:IndoPak;src:url($font)}
@page{size:A4;margin:16mm 15mm;@bottom-right{content:counter(page) " / " counter(pages);font:8pt "Helvetica Neue"}}
body{font:10.5pt/1.55 "Helvetica Neue","Kohinoor Bangla",sans-serif;color:#17203f;margin:0}
h1{font-size:22pt;margin:0 0 4mm} h2{font-size:14pt;margin:6mm 0 3mm;break-after:avoid} h3{font-size:11pt;margin:0 0 1mm;break-after:avoid}
p{margin:0 0 1.5mm}
section{border:1px solid #cfd6e8;border-radius:8px;padding:3.5mm 4mm;margin:0 0 3.5mm}
.tick,.flag,h3{break-inside:avoid} .ar{font:18pt/2.1 IndoPak;text-align:right}
.said{font-weight:600} .en{color:#5b6486;font-size:9pt} .src{color:#8a5a00;font-size:9pt}
.flag{background:#fdeec6;border-radius:5px;padding:2mm 3mm;font-weight:600}
.tick{display:flex;gap:5mm;align-items:end;border-top:1px dashed #cfd6e8;padding-top:2mm;font-size:9pt} .tick i{flex:1;border-bottom:1px solid #9aa4c0;height:5mm}
</style>
<h1>দুআ ও সূরা: আলেমের পর্যালোচনার জন্য</h1>
<p>মোট $n টি আরবি লেখা। <b>কোনো আলেম এখনো এগুলো দেখেননি।</b></p>
<p>উচ্চারণ হরকত দেখে software দিয়ে বানানো। এতে তাজবিদের নিয়ম (গুন্নাহ, ইখফা, ইদগাম, মাদের দৈর্ঘ্য) দেখানো হয়নি। বাংলা অর্থ ও ইংরেজি অর্থ আমাদের নিজের।</p>
<p>হলুদ ঘরের প্রশ্নগুলো আগে দেখুন।</p>
$body
<h2>স্বাক্ষর</h2>
<section><p>নাম:</p><p>প্রতিষ্ঠান ও যোগাযোগ:</p><p>তারিখ ও স্বাক্ষর:</p><p>&nbsp;</p></section>
</html>''';

    final dir = Directory('build/review-duas')..createSync(recursive: true);
    final page = File('${dir.path}/review.html')..writeAsStringSync(html);
    final pdf = File('docs/content/dua-review.pdf');
    final r = await Process.run(
      '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
      [
        '--headless=new',
        '--disable-gpu',
        '--no-pdf-header-footer',
        '--user-data-dir=${dir.absolute.path}/chrome',
        '--print-to-pdf=${pdf.absolute.path}',
        '${page.absolute.uri}',
      ],
    );
    expect(r.exitCode, 0);
    expect(pdf.existsSync(), isTrue);
  });
}
