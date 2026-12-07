import 'package:studyfuel/core/api/api_exception.dart';

/// Copy for stall-side menu failures. Mirrors PartnerOrdersMessages.
abstract final class PartnerMenuMessages {
  static const foodGone = 'That food no longer exists.';
  static const photoNotUploaded = 'Saved, but the photo could not be uploaded';

  static const hiddenSwitchHelp =
      "Students won't see this until an admin restores it";

  static String hiddenNotice(String reason) => reason.isEmpty
      ? 'Hidden by an admin.'
      : 'Hidden by an admin: $reason';

  static String messageFor(ApiException e) {
    return switch (e.code) {
      'not_found' => foodGone,
      _ => switch (e) {
        ApiNetworkException(isTimeout: true) =>
          'The server took too long to respond. Check your connection and '
              'try again.',
        ApiNetworkException() =>
          'Could not reach the server. Check your connection and try again.',
        ApiThrottledException() =>
          'Too many attempts. Please wait a moment and try again.',
        ApiServerException() =>
          'Something went wrong on our side. Please try again shortly.',
        ApiUnauthorizedException() =>
          'Your session has ended. Please sign in again.',
        ApiForbiddenException() => 'Only stall accounts can manage the menu.',
        ApiValidationException() =>
          'Some details are not valid. Check them and try again.',
        _ => 'Something went wrong. Please try again.',
      },
    };
  }
}
