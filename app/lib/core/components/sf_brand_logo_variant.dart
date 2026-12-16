/// Shape of an `SfBrandLogo`: the square mark, or the one-line wordmark.
enum SfBrandLogoVariant {
  mark('mark'),
  wordmarkLine('wordmark-line');

  const SfBrandLogoVariant(this.fileSuffix);

  final String fileSuffix;
}
