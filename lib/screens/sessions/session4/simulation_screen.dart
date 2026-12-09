import 'package:flutter/material.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_lab_screen.dart';
import 'actualize_screen.dart';

class SimulationScreen extends StatelessWidget {
  const SimulationScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  Widget build(BuildContext context) => SessionLabScreen(
      sessionNumber: 4,
      actualize: false,
      state: state,
      nextStage: ActualizeScreen(state: state, audio: audio));
}
