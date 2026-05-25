import 'package:sqlite_crdt/sqlite_crdt.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/database.dart';
import '../domain/timeline_entry.dart';
import '../domain/timeline_repository.dart';

const _table = 'timeline_entries';
const _uuid = Uuid();

class TimelineRepositoryImpl implements TimelineRepository {
  final SqliteCrdt _db;

  TimelineRepositoryImpl(this._db);

  static Future<TimelineRepositoryImpl> create() async {
    final db = await getDatabase();
    return TimelineRepositoryImpl(db);
  }

  @override
  Future<void> save(TimelineEntry entry) async {
    final m = entry.toMap();
    await _db.execute('''
      INSERT INTO $_table (id, created_at, body, context_note, entry_type, era_tag, is_crisis_visible)
      VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7)
      ON CONFLICT(id) DO UPDATE SET
        body = excluded.body,
        context_note = excluded.context_note,
        entry_type = excluded.entry_type,
        era_tag = excluded.era_tag,
        is_crisis_visible = excluded.is_crisis_visible
    ''', [
      m['id'],
      m['created_at'],
      m['body'],
      m['context_note'],
      m['entry_type'],
      m['era_tag'],
      m['is_crisis_visible'],
    ]);
  }

  @override
  Future<void> delete(String id) async {
    await _db.execute(
      'DELETE FROM $_table WHERE id = ?1',
      [id],
    );
  }

  @override
  Future<TimelineEntry?> getById(String id) async {
    final rows = await _db.query(
      'SELECT * FROM $_table WHERE id = ?1 AND is_deleted = 0',
      [id],
    );
    if (rows.isEmpty) return null;
    return TimelineEntry.fromMap(rows.first);
  }

  @override
  Future<List<TimelineEntry>> getAll() async {
    final rows = await _db.query(
      'SELECT * FROM $_table WHERE is_deleted = 0 ORDER BY created_at DESC',
    );
    return rows.map(TimelineEntry.fromMap).toList();
  }

  @override
  Future<List<TimelineEntry>> getCrisisEntries() async {
    final rows = await _db.query(
      'SELECT * FROM $_table WHERE is_deleted = 0 AND is_crisis_visible = 1 ORDER BY created_at DESC',
    );
    return rows.map(TimelineEntry.fromMap).toList();
  }

  @override
  Stream<List<TimelineEntry>> watchAll() {
    return _db
        .watch(
          'SELECT * FROM $_table WHERE is_deleted = 0 ORDER BY created_at DESC',
        )
        .map((rows) => rows.map(TimelineEntry.fromMap).toList());
  }

  @override
  Stream<List<TimelineEntry>> watchCrisisEntries() {
    return _db
        .watch(
          'SELECT * FROM $_table WHERE is_deleted = 0 AND is_crisis_visible = 1 ORDER BY created_at DESC',
        )
        .map((rows) => rows.map(TimelineEntry.fromMap).toList());
  }
}

String generateEntryId() => _uuid.v4();
