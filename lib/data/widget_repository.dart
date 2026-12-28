import 'dart:convert';

import 'package:flutter/services.dart';

import '../features/today/today_screen.dart' show amolTitle;
import 'day_view.dart';
import 'now.dart';
import 'prayer_repository.dart';
import 'settings.dart';
import 'waits.dart';
import '../l10n/l10n.dart';

/// A star tapped on the home screen while the app was closed.
typedef WidgetTap = ({String day, String id});

abstract interface class WidgetRepository {
  Future<void> save(String json);
  Future<List<WidgetTap>> takeTaps();
}

/// The widgets of Android and iPhone. Elsewhere nobody answers, and that is
/// fine.
class PhoneWidgets implements WidgetRepository {
  const PhoneWidgets();
  static const channel = MethodChannel('sunnah/widget');

  @override
  Future<void> save(String json) async {
    try {
      await channel.invokeMethod<void>('save', json);
    } on MissingPluginException {
      return;
    }
  }

  @override
  Future<List<WidgetTap>> takeTaps() async {
    try {
      final s = await channel.invokeMethod<String>('taps') ?? '[]';
      return [
        for (final t in jsonDecode(s) as List)
          (day: (t as Map)['day'] as String, id: t['id'] as String),
      ];
    } on MissingPluginException {
      return const [];
    }
  }
}

/// The widget has room for three. A longer list shows what belongs to today,
/// with what is still open first.
List<String> _onWidget(DayView v, Settings s, Set<String> done) {
  if (s.mine.length <= 3) return s.mine;
  final today = s.mine.where(v.facts.has);
  bool isDone(String id) => done.contains(v.slotOf(id));
  return [
    ...today.where((id) => !isDone(id)),
    ...today.where(isDone),
  ].take(3).toList();
}

/// What the widgets call "now", at each moment it may change in the next two
/// days.
List<Map<String, Object>> _nowChanges(
  DayView v,
  Settings s,
  Set<String> done,
  PrayerRepository repo,
) {
  const half = Duration(minutes: 30);
  const second = Duration(seconds: 1);
  final times = <DateTime>[];
  for (var i = 0; i < 3; i++) {
    final date = v.today.date;
    final d = repo.day(s, date.year, date.month, date.day + i);
    final next = repo.day(s, date.year, date.month, date.day + i + 1);
    times.addAll([
      d.fajr,
      d.sunrise,
      d.sunrise.add(const Duration(hours: 1)),
      for (final w in waitsOf(d)) ...[w.from, w.to],
      d.asr,
      d.maghrib.subtract(const Duration(hours: 1)),
      d.maghrib.subtract(half),
      d.maghrib,
      d.maghrib.add(half),
      d.isha,
      d.maghrib.add(next.fajr.difference(d.maghrib) * (2 / 3)),
    ]);
  }
  times.sort();
  final out = <Map<String, Object>>[];
  Map<String, Object> at(DateTime t, int from) {
    final view = DayView.at(t, s, repo);
    // What was marked belongs to the day it was marked on.
    final lines = nowFor(
      view,
      s,
      done: view.dayKey == v.dayKey ? done : const {},
    );
    final prayer = lines.first;
    // A waiting moment is told short, to fit a widget.
    final line = switch (view.wait) {
      final w? when view.current == null => tr.widgetWait(
        w.kind.label,
        hm(w.to),
      ),
      _ =>
        '${prayer.title}, ${_lower(view.current == null ? prayer.sub : _until(view))}',
    };
    return {'from': from, 'line': line, 'extra': lines[1].title};
  }

  out.add(at(v.now, v.now.millisecondsSinceEpoch));
  for (final t in times.where((t) => t.isAfter(v.now))) {
    final next = at(t.add(second), t.millisecondsSinceEpoch);
    if (next['line'] != out.last['line'] ||
        next['extra'] != out.last['extra']) {
      out.add(next);
    }
  }
  return out;
}

String _until(DayView v) => switch (v.endOf(v.current!)) {
  null => tr.widgetNow,
  final end => tr.widgetUntil(hm(end)),
};

String _lower(String s) => s.startsWith('Voluntary') ? 'v${s.substring(1)}' : s;

/// Everything the widgets show for the next days, so they need no app running.
String widgetData(
  DayView v,
  Settings s,
  Set<String> done,
  PrayerRepository repo,
) {
  final events = <Map<String, Object>>[];
  // Each step asks what comes after the event before it.
  var at = v;
  for (var i = 0; i < 24; i++) {
    final n = at.next;
    events.add({
      'at': n.at.millisecondsSinceEpoch,
      'lead': n.lead,
      'name': '${n.name} ${hm(n.at)}',
      'hijri': tr.hijriDay(digits(at.hijri.day), at.hijri.monthName),
      'light': at.isDaylight,
    });
    at = DayView.at(n.at.add(const Duration(seconds: 1)), s, repo);
  }
  return jsonEncode({
    // The widgets' own words, so that they follow the language of the app.
    'words': {
      'open': tr.widgetOpen,
      'fill': tr.widgetFill,
      'done': tr.widgetDone,
      'notDone': tr.widgetNotDone,
      // The widget puts the title where the %s is.
      'mark': tr.widgetMark('%s'),
    },
    'day': v.dayKey,
    'ends': v.tomorrow.fajr.millisecondsSinceEpoch,
    'events': events,
    'now': _nowChanges(v, s, done, repo),
    'amols': [
      for (final id in _onWidget(v, s, done))
        {
          'id': v.slotOf(id),
          'title': amolTitle(id, v, s),
          'done': done.contains(v.slotOf(id)),
        },
    ],
  });
}
