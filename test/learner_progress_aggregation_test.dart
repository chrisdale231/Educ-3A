import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/widgets/session_stage_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('unique stage completions drive all five-stage percentages', () async {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final state = AppState();
    expect(state.overallProgress, 0);
    expect(state.completedSessions, 0);

    await state.recordStageCompletion(2, 'begin');
    await state.recordStageCompletion(2, 'begin');
    expect(state.sessionProgress(2), .2);
    expect(state.stageProgress('begin'), .125);
    expect(state.overallProgress, .025);
    expect(state.bestQuizScore, 0);
    expect(state.bestGameScore, 0);

    await state.recordStageCompletion(2, 'evoke');
    expect(state.sessionProgress(2), .4);
    expect(state.simulationTasksDone, 1);
    expect(state.overallProgress, .05);

    for (final stage in const ['actualize', 'conquer', 'own']) {
      await state.recordStageCompletion(2, stage);
    }
    expect(state.sessionProgress(2), 1);
    expect(state.completedSessions, 1);
    expect(state.overallProgress, .125);
    expect(state.simulationTasksDone, 2);
    expect(state.gameChallengesCleared, 1);

    await state.recordStageCompletion(1, 'begin');
    expect(state.overallProgress, .15);
    expect(state.stageProgress('begin'), .25);

    final restored = await SessionStageProgress.load(2);
    expect(restored.values.where((completed) => completed).length, 5);
  });
}
