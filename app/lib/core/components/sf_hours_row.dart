/// One line of an `SfHoursTable`.
class SfHoursRow {
  const SfHoursRow({required this.day, required this.hours, this.breakHours});

  /// Short day name, e.g. `Mon`.
  final String day;

  /// e.g. `08:00–17:00`.
  final String hours;

  /// e.g. `Break 13:00–14:00`; null = no break.
  final String? breakHours;
}
