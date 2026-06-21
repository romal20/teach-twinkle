import 'package:flutter/foundation.dart';

/// Analytics service — logs events via [debugPrint] now,
/// ready to swap in Firebase Analytics later by replacing
/// the [_log] implementation.
class AnalyticsService {
  // ── Singleton ──────────────────────────────────────────────────────────────
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  // ── Internal logger ────────────────────────────────────────────────────────
  void _log(String event, [Map<String, dynamic>? params]) {
    final buffer = StringBuffer('[Analytics] $event');
    if (params != null && params.isNotEmpty) {
      buffer.write(' | ');
      buffer.write(params.entries.map((e) => '${e.key}=${e.value}').join(', '));
    }
    debugPrint(buffer.toString());
  }

  // ── Public events ──────────────────────────────────────────────────────────

  void sessionStarted({required int sessionCount}) =>
      _log('session_started', {'session_count': sessionCount});

  void objectShown({required String objectId, required int round}) =>
      _log('object_shown', {'object_id': objectId, 'round': round});

  void objectTapped({required String objectId, required int round}) =>
      _log('object_tapped', {'object_id': objectId, 'round': round});

  void objectSpoken({required String objectId, required String text}) =>
      _log('object_spoken', {'object_id': objectId, 'text': text});

  void roundCompleted({required int round, required String objectId}) =>
      _log('round_completed', {'round': round, 'object_id': objectId});

  void sessionCompleted({required int totalRounds, required int sessionCount}) =>
      _log('session_completed', {
        'total_rounds': totalRounds,
        'session_count': sessionCount,
      });
}
