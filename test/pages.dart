import 'package:sunnah/data/jamaah.dart';
import 'package:sunnah/data/own_amol.dart';
import 'package:sunnah/data/settings.dart';

const first = Settings();
// A long list, with the longest name and an amol on some days only.
const many = Settings(
  onboarded: true,
  mine: [
    'fasting', 'own-1', 'evening', 'witr', 'own-2', 'rawatib', 'duha', //
    'after',
  ],
  retired: ['tahajjud', 'own-3'],
  own: [
    OwnAmol(
      id: 'own-1',
      name: 'Read two pages of the book my teacher gave me last spring',
      note: 'Start again from the second chapter, slowly, with a pencil.',
      after: null,
    ),
    OwnAmol(id: 'own-2', name: 'Call my mother', days: {5, 7}),
    OwnAmol(id: 'own-3', name: 'Walk after Fajr', after: Prayer.fajr),
  ],
  reminders: {'own-1', 'own-2', 'maghrib'},
);

// A mosque with every kind of time, one of them out of season.
const mosque = Settings(
  onboarded: true,
  jamaah: {
    Gathering.fajr: Jamaah.after(20),
    Gathering.dhuhr: Jamaah.at(13 * 60 + 30),
    Gathering.jumuah: Jamaah.at(13 * 60),
    Gathering.asr: Jamaah.at(17 * 60 + 30),
    Gathering.maghrib: Jamaah.after(5),
  },
  reminders: {
    'before-fajr', 'before-sunrise', 'before-maghrib', 'jamaah-fajr', //
    'jamaah-dhuhr', 'jamaah-asr', 'maghrib',
  },
);

/// Every screen that gets a picture and must fit every phone: its address, and
/// the settings it opens with.
const pages = <String, (String, Settings)>{
  'welcome': ('/welcome', first),
  'location': ('/location', first),
  'timecheck': ('/times-check', first),
  'school': ('/school', first),
  'pick': ('/pick', first),
  'reminders': ('/reminders', first),
  'today': ('/today', Settings(onboarded: true)),
  'prayers': ('/prayers', Settings(onboarded: true)),
  'adjust': ('/adjust', Settings(onboarded: true)),
  'adjust-jamaah': ('/adjust?tab=jamaah', mosque),
  'centre-jamaah': ('/centre', mosque),
  'fasting': ('/fasting', Settings(onboarded: true)),
  'voluntary': ('/voluntary', Settings(onboarded: true)),
  'pause': ('/pause', Settings(onboarded: true)),
  'paused': (
    '/today',
    Settings(onboarded: true, pause: Pause(from: '2027-01-21')),
  ),
  'calendar': ('/calendar', Settings(onboarded: true)),
  'day': ('/day/2027-01-22', Settings(onboarded: true)),
  'amol': ('/amol/white-days', Settings(onboarded: true)),
  'amol-long': ('/amol/salawat', Settings(onboarded: true)),
  'amol-grades': ('/amol/a067', Settings(onboarded: true)),
  'amol-named-source': ('/amol/a053', Settings(onboarded: true)),
  'amol-note': ('/amol/a086', Settings(onboarded: true)),
  'share-long': ('/share/a034', Settings(onboarded: true)),
  'schools-long': ('/schools?amol=a034', Settings(onboarded: true)),
  'day-ramadan': ('/day/2027-02-28', Settings(onboarded: true)),
  'day-eid': ('/day/2027-05-16', Settings(onboarded: true)),
  'today-dated': ('/today', Settings(onboarded: true, mine: ['witr'])),
  'schools': ('/schools', Settings(onboarded: true)),
  'schools-amol': ('/schools?amol=friday', Settings(onboarded: true)),
  'all': ('/all', Settings(onboarded: true)),
  'own-new': ('/own/new', Settings(onboarded: true)),
  'own-edit': ('/own/own-1', many),
  'own-amol': ('/amol/own-1', many),
  'amol-mine': ('/amol/witr', many),
  'today-many': ('/today', many),
  'you-many': ('/you', many),
  'my-amols-many': ('/my-amols', many),
  'centre-many': ('/centre', many),
  'moon': ('/moon', Settings(onboarded: true)),
  'you': ('/you', Settings(onboarded: true)),
  'my-amols': ('/my-amols', Settings(onboarded: true)),
  'centre': ('/centre', Settings(onboarded: true)),
  'settings': ('/settings', Settings(onboarded: true)),
  'sources': ('/sources', Settings(onboarded: true)),
  'report': ('/report?amol=witr', Settings(onboarded: true)),
  'share': ('/share/white-days', Settings(onboarded: true)),
  'sets': ('/zikr', Settings(onboarded: true)),
  'counter': ('/count/evening', Settings(onboarded: true)),
  'counter-long': ('/count/sleep', Settings(onboarded: true)),
  'said': ('/said/evening', Settings(onboarded: true)),
  'dua': ('/dua', Settings(onboarded: true)),
  'dua-saved': (
    '/dua',
    Settings(onboarded: true, savedDuas: ['travel', 'gone', 'rain']),
  ),
  'dua-group': ('/duas/illness-and-loss', Settings(onboarded: true)),
  'dua-one': ('/dua/sick-heal', Settings(onboarded: true)),
  'dua-longest': ('/dua/travel', Settings(onboarded: true, arabicSize: 4)),
  'dua-fatiha-big': ('/dua/q-fatiha', Settings(onboarded: true, arabicSize: 4)),
  'dua-quran': ('/dua/q-prayer', Settings(onboarded: true)),
  'report-dua': ('/report?dua=thanks', Settings(onboarded: true)),
  'prayer-fajr': ('/prayer/fajr', Settings(onboarded: true)),
  'prayer-isha': ('/prayer/isha', Settings(onboarded: true)),
  'prayer-dhuhr': ('/prayer/dhuhr', Settings(onboarded: true)),
  'prayer-witr': ('/prayer/witr', Settings(onboarded: true)),
  'prayer-travel': ('/prayer/travel', Settings(onboarded: true)),
  'prayer-istikhara': ('/prayer/istikhara', Settings(onboarded: true)),
  'prayer-eid': ('/prayer/eid', Settings(onboarded: true)),
  'prayer-janazah': ('/prayer/janazah', Settings(onboarded: true)),
  'prayer-rain': ('/prayer/rain', Settings(onboarded: true)),
  'prayer-sajdah': ('/prayer/sajdah', Settings(onboarded: true)),
  'prayer-wudu': ('/prayer/wudu', Settings(onboarded: true)),
  'guides-night': ('/guides/night', Settings(onboarded: true)),
  'guides-all': ('/guides', Settings(onboarded: true)),
  'prayer-absent': ('/prayer/absent', Settings(onboarded: true)),
  'prayer-ill': ('/prayer/ill', Settings(onboarded: true)),
  'prayer-forgetting': ('/prayer/forgetting', Settings(onboarded: true)),
  'guides-friday': ('/guides/friday', Settings(onboarded: true)),
  'way': ('/way', Settings(onboarded: true)),
  'how': ('/how/asr', Settings(onboarded: true)),
  'words': ('/words', Settings(onboarded: true)),
  'free': ('/free', Settings(onboarded: true)),
};
