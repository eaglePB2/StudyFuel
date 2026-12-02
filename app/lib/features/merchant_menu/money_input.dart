/// Price text <-> integer sen, with integer maths only (no `double`).
///
/// Accepted: digits with an optional `.` and 1 or 2 decimals, e.g. `8`,
/// `8.5`, `8.50`, `0.1`, `1000`, and `.5` (read as 0.50). Surrounding spaces
/// are ignored. Rejected (null): empty, letters, commas, signs, a trailing
/// dot (`8.`), more than 2 decimals (`1.234`). The 10..100000 sen range is a
/// separate check ([priceInRange]).
int? parseRmToSen(String text) {
  final m = RegExp(r'^(\d*)(?:\.(\d{1,2}))?$').firstMatch(text.trim());
  if (m == null) return null;
  final whole = m.group(1)!;
  final frac = m.group(2);
  if (whole.isEmpty && frac == null) return null;
  // Guards the int parse of absurd input; far above the allowed range.
  if (whole.length > 7) return null;
  return (whole.isEmpty ? 0 : int.parse(whole)) * 100 +
      (frac == null ? 0 : int.parse(frac.padRight(2, '0')));
}

/// Sen as price-field text: `850` -> `8.50`.
String formatSenInput(int sen) =>
    '${sen ~/ 100}.${(sen % 100).toString().padLeft(2, '0')}';

const minPriceSen = 10;
const maxPriceSen = 100000;

bool priceInRange(int sen) => sen >= minPriceSen && sen <= maxPriceSen;
