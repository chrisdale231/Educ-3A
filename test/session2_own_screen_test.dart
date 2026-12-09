import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session2/quiz_screen.dart';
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

  testWidgets('OWN completes ten questions and keeps one saved result',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    final audio = _SilentAudio(state);
    await tester
        .pumpWidget(MaterialApp(home: QuizScreen(state: state, audio: audio)));
    await tester.pumpAndSettle();
    expect(find.text('SESSION 2 • OWN'), findsOneWidget);
    expect(find.text('Question 1/10'), findsOneWidget);
    expect(find.text('BEACON Student App'), findsNothing);

    await tester.scrollUntilVisible(
        find.byKey(const ValueKey('s2-own-choice-0')), 220);
    await tester.tap(find.byKey(const ValueKey('s2-own-choice-0')));
    await state.setLanguage('tl');
    await tester.pump();
    expect(find.text('Ipasa ang Sagot'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ipasa ang Sagot'), 250);
    await tester.tap(find.text('Ipasa ang Sagot'));
    await tester.pumpAndSettle();
    expect(find.text('Tama! Mahusay.'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('session_2_own_set0_answers')?.first, '0');
    await state.setLanguage('ceb');
    await tester.pump();
    expect(find.text('Sunod nga Pangutana'), findsOneWidget);
    await tester.ensureVisible(find.text('Sunod nga Pangutana'));
    await tester.tap(find.text('Sunod nga Pangutana'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(find.text('Pangutana 2/10'), findsOneWidget);
    await state.setLanguage('en');
    await tester.pump();

    for (var i = 1; i < ownQuestions.length; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, 900));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
          find.byKey(ValueKey('s2-own-choice-${ownQuestions[i].answer}')), 220);
      await tester
          .tap(find.byKey(ValueKey('s2-own-choice-${ownQuestions[i].answer}')));
      await tester.scrollUntilVisible(find.text('Submit Answer'), 250);
      await tester.ensureVisible(find.text('Submit Answer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Answer'));
      await tester.pumpAndSettle();
      expect(find.text('Correct! Great work.'), findsOneWidget);
      final action = i == 9 ? 'View Result' : 'Next Question';
      await tester.ensureVisible(find.text(action));
      await tester.pumpAndSettle();
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
    }
    expect(find.text('Activity Completed!'), findsOneWidget);
    expect(find.text('10 / 10'), findsOneWidget);
    expect(prefs.getBool('session_2_own_set0_recorded'), isTrue);
    expect((await SessionStageProgress.load(2))['own'], isTrue);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Back to Session 2'), 300);
    await tester.ensureVisible(find.text('Back to Session 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to Session 2'));
    await tester.pumpAndSettle();
    expect(find.byType(Session2HomeScreen), findsOneWidget);
  });

  for (final locale in ['en', 'tl', 'ceb']) {
    testWidgets('OWN fits a narrow portrait in $locale', (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final state = AppState();
      await state.setLanguage(locale);
      if (locale == 'ceb') await state.setLightMode(false);
      final prefs = await SharedPreferences.getInstance();
      for (final position in [0, 7, 9]) {
        await prefs.setStringList('session_2_own_set0_answers', [
          for (var i = 0; i < ownQuestions.length; i++)
            i < position ? '${ownQuestions[i].answer}' : '-1'
        ]);
        await tester.pumpWidget(MaterialApp(
            home: QuizScreen(
                key: ValueKey('$locale-$position'),
                state: state,
                audio: _SilentAudio(state))));
        await tester.pumpAndSettle();
        expect(find.text('SESSION 2 • OWN'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
            find.byKey(const ValueKey('s2-own-choice-3')), 220);
        await tester
            .ensureVisible(find.byKey(const ValueKey('s2-own-choice-3')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
