import 'dart:async';

import 'package:flutter/widgets.dart';

/// Polling rates from docs/api/orders-v1.md (App notes).
const ordersListPollInterval = Duration(seconds: 30);
const orderDetailPollInterval = Duration(seconds: 15);

/// Calls [onTick] every [interval] while [enabled] and the app is resumed.
/// Coming back to the foreground ticks once at once. Call [dispose] when done.
class PollingTimer with WidgetsBindingObserver {
  PollingTimer({required this.interval, required this.onTick}) {
    WidgetsBinding.instance.addObserver(this);
  }

  final Duration interval;
  final void Function() onTick;

  Timer? _timer;
  bool _enabled = false;
  bool _resumed = true;

  bool get isRunning => _timer != null;

  set enabled(bool value) {
    _enabled = value;
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final wasRunning = isRunning;
    _resumed = state == AppLifecycleState.resumed;
    _sync();
    if (!wasRunning && isRunning) onTick();
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _timer = null;
  }

  void _sync() {
    if (_enabled && _resumed) {
      _timer ??= Timer.periodic(interval, (_) => onTick());
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }
}
