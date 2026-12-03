/// How a number compares with the previous window.
enum SalesDeltaKind { up, down, flat, fresh }

class SalesDelta {
  const SalesDelta(this.kind, [this.percent = 0]);

  final SalesDeltaKind kind;

  /// Whole-number magnitude, 0 for flat and fresh.
  final int percent;

  /// Integer math only. Previous 0 and current above 0 is "new"; equal (or a
  /// change that rounds to 0%) is flat. Rounds half away from zero.
  factory SalesDelta.of(int current, int previous) {
    if (current == previous) return const SalesDelta(SalesDeltaKind.flat);
    if (previous == 0) return const SalesDelta(SalesDeltaKind.fresh);
    final diff = (current - previous).abs();
    final percent = (diff * 200 + previous) ~/ (2 * previous);
    if (percent == 0) return const SalesDelta(SalesDeltaKind.flat);
    return SalesDelta(
      current > previous ? SalesDeltaKind.up : SalesDeltaKind.down,
      percent,
    );
  }

  /// `+12% vs yesterday`, `-8% vs previous 7 days`, `New`, `No change`.
  String text(String previousLabel) => switch (kind) {
    SalesDeltaKind.up => '+$percent% vs $previousLabel',
    SalesDeltaKind.down => '-$percent% vs $previousLabel',
    SalesDeltaKind.fresh => 'New',
    SalesDeltaKind.flat => 'No change',
  };
}

/// The delta of a stat that is null when there were no orders (the average).
/// No delta when the current value is missing: "—" says it all.
SalesDelta? nullableDelta(int? current, int? previous) {
  if (current == null) return null;
  return SalesDelta.of(current, previous ?? 0);
}

/// `+0.3 vs previous 7 days` from two 1-decimal averages, in tenths so no
/// float compare. Null when either side has no ratings.
({SalesDeltaKind kind, String text})? ratingDelta(
  double? current,
  double? previous,
  String label,
) {
  if (current == null || previous == null) return null;
  final diff = (current * 10).round() - (previous * 10).round();
  if (diff == 0) return (kind: SalesDeltaKind.flat, text: 'No change');
  final a = diff.abs();
  return (
    kind: diff > 0 ? SalesDeltaKind.up : SalesDeltaKind.down,
    text: '${diff > 0 ? '+' : '-'}${a ~/ 10}.${a % 10} vs $label',
  );
}
