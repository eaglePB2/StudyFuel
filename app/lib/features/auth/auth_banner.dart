import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

/// A message shown above a screen's primary button.
typedef AuthBanner = ({SfBannerVariant variant, String message});

AuthBanner errorBanner(String message) =>
    (variant: SfBannerVariant.error, message: message);

AuthBanner successBanner(String message) =>
    (variant: SfBannerVariant.success, message: message);

AuthBanner infoBanner(String message) =>
    (variant: SfBannerVariant.info, message: message);

/// The widget for [banner], or null.
Widget? bannerWidget(AuthBanner? banner) => banner == null
    ? null
    : SfInlineBanner(message: banner.message, variant: banner.variant);
