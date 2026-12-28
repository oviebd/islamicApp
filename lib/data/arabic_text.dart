// Letters are never changed here. Only one space becomes a line break.

final _marks = RegExp('[\u0640\u064B-\u065F\u0670\u06D6-\u06ED]');

const _bismillah = 'بسم الله الرحمن الرحيم';

/// Puts the whole Bismillah ar-Rahman ar-Rahim on a line of its own when a text
/// opens with it. A sentence that only begins with Bismillah stays as it is.
String bismillahApart(String arabic) {
  final words = arabic.split(' ');
  if (words.length <= 4) return arabic;
  final first = words.take(4).join(' ').replaceAll(_marks, '');
  if (first.replaceAll('ٱ', 'ا') != _bismillah) return arabic;
  return '${words.take(4).join(' ')}\n${words.skip(4).join(' ')}';
}
