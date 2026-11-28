import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/api/health_repository.dart';
import 'package:studyfuel/core/config/app_config.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/features/auth/session_notifier.dart';
import 'package:studyfuel/features/auth/user_role.dart';
import 'package:studyfuel/features/dev/dev_role_picker_screen.dart';

import '../support/fakes.dart';

Future<ProviderContainer> _pump(WidgetTester t, HealthStatus status) async {
  final container = ProviderContainer(
    overrides: [
      healthRepositoryProvider.overrideWithValue(FakeHealthRepository(status)),
    ],
  );
  addTearDown(container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: SfTheme.light(),
        home: const DevRolePickerScreen(),
      ),
    ),
  );
  await t.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('shows ok state with icon and text', (t) async {
    await _pump(t, HealthStatus.ok);
    expect(find.text('Backend: ok'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });

  testWidgets('shows down state with icon and text', (t) async {
    await _pump(t, HealthStatus.down);
    expect(find.text('Backend: down'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('shows API base URL and refresh', (t) async {
    await _pump(t, HealthStatus.ok);
    expect(find.text(kApiBaseUrl), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });

  testWidgets('both role buttons present, 48dp+, and sign in', (t) async {
    final c = await _pump(t, HealthStatus.ok);
    for (final label in ['Enter as Student', 'Enter as Merchant']) {
      final size = t.getSize(find.widgetWithText(FilledButton, label));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    }
    await t.tap(find.text('Enter as Merchant'));
    expect(c.read(sessionProvider).role, UserRole.merchant);
  });
}
