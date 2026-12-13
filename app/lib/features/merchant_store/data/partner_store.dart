import 'package:studyfuel/features/browse/data/json_read.dart';
import 'package:studyfuel/features/browse/data/merchant_hours.dart';
import 'package:studyfuel/features/shared/admin_hidden.dart';

/// `pause` of the Store resource. [pausedUntil] is null while not paused and
/// while paused until reopened; tell them apart with [paused].
class StorePause {
  const StorePause({required this.paused, this.pausedUntil});

  factory StorePause.fromJson(Object? json) {
    final m = asMap(json, 'pause');
    return StorePause(
      paused: m.req<bool>('paused'),
      pausedUntil: m.optTime('paused_until'),
    );
  }

  final bool paused;
  final DateTime? pausedUntil;
}

/// The stall's own record (docs/api/partner-store-v1.md "Store").
class PartnerStore {
  const PartnerStore({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.phone,
    required this.email,
    required this.imageUrl,
    required this.isActive,
    required this.isOpenNow,
    required this.pause,
    required this.hours,
    this.slotCapacity = 10,
    this.adminHidden,
  });

  factory PartnerStore.fromJson(Object? json) {
    final m = asMap(json, 'store');
    return PartnerStore(
      id: m.req<int>('id'),
      name: m.req<String>('name'),
      description: m.opt<String>('description'),
      address: m.opt<String>('address'),
      phone: m.opt<String>('phone'),
      email: m.opt<String>('email'),
      imageUrl: m.opt<String>('image_url'),
      isActive: m.req<bool>('is_active'),
      isOpenNow: m.req<bool>('is_open_now'),
      pause: StorePause.fromJson(m['pause']),
      hours: m.list('hours', MerchantHours.fromJson),
      slotCapacity: m.opt<int>('slot_capacity') ?? 10,
      adminHidden: AdminHidden.tryParse(m['admin_hidden']),
    );
  }

  final int id;
  final String name;
  final String? description;
  final String? address;
  final String? phone;
  final String? email;
  final String? imageUrl;

  /// Admin-owned: false hides the stall from students.
  final bool isActive;
  final bool isOpenNow;
  final StorePause pause;

  /// Open days only, ordered by weekday.
  final List<MerchantHours> hours;

  /// Orders one pickup time can take (1-50).
  final int slotCapacity;

  /// Set when an admin hid the stall; null = not hidden.
  final AdminHidden? adminHidden;
}
