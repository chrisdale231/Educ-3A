import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session2/simulation_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session2/home_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/services/audio_service.dart';
import 'package:physics_of_fluids/widgets/session_stage_progress.dart';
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

  test('EVOKE artwork is bundled as readable PNG assets', () async {
    for (final path in [
      'assets/sessions/session2/evoke/objects/regular_cube.png',
      'assets/sessions/session2/evoke/objects/partly_floating_block.png',
      'assets/sessions/session2/evoke/equipment/overflow_can.png',
    ]) {
      final bytes = await rootBundle.load(path);
      expect(bytes.lengthInBytes, greaterThan(8), reason: path);
      expect(bytes.buffer.asUint8List(0, 8), [137, 80, 78, 71, 13, 10, 26, 10],
          reason: path);
    }
  });

  testWidgets('Session 2 EVOKE checks both levels and returns to home',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    final audio = _SilentAudio(state);
    await tester.pumpWidget(MaterialApp(
      home: SimulationScreen(state: state, audio: audio),
    ));
    await tester.pump();

    expect(find.text('SESSION 2 • EVOKE'), findsOneWidget);
    expect(find.text('Regular cube'), findsOneWidget);
    expect(find.text('Irregular rock'), findsOneWidget);
    expect(find.text('Partly floating block'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(
        find.byKey(const ValueKey('evoke-initial-answer')), '20');
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong!'), findsOneWidget);
    expect(find.text('Your answer: 20 mL'), findsOneWidget);
    expect(find.text('Actual result: 50 mL'), findsOneWidget);
    await tester.tap(find.text('Try Again').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('evoke-initial-answer')), findsOneWidget);

    await tester.enterText(
        find.byKey(const ValueKey('evoke-initial-answer')), '50');
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    await tester.tap(find.text('Next Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Water Displacement'), findsOneWidget);

    await tester.ensureVisible(find.text('Drag or tap to place object'));
    await tester.tap(find.text('Drag or tap to place object'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('evoke-displaced-answer')), '20');
    await tester.ensureVisible(find.text('Check Answer'));
    await tester.tap(find.text('Check Answer'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong!'), findsOneWidget);
    expect(find.text('Actual result: 45 mL'), findsOneWidget);
    await tester.tap(find.text('Try Again').last);
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('evoke-displaced-answer')), findsOneWidget);
    await tester.enterText(
        find.byKey(const ValueKey('evoke-displaced-answer')), '45');
    await tester.ensureVisible(find.text('Check Answer'));
    await tester.tap(find.text('Check Answer'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Actual result: 45 mL'), findsOneWidget);
    await tester.tap(find.text('Next Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Activity Completed!'), findsOneWidget);
    expect(
        find.text('50%'), findsOneWidget); // Two correct checks, two retries.
    expect((await SessionStageProgress.load(2))['evoke'], isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('session_2_evoke_trials'), hasLength(1));
    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.byType(Session2HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('floating block uses its submerged volume and language persists',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    await tester.pumpWidget(MaterialApp(
      home: SimulationScreen(state: state, audio: _SilentAudio(state)),
    ));
    await tester.pump();
    await tester.tap(find.text('Regular cube'));
    await tester.pump();
    await tester.tap(find.text('Partly floating block'));
    await tester.pump();
    await tester.enterText(
        find.byKey(const ValueKey('evoke-initial-answer')), '50');
    await state.setLanguage('tl');
    await tester.pump();
    expect(find.text('Pumili ng bagay:'), findsOneWidget);
    expect(find.byKey(const ValueKey('evoke-initial-answer')), findsOneWidget);
    await state.setLanguage('en');
    await tester.pump();
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next Activity'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Drag or tap to place object'));
    await tester.tap(find.text('Drag or tap to place object'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('evoke-displaced-answer')), '36');
    await tester.ensureVisible(find.text('Check Answer'));
    await tester.tap(find.text('Check Answer'));
    await tester.pumpAndSettle();
    expect(find.text('Actual result: 36 mL'), findsOneWidget);
  });

  testWidgets('EVOKE fits a narrow dark-mode viewport in Bisaya',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    await state.setLightMode(false);
    await state.setLanguage('ceb');
    await tester.pumpWidget(MaterialApp(
      home: SimulationScreen(state: state, audio: _SilentAudio(state)),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Pilia ang butang:'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
