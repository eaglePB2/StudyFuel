import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/features/merchant_orders/new_order_alert.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final haptics = <String>[];
  late Object? Function(MethodCall) onPlatform;

  setUp(() {
    haptics.clear();
    onPlatform = (c) {
      if (c.method == 'HapticFeedback.vibrate') haptics.add('${c.arguments}');
      return null;
    };
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (c) async => onPlatform(c));
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );

  test('vibrates with a repeated heavy impact, not one weak buzz', () async {
    await DeviceAlertPlayer(gap: Duration.zero, sound: () async {}).play();
    expect(haptics, List.filled(3, 'HapticFeedbackType.heavyImpact'));
  });

  test('a failing haptic or sound is logged in debug and never thrown', () async {
    onPlatform = (c) => throw PlatformException(code: 'no_haptics');
    final logs = <String?>[];
    final old = debugPrint;
    debugPrint = (m, {wrapWidth}) => logs.add(m);
    addTearDown(() => debugPrint = old);
    await DeviceAlertPlayer(
      gap: Duration.zero,
      sound: () async => throw StateError('no audio device'),
    ).play();
    expect(logs.where((l) => l!.contains('haptic')), isNotEmpty);
    expect(logs.where((l) => l!.contains('sound')), isNotEmpty);
  });
}
