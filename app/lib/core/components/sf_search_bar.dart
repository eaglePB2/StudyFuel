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
    super.key,
  });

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
  TextEditingController? _own;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void didUpdateWidget(SfSearchBar old) {
    super.didUpdateWidget(old);
    // A caller-supplied controller now takes over: drop the one we owned.
    if (old.controller == null && widget.controller != null) {
      _own?.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => SearchBar(
        controller: _controller,
        hintText: widget.hintText,
        autoFocus: widget.autofocus,
        readOnly: widget.readOnly,
        onTap: widget.onTap,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        elevation: const WidgetStatePropertyAll(0),
        constraints: const BoxConstraints(
          minHeight: SfSizes.minTouchTarget + 8,
        ),
        leading: const Icon(Icons.search),
        trailing: [
          if (_controller.text.isNotEmpty && !widget.readOnly)
            IconButton(
              tooltip: 'Clear search',
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                widget.onChanged?.call('');
              },
            ),
        ],
      ),
    );
  }
}
