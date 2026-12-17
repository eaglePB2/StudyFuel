import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/browse/browse_loading.dart';
import 'package:studyfuel/features/orders/orders_messages.dart';
import 'package:studyfuel/features/orders/providers/paged_notifier.dart';

/// A [PagedState] as a screen: skeleton, error with retry, empty state, or a
/// refreshable list that asks for the next page near its end.
class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    required this.state,
    required this.itemBuilder,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onRetry,
    required this.empty,
    required this.loadingLabel,
    this.messageFor = OrdersMessages.messageFor,
    super.key,
  });

  final PagedState<T> state;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final VoidCallback onRetry;
  final Widget empty;
  final String loadingLabel;

  /// Copy for a failure; the student orders by default.
  final String Function(ApiException e) messageFor;

  static const double _loadMoreExtent = 240;

  @override
  Widget build(BuildContext context) {
    final error = state.error;
    if (state.status == PagedStatus.loading) {
      return BrowseLoading(label: loadingLabel, child: const _Skeleton());
    }
    if (state.status == PagedStatus.error && error != null) {
      return Semantics(
        liveRegion: true,
        container: true,
        child: SfErrorState(
          message: messageFor(error),
          onRetry: onRetry,
        ),
      );
    }
    final footer = state.status == PagedStatus.loadingMore ||
        state.status == PagedStatus.loadMoreError;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: state.items.isEmpty
          ? LayoutBuilder(
              builder: (context, c) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [SizedBox(height: c.maxHeight, child: empty)],
              ),
            )
          : NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.metrics.extentAfter < _loadMoreExtent) onLoadMore();
                return false;
              },
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: SfSizes.maxContentWidth,
                  ),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(SfSpacing.lg),
                    itemCount: state.items.length + (footer ? 1 : 0),
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: SfSpacing.md),
                    itemBuilder: (context, i) => i < state.items.length
                        ? itemBuilder(context, state.items[i])
                        : _Footer(state: state, onRetry: onRetry, messageFor: messageFor),
                  ),
                ),
              ),
            ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.state,
    required this.onRetry,
    required this.messageFor,
  });

  final PagedState<Object?> state;
  final VoidCallback onRetry;
  final String Function(ApiException e) messageFor;

  @override
  Widget build(BuildContext context) {
    final error = state.error;
    if (state.status == PagedStatus.loadMoreError && error != null) {
      return Column(
        children: [
          SfInlineBanner(message: messageFor(error)),
          SfButton(
            label: 'Try again',
            icon: Icons.refresh,
            variant: SfButtonVariant.text,
            onPressed: onRetry,
          ),
        ],
      );
    }
    return const Padding(
      padding: EdgeInsets.all(SfSpacing.md),
      child: Center(
        child: SizedBox.square(
          dimension: SfSizes.iconMd,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
    physics: NeverScrollableScrollPhysics(),
    padding: EdgeInsets.all(SfSpacing.lg),
    // Stretch: SfSkeleton.box has no width of its own, so a centred column
    // gave it zero width (invisible) and shrank the parent column with it.
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SfSkeleton.box(height: 120),
        SizedBox(height: SfSpacing.md),
        SfSkeleton.box(height: 120),
        SizedBox(height: SfSpacing.md),
        SfSkeleton.box(height: 120),
      ],
    ),
  );
}
