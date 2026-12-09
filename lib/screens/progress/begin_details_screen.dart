import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../../services/audio_service.dart';
import 'stage_details_screen.dart';

class BeginDetailsScreen extends StatelessWidget {
  const BeginDetailsScreen(
      {super.key, required this.state, required this.audio});

  final AppState state;
  final AudioService audio;

  @override
  Widget build(BuildContext context) => StageDetailsScreen(
        stage: LearningStage.begin,
        state: state,
        audio: audio,
      );
}
