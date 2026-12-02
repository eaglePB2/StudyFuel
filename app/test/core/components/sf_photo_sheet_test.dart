import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/api_exception.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';

/// Opens the sheet from a button; returns the sources the sheet asked for.
Future<List<ImageSource>> _open(
  WidgetTester t, {
  bool hasPhoto = true,
  Future<String?> Function(ImageSource)? onPick,
  Future<String?> Function()? onRemove,
}) async {
  final picked = <ImageSource>[];
  await pumpApp(
    t,
    Builder(
      builder: (context) => TextButton(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          builder: (_) => SfPhotoSheet(
            hasPhoto: hasPhoto,
            onPick: (s) {
              picked.add(s);
              return onPick?.call(s) ?? Future.value('Photo selected');
            },
            onRemove: onRemove ?? () async => 'Photo removed',
            apiMessage: (e) => 'api: ${e.message}',
          ),
        ),
        child: const Text('open'),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await _settle(t);
  return picked;
}

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
  await t.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('gallery and camera ask for their source', (t) async {
    final picked = await _open(t, hasPhoto: false);
    await t.tap(find.text('Choose from gallery'));
    await _settle(t);
    expect(picked, [ImageSource.gallery]);

    await t.tap(find.text('open'));
    await _settle(t);
    await t.tap(find.text('Take photo'));
    await _settle(t);
    expect(picked.last, ImageSource.camera);
  });

  testWidgets('success closes the sheet and shows the snackbar', (t) async {
    await _open(t);
    await t.tap(find.text('Choose from gallery'));
    await _settle(t);
    expect(find.byType(SfPhotoSheet), findsNothing);
    expect(find.text('Photo selected'), findsOneWidget);
  });

  testWidgets('null (user backed out) leaves the sheet open', (t) async {
    await _open(t, onPick: (_) async => null);
    await t.tap(find.text('Choose from gallery'));
    await _settle(t);
    expect(find.byType(SfPhotoSheet), findsOneWidget);
  });

  testWidgets('Remove photo only when hasPhoto', (t) async {
    await _open(t, hasPhoto: false);
    expect(find.text('Remove photo'), findsNothing);
  });

  testWidgets('Remove photo runs onRemove and closes', (t) async {
    await _open(t);
    await t.tap(find.text('Remove photo'));
    await _settle(t);
    expect(find.text('Photo removed'), findsOneWidget);
    expect(find.byType(SfPhotoSheet), findsNothing);
  });

  testWidgets('busy: progress bar, rows disabled until it finishes', (t) async {
    final gate = Completer<String?>();
    await _open(t, onPick: (_) => gate.future);
    await t.tap(find.text('Choose from gallery'));
    await t.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(
      t.widget<ListTile>(find.widgetWithText(ListTile, 'Take photo')).enabled,
      isFalse,
    );
    gate.complete('done');
    await _settle(t);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('an ApiException shows apiMessage in a banner; sheet stays', (
    t,
  ) async {
    await _open(
      t,
      onPick: (_) async => throw const ApiValidationException('too small'),
    );
    await t.tap(find.text('Choose from gallery'));
    await _settle(t);
    expect(find.text('api: too small'), findsOneWidget);
    expect(find.byType(SfInlineBanner), findsOneWidget);
    expect(find.byType(SfPhotoSheet), findsOneWidget);
  });

  testWidgets('any other failure says the picker could not open', (t) async {
    await _open(t, onPick: (_) async => throw StateError('denied'));
    await t.tap(find.text('Take photo'));
    await _settle(t);
    expect(find.text('Could not open the photo picker.'), findsOneWidget);
  });

  testWidgets('rows are 56 dp tall and labelled for screen readers', (t) async {
    final h = t.ensureSemantics();
    await _open(t);
    for (final label in ['Choose from gallery', 'Take photo', 'Remove photo']) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
      expect(
        t.getSize(find.widgetWithText(ListTile, label)).height,
        greaterThanOrEqualTo(56),
      );
    }
    h.dispose();
  });

  testWidgets('dark theme and 2.0x text render without overflow', (t) async {
    await pumpApp(
      t,
      SfPhotoSheet(
        hasPhoto: true,
        onPick: (_) async => null,
        onRemove: () async => null,
        apiMessage: (e) => e.message,
      ),
      themeMode: ThemeMode.dark,
      textScale: 2.0,
    );
    expect(t.takeException(), isNull);
  });
}
