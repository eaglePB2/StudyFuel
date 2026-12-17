import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/theme/sf_theme.dart';
import 'package:studyfuel/features/cart/cart_count_provider.dart';
import 'package:studyfuel/features/student_shell/student_shell.dart';

void main() {
  testWidgets('switching tab clears a leftover snackbar', (t) async {
    final router = GoRouter(
      initialLocation: '/a',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (c, s, shell) => StudentShell(navigationShell: shell),
          branches: [
            for (final p in ['a', 'b', 'c', 'd'])
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/$p',
                    builder: (c, s) => Scaffold(body: Text('page $p')),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [cartCountProvider.overrideWithValue(0)],
        child: MaterialApp.router(theme: SfTheme.light(), routerConfig: router),
      ),
    );
    await t.pumpAndSettle();
    ScaffoldMessenger.of(t.element(find.byType(StudentShell)))
        .showSnackBar(const SnackBar(content: Text('Added to cart')));
    await t.pump(const Duration(milliseconds: 750));
    expect(find.text('Added to cart'), findsOneWidget);
    await t.tap(find.text('Cart'));
    await t.pumpAndSettle();
    expect(find.text('Added to cart'), findsNothing);
  });
}
