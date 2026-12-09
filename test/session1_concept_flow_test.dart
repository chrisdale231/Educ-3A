import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session1/concept_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('previous and next visit all ten Session 1 concepts',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(
      MaterialApp(home: ConceptScreen(state: state)),
    );

    const titles = <String>[
      'Fluid Properties',
      'Mass (m)',
      'Volume (V)',
      'Density (ρ)',
      'Buoyant Force (Fᵦ)',
      'Floating',
      'Sinking',
      'Suspension',
      'Fluid Displacement',
      'Apparent Weight',
    ];

    for (var index = 0; index < titles.length; index++) {
      expect(find.text('${index + 1} / 10'), findsOneWidget);
      expect(find.text(titles[index]), findsOneWidget);
      if (index < titles.length - 1) {
        final next = find.byKey(const ValueKey('session-1-next-button'));
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
    }

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('9 / 10'), findsOneWidget);
    expect(find.text('Fluid Displacement'), findsOneWidget);
  });

  testWidgets('language switching keeps the current Session 1 concept',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(
      MaterialApp(home: ConceptScreen(state: state)),
    );

    final next = find.byKey(const ValueKey('session-1-next-button'));
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('2 / 10'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lesson-language-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lesson-language-menu')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('lesson-language-en')),
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .getBottomLeft(find.byKey(const ValueKey('lesson-language-menu')))
          .dy,
      lessThan(tester.getTopLeft(find.text('Mass (m)')).dy),
    );
    await tester.tap(find.byKey(const ValueKey('lesson-language-ceb')));
    await tester.pumpAndSettle();

    expect(find.text('2 / 10'), findsOneWidget);
    expect(find.text('Masa (m)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lesson-language-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lesson-language-tl')));
    await tester.pumpAndSettle();

    expect(find.text('2 / 10'), findsOneWidget);
    expect(find.text('Masa (m)'), findsOneWidget);
  });

  testWidgets('language selector supports light and dark lesson themes',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    var dark = false;

    Future<void> pumpLesson() => tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            home: ConceptScreen(
              key: const ValueKey('session-one-concepts'),
              state: state,
            ),
          ),
        );

    await pumpLesson();
    final next = find.byKey(const ValueKey('session-1-next-button'));
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('2 / 10'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lesson-language-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lesson-language-menu')), findsOneWidget);

    dark = true;
    await pumpLesson();
    await tester.pumpAndSettle();

    expect(find.text('2 / 10'), findsOneWidget);
    expect(find.text('Mass (m)'), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-language-menu')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
