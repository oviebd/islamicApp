// The religious words of the app in other languages. The English and the
// Arabic stay in lib/data/, as the reviewer's documents have them. A test sees
// that nothing is missing.

import 'content_bn.dart';
import 'l10n.dart';

extension Content on String {
  /// This English text of the content, in the language of the app.
  String get tx => tr.localeName == 'bn' ? contentBn[this] ?? this : this;

  /// A reference or a grade: the names of the books and the graders in the
  /// language of the app, the numbers as they are on sunnah.com.
  String get cite {
    if (tr.localeName != 'bn') return this;
    var out = this;
    for (final (en, bn) in _cited) {
      out = out.replaceAll(en, bn);
    }
    return digits(out);
  }
}

/// Longer names before the ones inside them.
const _cited = [
  ('Isnaad Sahih', 'সনদ সহিহ'),
  ('Isnaad Hasan', 'সনদ হাসান'),
  ('Isnaad Daif', 'সনদ যঈফ'),
  ('Sahih Lighairihi', 'সহিহ লি-গাইরিহি'),
  ('Hasan Lighairihi', 'হাসান লি-গাইরিহি'),
  ('Hasan Sahih', 'হাসান সহিহ'),
  ('Sahih', 'সহিহ'),
  ('Hasan', 'হাসান'),
  ('Daif', 'যঈফ'),
  ('Bashshar Awwad', 'বাশশার আওয়াদ'),
  ('al-Albani', 'আলবানি'),
  ('Al-Albani', 'আলবানি'),
  ('Zubair Ali Zai', 'যুবাইর আলী যাঈ'),
  ('Shuaib Al Arnaut', 'শুআইব আল-আরনাউত'),
  ('al-Arnaut', 'আল-আরনাউত'),
  ('al-Hakim', 'হাকিম'),
  ('al-Bayhaqi', 'বাইহাকি'),
  ('Bayhaqi', 'বাইহাকি'),
  ('graders differ', 'মান নিয়ে মতভেদ আছে'),
  (', from Abu Said al-Khudri', ', আবু সাঈদ খুদরি (রা.) থেকে'),
  ('Isnaad', 'সনদ'),
  ('Shakir', 'শাকির'),
  ('Ibn Abi Shaybah', 'ইবনে আবি শাইবা'),
  ('Ibn Majah', 'ইবনে মাজাহ'),
  ('Ibn Hibban', 'ইবনে হিব্বান'),
  ('Abu Dawud', 'আবু দাউদ'),
  ('Bukhari', 'বুখারি'),
  ('Muslim', 'মুসলিম'),
  ('Tirmidhi', 'তিরমিযি'),
  ('Nasa’i', 'নাসাঈ'),
  ('Nasai', 'নাসাঈ'),
  ('Ahmad', 'আহমাদ'),
  ('Muwatta', 'মুয়াত্তা'),
  ('Malik', 'মালিক'),
  ('Quran', 'কুরআন'),
  (' and ', ' ও '),
];
