/// Which brand a logo belongs to. The app is one binary: students see StudyFuel, merchants PartnerFuel.
enum SfBrand {
  studyfuel('StudyFuel'),
  partnerfuel('PartnerFuel');

  const SfBrand(this.label);

  final String label;
}
