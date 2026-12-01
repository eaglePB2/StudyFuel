import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/router/routes.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_async_view.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/browse/browse_messages.dart';
import 'package:studyfuel/features/checkout/data/order.dart';
import 'package:studyfuel/features/orders/order_details_body.dart';
import 'package:studyfuel/features/orders/orders_messages.dart';
import 'package:studyfuel/features/orders/providers/orders_providers.dart';

/// Order page. [id] is null when the link's id is not a number.
class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({required this.id, super.key});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.studentOrders),
        ),
        title: const Text('Order'),
      ),
      body: SafeArea(
        top: false,
        child: id == null
            ? const _NotFound()
            : BrowseAsyncView<Order>(
                value: ref.watch(orderDetailProvider(id)),
                loading: const BrowseLoading(
                  label: 'Loading order',
                  child: _Skeleton(),
                ),
                error: (e) => isNotFound(e)
                    ? const _NotFound()
                    : Semantics(
                        liveRegion: true,
                        container: true,
                        child: SfErrorState(
                          message: OrdersMessages.messageFor(
                            ApiException.of(e),
                          ),
                          onRetry: () => ref.invalidate(orderDetailProvider(id)),
                        ),
                      ),
                // Unpaid orders are never shown here.
                data: (o) => o.orderStatus == null
                    ? const _NotFound()
                    : OrderDetailsBody(order: o),
              ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) => SfEmptyState(
    icon: Icons.search_off,
    title: 'This order is no longer available',
    actionLabel: 'Back to orders',
    onAction: () => context.go(Routes.studentOrders),
  );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: SfSizes.maxContentWidth),
      child: const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(SfSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SfSkeleton.line(width: 200, height: 24),
            SizedBox(height: SfSpacing.md),
            SfSkeleton.line(width: 120, height: 28),
            SizedBox(height: SfSpacing.xl),
            SfSkeleton.box(height: 160),
            SizedBox(height: SfSpacing.xl),
            SfSkeleton.line(),
            SizedBox(height: SfSpacing.sm),
            SfSkeleton.line(),
          ],
        ),
      ),
    ),
  );
}
