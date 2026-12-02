import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel_widgetbook/support/stage.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookComponent sfInlineBannerComponent() {
  return WidgetbookComponent(
    name: 'Sf Inline Banner',
    useCases: [
      WidgetbookUseCase(
        name: 'Error',
        builder: (context) => const Stage(
          child: SfInlineBanner(
            message: 'Wrong email or password. Please try again.',
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Success',
        builder: (context) => const Stage(
          child: SfInlineBanner(
            message: 'Password updated. Log in.',
            variant: SfBannerVariant.success,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Info',
        builder: (context) => const Stage(
          child: SfInlineBanner(
            message: 'If an account exists, we sent a code to your email.',
            variant: SfBannerVariant.info,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Warning',
        builder: (context) => const Stage(
          child: SfInlineBanner(
            message: '4 foods low on stock',
            variant: SfBannerVariant.warning,
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Long Text',
        builder: (context) => const Stage(
          child: SfInlineBanner(
            message:
                'Too many attempts. Please wait 42 seconds and try again. '
                'If this keeps happening, check your connection.',
          ),
        ),
      ),
    ],
  );
}
