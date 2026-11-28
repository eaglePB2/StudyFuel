import 'package:flutter/widgets.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/features/auth/auth_messages.dart';

/// Controller, focus and error of one form field. Validates when the field
/// loses focus; once an error shows, it re-checks on every edit so the message
/// clears as soon as the value is fixed.
class AuthField {
  AuthField({
    required this.validator,
    required this._onUpdate,
    String initial = '',
  }) : controller = TextEditingController(text: initial) {
    focusNode.addListener(_onFocus);
  }

  final String? Function(String) validator;
  final VoidCallback _onUpdate;
  final TextEditingController controller;
  final FocusNode focusNode = FocusNode();

  String? error;
  bool _fromServer = false;

  String get text => controller.text;

  void _onFocus() {
    // A server message stays until the user edits the value.
    if (!focusNode.hasFocus && !_fromServer) validate();
  }

  /// Runs the rule, shows the result, and returns whether the value is valid.
  bool validate() {
    _fromServer = false;
    error = validator(text);
    _onUpdate();
    return error == null;
  }

  void onChanged(String _) {
    _fromServer = false;
    if (error == null) return;
    error = validator(text);
    _onUpdate();
  }

  /// Shows a server-side message under the field.
  void setServerError(String message) {
    _fromServer = true;
    error = message;
    _onUpdate();
  }

  void dispose() {
    focusNode
      ..removeListener(_onFocus)
      ..dispose();
    controller.dispose();
  }
}

/// Validates [fields] in order. Focuses the first invalid one and returns
/// false if any is invalid.
bool validateAll(List<AuthField> fields) {
  AuthField? firstInvalid;
  for (final f in fields) {
    if (!f.validate()) firstInvalid ??= f;
  }
  firstInvalid?.focusNode.requestFocus();
  return firstInvalid == null;
}

/// Puts a failed request on screen. Server field errors (422 with `errors`)
/// go under the field named by their key in [byKey]; the first message that
/// has no matching field, and every error without field errors, is returned
/// for the banner. Focuses the first field that got an error (in the order of
/// [order]).
String? applyApiError(
  ApiException e, {
  required Map<String, AuthField> byKey,
  required List<AuthField> order,
}) {
  String? banner;
  if (e is ApiValidationException && e.fieldErrors.isNotEmpty) {
    for (final entry in e.fieldErrors.entries) {
      final field = byKey[entry.key];
      final message = entry.value.isEmpty ? e.message : entry.value.first;
      if (field == null) {
        banner ??= message;
      } else {
        field.setServerError(message);
      }
    }
    for (final f in order) {
      if (f.error != null) {
        f.focusNode.requestFocus();
        break;
      }
    }
    return banner;
  }
  return messageFor(e);
}
