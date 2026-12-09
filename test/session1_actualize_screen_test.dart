import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session1/Actualize_screen.dart';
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
  for (final size in const [
    Size(360, 640),
    Size(360, 800),
    Size(393, 852),
    Size(412, 915),
    Size(720, 1600),
  ]) {
    testWidgets('Session 1 Actualize fits $size at all five progress steps',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (var completed = 0; completed < 5; completed++) {
        SharedPreferences.setMockInitialValues({
          'session1_actualize_recorded_objects':
              List.generate(completed, (index) => '$index'),
        });
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        final state = AppState();
        final audio = _SilentAudioService(state);
        await tester.pumpWidget(MaterialApp(
          home: ActualizeScreen(
              key: ValueKey(completed), state: state, audio: audio),
        ));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('${completed + 1} / 5'), findsOneWidget);
        final start = find.bySemanticsLabel('Start Activity');
        expect(start, findsOneWidget);
        final bottom = tester.getBottomLeft(start).dy;
        expect(bottom, greaterThan(size.height * .75));
        expect(bottom, lessThanOrEqualTo(size.height));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await audio.dispose();
      }
    });
  }

  testWidgets('Neutral-density controls remain reachable on a short phone',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    final audio = _SilentAudioService(state);
    addTearDown(audio.dispose);
    await tester.pumpWidget(MaterialApp(
      home: ActualizeScreen(state: state, audio: audio),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    final tile =
        find.widgetWithText(ExpansionTile, 'Adjustable Neutral-Density Block');
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(Slider), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Session 1 Actualize starts inside a phone viewport',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final state = AppState();
    final audio = _SilentAudioService(state);
    tester.view.physicalSize = const Size(500, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(audio.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ActualizeScreen(state: state, audio: audio),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Measure the Objects'), findsOneWidget);
    expect(find.text('Start Activity'), findsOneWidget);

    // The image buttons sit below the initial viewport; scroll them into view
    // so their images are painted, including the small-screen layout.
    await tester.ensureVisible(find.text('Start Activity'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Start Activity'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Select an Object'), findsOneWidget);
    expect(find.text('Digital Mass Balance'), findsOneWidget);
    expect(find.text('Water Displacement'), findsOneWidget);

    final massButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Measure Mass'),
    );
    massButton.onPressed!();
    await tester.pump(const Duration(milliseconds: 100));
    final volumeButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Measure Volume'),
    );
    volumeButton.onPressed!();
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();

    expect(find.textContaining('2.20 g/cm³'), findsOneWidget);
    expect(find.text('Record Measurement'), findsOneWidget);
    expect(tester.takeException(), isNull);

    expect(tester.takeException(), isNull);
  });
}
