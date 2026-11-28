import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/tokens/sf_radius.dart';

/// Loading placeholder with a gentle opacity pulse (no shimmer). Static when
/// the platform asks to disable animations.
class SfSkeleton extends StatefulWidget {
  const SfSkeleton.box({
    required this.height,
    this.width,
    this.radius = SfRadius.md,
    super.key,
  }) : _circle = false;

  const SfSkeleton.line({this.width, this.height = 14, super.key})
    : radius = SfRadius.sm,
      _circle = false;

  const SfSkeleton.circle({required double size, super.key})
    : width = size,
      height = size,
      radius = SfRadius.full,
      _circle = true;

  /// Null = fill available width.
  final double? width;
  final double height;
  final double radius;
  final bool _circle;

  @override
  State<SfSkeleton> createState() => _SfSkeletonState();
}

class _SfSkeletonState extends State<SfSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c
        ..stop()
        ..value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true, min: 0.45, max: 1);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _c,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              shape: widget._circle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: widget._circle
                  ? null
                  : BorderRadius.circular(widget.radius),
            ),
          ),
        ),
      ),
    );
  }
}
