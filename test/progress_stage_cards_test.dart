import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/progress.dart';
import 'package:physics_of_fluids/screens/progress/begin_details_screen.dart';
import 'package:physics_of_fluids/screens/progress/evoke_details_screen.dart';
import 'package:physics_of_fluids/screens/progress/actualize_details_screen.dart';
import 'package:physics_of_fluids/screens/progress/conquer_details_screen.dart';
import 'package:physics_of_fluids/screens/progress/own_details_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session1/concept_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session1/Actualize_screen.dart'
    as actualize;
import 'package:physics_of_fluids/screens/sessions/session1/game_screen.dart'
    as game;
import 'package:physics_of_fluids/screens/sessions/session1/quiz_screen.dart'
    as quiz;
import 'package:physics_of_fluids/screens/sessions/session1/simulation_screen.dart'
    as simulation;
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/services/audio_service.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  testWidgets('five stage cards switch to their dark image assets',
      (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    final audio = _SilentAudioService(state);
    await tester.pumpWidget(
        MaterialApp(home: ProgressScreen(state: state, audio: audio)));

    for (final name in ['begin', 'evoke', 'actualize', 'conquer', 'own']) {
      expect(_asset(name, 'light'), findsOneWidget);
      expect(find.bySemanticsLabel('View ${_title(name)} details'),
          findsOneWidget);
    }

    await state.setLightMode(false);
    await tester.pump();
    for (final name in ['begin', 'evoke', 'actualize', 'conquer', 'own']) {
      expect(_asset(name, 'dark'), findsOneWidget);
    }
  });

  testWidgets('Begin View Details opens its details and keeps back navigation',
      (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    final audio = _SilentAudioService(state);
    await tester.pumpWidget(
        MaterialApp(home: ProgressScreen(state: state, audio: audio)));

    final button = find.bySemanticsLabel('View Begin details');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.byType(BeginDetailsScreen), findsOneWidget);
    expect(find.text('Learn Key Concepts'), findsOneWidget);
    expect(find.text('Session 1 · Concept lesson'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to My Progress'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgressScreen), findsOneWidget);
  });

  for (final stage in <String, Type>{
    'Evoke': EvokeDetailsScreen,
    'Actualize': ActualizeDetailsScreen,
    'Conquer': ConquerDetailsScreen,
    'Own': OwnDetailsScreen,
  }.entries) {
    testWidgets('${stage.key} View Details opens its own activity',
        (tester) async {
      tester.view.physicalSize = const Size(600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState();
      final audio = _SilentAudioService(state);
      await tester.pumpWidget(
          MaterialApp(home: ProgressScreen(state: state, audio: audio)));

      final button = find.bySemanticsLabel('View ${stage.key} details');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(stage.value), findsOneWidget);
    });
  }

  testWidgets('Begin details reflects saved steps and includes Session 4',
      (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    final audio = _SilentAudioService(state);
    await tester.pumpWidget(
        MaterialApp(home: BeginDetailsScreen(state: state, audio: audio)));
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('0 of 8 concepts completed'), findsOneWidget);
    expect(find.text('BEACON'), findsNothing);
    expect(find.byIcon(Icons.notifications_outlined), findsNothing);

    await state.saveConceptStep(1, 10);
    await state.recordStageCompletion(1, 'begin');
    await tester.pump();
    expect(find.text('12.5%'), findsOneWidget);
    expect(find.text('1 of 8 concepts completed'), findsOneWidget);

    await state.setLightMode(false);
    await tester.pump();
    expect(find.text('Begin'), findsOneWidget);

    expect(find.text('Session 4 · Concept lesson'), findsOneWidget);

    final open = find.text('Session 1 · Concept lesson');
    await tester.ensureVisible(open);
    await tester.pumpAndSettle();
    await tester.tap(open);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ConceptScreen), findsOneWidget);
  });

  testWidgets('each learning stage lists its Session 4 activity',
      (tester) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    final audio = _SilentAudioService(state);
    for (final (page, label) in <(Widget, String)>[
      (BeginDetailsScreen(state: state, audio: audio), 'Concept lesson'),
      (EvokeDetailsScreen(state: state, audio: audio), 'Interactive simulation'),
      (ActualizeDetailsScreen(state: state, audio: audio), 'Guided activity'),
      (ConquerDetailsScreen(state: state, audio: audio), 'Game challenge'),
      (OwnDetailsScreen(state: state, audio: audio), 'Quiz'),
    ]) {
      await tester.pumpWidget(MaterialApp(home: page));
      expect(find.text('Session 4 · $label'), findsOneWidget);
    }
  });

  testWidgets('Learning Sessions shows the Session 4 card', (tester) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    final audio = _SilentAudioService(state);
    await tester.pumpWidget(
        MaterialApp(home: ProgressScreen(state: state, audio: audio)));
    await tester.ensureVisible(find.text('Learning Sessions'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(
        'Play Session 4, Practice and Problem Solving'), findsOneWidget);
  });

  for (final entry in <(Widget Function(AppState, AudioService), Type)>[
    (
      (state, audio) => EvokeDetailsScreen(state: state, audio: audio),
      simulation.SimulationScreen
    ),
    (
      (state, audio) => ActualizeDetailsScreen(state: state, audio: audio),
      actualize.ActualizeScreen
    ),
    (
      (state, audio) => ConquerDetailsScreen(state: state, audio: audio),
      game.GameScreen
    ),
    (
      (state, audio) => OwnDetailsScreen(state: state, audio: audio),
      quiz.QuizScreen
    ),
  ]) {
    testWidgets('${entry.$2} opens from its details activity row',
        (tester) async {
      tester.view.physicalSize = const Size(600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final state = AppState();
      final audio = _SilentAudioService(state);
      await tester.pumpWidget(MaterialApp(home: entry.$1(state, audio)));
      final first = find.textContaining('Session 1 ·');
      await tester.ensureVisible(first);
      await tester.pumpAndSettle();
      await tester.tap(first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(entry.$2), findsOneWidget);
    });
  }
}

Finder _asset(String name, String theme) => find.byWidgetPredicate((widget) =>
    widget is Image &&
    widget.image is AssetImage &&
    (widget.image as AssetImage).assetName ==
        'assets/progress_cards/$theme/$name.png');

String _title(String name) => '${name[0].toUpperCase()}${name.substring(1)}';
