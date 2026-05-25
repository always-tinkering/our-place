import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqlite_crdt/sqlite_crdt.dart';

const _kDbVersion = 2;

SqliteCrdt? _instance;

Future<SqliteCrdt> getDatabase() async {
  if (_instance != null) return _instance!;
  final dir = await getApplicationDocumentsDirectory();
  final path = '${dir.path}${Platform.pathSeparator}our_place.db';
  _instance = await SqliteCrdt.open(
    path,
    version: _kDbVersion,
    onCreate: _createSchema,
    onUpgrade: _migrateSchema,
  );
  return _instance!;
}

Future<void> _createSchema(CrdtTableExecutor db, int version) async {
  await db.execute('''
    CREATE TABLE timeline_entries (
      id                  TEXT NOT NULL,
      created_at          INTEGER NOT NULL,
      updated_at          INTEGER NOT NULL,
      body                TEXT NOT NULL,
      meaning             TEXT,
      entry_type          TEXT NOT NULL,
      era_tag             TEXT,
      is_crisis_visible   INTEGER NOT NULL DEFAULT 1,
      source_gratitude_id TEXT,
      PRIMARY KEY (id)
    )
  ''');
  await db.execute('''
    CREATE VIRTUAL TABLE timeline_fts USING fts5(
      id UNINDEXED,
      body,
      meaning,
      era_tag,
      content=timeline_entries,
      content_rowid=rowid
    )
  ''');
  await db.execute('''
    CREATE TRIGGER timeline_fts_insert AFTER INSERT ON timeline_entries BEGIN
      INSERT INTO timeline_fts(rowid, id, body, meaning, era_tag)
      VALUES (new.rowid, new.id, new.body, new.meaning, new.era_tag);
    END
  ''');
  await db.execute('''
    CREATE TRIGGER timeline_fts_update AFTER UPDATE ON timeline_entries BEGIN
      INSERT INTO timeline_fts(timeline_fts, rowid, id, body, meaning, era_tag)
      VALUES ('delete', old.rowid, old.id, old.body, old.meaning, old.era_tag);
      INSERT INTO timeline_fts(rowid, id, body, meaning, era_tag)
      VALUES (new.rowid, new.id, new.body, new.meaning, new.era_tag);
    END
  ''');
  await db.execute('''
    CREATE TRIGGER timeline_fts_delete AFTER DELETE ON timeline_entries BEGIN
      INSERT INTO timeline_fts(timeline_fts, rowid, id, body, meaning, era_tag)
      VALUES ('delete', old.rowid, old.id, old.body, old.meaning, old.era_tag);
    END
  ''');
}

Future<void> _migrateSchema(
    CrdtTableExecutor db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) {
    // v1 → v2: rename context_note → meaning, add updated_at, source_gratitude_id, FTS5
    await db.execute(
        'ALTER TABLE timeline_entries ADD COLUMN updated_at INTEGER');
    await db.execute('ALTER TABLE timeline_entries ADD COLUMN meaning TEXT');
    await db.execute(
        'ALTER TABLE timeline_entries ADD COLUMN source_gratitude_id TEXT');
    // Backfill updated_at from created_at for existing rows
    await db.execute(
        'UPDATE timeline_entries SET updated_at = created_at WHERE updated_at IS NULL');
    // Copy context_note into meaning for existing rows
    await db.execute(
        'UPDATE timeline_entries SET meaning = context_note WHERE context_note IS NOT NULL AND meaning IS NULL');
    // Create FTS5 index for full-text search
    await db.execute('''
      CREATE VIRTUAL TABLE IF NOT EXISTS timeline_fts USING fts5(
        id UNINDEXED,
        body,
        meaning,
        era_tag,
        content=timeline_entries,
        content_rowid=rowid
      )
    ''');
    await db.execute(
        'INSERT INTO timeline_fts(rowid, id, body, meaning, era_tag) SELECT rowid, id, body, meaning, era_tag FROM timeline_entries');
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS timeline_fts_insert AFTER INSERT ON timeline_entries BEGIN
        INSERT INTO timeline_fts(rowid, id, body, meaning, era_tag)
        VALUES (new.rowid, new.id, new.body, new.meaning, new.era_tag);
      END
    ''');
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS timeline_fts_update AFTER UPDATE ON timeline_entries BEGIN
        INSERT INTO timeline_fts(timeline_fts, rowid, id, body, meaning, era_tag)
        VALUES ('delete', old.rowid, old.id, old.body, old.meaning, old.era_tag);
        INSERT INTO timeline_fts(rowid, id, body, meaning, era_tag)
        VALUES (new.rowid, new.id, new.body, new.meaning, new.era_tag);
      END
    ''');
    await db.execute('''
      CREATE TRIGGER IF NOT EXISTS timeline_fts_delete AFTER DELETE ON timeline_entries BEGIN
        INSERT INTO timeline_fts(timeline_fts, rowid, id, body, meaning, era_tag)
        VALUES ('delete', old.rowid, old.id, old.body, old.meaning, old.era_tag);
      END
    ''');
  }
}
