import 'package:flutter_test/flutter_test.dart';
import 'package:mega/core/time/bundle_period.dart';
import 'package:mega/core/format/bundle_input.dart';

void main() {
  group('BundlePeriod & Math', () {
    test('compute: fresh bundle within validity', () {
      final start = DateTime(2026, 6, 1, 10, 0, 0);
      final now = DateTime(2026, 6, 5, 10, 0, 0);
      final period = BundlePeriod.compute(
        startMs: start.millisecondsSinceEpoch,
        validityDays: 30,
        autoRenew: false,
        now: now,
      );

      expect(period.start, start);
      expect(period.end, start.add(const Duration(days: 30)));
      expect(period.isExpired, false);
      expect(period.daysLeft(now), 26);
      expect(period.daysElapsed(now), 4);
    });

    test('compute: expired bundle with autoRenew = false', () {
      final start = DateTime(2026, 6, 1, 10, 0, 0);
      final now = DateTime(2026, 7, 5, 10, 0, 0); // 34 days later
      final period = BundlePeriod.compute(
        startMs: start.millisecondsSinceEpoch,
        validityDays: 30,
        autoRenew: false,
        now: now,
      );

      expect(period.isExpired, true);
      expect(period.daysLeft(now), 0);
    });

    test('compute: expired bundle with autoRenew = true advances periods', () {
      final start = DateTime(2026, 6, 1, 10, 0, 0);
      final now = DateTime(2026, 7, 5, 10, 0, 0); // 34 days later
      final period = BundlePeriod.compute(
        startMs: start.millisecondsSinceEpoch,
        validityDays: 30,
        autoRenew: true,
        now: now,
      );

      // Advanced by 1 period (30 days)
      expect(period.isExpired, false);
      expect(period.start, start.add(const Duration(days: 30)));
      expect(period.end, start.add(const Duration(days: 60)));
      expect(period.daysLeft(now), 26);
    });

    test('safeDailyAllowance: calculates remaining / days left', () {
      final start = DateTime(2026, 6, 1, 0, 0, 0);
      final now = DateTime(2026, 6, 21, 0, 0, 0); // 10 days left
      final period = BundlePeriod.compute(
        startMs: start.millisecondsSinceEpoch,
        validityDays: 30,
        autoRenew: false,
        now: now,
      );

      final allowance = period.safeDailyAllowance(10000000000, now); // 10 GB remaining
      expect(allowance, 1000000000); // 1 GB / day
    });

    test('Daily budget excludes reserve and subtracts today exactly once', () {
      final start = DateTime(2026, 6, 1);
      final now = DateTime(2026, 6, 2, 12);
      final period = BundlePeriod.compute(
        startMs: start.millisecondsSinceEpoch,
        validityDays: 3,
        autoRenew: false,
        now: now,
      );
      final result = period.budget(total: 1000, reserve: 100, used: 500, today: 100, now: now)!;
      expect(result.availableToday, 150);
      expect(result.aheadOfPace, isTrue);
      expect(
        period.budget(total: 1000, reserve: 100, used: 950, today: 150, now: now)!.reserveReached,
        isTrue,
      );
      expect(period.budget(total: 1000, reserve: 0, used: 200, today: null, now: now), isNull);
    });

    test('Partial first day ignores traffic from before activation', () {
      final start = DateTime(2026, 6, 1, 12);
      final now = start.add(const Duration(hours: 1));
      final period = BundlePeriod.compute(
        startMs: start.millisecondsSinceEpoch,
        validityDays: 1,
        autoRenew: false,
        now: now,
      );
      expect(
        period.budget(total: 1200, reserve: 200, used: 100, today: 900, now: now)!.availableToday,
        400,
      );
      expect(
        BundlePeriod.compute(
          startMs: start.millisecondsSinceEpoch,
          validityDays: 1,
          autoRenew: false,
          now: period.end,
        ).isExpired,
        isTrue,
      );
    });

    test('Arabic decimal amounts and invalid input', () {
      expect(parseBundleBytes('١٫٥', gb: true), 1536 * 1048576);
      expect(parseBundleBytes('۲۵۰'), 250 * 1048576);
      for (final input in ['NaN', '-3', 'Infinity', '1e50', '']) {
        expect(parseBundleBytes(input), isNull);
      }
    });
  });
}
