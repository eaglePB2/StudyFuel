import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';
import 'package:studyfuel/features/auth/data/user.dart';
import 'package:studyfuel/features/profile/avatar_sheet.dart';

import '../../support/profile_fixtures.dart';
import '../../support/profile_harness.dart';

/// Opens the profile and its photo sheet. [picked] records the sources the
/// fake picker was asked for; [file] is what it returns (null = cancelled).
Future<List<ImageSource>> _open(
  WidgetTester t,
  FakeProfileRepo repo, {
  User? user,
  XFile? file,
}) async {
  final picked = <ImageSource>[];
  await pumpProfile(
    t,
    repo,
    user: user,
    picker: (source) async {
      picked.add(source);
      return file;
    },
  );
  await tapAndWait(t, find.byType(SfAvatar));
  return picked;
}

final _photo = XFile('photo.jpg');

void main() {
  testWidgets('sheet dismissed mid-upload still updates the session avatar', (t) async {
    final gate = Completer<User>();
    final repo = FakeProfileRepo()..onUpload = (_, _) => gate.future;
    await _open(t, repo, file: _photo);
    await t.tap(find.text('Choose from gallery'));
    await t.pump();
    Navigator.of(t.element(find.byType(AvatarSheet))).pop();
    await pumpTransition(t);
    expect(find.byType(AvatarSheet), findsNothing);
    gate.complete(profileUser(avatar: avatarUrl));
    await pumpTransition(t);
    expect(sessionUser(t)!.avatarUrl, avatarUrl);
    expect(t.takeException(), isNull);
  });

  testWidgets('gallery pick uploads and updates the session avatar', (t) async {
    final repo = FakeProfileRepo();
    final picked = await _open(t, repo, file: _photo);
    await tapAndWait(t, find.text('Choose from gallery'));
    expect(picked, [ImageSource.gallery]);
    expect(repo.calls, contains('upload photo.jpg'));
    expect(sessionUser(t)!.avatarUrl, avatarUrl);
    expect(find.text('Choose from gallery'), findsNothing); // sheet closed
    expect(find.text('Photo updated'), findsOneWidget);
  });

  testWidgets('Take photo asks the camera', (t) async {
    final repo = FakeProfileRepo();
    final picked = await _open(t, repo, file: _photo);
    await tapAndWait(t, find.text('Take photo'));
    expect(picked, [ImageSource.camera]);
    expect(repo.calls, contains('upload photo.jpg'));
  });

  testWidgets('cancelling the picker does nothing', (t) async {
    final repo = FakeProfileRepo();
    await _open(t, repo);
    await tapAndWait(t, find.text('Choose from gallery'));
    expect(repo.calls.where((c) => c.startsWith('upload')), isEmpty);
    expect(find.text('Choose from gallery'), findsOneWidget); // still open
    expect(find.byType(SfInlineBanner), findsNothing);
    expect(sessionUser(t)!.avatarUrl, isNull);
  });

  testWidgets('Remove photo is hidden without a photo', (t) async {
    await _open(t, FakeProfileRepo());
    expect(find.text('Remove photo'), findsNothing);
  });

  testWidgets('Remove photo calls DELETE and clears the avatar', (t) async {
    final repo = FakeProfileRepo();
    await _open(t, repo, user: profileUser(avatar: avatarUrl));
    await tapAndWait(t, find.text('Remove photo'));
    expect(repo.calls, contains('remove'));
    expect(sessionUser(t)!.avatarUrl, isNull);
    expect(find.text('Photo removed'), findsOneWidget);
  });

  testWidgets('a rejected upload shows the server message; sheet stays', (t) async {
    final repo = FakeProfileRepo()
      ..onUpload = (_, _) async => throw const ApiValidationException(
        'Invalid',
        fieldErrors: {
          'avatar': ['The photo must be at least 128 pixels wide.'],
        },
      );
    await _open(t, repo, file: _photo);
    await tapAndWait(t, find.text('Choose from gallery'));
    expect(find.text('The photo must be at least 128 pixels wide.'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
    expect(sessionUser(t)!.avatarUrl, isNull);
  });

  testWidgets('a picker failure shows a banner', (t) async {
    await pumpProfile(
      t,
      FakeProfileRepo(),
      picker: (_) async => throw StateError('no permission'),
    );
    await tapAndWait(t, find.byType(SfAvatar));
    await tapAndWait(t, find.text('Take photo'));
    expect(find.text('Could not open the photo picker.'), findsOneWidget);
  });

  testWidgets('the three actions are labelled for screen readers', (t) async {
    final handle = t.ensureSemantics();
    await _open(t, FakeProfileRepo(), user: profileUser(avatar: avatarUrl));
    for (final label in ['Choose from gallery', 'Take photo', 'Remove photo']) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    handle.dispose();
  });
}
