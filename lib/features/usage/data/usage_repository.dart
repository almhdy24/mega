import 'package:sqflite/sqflite.dart';

import '../../../core/platform/usage_channel.dart';
import '../../../core/time/day_range.dart';
import '../domain/daily_usage.dart';
import '../domain/past_bundle.dart';

class UsageRepository {
  final Database db;
  final UsageSource usageSource;

  UsageRepository({required this.db, required this.usageSource});

  Future<UsageResultStatus>? _ongoingSync;
  int _ongoingSyncDays = 0;

  /// Adaptively synchronizes usage:
  /// Performs a full 35-day sync if the database is empty or if more than 24 hours
  /// have passed since [lastFullSyncMs]. Otherwise performs a 2-day sync (today and yesterday).
  Future<UsageResultStatus> syncAdaptive({
    required int lastFullSyncMs,
    void Function(int newFullSyncMs)? onFullSyncSuccess,
    DateTime? referenceNow,
  }) async {
    final now = referenceNow ?? DateTime.now();
    final isDbEmpty = await isUsageEmpty();
    const oneDayMs = 24 * 60 * 60 * 1000;
    final shouldFullSync = isDbEmpty || (now.millisecondsSinceEpoch - lastFullSyncMs > oneDayMs);
    final days = shouldFullSync ? 35 : 2;

    final status = await syncSnapshots(days: days, referenceNow: now);
    if (shouldFullSync &&
        (status == UsageResultStatus.ok || status == UsageResultStatus.unsupported)) {
      onFullSyncSuccess?.call(now.millisecondsSinceEpoch);
    }
    return status;
  }

  Future<UsageResultStatus> syncSnapshots({int days = 35, DateTime? referenceNow}) async {
    while (_ongoingSync != null) {
      final active = _ongoingSync!;
      if (_ongoingSyncDays >= days) return active;
      await active;
    }
    _ongoingSyncDays = days;
    try {
      return await (_ongoingSync = _performSyncSnapshots(days, referenceNow ?? DateTime.now()));
    } finally {
      _ongoingSync = null;
    }
  }

  Future<UsageResultStatus> _performSyncSnapshots(int days, DateTime now) async {
    if (!await usageSource.hasAccess()) return UsageResultStatus.denied;
    var status = UsageResultStatus.ok;
    // Do not hold a SQLite write lock across slow binder calls. Use REPLACE
    // with whole counter pairs (UPSERT syntax requires SQLite 3.24).
    final batch = db.batch();
    for (var i = 0; i < days; i++) {
      final start = DateTime(now.year, now.month, now.day - i);
      final end = i == 0 ? now : DayRange.endOfDay(start);
      final result = await usageSource.queryRange(start, end);
      if (result.status == UsageResultStatus.denied) return result.status;
      if (result.status == UsageResultStatus.error || status == UsageResultStatus.ok) {
        status = result.status;
      }
      final t = result.totals;
      if (t.mobileTotal == null && t.wifiTotal == null) continue;
      final key = DayRange.formatDay(start);
      final old = await getUsageForDay(key);
      final mobile = t.mobileTotal != null && t.mobileTotal! >= (old?.mobileTotal ?? -1);
      final wifi = t.wifiTotal != null && t.wifiTotal! >= (old?.wifiTotal ?? -1);
      if (!mobile && !wifi) continue;
      batch.insert('usage_daily', {
        'day': key,
        'mobile_rx': mobile ? t.mobileRx : old?.mobileRx,
        'mobile_tx': mobile ? t.mobileTx : old?.mobileTx,
        'wifi_rx': wifi ? t.wifiRx : old?.wifiRx,
        'wifi_tx': wifi ? t.wifiTx : old?.wifiTx,
        'updated_at': now.millisecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
    return status;
  }

  /// Check whether usage_daily table is currently empty
  Future<bool> isUsageEmpty() async {
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM usage_daily')) ?? 0;
    return count == 0;
  }

  /// Get daily usage entry for a specific 'YYYY-MM-DD'
  Future<DailyUsage?> getUsageForDay(String day) async {
    final rows = await db.query('usage_daily', where: 'day = ?', whereArgs: [day], limit: 1);
    if (rows.isEmpty) return null;
    return DailyUsage.fromMap(rows.first);
  }

  // Used only as an explicitly partial archive fallback. Ignore boundary
  // days unless fully inside the interval. Never add this to native usage.
  Future<int?> recordedMobile(DateTime start, DateTime end) async {
    final first = start == DayRange.startOfDay(start) ? start : DayRange.endOfDay(start);
    final rows = await db.rawQuery(
      '''
      SELECT SUM(mobile_rx + mobile_tx) AS bytes FROM usage_daily
      WHERE day >= ? AND day < ?
    ''',
      [DayRange.formatDay(first), DayRange.formatDay(end)],
    );
    return rows.single['bytes'] as int?;
  }

  /// Get historical daily usage for the specified number of [days] (ordered chronologically)
  Future<List<DailyUsage>> getDailyHistory({int days = 30, DateTime? referenceNow}) async {
    final now = referenceNow ?? DateTime.now();
    final count = days.clamp(1, 90);
    final startDay = DayRange.formatDay(DateTime(now.year, now.month, now.day - count + 1));
    final endDay = DayRange.formatDay(now);

    final rows = await db.query(
      'usage_daily',
      where: 'day >= ? AND day <= ?',
      whereArgs: [startDay, endDay],
      orderBy: 'day ASC',
    );

    return rows.map((r) => DailyUsage.fromMap(r)).toList();
  }

  /// Save a completed bundle period without deleting previous entries.
  Future<void> savePastBundle(PastBundle bundle) async {
    await db.insert('bundles', bundle.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Get the last [limit] past bundles (most recent first).
  Future<List<PastBundle>> getPastBundles({int limit = 6}) async {
    final rows = await db.query('bundles', orderBy: 'end_ms DESC', limit: limit);
    return rows.map((r) => PastBundle.fromMap(r)).toList();
  }
}
