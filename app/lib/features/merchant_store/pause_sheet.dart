import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_store/partner_store_messages.dart';
import 'package:studyfuel/features/merchant_store/providers/partner_store_providers.dart';

Future<void> showPauseSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (_) => const PauseSheet(),
);

/// "New orders": 15 min, 30 min, 1 hour, until reopened, and Resume while
/// paused. One tap applies and closes; the tapped row shows a spinner, and a
/// failure keeps the sheet open with a banner.
class PauseSheet extends ConsumerStatefulWidget {
  const PauseSheet({super.key});

  @override
  ConsumerState<PauseSheet> createState() => _PauseSheetState();
}

class _PauseSheetState extends ConsumerState<PauseSheet> {
  static const _options = <(String, String, int?)>[
    ('pause-15', '15 min', 15),
    ('pause-30', '30 min', 30),
    ('pause-60', '1 hour', 60),
    ('pause-until-reopen', 'Until I reopen', null),
  ];

  /// Key of the row whose request is running.
  String? _busy;
  String? _error;

  Future<void> _run(String key, Future<void> Function() action) async {
    if (_busy != null) return;
    setState(() {
      _busy = key;
      _error = null;
    });
    try {
      await action();
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = null;
          _error = PartnerStoreMessages.messageFor(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.read(partnerStoreProvider.notifier);
    final paused = ref.watch(partnerStoreProvider.select((s) => s.isPaused));
    final text = Theme.of(context).textTheme;
    Widget row(String key, String label, int? minutes) => ListTile(
      key: Key(key),
      title: Text(label),
      enabled: _busy == null,
      minTileHeight: 56,
      trailing: _busy == key
          ? const SizedBox.square(
              dimension: SfSizes.iconSm,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : null,
      onTap: () => _run(key, () => store.pause(minutes)),
    );
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: SfSpacing.lg),
              child: Semantics(
                header: true,
                child: Text('New orders', style: text.titleLarge),
              ),
            ),
            if (paused)
              Padding(
                padding: const EdgeInsets.all(SfSpacing.lg),
                child: SfButton(
                  key: const Key('pause-resume'),
                  label: 'Resume taking orders',
                  fullWidth: true,
                  minHeight: SfSizes.primaryAction,
                  isLoading: _busy == 'pause-resume',
                  onPressed: _busy == null
                      ? () => _run('pause-resume', store.resume)
                      : null,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SfSpacing.lg,
                SfSpacing.sm,
                SfSpacing.lg,
                0,
              ),
              child: Text(
                paused ? 'Change pause' : 'Pause new orders for',
                style: text.titleSmall,
              ),
            ),
            for (final (key, label, minutes) in _options)
              row(key, label, minutes),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(SfSpacing.lg),
                child: SfInlineBanner(message: _error!),
              ),
          ],
        ),
      ),
    );
  }
}
