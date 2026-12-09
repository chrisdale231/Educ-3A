import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/home_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session2/home_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/services/audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _SilentAudioService extends AudioService {
  _SilentAudioService(super.state);

  @override
  Future<void> effect(String name) async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  testWidgets('Session 1 pass message appears once after all five stages',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final state = AppState();
    final audio = _SilentAudioService(state);
    addTearDown(audio.dispose);
    await tester
        .pumpWidget(MaterialApp(home: HomeScreen(state: state, audio: audio)));
    await tester.pump();
    expect(find.text('Session 1 Passed!'), findsNothing);

    for (final stage in AppState.stages) {
      await state.recordStageCompletion(1, stage);
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Session 1 Passed!'), findsOneWidget);
    expect(find.text('Continue to Session 2'), findsOneWidget);

    await tester.tap(find.text('Back to Home'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Session 1 Passed!'), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(
        (await SharedPreferences.getInstance())
            .getBool('session_1_pass_message_shown'),
        isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Continue opens Session 2 from the Session 1 pass message',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final state = AppState();
    final audio = _SilentAudioService(state);
    addTearDown(audio.dispose);
    for (final stage in AppState.stages) {
      await state.recordStageCompletion(1, stage);
    }
    await tester
        .pumpWidget(MaterialApp(home: HomeScreen(state: state, audio: audio)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Continue to Session 2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(Session2HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
