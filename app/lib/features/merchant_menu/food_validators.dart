import 'package:studyfuel/features/merchant_menu/money_input.dart';
import 'package:studyfuel/features/merchant_menu/stock_input.dart';

/// Client-side form rules mirroring docs/api/partner-menu-v1.md; the server
/// stays the authority. Each returns an error message, or null when valid.
abstract final class FoodValidators {
  static String? name(String v) {
    final n = v.trim().length;
    return n < 2 || n > 80 ? 'Enter a name, 2 to 80 characters.' : null;
  }

  static String? price(String v) {
    final sen = parseRmToSen(v);
    if (sen == null) return 'Enter a price like 8.50.';
    return priceInRange(sen)
        ? null
        : 'Price must be between RM 0.10 and RM 1000.00.';
  }

  static String? stock(String v) {
    final n = int.tryParse(v.trim());
    return n == null || n < 0 || n > maxStock
        ? 'Enter a stock from 0 to $maxStock.'
        : null;
  }

  static String? description(String v) => v.trim().length > 500
      ? 'Description can be at most 500 characters.'
      : null;
}
