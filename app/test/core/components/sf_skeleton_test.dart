import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studyfuel/core/components/components.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/render_matrix.dart';

void main() {
  renderMatrix(
    'SfSkeleton',
    () => const Column(
      children: [
        SfSkeleton.box(height: 80, width: 200),
        SfSkeleton.line(),
        SfSkeleton.circle(size: 40),
      ],
    ),
  );

  testWidgets('constructors produce requested sizes', (tester) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          SfSkeleton.box(height: 80, width: 200),
          SfSkeleton.line(width: 120),
          SfSkeleton.circle(size: 40),
        ],
      ),
    );
    final sizes = find
        .byType(SfSkeleton)
        .evaluate()
        .map((e) => tester.getSize(find.byWidget(e.widget)))
        .toList();
    expect(sizes, [
      const Size(200, 80),
      const Size(120, 14),
      const Size(40, 40),
    ]);
  });

  testWidgets('pulses opacity when animations are enabled', (tester) async {
    await pumpApp(tester, const SfSkeleton.line(width: 100));
    final f = find.byType(FadeTransition).last;
    final a = tester.widget<FadeTransition>(f).opacity.value;
    await tester.pump(const Duration(milliseconds: 450));
    final b = tester.widget<FadeTransition>(f).opacity.value;
    expect(a, isNot(b));
  });

  testWidgets('static when disableAnimations is set', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Theme(
            data: ThemeData(),
            child: const SfSkeleton.line(width: 100),
          ),
        ),
      ),
    );
    final f = find.byType(FadeTransition).last;
    final a = tester.widget<FadeTransition>(f).opacity.value;
    await tester.pump(const Duration(milliseconds: 450));
    expect(tester.widget<FadeTransition>(f).opacity.value, a);
    expect(a, 1);
  });

  testWidgets('is hidden from semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, const SfSkeleton.box(height: 20, width: 20));
    expect(find.byType(ExcludeSemantics), findsWidgets);
    handle.dispose();
  });
}
