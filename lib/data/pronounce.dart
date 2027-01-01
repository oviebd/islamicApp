// How the Arabic sounds, in English or Bangla letters, worked out from its
// vowel marks. A help to read along, not a replacement for a teacher: it leaves
// out the rules of tajweed. No scholar has checked it.

import 'quran.dart';

/// One sound of the text: a consonant, or nothing at the head of a word, and
/// the vowel after it.
class _Sound {
  _Sound(this.letter);

  /// The Arabic consonant, or '' where only a vowel is left.
  final String letter;

  /// 'a', 'i', 'u', or '' for none.
  String vowel = '';
  bool long = false;
  bool doubled = false;

  /// The ending with noon: 'a', 'i' or 'u', or ''.
  String nun = '';
}

const _fatha = '\u064E', _damma = '\u064F', _kasra = '\u0650';
const _shadda = '\u0651', _dagger = '\u0670';
const _sukun = {'\u0652', '\u06E1'};
const _silent = {'\u06DF', '\u06E0'};
const _tanween = {'\u064B': 'a', '\u064C': 'u', '\u064D': 'i'};

/// Marks of the Indo-Pak text that stand for a whole long vowel.
const _longMarks = {'\u0656': 'i', '\u0657': 'u'};

const _hamzas = {'ء', 'أ', 'إ', 'ؤ', 'ئ', '\u0654'};

/// Words written with a short vowel and said with a long one, or the other way
/// round, as bare letters with the letter that differs.
const _longAfter = {
  'هذا': 0,
  'هذه': 0,
  'ذلك': 0,
  'كذلك': 1,
  'لكن': 0,
  'إله': 1,
  'وإله': 2,
  'الرحمن': 3,
};

bool _isLetter(String c) {
  final u = c.codeUnitAt(0);
  return (u >= 0x621 && u <= 0x63A) ||
      (u >= 0x641 && u <= 0x64A) ||
      // The dotless tooth that carries a hamza.
      u == 0x66E ||
      u == 0x671 ||
      u == 0x654 ||
      u == 0x655;
}

/// A letter with the marks written on it.
class _Glyph {
  _Glyph(this.letter);

  final String letter;
  final Set<String> marks = {};

  String? get short => marks.contains(_fatha)
      ? 'a'
      : marks.contains(_damma)
      ? 'u'
      : marks.contains(_kasra)
      ? 'i'
      : null;

  String? get nun {
    for (final m in marks) {
      if (_tanween[m] case final v?) return v;
    }
    return null;
  }

  bool get sukun => marks.any(_sukun.contains);
  bool get bare => short == null && nun == null && !sukun && !doubled;
  bool get doubled => marks.contains(_shadda);
}

List<_Glyph> _glyphs(String word) {
  final out = <_Glyph>[];
  for (final c in word.split('')) {
    if (_isLetter(c)) {
      // A hamza written on a seat takes its place, and its marks.
      if ((c == '\u0654' || c == '\u0655') &&
          out.isNotEmpty &&
          const {
            'و',
            'ي',
            'ى',
            'ا',
            '\u0640',
            '\u066E',
          }.contains(out.last.letter)) {
        out.add(_Glyph('\u0654')..marks.addAll(out.removeLast().marks));
      } else {
        out.add(_Glyph(c));
      }
    } else if (c == '\u0640') {
      out.add(_Glyph(c));
    } else if (c == 'ۥ' || c == 'ۦ') {
      out.add(_Glyph(c));
    } else if (out.isNotEmpty) {
      out.last.marks.add(c);
    }
  }
  // A line with nothing of its own only carries the next mark.
  for (var i = out.length - 1; i > 0; i--) {
    if (out[i].letter == '\u0640') {
      out[i - 1].marks.addAll(out[i].marks);
      out.removeAt(i);
    }
  }
  for (var i = 1; i < out.length; i++) {
    if (out[i].letter != 'ا' || out[i - 1].letter != 'ل') continue;
    // A lam with a mark of its own is followed by a hamza, not a lam-alef.
    if (!out[i - 1].bare) continue;
    for (final m in const [_fatha, _damma, _kasra, _shadda]) {
      if (out[i].marks.remove(m)) out[i - 1].marks.add(m);
    }
  }
  return out;
}

/// The sounds of one word. [start] is true at the start and after a pause,
/// where a joining alef is said.
List<_Sound> _word(String word, {required bool start}) {
  final g = _glyphs(word);
  final out = <_Sound>[];
  if (g.isEmpty) return out;
  final bareLetters = g.map((x) => x.letter).join();
  // Only where the long a is not written.
  final longAt = word.contains(_dagger) ? null : _longAfter[bareLetters];

  _Sound? last() => out.isEmpty ? null : out.last;

  void lengthen(String vowel) {
    final s = last();
    if (s == null) return;
    s.vowel = vowel;
    s.long = true;
  }

  for (var i = 0; i < g.length; i++) {
    final x = g[i];
    final next = i + 1 < g.length ? g[i + 1] : null;
    final before = i > 0 ? g[i - 1] : null;
    final l = x.letter == 'ى' && (x.short != null || x.doubled || x.sukun)
        ? 'ي'
        : x.letter;

    if (x.marks.any(_silent.contains)) continue;
    if (l == 'ۥ' || l == 'ۦ') {
      lengthen(l == 'ۥ' ? 'u' : 'i');
      continue;
    }
    // A dal with no vowel melts into the ta after it.
    if (l == 'د' && x.sukun && next?.letter == 'ت' && next!.doubled) continue;
    // The article before a sun letter: the lam is not heard.
    if (l == 'ل' && x.bare && (next?.doubled ?? false) && i > 0) continue;

    // The Indo-Pak text also puts the fatha on the joining alef of the article,
    // for a reader who stopped before it. Read on, it is not said. "Alla" is
    // not the article.
    if (!start &&
        i == 0 &&
        l == 'ا' &&
        x.short == 'a' &&
        next?.letter == 'ل' &&
        bareLetters != 'الا' &&
        (next!.sukun ||
            next.doubled ||
            (next.bare && g.length > 2 && g[2].doubled))) {
      continue;
    }

    // The Indo-Pak text writes a hamza as an alef with a mark of its own: a
    // vowel, a stop, or a long a standing on it.
    final dagger = x.marks.contains(_dagger);
    final afterA = last()?.vowel == 'a';
    if (l == 'ا' && (x.short != null || x.sukun || (dagger && !afterA))) {
      out.add(
        _Sound('ء')
          ..vowel = dagger ? 'a' : x.short ?? ''
          ..long = dagger
          ..nun = x.nun ?? '',
      );
      continue;
    }
    if (l == 'ا' || l == 'ٱ' || l == 'ى') {
      final after = last()?.vowel ?? '';
      final prefix =
          i == 1 && const {'و', 'ف', 'ب', 'ك', 'ل'}.contains(before?.letter);
      final joins =
          l == 'ٱ' ||
          (l == 'ا' &&
              x.short == null &&
              (i == 0 ||
                  (prefix &&
                      next != null &&
                      (next.sukun ||
                          (next.letter == 'ل' &&
                              i + 2 < g.length &&
                              (next.bare || next.sukun))))));
      if (joins || (l == 'ا' && i == 0)) {
        // Said only where nothing comes before it.
        if (i == 0 && start) {
          final third = i + 2 < g.length ? g[i + 2] : null;
          out.add(
            _Sound('')
              ..vowel =
                  x.short ??
                  (next?.letter == 'ل'
                      ? 'a'
                      : third?.short == 'u'
                      ? 'u'
                      : 'i'),
          );
        }
        continue;
      }
      // Silent after an ending with noon, and after the waw of a plural.
      if (before?.nun != null || (before?.marks.contains('\u064B') ?? false)) {
        continue;
      }
      if (before?.letter == 'و' && last()?.long == true && next == null) {
        continue;
      }
      if (x.nun != null) {
        last()?.nun = x.nun!;
        continue;
      }
      if (after == 'i' && l == 'ى') {
        lengthen('i');
      } else {
        lengthen('a');
      }
      continue;
    }
    if (l == 'آ') {
      out.add(
        _Sound('ء')
          ..vowel = 'a'
          ..long = true,
      );
      continue;
    }
    if ((l == 'و' || l == 'ي') && (x.bare || x.sukun)) {
      final v = l == 'و' ? 'u' : 'i';
      final longA = (last()?.long ?? false) && last()?.vowel == 'a';
      // A waw, or a last ya, that only carries a long a, as in salah.
      if (x.marks.contains(_dagger) && !longA && (l == 'و' || next == null)) {
        lengthen('a');
        continue;
      }
      // A last ya after a short a is the long a of "ala".
      if (l == 'ي' && x.bare && !dagger && next == null && afterA) {
        lengthen('a');
        continue;
      }
      if (last()?.vowel == v) {
        lengthen(v);
        continue;
      }
      // A ya that only carries the long a before it.
      if (x.bare && !dagger && longA) continue;
    }

    if (l == '\u066E') {
      // Only a tooth for the hamza written on it.
      continue;
    }
    final s = _Sound(l == 'ة' ? 'ة' : (_hamzas.contains(l) ? 'ء' : l))
      ..vowel = x.short ?? ''
      // Doubled at the head of a word only marks a join with the one before.
      ..doubled = x.doubled && i > 0
      ..nun = x.nun ?? '';
    if (s.nun.isNotEmpty) s.vowel = '';
    if (s.letter == 'ء' && x.marks.contains('\u0653') && s.vowel == 'a') {
      s.long = true;
    }
    if (dagger || (longAt != null && out.length == longAt && s.vowel == 'a')) {
      s.vowel = 'a';
      s.long = true;
    }
    // The heavens are often written without the long a after the meem.
    if (l == 'م' && s.vowel == 'a' && bareLetters.contains('سموات')) {
      s.long = true;
    }
    for (final e in _longMarks.entries) {
      if (x.marks.contains(e.key)) {
        s.vowel = e.value;
        s.long = true;
      }
    }
    // The name of Allah is said with a long a that is not written.
    if (l == 'ه' &&
        out.isNotEmpty &&
        out.last.letter == 'ل' &&
        out.last.doubled &&
        out.last.vowel == 'a' &&
        (out.length < 2 || out[out.length - 2].letter != 'ض')) {
      out.last.long = true;
    }
    out.add(s);
  }
  // "Ana", I, is short.
  if (bareLetters == 'أنا' && out.isNotEmpty) out.last.long = false;
  return out;
}

/// At a pause the last short vowel falls away.
void _pause(List<_Sound> word) {
  if (word.isEmpty) return;
  final s = word.last;
  if (s.letter == 'ة') {
    word.last = _Sound('ه');
    return;
  }
  if (s.nun == 'a') {
    s
      ..vowel = 'a'
      ..long = true
      ..nun = '';
  } else if (s.nun.isNotEmpty) {
    s.nun = '';
  } else if (!s.long) {
    s.vowel = '';
  }
}

const _en = {
  'ء': '’', 'ب': 'b', 'ة': 't', 'ت': 't', 'ث': 'th', 'ج': 'j', 'ح': 'ḥ', //
  'خ': 'kh', 'د': 'd', 'ذ': 'dh', 'ر': 'r', 'ز': 'z', 'س': 's', 'ش': 'sh',
  'ص': 'ṣ', 'ض': 'ḍ', 'ط': 'ṭ', 'ظ': 'ẓ', 'ع': '‘', 'غ': 'gh', 'ف': 'f',
  'ق': 'q', 'ك': 'k', 'ل': 'l', 'م': 'm', 'ن': 'n', 'ه': 'h', 'و': 'w',
  'ي': 'y',
};

const _bn = {
  'ب': 'ব', 'ة': 'ত', 'ت': 'ত', 'ث': 'ছ', 'ج': 'জ', 'ح': 'হ', 'خ': 'খ', //
  'د': 'দ', 'ذ': 'য', 'ر': 'র', 'ز': 'য', 'س': 'স', 'ش': 'শ', 'ص': 'স',
  'ض': 'দ', 'ط': 'ত', 'ظ': 'য', 'غ': 'গ', 'ف': 'ফ', 'ق': 'ক্ব', 'ك': 'ক',
  'ل': 'ল', 'م': 'ম', 'ن': 'ন', 'ه': 'হ',
};

String _english(List<_Sound> word) {
  final b = StringBuffer();
  for (final s in word) {
    // A hamza at the head of a word is only its vowel, if it has one.
    final c = s.letter == 'ء' && b.isEmpty && s.vowel.isNotEmpty
        ? ''
        : _en[s.letter] ?? '';
    b.write(s.doubled ? '$c$c' : c);
    b.write(switch ((s.vowel, s.long)) {
      ('a', true) => 'aa',
      ('i', true) => 'ee',
      ('u', true) => 'oo',
      (final v, _) => v,
    });
    if (s.nun.isNotEmpty) b.write('${s.nun}n');
  }
  return '$b';
}

String _bangla(List<_Sound> word) {
  final b = StringBuffer();

  // A vowel as a sign on a consonant, and standing alone.
  String sign(String v, bool long) => switch (v) {
    'a' => long ? 'া-' : 'া',
    'i' => long ? 'ী' : 'ি',
    'u' => long ? 'ূ' : 'ু',
    _ => '',
  };
  String alone(String v, bool long) => switch (v) {
    'a' => long ? 'আ-' : 'আ',
    'i' => long ? 'ঈ' : 'ই',
    'u' => long ? 'ঊ' : 'উ',
    _ => '',
  };

  for (final (i, sound) in word.indexed) {
    // An ending with noon is its vowel, written as any other, and a noon.
    var s = sound;
    if (s.nun.isNotEmpty) {
      s = _Sound(s.letter)
        ..vowel = s.nun
        ..doubled = s.doubled;
    }
    final beforeVowel = i > 0 ? word[i - 1].vowel : '';
    switch (s.letter) {
      case '':
        b.write(alone(s.vowel, s.long));
      case 'ء' || 'ع':
        if (s.letter == 'ع') {
          b.write('‘');
        } else if (i > 0 || s.vowel.isEmpty) {
          b.write('’');
        }
        if (s.doubled) b.write('‘');
        b.write(alone(s.vowel, s.long));
      case 'و':
        if (s.vowel.isEmpty && !s.doubled) {
          b.write(beforeVowel == 'a' ? 'ও' : 'ব');
        } else {
          if (s.doubled) b.write('ও');
          b.write(switch (s.vowel) {
            'a' => s.long ? 'ওয়া-' : 'ওয়া',
            'i' => s.long ? 'বী' : 'বি',
            'u' => s.long ? 'ঊ' : 'উ',
            _ => 'ও',
          });
        }
      case 'ي':
        if (s.vowel.isEmpty && !s.doubled) {
          b.write(beforeVowel == 'a' ? 'ই' : 'য়');
        } else {
          if (s.doubled) {
            b.write(beforeVowel == 'i' ? 'য়্য' : 'ইয়্য');
            b.write(sign(s.vowel, s.long));
          } else {
            // After an i the glide is already there.
            final glide = beforeVowel == 'i' ? '' : 'ই';
            b.write(switch (s.vowel) {
              'a' => s.long ? '$glideয়া-' : '$glideয়া',
              'i' => s.long ? 'য়ী' : 'য়ি',
              'u' => s.long ? '$glideয়ূ' : '$glideয়ু',
              _ => 'ই',
            });
          }
        }
      default:
        final c = _bn[s.letter] ?? '';
        // ক্ব doubles as ক্ক্ব.
        b.write(s.doubled ? '${c.substring(0, 1)}্$c' : c);
        b.write(sign(s.vowel, s.long));
    }
    if (sound.nun.isNotEmpty) b.write('ন');
  }
  return '$b';
}

/// The blessing on the Prophet stands without vowel marks inside one dua, so
/// its sound is taken from the marked form.
const _blessing = 'صلى الله عليه وسلم';
const _blessingSaid = 'صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ';

final _punctuation = RegExp('[،.؛:!؟]');

/// Whether the word leans on the one before it: after a joining alef is left
/// out, it begins with a consonant that has no vowel of its own.
bool _leans(String word, List<_Sound> sounds) =>
    (word.startsWith('ا') || word.startsWith('ٱ')) &&
    sounds.first.letter.isNotEmpty &&
    (sounds.first.vowel.isEmpty || sounds.first.doubled);

/// How [arabic] sounds. A new line, and the end, are pauses. A joined word is
/// written with its first sound at the end of the one before, and a hyphen.
String pronounce(String arabic, {bool bangla = false}) {
  String write(List<_Sound> w) => bangla ? _bangla(w) : _english(w);
  final lines = <String>[];
  for (final line in arabic.replaceAll(_blessing, _blessingSaid).split('\n')) {
    final parts = [
      for (final p in line.split(' '))
        if (p.replaceAll(_punctuation, '').isNotEmpty) p,
    ];
    final text = StringBuffer();
    final words = <(String, List<_Sound>, String)>[];
    for (final (i, part) in parts.indexed) {
      final bare = part.replaceAll(_punctuation, '');
      // After a comma the reader takes breath, and a joining alef is said.
      final sounds = _word(
        bare,
        start: words.isEmpty || words.last.$3.isNotEmpty,
      );
      if (sounds.isEmpty) continue;
      if (i == parts.length - 1 || part.contains('.')) _pause(sounds);
      final mark = part.contains('،')
          ? ','
          : part.contains('.')
          ? (bangla ? '।' : '.')
          : '';
      words.add((bare, sounds, mark));
    }
    for (var i = 1; i < words.length; i++) {
      // A long vowel is cut short before two joined consonants.
      if (words[i - 1].$3.isEmpty && _leans(words[i].$1, words[i].$2)) {
        words[i - 1].$2.last.long = false;
      }
    }
    for (final (i, (bare, sounds, mark)) in words.indexed) {
      var rest = sounds;
      if (i > 0) {
        final (_, _, before) = words[i - 1];
        if (before.isEmpty && _leans(bare, sounds)) {
          final first = sounds.first;
          text.write(write([_Sound(first.letter)]));
          text.write('-');
          rest = first.doubled
              ? [
                  _Sound(first.letter)
                    ..vowel = first.vowel
                    ..long = first.long
                    ..nun = first.nun,
                  ...sounds.skip(1),
                ]
              : sounds.sublist(1);
        } else {
          text.write(' ');
        }
      }
      text.write('${write(rest)}$mark');
    }
    lines.add('$text');
  }
  return lines.join('\n');
}

/// How a text sounds, with a pause at the end of every ayah.
String soundOf(String arabic, List<Sura> ayat, {bool bangla = false}) =>
    pronounce(
      [
        for (final p in passages(arabic, ayat)) ...[
          if (p.opening case final o?) o.$1,
          for (final a in p.ayat) a.$1,
        ],
      ].join('\n'),
      bangla: bangla,
    );
