import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session4/simulation_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/services/audio_service.dart';
import 'package:physics_of_fluids/widgets/session_physics.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('guided density values classify float, sink and neutral buoyancy', () {
    expect(SessionPhysics.density(80, 100), .8);
    expect(SessionPhysics.density(200, 100), 2);
    expect(SessionPhysics.density(100, 250), .4);
    expect(SessionPhysics.density(170, 200), .85);
    expect(SessionPhysics.behavior(1, 1), 'Suspended');
    expect(SessionPhysics.behavior(.85, .92), 'Floats');
    expect(SessionPhysics.behavior(.85, .79), 'Sinks');
  });

  testWidgets(
      'mass test requires prediction and language change keeps experiment',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState()..sync.sessionAccessKnown = true;
    final audio = AudioService(state);
    await tester.pumpWidget(
        MaterialApp(home: SimulationScreen(state: state, audio: audio)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 1/3'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Choose a prediction'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sink'));
    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Actual Result'), findsOneWidget);
    await state.setLanguage('tl');
    await tester.pumpAndSettle();
    expect(find.textContaining('Tanong 1/3'), findsOneWidget);
    expect(find.textContaining('Aktuwal na Resulta'), findsOneWidget);
  });

  testWidgets('three experiments reach results and record completion',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState()..sync.sessionAccessKnown = true;
    await tester.pumpWidget(MaterialApp(
        home: SimulationScreen(state: state, audio: AudioService(state))));
    await tester.pumpAndSettle();
    tester.widget<Slider>(find.byType(Slider)).onChanged!(150);
    await tester.pumpAndSettle();
    expect(find.textContaining('1.50 g/cm³'), findsWidgets);

    Future<void> chooseAndTest(String choice) async {
      await tester.tap(find.text(choice).first);
      await tester.tap(find.text('Test'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Actual Result'), findsOneWidget);
    }

    await chooseAndTest('Sink');
    await tester.tap(find.text('Test & Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 2/3'), findsOneWidget);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(200);
    await tester.pumpAndSettle();
    expect(find.textContaining('0.50 g/cm³'), findsWidgets);
    await chooseAndTest('Float');
    await tester.tap(find.text('Test & Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 3/3'), findsOneWidget);
    await chooseAndTest('Float');
    await tester.tap(find.text('Test & Next'));
    await tester.pumpAndSettle();
    await chooseAndTest('Float');
    await tester.tap(find.text('Test & Next'));
    await tester.pumpAndSettle();
    await chooseAndTest('Sink');
    expect(state.stageCompleted(4, 'evoke'), isTrue);
    await tester.tap(find.text('Check Result'));
    await tester.pumpAndSettle();
    expect(find.text('Simulation Results'), findsOneWidget);
    expect(find.textContaining('3/3 experiments completed'), findsOneWidget);
    expect(find.textContaining('150 g ÷ 100 cm³'), findsOneWidget);
    expect(find.textContaining('100 g ÷ 200 cm³'), findsOneWidget);
    await tester.tap(find.text('RETRY SIMULATION'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 1/3'), findsOneWidget);
    expect(state.stageCompleted(4, 'evoke'), isTrue);
  });
}
