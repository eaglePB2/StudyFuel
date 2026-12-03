/// The three ranges of docs/api/partner-dashboard-v1.md.
enum SalesRange {
  today('today', 'Today', 'yesterday', 'No sales yet today'),
  week('7d', '7 days', 'previous 7 days', 'No sales in the last 7 days'),
  month('30d', '30 days', 'previous 30 days', 'No sales in the last 30 days');

  const SalesRange(this.api, this.label, this.previousLabel, this.emptyTitle);

  /// The `range` query value.
  final String api;

  /// Segment label.
  final String label;

  /// What the previous window is called: "+12% vs yesterday".
  final String previousLabel;

  /// Empty-state title when the range has no sales.
  final String emptyTitle;

  bool get isHourly => this == today;
}
