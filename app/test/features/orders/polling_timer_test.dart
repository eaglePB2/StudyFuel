import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/features/orders/orders_polling.dart';

void main() {
  const interval = Duration(seconds: 15);

  test('documented constants', () {
    expect(ordersListPollInterval, const Duration(seconds: 30));
    expect(orderDetailPollInterval, interval);
  });

  testWidgets('ticks every interval only while enabled', (tester) async {
    var n = 0;
    final p = PollingTimer(interval: interval, onTick: () => n++);
    addTearDown(p.dispose);

    await tester.pump(interval * 2);
    expect(n, 0, reason: 'disabled by default');

    p.enabled = true;
    await tester.pump(interval);
    expect(n, 1);
    await tester.pump(interval);
    expect(n, 2);

    p.enabled = false;
    expect(p.isRunning, isFalse);
    await tester.pump(interval * 3);
    expect(n, 2);
  });

  testWidgets('pauses in background, ticks once on resume', (tester) async {
    var n = 0;
    final p = PollingTimer(interval: interval, onTick: () => n++)
      ..enabled = true;
    addTearDown(p.dispose);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(p.isRunning, isFalse);
    await tester.pump(interval * 3);
    expect(n, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(n, 1);
    await tester.pump(interval);
    expect(n, 2);
  });

  testWidgets('resume while disabled does not tick', (tester) async {
    var n = 0;
    final p = PollingTimer(interval: interval, onTick: () => n++);
    addTearDown(p.dispose);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(interval * 2);
    expect(n, 0);
  });

  testWidgets('dispose stops it', (tester) async {
    var n = 0;
    PollingTimer(interval: interval, onTick: () => n++)
      ..enabled = true
      ..dispose();
    await tester.pump(interval * 2);
    expect(n, 0);
  });
}
