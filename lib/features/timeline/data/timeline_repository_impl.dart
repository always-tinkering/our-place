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
      INSERT INTO $_table
        (id, created_at, updated_at, body, meaning, entry_type, era_tag, is_crisis_visible, source_gratitude_id)
      VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9)
      ON CONFLICT(id) DO UPDATE SET
        updated_at          = excluded.updated_at,
        body                = excluded.body,
        meaning             = excluded.meaning,
        entry_type          = excluded.entry_type,
        era_tag             = excluded.era_tag,
        is_crisis_visible   = excluded.is_crisis_visible,
        source_gratitude_id = excluded.source_gratitude_id
    ''', [
      m['id'],
      m['created_at'],
      m['updated_at'],
      m['body'],
      m['meaning'],
      m['entry_type'],
      m['era_tag'],
      m['is_crisis_visible'],
      m['source_gratitude_id'],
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
      'SELECT * FROM $_table WHERE id = ?1',
      [id],
    );
    if (rows.isEmpty) return null;
    return TimelineEntry.fromMap(rows.first);
  }

  @override
  Future<List<TimelineEntry>> getAll() async {
    final rows = await _db.query(
      'SELECT * FROM $_table ORDER BY created_at DESC',
    );
    return rows.map(TimelineEntry.fromMap).toList();
  }

  @override
  Future<List<TimelineEntry>> getCrisisEntries() async {
    final rows = await _db.query(
      'SELECT * FROM $_table WHERE is_crisis_visible = 1 ORDER BY created_at DESC',
    );
    return rows.map(TimelineEntry.fromMap).toList();
  }

  @override
  Stream<List<TimelineEntry>> watchAll() {
    return _db
        .watch(
          'SELECT * FROM $_table ORDER BY created_at DESC',
        )
        .map((rows) => rows.map(TimelineEntry.fromMap).toList());
  }

  @override
  Stream<List<TimelineEntry>> watchCrisisEntries() {
    return _db
        .watch(
          'SELECT * FROM $_table WHERE is_crisis_visible = 1 ORDER BY created_at DESC',
        )
        .map((rows) => rows.map(TimelineEntry.fromMap).toList());
  }

  @override
  Future<List<TimelineEntry>> search(String query) async {
    if (query.trim().isEmpty) return getAll();
    final sanitized = query.trim().replaceAll('"', '""');
    final rows = await _db.query(
      '''
      SELECT t.* FROM $_table t
      JOIN timeline_fts f ON t.rowid = f.rowid
      WHERE timeline_fts MATCH ?"
      ORDER BY t.created_at DESC
      ''',
      ['"$sanitized"'],
    );
    return rows.map(TimelineEntry.fromMap).toList();
  }

  @override
  Future<List<String>> getDistinctEraTags() async {
    final rows = await _db.query(
      'SELECT DISTINCT era_tag FROM $_table WHERE era_tag IS NOT NULL ORDER BY era_tag',
    );
    return rows.map((r) => r['era_tag'] as String).toList();
  }
}

String generateEntryId() => _uuid.v4();
