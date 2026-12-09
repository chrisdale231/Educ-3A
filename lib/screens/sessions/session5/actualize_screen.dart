import 'package:flutter/material.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_lab_screen.dart';
import 'game_screen.dart';

class ActualizeScreen extends StatelessWidget {
  const ActualizeScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  Widget build(BuildContext context) => SessionLabScreen(
      sessionNumber: 5,
      actualize: true,
      state: state,
      nextStage: GameScreen(state: state, audio: audio));
}
