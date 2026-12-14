import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session1/sessions.dart';
import 'package:physics_of_fluids/screens/sessions/session4/home_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session4/session_complete_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/services/audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _SilentAudio extends AudioService {
  _SilentAudio(super.state);
  @override
  Future<void> effect(String name) async {}
  @override
  Future<void> dispose() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('recorded Session 4 progress stays incomplete from zero through four',
      () async {
    final state = AppState();
    for (var count = 0; count < AppState.stages.length; count++) {
      expect(state.completedStagesInSession(4), count);
      expect(state.sessionProgress(4), count / 5);
      await state.recordStageCompletion(4, AppState.stages[count]);
    }
    expect(state.completedStagesInSession(4), 5);
    expect(state.sessionProgress(4), 1);
  });

  testWidgets('Session 4 home fits a narrow viewport', (tester) async {
    tester.view.physicalSize = const Size(492, 1010);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    await tester.pumpWidget(MaterialApp(
      home: Session4HomeScreen(state: state, audio: _SilentAudio(state)),
    ));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home opens completion only after all five recorded stages',
      (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState()..sync.sessionAccessKnown = true;
    for (final stage in AppState.stages.take(4)) {
      await state.recordStageCompletion(4, stage);
    }
    await tester.pumpWidget(MaterialApp(
        home: Session4HomeScreen(state: state, audio: _SilentAudio(state))));
    await tester.pumpAndSettle();
    expect(find.byType(Session4CompleteScreen), findsNothing);
    expect(find.text('Session 4: 4/5'), findsNothing);
    await state.recordStageCompletion(4, 'own');
    await tester.pumpAndSettle();
    // A stage may complete while another route is open. Returning to the menu
    // is what triggers the one-time completion navigation.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MaterialApp(
        home: Session4HomeScreen(state: state, audio: _SilentAudio(state))));
    await tester.pumpAndSettle();
    expect(find.byType(Session4CompleteScreen), findsOneWidget);
    expect(find.text('Progress: 5/5'), findsOneWidget);
    expect(find.byKey(const ValueKey('s4-star-own')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('s4-complete-back')));
    await tester.pumpAndSettle();
    expect(find.byType(Session4HomeScreen), findsOneWidget);
    expect(find.byType(Session4CompleteScreen), findsNothing);
    await tester.pump();
    expect(find.byType(Session4CompleteScreen), findsNothing);
    await tester.tap(find.byKey(const ValueKey('s4-view-completion')));
    await tester.pumpAndSettle();
    expect(find.byType(Session4CompleteScreen), findsOneWidget);
    expect(state.completedStagesInSession(4), 5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('translations and timeline reflect actual records',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState()..lightMode = false;
    for (final stage in AppState.stages) {
      await state.recordStageCompletion(4, stage);
    }
    await state.recordStageCompletion(2, 'begin');
    await tester.pumpWidget(MaterialApp(
        home:
            Session4CompleteScreen(state: state, audio: _SilentAudio(state))));
    await tester.pumpAndSettle();
    expect(find.text('Session 4 Completed!'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsNWidgets(3));
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    await state.setLanguage('tl');
    await tester.pumpAndSettle();
    expect(find.text('Natapos na ang Session 4!'), findsOneWidget);
    expect(find.text('Mass at volume → density'), findsOneWidget);
    await state.setLanguage('ceb');
    await tester.pumpAndSettle();
    expect(find.text('Nahuman na ang Session 4!'), findsOneWidget);
    expect(find.text('Adto sa Laing Session'), findsOneWidget);
    expect(state.completedStagesInSession(4), 5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation returns to existing session selection',
      (tester) async {
    final state = AppState()..sync.sessionAccessKnown = true;
    for (final stage in AppState.stages) {
      await state.recordStageCompletion(4, stage);
    }
    await tester.pumpWidget(MaterialApp(
        home:
            Session4CompleteScreen(state: state, audio: _SilentAudio(state))));
    await tester.pumpAndSettle();
    await tester
        .ensureVisible(find.byKey(const ValueKey('s4-navigate-sessions')));
    await tester.tap(find.byKey(const ValueKey('s4-navigate-sessions')));
    await tester.pumpAndSettle();
    expect(find.byType(SessionsScreen), findsOneWidget);
    expect(state.completedStagesInSession(4), 5);
    expect(tester.takeException(), isNull);
  });
}
