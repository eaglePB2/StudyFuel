/// Moves order [code] forward to [status] (`preparing`, `ready`, `collected`),
/// like the stall would. The real thing is the backend's dev-only
/// `php artisan orders:dev-advance {code} {status}`.
///
/// NOT IMPLEMENTED. A test runs on the device and cannot run artisan. Open
/// question for the manager: the options are (a) a host-side driver that runs
/// the command between test phases, or (b) a dev-only HTTP hook, which would
/// be a change to docs/api/orders-v1.md (a contract change, so not done here).
Future<void> advanceOrder(String code, String status) {
  throw UnimplementedError(
    'advanceOrder($code, $status): orders:dev-advance runs on the host, not '
    'on the device. Drive it from a host-side script between the phases of '
    'orders_flow_test.dart, or add a dev-only hook (needs a contract change).',
  );
}
