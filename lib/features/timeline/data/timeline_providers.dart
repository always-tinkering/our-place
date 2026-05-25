import 'package:flutter_riverpod/flutter_riverpod.dart';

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
