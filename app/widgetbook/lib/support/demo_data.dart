import 'package:studyfuel/core/tokens/order_status.dart';

/// FICTIONAL sample data for tests and Widgetbook. None of these stalls,
/// foods, prices or orders are real. Prices are in sen (1/100 of RM 1).
class DemoMerchant {
  const DemoMerchant({
    required this.name,
    required this.tags,
    required this.isOpen,
  });

  final String name;
  final List<String> tags;
  final bool isOpen;
}

class DemoFood {
  const DemoFood({
    required this.name,
    required this.priceSen,
    required this.merchantName,
    this.originalPriceSen,
    this.tag,
  });

  final String name;
  final int priceSen;
  final int? originalPriceSen;
  final String merchantName;
  final String? tag;
}

class DemoOrder {
  const DemoOrder({
    required this.code,
    required this.merchantName,
    required this.itemsSummary,
    required this.totalSen,
    required this.status,
    required this.timeLabel,
  });

  final String code;
  final String merchantName;
  final String itemsSummary;
  final int totalSen;
  final OrderStatus status;
  final String timeLabel;
}

abstract final class DemoData {
  static const String longMerchantName =
      'Demo Stall B with a Deliberately Very Long Sample Name';

  static const List<DemoMerchant> merchants = [
    DemoMerchant(
      name: 'Demo Stall A',
      tags: ['Sample Rice', 'Sample Halal'],
      isOpen: true,
    ),
    DemoMerchant(
      name: 'Sample Noodle Bar',
      tags: ['Sample Noodles'],
      isOpen: true,
    ),
    DemoMerchant(
      name: longMerchantName,
      tags: [
        'Sample Drinks',
        'Sample Snacks',
        'Sample Dessert',
        'Sample Vegan',
      ],
      isOpen: false,
    ),
  ];

  static const List<DemoFood> foods = [
    DemoFood(
      name: 'Sample Chicken Rice',
      priceSen: 650,
      merchantName: 'Demo Stall A',
      tag: 'Sample Bestseller',
    ),
    DemoFood(
      name: 'Sample Fried Noodles',
      priceSen: 590,
      originalPriceSen: 720,
      merchantName: 'Sample Noodle Bar',
    ),
    DemoFood(
      name: 'Sample Iced Tea',
      priceSen: 250,
      merchantName: longMerchantName,
      tag: 'Sample Cold',
    ),
  ];

  static const List<DemoOrder> orders = [
    DemoOrder(
      code: 'DEMO-1042',
      merchantName: 'Demo Stall A',
      itemsSummary: '2x Sample Chicken Rice, 1x Sample Iced Tea',
      totalSen: 1550,
      status: OrderStatus.ready,
      timeLabel: 'Today, 12:30 PM',
    ),
    DemoOrder(
      code: 'DEMO-1041',
      merchantName: 'Sample Noodle Bar',
      itemsSummary: '1x Sample Fried Noodles',
      totalSen: 590,
      status: OrderStatus.preparing,
      timeLabel: 'Today, 12:10 PM',
    ),
    DemoOrder(
      code: 'DEMO-1040',
      merchantName: 'Demo Stall A',
      itemsSummary: '1x Sample Chicken Rice',
      totalSen: 650,
      status: OrderStatus.collected,
      timeLabel: 'Yesterday, 1:05 PM',
    ),
    DemoOrder(
      code: 'DEMO-1039',
      merchantName: 'Sample Noodle Bar',
      itemsSummary: '1x Sample Fried Noodles',
      totalSen: 590,
      status: OrderStatus.refunded,
      timeLabel: 'Refunded Dec 8, 2026',
    ),
  ];
}
