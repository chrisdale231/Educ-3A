import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session2/actualize_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session2/home_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session2/game_screen.dart';
import 'package:physics_of_fluids/screens/sessions/session2/quiz_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/services/audio_service.dart';
import 'package:physics_of_fluids/widgets/session_stage_progress.dart';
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

  test('regular and irregular simulated measurements use correct units', () {
    expect(
        VolumeMeasurement.expectedReading(
            VolumeObject.cube, VolumeMethod.ruler, 0),
        27);
    expect(
        VolumeMeasurement.expectedReading(
            VolumeObject.stone, VolumeMethod.cylinder, 50),
        95);
    expect(
        VolumeMeasurement.displacedFromReading(VolumeMethod.cylinder, 50, 95),
        45);
    expect(
        VolumeMeasurement.expectedReading(
            VolumeObject.key, VolumeMethod.overflow, 0),
        12);
    expect(VolumeObject.stone.allows(VolumeMethod.ruler), isFalse);
  });

  test('floating displacement uses submerged volume and capacity is checked',
      () {
    expect(VolumeObject.floatingBlock.volumeCm3, 60);
    expect(VolumeObject.floatingBlock.displacedCm3, 36);
    expect(
        VolumeMeasurement.expectedReading(
            VolumeObject.floatingBlock, VolumeMethod.cylinder, 50),
        86);
    expect(
        () => VolumeMeasurement.expectedReading(
            VolumeObject.stone, VolumeMethod.cylinder, 230),
        throwsArgumentError);
    expect(VolumeMeasurement.readingMatches(double.nan, 50), isFalse);
  });

  testWidgets('Session 2 lab is guarded and shows ten actualize steps',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    await tester.pumpWidget(MaterialApp(
      home: VolumeLabScreen(
        state: state,
        actualize: true,
        nextStage: const SizedBox(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.textContaining('1 / 10'), findsOneWidget);
    expect(find.text('Determine & Measure Volume'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('EVOKE saves a checked simulated ruler observation once',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    await tester.pumpWidget(MaterialApp(
      home: VolumeLabScreen(
        state: state,
        actualize: false,
        nextStage: const SizedBox(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 150));
    await tester
        .ensureVisible(find.byType(DropdownButtonFormField<VolumeMethod>));
    await tester.tap(find.byType(DropdownButtonFormField<VolumeMethod>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ruler and formula').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '27');
    await tester.enterText(find.byType(TextField).at(1), '27');
    await tester.ensureVisible(find.text('Check answer'));
    await tester.tap(find.text('Check answer'));
    await tester.pump();
    await tester.tap(find.text('Save observation'));
    await tester.pump(const Duration(milliseconds: 200));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('session_2_evoke_trials'), hasLength(1));
    expect((await SessionStageProgress.load(2))['evoke'], isTrue);
  });

  testWidgets('Session 2 home shows six image buttons in the requested order',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    final audio = _SilentAudioService(state);
    await tester.pumpWidget(MaterialApp(
      home: Session2HomeScreen(state: state, audio: audio),
    ));
    await tester.pump(const Duration(milliseconds: 150));
    final labels = <String>[];
    for (final widget in tester.widgetList<Semantics>(find.byType(Semantics))) {
      if (const {'Begin', 'Evoke', 'Actualize', 'Own', 'Conquer', 'Exit'}
          .contains(widget.properties.label)) {
        labels.add(widget.properties.label!);
      }
    }
    expect(labels, ['Begin', 'Evoke', 'Actualize', 'Own', 'Conquer', 'Exit']);
    expect(find.text('NAVIGATE'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Volume Quest opens an interactive visual scenario',
      (tester) async {
    final state = AppState();
    final audio = _SilentAudioService(state);
    await tester.pumpWidget(MaterialApp(
      home: GameScreen(state: state, audio: audio),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Start Activity'));
    await tester.pump();
    expect(find.byType(VolumeQuestStimulus), findsOneWidget);
    expect(find.text('What is volume?'), findsOneWidget);
  });

  testWidgets('OWN shows its result without a Navigate activity',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'session_2_own_set0_answers', List<String>.filled(10, '0'));
    await prefs.setBool('session_2_own_set0_recorded', true);
    final state = AppState();
    final audio = _SilentAudioService(state);
    await tester.pumpWidget(MaterialApp(
      home: QuizScreen(state: state, audio: audio),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Activity Completed!'), findsOneWidget);
    expect(find.text('NAVIGATE'), findsNothing);
    expect(find.text('Back to Session 2'), findsOneWidget);
  });
}
