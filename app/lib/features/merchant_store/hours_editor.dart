import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';
import 'package:studyfuel/features/merchant_store/data/partner_store.dart';
import 'package:studyfuel/features/merchant_store/hours_day_card.dart';
import 'package:studyfuel/features/merchant_store/hours_draft.dart';
import 'package:studyfuel/features/merchant_store/partner_store_messages.dart';
import 'package:studyfuel/features/merchant_store/providers/partner_store_providers.dart';

const _noErrors = (hours: null, breakRange: null);

/// The seven rows, the checks and the save. Client rules are the server's
/// (see [validateDay]); server `hours.N.field` errors are mapped back to the
/// weekday row N was sent for.
class HoursEditor extends ConsumerStatefulWidget {
  const HoursEditor({required this.store, super.key});

  final PartnerStore store;

  @override
  ConsumerState<HoursEditor> createState() => _HoursEditorState();
}

class _HoursEditorState extends ConsumerState<HoursEditor> {
  late List<DayDraft> _days = draftsFrom(widget.store.hours);
  late final String _baseline = _sig;
  final _rowKeys = List.generate(7, (_) => GlobalKey());
  Map<int, DayErrors> _errors = const {};
  String? _banner;
  bool _saving = false;

  String get _sig => _days.map((d) => d.sig).join('/');

  bool get _dirty => _sig != _baseline;

  void _set(int i, DayDraft d) => setState(() {
    _days = [..._days]..[i] = d;
    _errors = {..._errors}..remove(i);
    _banner = null;
  });

  void _copyMonday() {
    final monday = _days[0];
    setState(() {
      _days = [monday, for (var i = 1; i < 7; i++) i < 5 ? monday : _days[i]];
      _errors = {..._errors}..removeWhere((i, _) => i < 5);
    });
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(content: Text('Copied Monday to Tuesday–Friday')),
      );
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
    required Key actionKey,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              key: actionKey,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _save() async {
    if (_saving) return;
    final errors = {
      for (var i = 0; i < 7; i++)
        if (_days[i].errors != _noErrors) i: _days[i].errors,
    };
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _banner = null;
      });
      final first = errors.keys.reduce((a, b) => a < b ? a : b);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _rowKeys[first].currentContext;
        if (ctx != null) Scrollable.ensureVisible(ctx);
      });
      return;
    }
    final sent = [
      for (var i = 0; i < 7; i++)
        if (_days[i].open) i,
    ];
    if (sent.isEmpty) {
      final ok = await _confirm(
        title: 'Close every day?',
        message: 'Students will see your stall as closed all week.',
        action: 'Save anyway',
        actionKey: const Key('hours-empty-confirm'),
      );
      if (!ok || !mounted) return;
    }
    setState(() {
      _saving = true;
      _banner = null;
      _errors = const {};
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(partnerStoreProvider.notifier).saveHours([
        for (final i in sent) _days[i].toJson(i + 1),
      ]);
      messenger.showSnackBar(const SnackBar(content: Text('Hours saved')));
      if (mounted) context.pop();
    } on ApiException catch (e) {
      if (mounted) _showServerErrors(e, sent);
    }
  }

  /// `hours.N.field` goes to the row of the Nth sent day; the rest is a
  /// banner.
  void _showServerErrors(ApiException e, List<int> sent) {
    final fields = e is ApiValidationException
        ? e.fieldErrors
        : const <String, List<String>>{};
    String? banner = fields.isEmpty ? PartnerStoreMessages.messageFor(e) : null;
    final errors = <int, DayErrors>{};
    for (final entry in fields.entries) {
      final message = entry.value.firstOrNull ?? e.message;
      final m = RegExp(r'^hours\.(\d+)\.(\w+)$').firstMatch(entry.key);
      final n = m == null ? null : int.parse(m.group(1)!);
      if (n == null || n >= sent.length) {
        banner ??= message;
        continue;
      }
      final day = sent[n];
      final old = errors[day] ?? _noErrors;
      errors[day] = m!.group(2)!.startsWith('break')
          ? (hours: old.hours, breakRange: old.breakRange ?? message)
          : (hours: old.hours ?? message, breakRange: old.breakRange);
    }
    setState(() {
      _saving = false;
      _errors = errors;
      _banner = banner;
    });
  }

  Future<void> _onPop() async {
    final discard = await _confirm(
      title: 'Discard changes?',
      message: 'Your changes have not been saved.',
      action: 'Discard',
      actionKey: const Key('hours-discard-confirm'),
    );
    if (discard && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onPop();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Opening hours')),
        bottomNavigationBar: SfBottomActionBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (banner != null) ...[
                SfInlineBanner(message: banner),
                const SizedBox(height: SfSpacing.md),
              ],
              SfButton(
                key: const Key('hours-save'),
                label: 'Save hours',
                fullWidth: true,
                minHeight: SfSizes.primaryAction,
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SfSizes.maxContentWidth,
              ),
              // Not a lazy list: every row must exist to scroll to an error.
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SfSpacing.lg),
                child: Column(
                  children: [
                    for (var i = 0; i < 7; i++)
                      KeyedSubtree(
                        key: _rowKeys[i],
                        child: HoursDayCard(
                          weekday: i + 1,
                          draft: _days[i],
                          errors: _errors[i] ?? _noErrors,
                          onChanged: (d) => _set(i, d),
                          onCopy: i == 0 ? _copyMonday : null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
