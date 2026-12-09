import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session1/game_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/services/audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _SilentAudioService extends AudioService {
  _SilentAudioService(super.state);

  @override
  Future<void> start() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Property Detective restores a question and supports retry',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'conquer_unlocked_level': 0,
      'conquer_current_level': 0,
      'conquer_question_in_level': 0,
      'conquer_view': 'question',
    });
    final state = AppState();

    await tester.pumpWidget(MaterialApp(
      home: GameScreen(state: state, audio: _SilentAudioService(state)),
    ));
    await tester.pumpAndSettle();

    expect(find.text('What is mass?'), findsOneWidget);
    expect(find.text('0.250 kg'), findsOneWidget);

    final wrongAnswer = find.textContaining('space occupied by an object');
    await tester.ensureVisible(wrongAnswer);
    await tester.tap(wrongAnswer);
    await tester.pump();
    final checkButton = find.text('Check Answer');
    await tester.ensureVisible(checkButton);
    await tester.tap(checkButton);
    await tester.pump();
    expect(find.text('Try Again'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pump();
    final correctAnswer = find.textContaining('amount of matter in an object');
    await tester.ensureVisible(correctAnswer);
    await tester.tap(correctAnswer);
    await tester.pump();
    await tester.ensureVisible(checkButton);
    await tester.tap(checkButton);
    await tester.pump();
    expect(find.text('Next Question'), findsOneWidget);
  });

  testWidgets('Property Detective restores unlocked level five progress',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'conquer_unlocked_level': 4,
      'conquer_current_level': 4,
      'conquer_question_in_level': 1,
      'conquer_view': 'question',
    });
    final state = AppState();

    await tester.pumpWidget(MaterialApp(
      home: GameScreen(state: state, audio: _SilentAudioService(state)),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Level 5 / 5'), findsOneWidget);
    expect(find.text('Which observation shows that an object is sinking?'),
        findsOneWidget);
    expect(find.textContaining('It moves down toward the bottom'),
        findsOneWidget);
  });
}
