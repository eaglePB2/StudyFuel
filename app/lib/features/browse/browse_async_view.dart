import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Renders an [AsyncValue] with a loading, error and data builder. Data that
/// is already on screen stays during a reload (pull to refresh), but a retry
/// after an error shows the loading state again.
class BrowseAsyncView<T> extends StatelessWidget {
  const BrowseAsyncView({
    required this.value,
    required this.data,
    required this.loading,
    required this.error,
    super.key,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget loading;
  final Widget Function(Object error) error;

  @override
  Widget build(BuildContext context) => value.when(
    skipLoadingOnReload: value.hasValue,
    data: data,
    loading: () => loading,
    error: (e, _) => error(e),
  );
}
