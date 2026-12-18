import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mega/core/platform/usage_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.elmahdi.mega/usage');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final source = PlatformUsageSource();
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('A zero pair is a reading. Missing and negative counters are not.', () async {
    final response = <String, Object>{
      'mobileSupported': true,
      'mobileRx': 0,
      'mobileTx': 0,
      'wifiRx': 200,
    };
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'hasUsageAccess' ? true : response,
    );
    Future<UsageResult> read() => source.queryRange(DateTime(2026), DateTime(2026, 1, 2));
    final initial = await read();
    expect(initial.totals.mobileTotal, 0);
    expect(initial.totals.wifiTotal, isNull);
    response['mobileRx'] = -1;
    expect((await read()).totals.mobileTotal, isNull);
    response.remove('mobileTx');
    expect((await read()).status, UsageResultStatus.error);
    response['mobileSupported'] = false;
    expect((await read()).status, UsageResultStatus.unsupported);
  });
}
