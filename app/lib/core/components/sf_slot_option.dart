/// One pickup time in an `SfSlotGrid`; [available] false means full.
class SfSlotOption {
  const SfSlotOption({required this.label, this.available = true});

  /// 24h clock text, e.g. `12:30`.
  final String label;
  final bool available;
}
