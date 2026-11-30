import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_sizes.dart';

/// Search field with a leading icon and a clear button when it has text.
/// Set [onTap] with [readOnly] to use it as a tappable entry point.
class SfSearchBar extends StatefulWidget {
  const SfSearchBar({
    this.controller,
    this.hintText = 'Search food or stalls',
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.readOnly = false,
    this.autofocus = false,
    this.inputFormatters,
    super.key,
  });

  /// Applied to each edit. The platform SearchBar has no inputFormatters
  /// parameter, so they are run here on the controller after every change.
  final List<TextInputFormatter>? inputFormatters;

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool autofocus;

  @override
  State<SfSearchBar> createState() => _SfSearchBarState();
}

class _SfSearchBarState extends State<SfSearchBar> {
  late TextEditingController _ctrl;
  bool _owned = false;

  /// The controller value as of the last change event, kept current on EVERY
  /// change (typing, Clear, programmatic) so formatters always see the true
  /// previous value.
  late TextEditingValue _last;
  bool _formatting = false;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    final given = widget.controller;
    _owned = given == null;
    _ctrl = given ?? TextEditingController();
    _last = _ctrl.value;
    _ctrl.addListener(_onControllerChange);
  }

  void _detach() {
    _ctrl.removeListener(_onControllerChange);
    if (_owned) _ctrl.dispose();
  }

  void _onControllerChange() {
    if (_formatting) return;
    final value = _ctrl.value;
    final formatters = widget.inputFormatters;
    final textChanged = value.text != _last.text;
    // Never rewrite while an IME composition is active.
    final composing = value.composing.isValid && !value.composing.isCollapsed;
    if (formatters == null ||
        formatters.isEmpty ||
        !textChanged ||
        composing) {
      _last = value;
      return;
    }
    var formatted = value;
    for (final f in formatters) {
      formatted = f.formatEditUpdate(_last, formatted);
    }
    _last = formatted;
    if (formatted != value) {
      _formatting = true;
      try {
        _ctrl.value = formatted;
      } finally {
        _formatting = false;
      }
    }
  }

  // Runs after the controller listener, so the text is already formatted.
  void _changed(String _) => widget.onChanged?.call(_ctrl.text);

  @override
  void didUpdateWidget(SfSearchBar old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      _detach();
      _attach();
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) => SearchBar(
        controller: _ctrl,
        hintText: widget.hintText,
        autoFocus: widget.autofocus,
        readOnly: widget.readOnly,
        onTap: widget.onTap,
        onChanged: _changed,
        onSubmitted: widget.onSubmitted,
        elevation: const WidgetStatePropertyAll(0),
        constraints: const BoxConstraints(
          minHeight: SfSizes.minTouchTarget + 8,
        ),
        leading: const Icon(Icons.search),
        trailing: [
          if (_ctrl.text.isNotEmpty && !widget.readOnly)
            IconButton(
              tooltip: 'Clear search',
              icon: const Icon(Icons.close),
              onPressed: () {
                _ctrl.clear();
                widget.onChanged?.call('');
              },
            ),
        ],
      ),
    );
  }
}
