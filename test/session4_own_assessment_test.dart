import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session4/quiz_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session4/home_screen.dart';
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

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('ten fixed questions and verified answer order', () {
    expect(ownQuestions.length, 10);
    expect(ownQuestions.map((q) => q.answer).toList(),
        [1, 0, 1, 1, 1, 1, 1, 1, 0, 2]);
    for (final q in ownQuestions) {
      expect(q.choices.length, 4);
      for (final language in ['en', 'tl', 'ceb']) {
        expect(q.question(language), isNotEmpty);
        for (var i = 0; i < 4; i++) {
          expect(q.choice(i, language), isNotEmpty);
        }
      }
    }
  });

  testWidgets('restores submitted answer offline without grading it twice',
      (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState()..sync.sessionAccessKnown = true;
    final audio = _SilentAudio(state);
    await tester.pumpWidget(MaterialApp(
        home: QuizScreen(
            key: const ValueKey('first'), state: state, audio: audio)));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('s4-own-choice-1')));
    await _tapVisible(tester, find.byKey(const ValueKey('s4-own-main-action')));
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('session_4_own_attempt_id');
    expect(prefs.getStringList('session_4_own_answers')?.first, '1');
    await tester.pumpWidget(MaterialApp(
        home: QuizScreen(
            key: const ValueKey('restored'), state: state, audio: audio)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('s4-own-feedback')), findsOneWidget);
    expect(prefs.getString('session_4_own_attempt_id'), id);
    await _tapVisible(tester, find.byKey(const ValueKey('s4-own-choice-2')));
    expect(prefs.getStringList('session_4_own_answers')?.first, '1');
    expect(tester.takeException(), isNull);
  });

  testWidgets('completed assessment returns to Session 4 home', (tester) async {
    SharedPreferences.setMockInitialValues({
      'session_4_own_recorded': true,
      'session_4_own_index': 9,
      'session_4_own_answers': [
        for (final question in ownQuestions) '${question.answer}'
      ],
    });
    final state = AppState()..sync.sessionAccessKnown = true;
    await tester.pumpWidget(MaterialApp(
        home: QuizScreen(state: state, audio: _SilentAudio(state))));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('s4-own-home')));
    expect(find.byType(Session4HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long Bisaya question fits a narrow dark-mode screen',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'session_4_own_index': 7,
      'session_4_own_answers': [
        for (var i = 0; i < 10; i++) i < 7 ? '${ownQuestions[i].answer}' : '-1'
      ],
    });
    final state = AppState()..sync.sessionAccessKnown = true;
    await state.setLanguage('ceb');
    await state.setLightMode(false);
    await tester.pumpWidget(MaterialApp(
        home: QuizScreen(state: state, audio: _SilentAudio(state))));
    await tester.pumpAndSettle();
    expect(find.text('Pangutana 8/10'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('s4-own-choice-3')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final wrongCount in [0, 2, 10]) {
    testWidgets('records ${10 - wrongCount}/10 and supports review and retry',
        (tester) async {
      tester.view.physicalSize = const Size(390, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final state = AppState()..sync.sessionAccessKnown = true;
      final audio = _SilentAudio(state);
      await tester.pumpWidget(
          MaterialApp(home: QuizScreen(state: state, audio: audio)));
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      for (var i = 0; i < 10; i++) {
        final answer = i < wrongCount
            ? (ownQuestions[i].answer + 1) % 4
            : ownQuestions[i].answer;
        await _tapVisible(
            tester, find.byKey(ValueKey('s4-own-choice-$answer')));
        if (i == 0) {
          await state.setLanguage('tl');
          await tester.pumpAndSettle();
          expect(find.text('Tanong 1/10'), findsOneWidget);
        }
        await _tapVisible(
            tester, find.byKey(const ValueKey('s4-own-main-action')));
        expect(prefs.getStringList('session_4_own_answers')?[i], '$answer');
        expect(find.byKey(const ValueKey('s4-own-feedback')), findsOneWidget);
        await state.setLanguage('ceb');
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('s4-own-feedback')), findsOneWidget);
        await state.setLanguage('en');
        await tester.pumpAndSettle();
        await _tapVisible(
            tester, find.byKey(const ValueKey('s4-own-main-action')));
      }
      expect(find.text('${10 - wrongCount} / 10'), findsOneWidget);
      expect(find.text('${(10 - wrongCount) * 10}%'), findsOneWidget);
      expect(prefs.getBool('session_4_own_recorded'), isTrue);
      expect((await SessionStageProgress.load(4))['own'], isTrue);
      await _tapVisible(tester, find.byKey(const ValueKey('s4-own-review')));
      expect(find.text('Question 1/10'), findsOneWidget);
      await _tapVisible(
          tester, find.byKey(const ValueKey('s4-own-back-results')));
      await _tapVisible(tester, find.byKey(const ValueKey('s4-own-result-9')));
      expect(find.text('Question 10/10'), findsOneWidget);
      await _tapVisible(
          tester, find.byKey(const ValueKey('s4-own-back-results')));
      await _tapVisible(tester, find.byKey(const ValueKey('s4-own-retry')));
      expect(find.text('Question 1/10'), findsOneWidget);
      expect(prefs.getStringList('session_4_own_answers'), isEmpty);
      expect(prefs.getBool('session_4_own_recorded'), isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
