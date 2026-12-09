import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session4/home_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session5/home_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session6/home_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/services/audio_service.dart';
import 'package:physics_of_fluids/widgets/session_access_gate.dart';
import 'package:physics_of_fluids/widgets/session_lab_screen.dart';
import 'package:physics_of_fluids/widgets/session_stage_progress.dart';
import 'package:physics_of_fluids/widgets/source_question_screen.dart';
import 'package:physics_of_fluids/widgets/source_question.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _SilentAudioService extends AudioService {
  _SilentAudioService(super.state);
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

  test('stage completion persists independently by session', () async {
    await SessionStageProgress.complete(4, 'evoke');
    expect((await SessionStageProgress.load(4))['evoke'], isTrue);
    expect((await SessionStageProgress.load(5))['evoke'], isFalse);
    expect((await SessionStageProgress.load(4))['actualize'], isFalse);
  });

  test('Bisaya preference persists through shared language state', () async {
    final state = AppState();
    await state.setLanguage('ceb');
    expect(state.languageCode, 'ceb');
    expect(await SharedPreferencesAsync().getString('languageCode'), 'ceb');
  });

  testWidgets('requested session homes fit a phone and obey teacher access',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    final audio = _SilentAudioService(state);
    state.sync.sessionAccessKnown = true;
    for (final home in <Widget>[
      Session4HomeScreen(state: state, audio: audio),
      Session5HomeScreen(state: state, audio: audio),
      Session6HomeScreen(state: state, audio: audio),
    ]) {
      await tester.pumpWidget(MaterialApp(home: home));
      await tester.pump(const Duration(milliseconds: 100));
      for (final label in [
        'Begin',
        'Evoke',
        'Actualize',
        'Own',
        'Conquer',
        'Exit'
      ]) {
        expect(
            find.byWidgetPredicate((widget) =>
                widget is Semantics && widget.properties.label == label),
            findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
    state.sync.sessionAccessKnown = false;
    await tester.pumpWidget(
        MaterialApp(home: Session4HomeScreen(state: state, audio: audio)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(sessionAccessUnknownMessage), findsOneWidget);
  });

  testWidgets('a submitted game answer is saved once and restored',
      (tester) async {
    final state = AppState();
    final audio = _SilentAudioService(state);
    const questions = [
      SourceQuestion(
          id: 'test-game-1',
          prompt: {
            'en': 'What floats?',
            'tl': 'Ano ang lumulutang?',
            'ceb': 'Unsa ang molutaw?'
          },
          choices: [
            {'en': 'Wood', 'tl': 'Kahoy', 'ceb': 'Kahoy'},
            {'en': 'Stone', 'tl': 'Bato', 'ceb': 'Bato'},
            {'en': 'Iron', 'tl': 'Bakal', 'ceb': 'Puthaw'},
            {'en': 'Glass', 'tl': 'Salamin', 'ceb': 'Bildo'},
          ],
          answer: 0)
    ];
    Widget player() => MaterialApp(
        home: SourceQuestionScreen(
            sessionNumber: 2,
            game: true,
            questions: questions,
            state: state,
            audio: audio));
    await tester.pumpWidget(player());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Start Activity'));
    await tester.pump();
    await tester.tap(find.text('A. Wood'));
    await tester.pump();
    await tester.tap(find.text('Check Answer'));
    await tester.pump();
    await tester.ensureVisible(find.text('Finish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('1 / 1'), findsOneWidget);
    expect(state.bestGameScore, 1);
    expect((await SessionStageProgress.load(2))['conquer'], isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(player());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('1 / 1'), findsOneWidget);
    expect(state.bestGameScore, 1);
  });

  testWidgets('Session 6 investigation requires and saves its planning tasks',
      (tester) async {
    final state = AppState();
    state.sync.sessionAccessKnown = true;
    Widget lab() => MaterialApp(
        home:
            SessionLabScreen(sessionNumber: 6, actualize: true, state: state));
    await tester.pumpWidget(lab());
    await tester.pump();
    expect(find.textContaining('Investigation task 1 / 5'), findsOneWidget);
    await tester.tap(find.text('Next task'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Investigation task 2 / 5'), findsOneWidget);
    await tester.tap(find.text('Next task'));
    await tester.pumpAndSettle();
    expect(find.text('Complete this task before continuing.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'More mass may sink');
    await tester.tap(find.text('Next task'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Investigation task 3 / 5'), findsOneWidget);
    expect(
        (await SharedPreferences.getInstance())
            .getString('session_6_actualize_hypothesis'),
        'More mass may sink');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(lab());
    await tester.pump();
    expect(find.textContaining('Investigation task 3 / 5'), findsOneWidget);
  });

  testWidgets('Session 6 EVOKE requires a fair-test plan before recording',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    state.sync.sessionAccessKnown = true;
    await tester.pumpWidget(MaterialApp(
        home: SessionLabScreen(
            sessionNumber: 6, actualize: false, state: state)));
    await tester.pump();
    await tester.ensureVisible(find.text('Test and record'));
    await tester.tap(find.text('Test and record'));
    await tester.pumpAndSettle();
    expect(find.textContaining('complete the fair-test checklist'),
        findsOneWidget);
    expect(
        (await SharedPreferences.getInstance())
            .getStringList('session_6_evoke_trials'),
        isNull);
  });

  testWidgets('Session 2 overflow measurement records collected volume',
      (tester) async {
    final state = AppState();
    state.sync.sessionAccessKnown = true;
    await tester.pumpWidget(MaterialApp(
        home:
            SessionLabScreen(sessionNumber: 2, actualize: true, state: state)));
    await tester.pump();
    await tester.tap(find.text('Graduated cylinder').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overflow vessel').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '20');
    await tester.ensureVisible(find.text('Test and record'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test and record'));
    await tester.pumpAndSettle();
    final saved = (await SharedPreferences.getInstance())
        .getStringList('session_2_actualize_trials');
    expect(saved, hasLength(1));
    final trial = jsonDecode(saved!.single) as Map<String, dynamic>;
    expect(trial['measurement_method'], 'Overflow vessel');
    expect(trial['displaced_cm3'], 20);
    expect(trial['initial_ml'], 0);
  });

  testWidgets(
      'Session 4 ACTUALIZE validates meniscus and uses displaced volume',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    state.sync.sessionAccessKnown = true;
    await tester.pumpWidget(MaterialApp(
        home:
            SessionLabScreen(sessionNumber: 4, actualize: true, state: state)));
    await tester.pump();
    await tester.ensureVisible(find.text('Test and record'));
    await tester.tap(find.text('Test and record'));
    await tester.pumpAndSettle();
    expect(
        find.textContaining('Read the bottom of the meniscus'), findsWidgets);
    await tester
        .ensureVisible(find.text('I checked the bottom of the meniscus'));
    await tester.tap(find.text('I checked the bottom of the meniscus'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '4');
    await tester.ensureVisible(find.text('Tare balance'));
    await tester.tap(find.text('Tare balance'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Test and record'));
    await tester.tap(find.text('Test and record'));
    await tester.pumpAndSettle();
    final saved = (await SharedPreferences.getInstance())
        .getStringList('session_4_actualize_trials');
    expect(saved, hasLength(1));
    final trial = jsonDecode(saved!.single) as Map<String, dynamic>;
    expect(trial['volume_cm3'], 20);
    expect(trial['calculated_density_g_cm3'], 4);
    expect(trial['observed'], 'Sinks');
  });

  testWidgets('Session 5 ACTUALIZE records three independent comparisons',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    state.sync.sessionAccessKnown = true;
    await tester.pumpWidget(MaterialApp(
        home:
            SessionLabScreen(sessionNumber: 5, actualize: true, state: state)));
    await tester.pump();

    Future<void> record() async {
      await tester.ensureVisible(find.text('Test and record'));
      await tester.tap(find.text('Test and record'));
      await tester.pumpAndSettle();
    }

    Future<void> choose(String label) async {
      final variable = find.byType(DropdownButtonFormField<String>).at(1);
      await tester.ensureVisible(variable);
      await tester.tap(variable);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await record();
    expect((await SessionStageProgress.load(5))['actualize'], isFalse);
    await tester.enterText(find.byType(TextField).first, '120');
    await record();
    expect((await SessionStageProgress.load(5))['actualize'], isFalse);

    await tester.enterText(find.byType(TextField).first, '130');
    await record();
    expect(find.textContaining('already recorded'), findsOneWidget);
    expect(
        (await SharedPreferences.getInstance())
            .getStringList('session_5_actualize_trials'),
        hasLength(2));

    await choose('Volume');
    await tester.enterText(find.byType(TextField).first, '80');
    await tester.enterText(find.byType(TextField).at(1), '120');
    await record();
    expect((await SessionStageProgress.load(5))['actualize'], isFalse);

    await choose('Shape');
    await tester.enterText(find.byType(TextField).at(1), '100');
    final shape = find.byType(DropdownButtonFormField<String>).at(2);
    await tester.ensureVisible(shape);
    await tester.tap(shape);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hollow boat').last);
    await tester.pumpAndSettle();
    await record();
    expect((await SessionStageProgress.load(5))['actualize'], isTrue);
    final saved = (await SharedPreferences.getInstance())
        .getStringList('session_5_actualize_trials')!;
    expect(saved, hasLength(4));
    expect(
        saved
            .skip(1)
            .map((row) =>
                (jsonDecode(row) as Map<String, dynamic>)['changed_variable'])
            .toSet(),
        {'Mass', 'Volume', 'Shape'});
  });
}
