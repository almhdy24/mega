import 'package:sqflite/sqflite.dart';

typedef Migration = Future<void> Function(Database db);

final List<Migration> migrations = [
  // Version 1
  (Database db) async {
    await db.execute('''
      CREATE TABLE usage_daily (
        day        TEXT PRIMARY KEY,
        mobile_rx  INTEGER NOT NULL DEFAULT 0,
        mobile_tx  INTEGER NOT NULL DEFAULT 0,
        wifi_rx    INTEGER NOT NULL DEFAULT 0,
        wifi_tx    INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE speed_tests (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        ts           INTEGER NOT NULL,
        ping_ms      REAL NOT NULL,
        jitter_ms    REAL NOT NULL,
        down_mbps    REAL NOT NULL,
        up_mbps      REAL NOT NULL,
        network_type TEXT NOT NULL,
        server       TEXT NOT NULL
      );
    ''');

    await db.execute('CREATE INDEX idx_speed_ts ON speed_tests(ts DESC);');
  },

  // Version 2: past bundles history table
  (Database db) async {
    await db.execute('''
      CREATE TABLE bundles (
        id         INTEGER PRIMARY KEY,
        start_ms   INTEGER NOT NULL,
        end_ms     INTEGER NOT NULL,
        size_bytes INTEGER NOT NULL,
        used_bytes INTEGER NOT NULL
      );
    ''');
    await db.execute('CREATE INDEX idx_bundles_end ON bundles(end_ms DESC);');
  },

  // Version 3: Clean up deprecated speed_tests table
  (Database db) async {
    await db.execute('DROP TABLE IF EXISTS speed_tests;');
  },
  // Version 4. Legacy zero pairs were also written for failed queries.
  // Preserve positive readings and mark ambiguous values as unknown.
  (Database db) async {
    await db.execute('ALTER TABLE usage_daily RENAME TO old_daily');
    await db.execute('''
      CREATE TABLE usage_daily (
        day TEXT PRIMARY KEY,
        mobile_rx INTEGER, mobile_tx INTEGER,
        wifi_rx INTEGER, wifi_tx INTEGER,
        updated_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      INSERT INTO usage_daily
      SELECT day,
        CASE WHEN mobile_rx + mobile_tx > 0 THEN mobile_rx END,
        CASE WHEN mobile_rx + mobile_tx > 0 THEN mobile_tx END,
        CASE WHEN wifi_rx + wifi_tx > 0 THEN wifi_rx END,
        CASE WHEN wifi_rx + wifi_tx > 0 THEN wifi_tx END,
        updated_at FROM old_daily
    ''');
    await db.execute('DROP TABLE old_daily');
    await db.execute('ALTER TABLE bundles RENAME TO old_bundles');
    await db.execute('''
      CREATE TABLE bundles (
        id INTEGER PRIMARY KEY, start_ms INTEGER NOT NULL, end_ms INTEGER NOT NULL,
        size_bytes INTEGER NOT NULL, used_bytes INTEGER, partial INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      INSERT INTO bundles SELECT id, start_ms, end_ms, size_bytes,
        NULLIF(used_bytes, 0), 1 FROM old_bundles
    ''');
    await db.execute('DROP TABLE old_bundles');
    await db.execute('CREATE INDEX idx_bundles_end ON bundles(end_ms DESC)');
  },
];
