import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/timeline_entry.dart';
import '../domain/timeline_repository.dart';
import 'timeline_repository_impl.dart';

final timelineRepositoryProvider =
    FutureProvider<TimelineRepository>((ref) async {
  return TimelineRepositoryImpl.create();
});

final timelineEntriesProvider =
    StreamProvider<List<TimelineEntry>>((ref) async* {
  final repo = await ref.watch(timelineRepositoryProvider.future);
  yield* repo.watchAll();
});

final crisisEntriesProvider =
    StreamProvider<List<TimelineEntry>>((ref) async* {
  final repo = await ref.watch(timelineRepositoryProvider.future);
  yield* repo.watchCrisisEntries();
});

// ── Presence Index ────────────────────────────────────────────────────────────

const _prefKeyLastDismissed = 'crisis_card_last_dismissed';
const _prefKeyEnabled = 'crisis_card_enabled';
const _prefKeyLateNightStart = 'crisis_late_night_start';
const _prefKeyLateNightEnd = 'crisis_late_night_end';

final crisisCardVisibleProvider =
    FutureProvider.autoDispose<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final enabled = prefs.getBool(_prefKeyEnabled) ?? true;
  if (!enabled) return false;

  final lastDismissedMs = prefs.getInt(_prefKeyLastDismissed) ?? 0;
  final lastDismissed =
      DateTime.fromMillisecondsSinceEpoch(lastDismissedMs);
  if (DateTime.now().difference(lastDismissed).inHours < 72) return false;

  final repo = await ref.watch(timelineRepositoryProvider.future);
  final entries = await repo.getAll();

  final now = DateTime.now();
  final lateStart = prefs.getInt(_prefKeyLateNightStart) ?? 23;
  final lateEnd = prefs.getInt(_prefKeyLateNightEnd) ?? 4;
  final hour = now.hour;

  // Signal A — late night access
  final signalA = hour >= lateStart || hour < lateEnd;

  // Signal B — no entry in 5+ days
  DateTime? lastEntry = entries.isEmpty
      ? null
      : entries
          .map((e) => e.createdAt)
          .reduce((a, b) => a.isAfter(b) ? a : b);
  final signalB =
      lastEntry == null || now.difference(lastEntry).inDays >= 5;

  // Signal C — velocity drop (current week vs 4-week baseline)
  final weekAgo = now.subtract(const Duration(days: 7));
  final currentWeek =
      entries.where((e) => e.createdAt.isAfter(weekAgo)).length.toDouble();

  final fourWeeksAgo = now.subtract(const Duration(days: 28));
  final fourWeekEntries =
      entries.where((e) => e.createdAt.isAfter(fourWeeksAgo)).length;
  final baseline = fourWeekEntries / 4.0;
  final signalC = baseline > 2 && currentWeek < (baseline * 0.4);

  final signals = [signalA, signalB, signalC].where((s) => s).length;
  return signals >= 2;
});

Future<void> dismissCrisisCard() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(
      _prefKeyLastDismissed, DateTime.now().millisecondsSinceEpoch);
}

