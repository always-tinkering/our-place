import 'timeline_entry.dart';

abstract interface class TimelineRepository {
  Future<void> save(TimelineEntry entry);
  Future<void> delete(String id);
  Future<TimelineEntry?> getById(String id);
  Future<List<TimelineEntry>> getAll();
  Future<List<TimelineEntry>> getCrisisEntries();
  Stream<List<TimelineEntry>> watchAll();
  Stream<List<TimelineEntry>> watchCrisisEntries();
}
