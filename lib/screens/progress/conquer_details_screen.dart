import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../../services/audio_service.dart';
import 'stage_details_screen.dart';

class ConquerDetailsScreen extends StatelessWidget {
  const ConquerDetailsScreen(
      {super.key, required this.state, required this.audio});

  final AppState state;
  final AudioService audio;

  @override
  Widget build(BuildContext context) => StageDetailsScreen(
        stage: LearningStage.conquer,
        state: state,
        audio: audio,
      );
}
