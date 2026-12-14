import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session4/concept_screen.dart';
import 'package:physics_of_fluids/services/app_state.dart';
import 'package:physics_of_fluids/services/audio_service.dart';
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

  testWidgets('Session 4 BEGIN uses the five supplied lesson images',
      (tester) async {
    tester.view.physicalSize = const Size(600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    await tester.pumpWidget(MaterialApp(
        home: ConceptScreen(state: state, audio: _SilentAudio(state))));
    expect(
        find.text('Case A — Constant Volume (Changing Mass)'), findsOneWidget);
    const images = [
      'Density demo_ floating and sinking blocks-1.png',
      'Same Clay, Different Shapes_ Sink or Float-2.png',
      'Tan block density calculation-4.png',
      'Float, sink, or stay suspended-3.png',
      'Density and buoyancy in three beakers-5.png',
    ];
    for (var page = 0; page < images.length; page++) {
      expect(find.text('${page + 1}/5'), findsOneWidget);
      expect(
          find.byWidgetPredicate((widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'assets/session4/begin/${images[page]}'),
          findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.text('TL'), findsOneWidget);
      expect(find.text('BIS'), findsOneWidget);
      if (page < images.length - 1) {
        final next = tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Next'));
        next.onPressed!();
        await tester.pumpAndSettle();
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('language change keeps the slide and image zoom opens',
      (tester) async {
    tester.view.physicalSize = const Size(600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();
    await tester.pumpWidget(MaterialApp(
        home: ConceptScreen(state: state, audio: _SilentAudio(state))));
    await state.setLanguage('tl');
    await tester.pumpAndSettle();
    expect(find.text('1/5'), findsOneWidget);
    expect(find.textContaining('Kapag pareho ang Volume'), findsOneWidget);
    final zoom = find.ancestor(
        of: find.text('Pindutin para palakihin'),
        matching: find.byType(InkWell));
    tester.widget<InkWell>(zoom.first).onTap!();
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byTooltip('Close image'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
