import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session2/concept_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Session 2 BEGIN changes language without resetting its page',
      (tester) async {
    final state = AppState();
    tester.view.physicalSize = const Size(500, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: ConceptScreen(state: state)));
    await tester.pumpAndSettle();

    expect(find.text('1 / 9'), findsOneWidget);
    expect(find.text('Volume (V)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('session2-begin-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bisaya').last);
    await tester.pumpAndSettle();

    expect(find.text('1 / 9'), findsOneWidget);
    expect(find.textContaining('Unsa ka dako'), findsOneWidget);

    final next = find.text('Sunod');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(find.text('2 / 9'), findsOneWidget);
    expect(find.text('Fluid Displacement'), findsWidgets);
    expect(find.text('Napalhing fluid: 18 mL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all nine BEGIN pages fit in dark mode', (tester) async {
    final state = AppState()..lightMode = false;
    tester.view.physicalSize = const Size(500, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: ConceptScreen(state: state)));
    await tester.pumpAndSettle();

    for (var page = 1; page <= 9; page++) {
      expect(find.text('$page / 9'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'overflow on page $page');
      if (page == 9) break;
      final next = find.text('Next');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
  });
}
