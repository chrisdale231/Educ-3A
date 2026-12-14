import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session4/conquer_cargo_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session4/game_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/services/audio_service.dart';
import 'package:physics_of_fluids/widgets/session_physics.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _SilentAudio extends AudioService {
  _SilentAudio(super.state);
  @override
  Future<void> effect(String name) async {}
  @override
  Future<void> syncMusic() async {}
  @override
  Future<void> dispose() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('five cargo calculations and original answer keys agree', () {
    expect(cargoLevels.length, 5);
    expect(conquerQuestions.length, 5);
    expect(conquerQuestions.map((q) => q.answer).toList(), [0, 1, 2, 1, 2]);
    expect(cargoLevels.map((level) => level.density).toList(),
        [.68, .85, .88, 1.05, 1.01]);
    expect(cargoLevels.map((level) => level.route).toList(),
        ['Floats', 'Sinks', 'Floats', 'Sinks', 'Floats']);
    for (var i = 0; i < 5; i++) {
      final level = cargoLevels[i];
      expect(level.volume, greaterThan(0));
      expect(conquerQuestions[i].choices.length, 4);
      expect(conquerQuestions[i].choice(conquerQuestions[i].answer, 'en'),
          contains(level.density.toStringAsFixed(2)));
      for (final language in ['en', 'tl', 'ceb']) {
        expect(conquerQuestions[i].question(language), isNotEmpty);
        expect(conquerQuestions[i].choice(0, language), isNotEmpty);
      }
    }
    expect(SessionPhysics.behavior(1, 1), 'Suspended');
  });

  test('a corrected retry does not change the first graded answer', () {
    final answers = <int, Map<String, Object?>>{};
    recordCargoAnswer(answers, 0, 1, conquerQuestions[0], cargoLevels[0]);
    expect(cargoCorrectCount(answers), 0);
    recordCargoAnswer(answers, 0, 0, conquerQuestions[0], cargoLevels[0]);
    expect(answers[0]!['selected_answer_index'], 1);
    expect(answers[0]!['correct'], false);
    expect(answers[0]!['retry_count'], 1);
    expect(cargoCorrectCount(answers), 0);
  });

  testWidgets('start and practice gate precede the first graded question',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    await tester.pumpWidget(MaterialApp(
        home: GameScreen(state: state, audio: _SilentAudio(state))));
    expect(find.text('START GAME'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('START GAME'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('START GAME'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Practice Game 1/2'), findsWidgets);
    expect(find.textContaining('Level 1/5'), findsNothing);
    await tester.scrollUntilVisible(find.text('CHECK ROUTE'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('CHECK ROUTE'));
    await tester.pump();
    expect(find.textContaining('Enter density and choose a route'),
        findsOneWidget);
    expect(find.textContaining('Level 1/5'), findsNothing);
    for (final digit in ['0', '.', '6', '8']) {
      await tester.scrollUntilVisible(find.text(digit), -200,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.scrollUntilVisible(find.text('Surface Deck • Float'), -200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Surface Deck • Float'));
    await tester.scrollUntilVisible(find.text('CHECK ROUTE'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('CHECK ROUTE'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    await tester.tap(find.text('NEXT LEVEL'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1500));
    await tester.pumpAndSettle();
    expect(find.textContaining('Level 1/5'), findsOneWidget);
    expect(find.textContaining('340g and a volume of 500cm³'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
