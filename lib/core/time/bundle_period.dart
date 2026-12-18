import 'dart:math';

/// Reserve is a planning preference. It never changes measured traffic.
class DailyBudget {
  final int availableToday;
  final bool aheadOfPace;
  final bool reserveReached;

  const DailyBudget(this.availableToday, this.aheadOfPace, this.reserveReached);
}

class BundlePeriod {
  final DateTime start;
  final DateTime end;
  final bool isExpired;

  const BundlePeriod({required this.start, required this.end, required this.isExpired});

  int get validityDays => max(1, end.difference(start).inDays);

  int daysLeft(DateTime now) {
    if (isExpired || now.isAfter(end)) return 0;
    final diffSec = end.difference(now).inMicroseconds / 1000000;
    if (diffSec <= 0) return 0;
    return max(0, (diffSec / 86400).ceil());
  }

  int daysElapsed(DateTime now) {
    if (now.isBefore(start)) return 1;
    final diff = now.difference(start).inDays;
    return max(1, diff);
  }

  int safeDailyAllowance(int remainingBytes, DateTime now) {
    final left = daysLeft(now);
    if (left <= 0) return remainingBytes;
    return max(0, remainingBytes ~/ left);
  }

  DailyBudget? budget({
    required int total,
    required int reserve,
    required int used,
    required int? today,
    required DateTime now,
  }) {
    if (isExpired || !now.isBefore(end) || now.isBefore(start) || total <= 0) return null;
    final midnight = DateTime(now.year, now.month, now.day);
    final from = start.isAfter(midnight) ? start : midnight;
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final until = end.isBefore(tomorrow) ? end : tomorrow;
    // First day may start after midnight. Never subtract pre-bundle usage.
    final spent = from == start ? used : today;
    if (spent == null || spent > used) return null;
    final spendable = max(0, total - reserve);
    final atStart = max(0, spendable - used + spent);
    // Allocate proportionally across partial first and last days.
    final target =
        (atStart * (until.difference(from).inMilliseconds / end.difference(from).inMilliseconds))
            .floor();
    final expected =
        spendable * (now.difference(start).inMilliseconds / end.difference(start).inMilliseconds);
    return DailyBudget(max(0, target - spent), used > expected, used >= spendable);
  }

  static BundlePeriod compute({
    required int startMs,
    required int validityDays,
    required bool autoRenew,
    required DateTime now,
  }) {
    final validDays = max(1, validityDays);
    final validityDuration = Duration(days: validDays);

    if (startMs <= 0) {
      return BundlePeriod(start: now, end: now.add(validityDuration), isExpired: false);
    }

    var periodStart = DateTime.fromMillisecondsSinceEpoch(startMs);
    var periodEnd = periodStart.add(validityDuration);

    if (autoRenew) {
      while (now.isAfter(periodEnd) || now.isAtSameMomentAs(periodEnd)) {
        periodStart = periodEnd;
        periodEnd = periodStart.add(validityDuration);
      }
      return BundlePeriod(start: periodStart, end: periodEnd, isExpired: false);
    } else {
      final expired = !now.isBefore(periodEnd);
      return BundlePeriod(start: periodStart, end: periodEnd, isExpired: expired);
    }
  }
}
