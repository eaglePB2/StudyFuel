import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/sf_slot_option.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';
import 'package:studyfuel/core/tokens/sf_spacing.dart';

/// Pickup times on a vertical wheel, one selectable. The centred row is the
/// choice; the wheel never settles on a full time (it moves to the nearest
/// available one) and reports only available times. [selected] indexes
/// [options]; null means none chosen, and the starting position is not a
/// choice until the student settles or taps.
class SfSlotWheel extends StatefulWidget {
  const SfSlotWheel({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<SfSlotOption> options;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  State<SfSlotWheel> createState() => _SfSlotWheelState();
}

class _SfSlotWheelState extends State<SfSlotWheel> {
  static const _maxRows = 5;
  late final FixedExtentScrollController _controller;
  late int _centre;
  int? _reported;
  int? _dragFrom;

  List<SfSlotOption> get _options => widget.options;

  @override
  void initState() {
    super.initState();
    _reported = widget.selected;
    _centre =
        widget.selected ?? math.max(0, _options.indexWhere((o) => o.available));
    _controller = FixedExtentScrollController(initialItem: _centre);
  }

  @override
  void didUpdateWidget(SfSlotWheel old) {
    super.didUpdateWidget(old);
    final s = widget.selected;
    final optionsChanged = !_sameOptions(old.options, _options);
    if (!optionsChanged && s == old.selected) return;
    _reported = s;
    final target = (s ?? math.max(0, _options.indexWhere((o) => o.available)))
        .clamp(0, math.max(0, _options.length - 1))
        .toInt();
    if (optionsChanged) {
      // Jump after the list rebuilds: it may not exist yet (empty before) and
      // the old offset may lie beyond the new length.
      _centre = target;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) _controller.jumpToItem(target);
      });
    } else if (target != _centre && _controller.hasClients) {
      _scrollTo(target);
    }
  }

  static bool _sameOptions(List<SfSlotOption> a, List<SfSlotOption> b) =>
      a.length == b.length &&
      [for (var i = 0; i < a.length; i++) i].every(
        (i) => a[i].label == b[i].label && a[i].available == b[i].available,
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollTo(int i) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToItem(i);
    } else {
      _controller.animateToItem(
        i,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  void _commit(int i) {
    if (i == _reported) return;
    _reported = i;
    widget.onSelected(i);
  }

  void _go(int i) {
    if (i != _centre) _scrollTo(i);
    _commit(i);
  }

  /// Nearest available index to [from] (a tie goes to the later time).
  int? _nearest(int from) {
    for (var d = 0; d < _options.length; d++) {
      for (final i in [from + d, from - d]) {
        if (i >= 0 && i < _options.length && _options[i].available) return i;
      }
    }
    return null;
  }

  /// Next available index in [step] direction from the current choice.
  int? _neighbour(int step) {
    for (
      var i = (widget.selected ?? _centre) + step;
      i >= 0 && i < _options.length;
      i += step
    ) {
      if (_options[i].available) return i;
    }
    return null;
  }

  void _step(int step) {
    final i = _neighbour(step);
    if (i != null) _go(i);
  }

  /// Only a drag or fling that moved the wheel settles; a tap also starts
  /// and ends a scroll, and a programmatic scroll ends one.
  bool _onScroll(ScrollNotification n) {
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _dragFrom = _centre;
    } else if (n is ScrollEndNotification && _dragFrom != null) {
      final moved = _dragFrom != _centre;
      _dragFrom = null;
      final i = moved ? _nearest(_centre) : null;
      if (i != null) _go(i);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_options.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.titleMedium;
    final extent = math.max(
      SfSizes.minTouchTarget,
      MediaQuery.textScalerOf(context).scale((style?.fontSize ?? 16) * 1.5) +
          SfSpacing.sm,
    );
    final chosen = widget.selected == _centre;
    final value = _labelAt(widget.selected, 'none chosen');
    return LayoutBuilder(
      builder: (context, box) {
        final rows = _rows(box.maxHeight, extent);
        return Semantics(
          container: true,
          label: 'Pickup times',
          value: value,
          increasedValue: _labelAt(_neighbour(1), value),
          decreasedValue: _labelAt(_neighbour(-1), value),
          onIncrease: () => _step(1),
          onDecrease: () => _step(-1),
          child: SizedBox(
            height: extent * rows,
            child: Stack(
              children: [
                Center(
                  child: IgnorePointer(
                    child: Container(
                      height: extent,
                      decoration: BoxDecoration(
                        color: chosen ? scheme.tertiary : null,
                        borderRadius: SfRadius.mdAll,
                        border: chosen
                            ? null
                            : Border.all(color: scheme.outline),
                      ),
                    ),
                  ),
                ),
                NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: ListWheelScrollView.useDelegate(
                    controller: _controller,
                    itemExtent: extent,
                    diameterRatio: 100,
                    perspective: 0.0001,
                    squeeze: 1,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (i) => setState(() => _centre = i),
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: _options.length,
                      builder: (context, i) => _Row(
                        option: _options[i],
                        chosen: chosen && i == _centre,
                        onTap: () => _go(i),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _labelAt(int? i, String fallback) =>
      i == null ? fallback : _options[i].label;

  /// Odd row count (one row in the middle, every option reachable from the
  /// first), capped by [maxHeight].
  int _rows(double maxHeight, double extent) {
    var rows = math.min(_maxRows, 2 * _options.length - 1);
    if (maxHeight.isFinite) {
      final fit = (maxHeight / extent).floor();
      if (fit < rows) rows = math.max(1, fit.isOdd ? fit : fit - 1);
    }
    return rows;
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.option, required this.chosen, required this.onTap});

  final SfSlotOption option;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final full = !option.available;
    final fg = chosen
        ? scheme.onTertiary
        : full
        ? scheme.onSurfaceVariant
        : scheme.onSurface;
    return Semantics(
      button: true,
      selected: chosen,
      enabled: !full,
      label: '${option.label}, ${full ? 'full' : 'available'}',
      excludeSemantics: true,
      onTap: full ? null : onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: full ? null : onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                option.label,
                style: text.titleMedium?.copyWith(
                  color: fg,
                  fontWeight: chosen ? FontWeight.w700 : null,
                ),
              ),
              if (full) ...[
                const SizedBox(width: SfSpacing.sm),
                Text('Full', style: text.labelLarge?.copyWith(color: fg)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
