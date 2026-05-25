import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqlite_crdt/sqlite_crdt.dart';

const _kDbVersion = 1;

SqliteCrdt? _instance;

Future<SqliteCrdt> getDatabase() async {
  if (_instance != null) return _instance!;
  final dir = await getApplicationDocumentsDirectory();
  final path = '${dir.path}${Platform.pathSeparator}our_place.db';
  _instance = await SqliteCrdt.open(
    path,
    version: _kDbVersion,
    onCreate: _createSchema,
  );
  return _instance!;
}

Future<void> _createSchema(CrdtTableExecutor db, int version) async {
  await db.execute('''
    CREATE TABLE timeline_entries (
      id          TEXT NOT NULL,
      created_at  INTEGER NOT NULL,
      body        TEXT NOT NULL,
      context_note TEXT,
      entry_type  TEXT NOT NULL,
      era_tag     TEXT,
      is_crisis_visible INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (id)
    )
  ''');
}
