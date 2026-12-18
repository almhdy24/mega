import 'package:flutter/services.dart';

class UsageTotals {
  final int? mobileRx, mobileTx, wifiRx, wifiTx;
  const UsageTotals({this.mobileRx, this.mobileTx, this.wifiRx, this.wifiTx});
  const UsageTotals.zero() : mobileRx = 0, mobileTx = 0, wifiRx = 0, wifiTx = 0;
  int? get mobileTotal => mobileRx == null || mobileTx == null ? null : mobileRx! + mobileTx!;
  int? get wifiTotal => wifiRx == null || wifiTx == null ? null : wifiRx! + wifiTx!;
}

enum UsageResultStatus { ok, denied, unsupported, error }

class UsageResult {
  final UsageResultStatus status;
  final UsageTotals totals;
  final String? message;

  const UsageResult({required this.status, this.totals = const UsageTotals(), this.message});

  const UsageResult.ok(this.totals) : status = UsageResultStatus.ok, message = null;

  const UsageResult.denied()
    : status = UsageResultStatus.denied,
      totals = const UsageTotals(),
      message = null;

  const UsageResult.unsupported([this.totals = const UsageTotals()])
    : status = UsageResultStatus.unsupported,
      message = null;

  const UsageResult.error(this.message)
    : status = UsageResultStatus.error,
      totals = const UsageTotals();
}

class AppUsageItem {
  final String packageName, appName;
  final int mobileBytes;
  const AppUsageItem({required this.packageName, required this.appName, required this.mobileBytes});
}

abstract class UsageSource {
  Future<bool> hasAccess();
  Future<void> openAccessSettings();
  Future<UsageResult> queryRange(DateTime startLocal, DateTime endLocal);
  Future<List<AppUsageItem>> queryTopApps({
    required DateTime startLocal,
    required DateTime endLocal,
    int limit = 10,
  });

  Future<void> scheduleAlertWorker();
  Future<void> cancelAlertWorker();
}

class PlatformUsageSource implements UsageSource {
  static const MethodChannel _channel = MethodChannel('com.elmahdi.mega/usage');

  @override
  Future<bool> hasAccess() async {
    try {
      final res = await _channel.invokeMethod<bool>('hasUsageAccess');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> openAccessSettings() async {
    try {
      await _channel.invokeMethod<void>('openUsageAccessSettings');
    } catch (e) {
      throw PlatformException(code: 'SETTINGS_ERROR', message: e.toString());
    }
  }

  static Future<bool> openAppSettings(String packageName) async {
    try {
      return await _channel.invokeMethod<bool>('openAppSettings', {'packageName': packageName}) ==
          true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<UsageResult> queryRange(DateTime startLocal, DateTime endLocal) async {
    try {
      final access = await hasAccess();
      if (!access) {
        return const UsageResult.denied();
      }

      final res = await _channel.invokeMapMethod<String, dynamic>('queryRange', {
        'startMs': startLocal.millisecondsSinceEpoch,
        'endMs': endLocal.millisecondsSinceEpoch,
      });

      if (res == null) return const UsageResult.error('empty');
      int? counter(String name) {
        final value = res[name];
        return value is int && value >= 0 ? value : null;
      }

      final supported = res['mobileSupported'] == true;
      final totals = UsageTotals(
        mobileRx: supported ? counter('mobileRx') : null,
        mobileTx: supported ? counter('mobileTx') : null,
        wifiRx: counter('wifiRx'),
        wifiTx: counter('wifiTx'),
      );
      if (res['mobileSupported'] == false) return UsageResult.unsupported(totals);
      if (totals.mobileTotal == null) {
        return UsageResult(status: UsageResultStatus.error, totals: totals);
      }
      return UsageResult.ok(totals);
    } on PlatformException catch (e) {
      return UsageResult.error(e.message ?? e.code);
    } catch (e) {
      return UsageResult.error(e.toString());
    }
  }

  @override
  Future<List<AppUsageItem>> queryTopApps({
    required DateTime startLocal,
    required DateTime endLocal,
    int limit = 10,
  }) async {
    final list = await _channel.invokeListMethod<Map<dynamic, dynamic>>('queryTopApps', {
      'startMs': startLocal.millisecondsSinceEpoch,
      'endMs': endLocal.millisecondsSinceEpoch,
      'limit': limit,
    });
    if (list == null) throw StateError('queryTopApps');
    return list
        .map(
          (item) => AppUsageItem(
            packageName: item['packageName'] as String,
            appName: item['appName'] as String,
            mobileBytes: item['mobileBytes'] as int,
          ),
        )
        .toList();
  }

  @override
  Future<void> scheduleAlertWorker() async {
    try {
      await _channel.invokeMethod<void>('scheduleAlertWorker');
    } catch (e) {
      throw PlatformException(code: 'WORKER_ERROR', message: e.toString());
    }
  }

  @override
  Future<void> cancelAlertWorker() async {
    try {
      await _channel.invokeMethod<void>('cancelAlertWorker');
    } catch (e) {
      throw PlatformException(code: 'WORKER_ERROR', message: e.toString());
    }
  }
}
