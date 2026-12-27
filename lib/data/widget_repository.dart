import 'dart:convert';

import 'package:flutter/services.dart';

import '../features/today/today_screen.dart' show amolTitle;
import 'day_view.dart';
import 'prayer_repository.dart';
import 'settings.dart';

/// A star tapped on the home screen while the app was closed.
typedef WidgetTap = ({String day, String id});

abstract interface class WidgetRepository {
  Future<void> save(String json);
  Future<List<WidgetTap>> takeTaps();
}

/// Android only for now. Elsewhere nobody answers, and that is fine.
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
      'hijri': '${at.hijri.day} ${at.hijri.monthName}',
      'light': at.isDaylight,
    });
    at = DayView.at(n.at.add(const Duration(seconds: 1)), s, repo);
  }
  return jsonEncode({
    'day': v.dayKey,
    'ends': v.tomorrow.fajr.millisecondsSinceEpoch,
    'events': events,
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
