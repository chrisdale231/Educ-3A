import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../../services/audio_service.dart';
import 'stage_details_screen.dart';

class ActualizeDetailsScreen extends StatelessWidget {
  const ActualizeDetailsScreen(
      {super.key, required this.state, required this.audio});

  final AppState state;
  final AudioService audio;

  @override
  Widget build(BuildContext context) => StageDetailsScreen(
        stage: LearningStage.actualize,
        state: state,
        audio: audio,
      );
}
