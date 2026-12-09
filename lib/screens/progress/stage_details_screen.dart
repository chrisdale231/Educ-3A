import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../../services/audio_service.dart';
import '../../widgets/session_access_gate.dart';
import '../sessions/session1/Actualize_screen.dart' as actualize1;
import '../sessions/session1/concept_screen.dart' as concept1;
import '../sessions/session1/game_screen.dart' as game1;
import '../sessions/session1/quiz_screen.dart' as quiz1;
import '../sessions/session1/simulation_screen.dart' as evoke1;
import '../sessions/session2/concept_screen.dart' as concept2;
import '../sessions/session2/actualize_screen.dart' as actualize2;
import '../sessions/session2/game_screen.dart' as game2;
import '../sessions/session2/quiz_screen.dart' as quiz2;
import '../sessions/session2/simulation_screen.dart' as evoke2;
import '../sessions/session4/concept_screen.dart' as concept4;
import '../sessions/session4/simulation_screen.dart' as evoke4;
import '../sessions/session4/actualize_screen.dart' as actualize4;
import '../sessions/session4/game_screen.dart' as game4;
import '../sessions/session4/quiz_screen.dart' as quiz4;
import '../sessions/session5/concept_screen.dart' as concept5;
import '../sessions/session5/simulation_screen.dart' as evoke5;
import '../sessions/session5/actualize_screen.dart' as actualize5;
import '../sessions/session5/game_screen.dart' as game5;
import '../sessions/session5/quiz_screen.dart' as quiz5;
import '../sessions/session6/concept_screen.dart' as concept6;
import '../sessions/session6/simulation_screen.dart' as evoke6;
import '../sessions/session6/actualize_screen.dart' as actualize6;
import '../sessions/session6/game_screen.dart' as game6;
import '../sessions/session6/quiz_screen.dart' as quiz6;
import '../sessions/session3/Actualize_screen.dart' as actualize3;
import '../sessions/session3/concept_screen.dart' as concept3;
import '../sessions/session3/game_screen.dart' as game3;
import '../sessions/session3/quiz_screen.dart' as quiz3;
import '../sessions/session3/simulation_screen.dart' as evoke3;
import '../sessions/session7/concept_screen.dart' as concept7;
import '../sessions/session7/game_screen.dart' as game7;
import '../sessions/session7/quiz_screen.dart' as quiz7;
import '../sessions/session7/simulation_screen.dart' as evoke7;
import '../sessions/session8/concept_screen.dart' as concept8;
import '../sessions/session8/game_screen.dart' as game8;
import '../sessions/session8/quiz_screen.dart' as quiz8;
import '../sessions/session8/simulation_screen.dart' as evoke8;

enum LearningStage { begin, evoke, actualize, conquer, own }

class StageDetailsScreen extends StatelessWidget {
  const StageDetailsScreen({
    super.key,
    required this.stage,
    required this.state,
    required this.audio,
  });

  final LearningStage stage;
  final AppState state;
  final AudioService audio;

  String get title => switch (stage) {
        LearningStage.begin => 'Begin',
        LearningStage.evoke => 'Evoke',
        LearningStage.actualize => 'Actualize',
        LearningStage.conquer => 'Conquer',
        LearningStage.own => 'Own',
      };

  String get description => switch (stage) {
        LearningStage.begin => 'Build prior knowledge and get ready to learn.',
        LearningStage.evoke => 'Spark curiosity and explore key ideas.',
        LearningStage.actualize =>
          'Deepen understanding through guided activities.',
        LearningStage.conquer => 'Apply your skills through fun challenges.',
        LearningStage.own => 'Show your mastery and track your understanding.',
      };

  String get sectionTitle => switch (stage) {
        LearningStage.begin => 'Learn Key Concepts',
        LearningStage.evoke => 'Evoke Activities',
        LearningStage.actualize => 'Guided Simulation Activities',
        LearningStage.conquer => 'Play Challenges',
        LearningStage.own => 'Practice & Show Mastery',
      };

  List<int> get sessions => const [1, 2, 3, 4, 5, 6, 7, 8];

  Color accent(bool dark) => stage == LearningStage.own
      ? (dark ? const Color(0xFFD182FF) : const Color(0xFF8125DB))
      : (dark ? const Color(0xFF62DFFF) : const Color(0xFF008CE8));

  String get illustration => switch (stage) {
        LearningStage.begin => 'assets/images/progress_sessions_icon.png',
        LearningStage.evoke ||
        LearningStage.actualize =>
          'assets/images/progress_simulation_icon.png',
        LearningStage.conquer => 'assets/images/progress_game_icon.png',
        LearningStage.own => 'assets/images/progress_quiz_icon.png',
      };

  Widget _activity(int session) => switch (stage) {
        LearningStage.begin => switch (session) {
            2 => concept2.ConceptScreen(state: state),
            3 => concept3.ConceptScreen(state: state),
            6 => concept6.ConceptScreen(state: state, audio: audio),
            5 => concept5.ConceptScreen(state: state, audio: audio),
            4 => concept4.ConceptScreen(state: state, audio: audio),
            7 => concept7.ConceptScreen(state: state),
            8 => concept8.ConceptScreen(state: state),
            _ => concept1.ConceptScreen(state: state, sessionNumber: session),
          },
        LearningStage.evoke => switch (session) {
            2 => evoke2.SimulationScreen(state: state, audio: audio),
            3 => evoke3.SimulationScreen(state: state, audio: audio),
            6 => evoke6.SimulationScreen(state: state, audio: audio),
            5 => evoke5.SimulationScreen(state: state, audio: audio),
            4 => evoke4.SimulationScreen(state: state, audio: audio),
            7 => evoke7.SimulationScreen(audio: audio),
            8 => evoke8.SimulationScreen(audio: audio),
            _ => evoke1.SimulationScreen(state: state, audio: audio),
          },
        LearningStage.actualize => switch (session) {
            2 => actualize2.ActualizeScreen(state: state, audio: audio),
            3 => actualize3.ActualizeScreen(state: state, audio: audio),
            4 => actualize4.ActualizeScreen(state: state, audio: audio),
            5 => actualize5.ActualizeScreen(state: state, audio: audio),
            6 => actualize6.ActualizeScreen(state: state, audio: audio),
            _ => actualize1.ActualizeScreen(state: state, audio: audio),
          },
        LearningStage.conquer => switch (session) {
            2 => game2.GameScreen(state: state, audio: audio),
            3 => game3.GameScreen(state: state, audio: audio),
            6 => game6.GameScreen(state: state, audio: audio),
            5 => game5.GameScreen(state: state, audio: audio),
            4 => game4.GameScreen(state: state, audio: audio),
            7 => game7.GameScreen(state: state, audio: audio),
            8 => game8.GameScreen(state: state, audio: audio),
            _ => game1.GameScreen(state: state, audio: audio),
          },
        LearningStage.own => switch (session) {
            2 => quiz2.QuizScreen(state: state, audio: audio),
            3 => quiz3.QuizScreen(state: state, audio: audio),
            6 => quiz6.QuizScreen(state: state, audio: audio),
            5 => quiz5.QuizScreen(state: state, audio: audio),
            4 => quiz4.QuizScreen(state: state, audio: audio),
            7 => quiz7.QuizScreen(state: state, audio: audio),
            8 => quiz8.QuizScreen(state: state, audio: audio),
            _ => quiz1.QuizScreen(state: state, audio: audio),
          },
      };

  void _openActivity(BuildContext context, int session) {
    if (!state.sync.canOpenSession(session)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(state.sync.sessionAccessKnown
            ? teacherLockedMessage
            : sessionAccessUnknownMessage),
      ));
      return;
    }
    audio.effect('tap');
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => SessionAccessGate(
        state: state,
        sessionNumber: session,
        child: _activity(session),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final dark = !state.lightMode;
          final color = accent(dark);
          final textColor = dark ? Colors.white : const Color(0xFF071747);
          final muted =
              dark ? const Color(0xFFB9D9FF) : const Color(0xFF365786);
          final completed = state.completedSessionsForStage(stage.name);
          final progress = state.stageProgress(stage.name);
          final percent = progress * 100;
          return Scaffold(
            body: DecoratedBox(
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF00123E) : const Color(0xFFEAF7FF),
                image: DecorationImage(
                  image: AssetImage(dark
                      ? 'assets/images/progress_background_dark.png'
                      : 'assets/images/progress_background_light.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton.filledTonal(
                                tooltip: 'Back to My Progress',
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            const SizedBox(height: 8),
                            _hero(textColor, muted, color),
                            const SizedBox(height: 16),
                            _panel(
                              dark,
                              child: _progressContent(
                                progress,
                                percent,
                                completed,
                                color,
                                textColor,
                                muted,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _panel(dark,
                                child: _introContent(color, textColor, muted)),
                            const SizedBox(height: 16),
                            Text(sectionTitle,
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: textColor)),
                            const SizedBox(height: 8),
                            for (final session in sessions.take(3)) ...[
                              _activityCard(context, session, dark, color,
                                  textColor, muted),
                              const SizedBox(height: 8),
                            ],
                            if (stage == LearningStage.own ||
                                stage == LearningStage.conquer) ...[
                              const SizedBox(height: 8),
                              _panel(
                                dark,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        stage == LearningStage.own
                                            ? 'Track Your Mastery'
                                            : 'Your Progress',
                                        style: TextStyle(
                                            color: textColor,
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    Text(
                                        stage == LearningStage.own
                                            ? 'Best quiz score: ${state.bestQuizScore}/10'
                                            : 'Best game score: ${state.bestGameScore}/12',
                                        style: TextStyle(
                                            color: muted, fontSize: 17)),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

  Widget _hero(Color textColor, Color muted, Color color) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    child: Text('Learning Stage',
                        style: TextStyle(
                            color: textColor, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 9),
                Text(title,
                    style: TextStyle(
                        color: textColor,
                        fontSize: 36,
                        height: 1,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 7),
                Text(description, style: TextStyle(color: muted, fontSize: 15)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(illustration,
              width: 104, height: 104, fit: BoxFit.contain),
        ],
      );

  Widget _panel(bool dark, {required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: dark ? const Color(0xE6071B45) : const Color(0xEDFFFFFF),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
              color: dark ? const Color(0xFF37BDFF) : const Color(0xFF77D5FF),
              width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0x22008CEF), blurRadius: 12)
          ],
        ),
        child: child,
      );

  Widget _progressContent(double progress, double percent, int completed,
          Color color, Color textColor, Color muted) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 420;
          final ring = SizedBox(
            width: compact ? 108 : 136,
            height: compact ? 108 : 136,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.expand(
                  child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 12,
                backgroundColor: color.withValues(alpha: .18),
                color: color,
              )),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text(
                    percent % 1 == 0
                        ? '${percent.round()}%'
                        : '${percent.toStringAsFixed(1)}%',
                    style: TextStyle(
                        color: textColor,
                        fontSize: compact ? 23 : 34,
                        fontWeight: FontWeight.w900)),
                Text('Stage progress',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: muted, fontSize: compact ? 11 : 13)),
              ]),
            ]),
          );
          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                  stage == LearningStage.begin
                      ? 'Your Begin Progress'
                      : 'Your $title Progress',
                  style: TextStyle(
                      color: textColor,
                      fontSize: compact ? 17 : 22,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(
                  '$completed of ${sessions.length} ${stage == LearningStage.begin ? 'concepts' : 'activities'} completed',
                  style: TextStyle(color: muted, fontSize: compact ? 12 : 15)),
              const SizedBox(height: 13),
              if (stage == LearningStage.evoke)
                Row(children: [
                  for (var index = 0; index < sessions.length; index++) ...[
                    if (index > 0) const SizedBox(width: 4),
                    Expanded(
                        child: LinearProgressIndicator(
                            value: state.stageCompleted(index + 1, stage.name)
                                ? 1
                                : 0,
                            minHeight: 13,
                            borderRadius: BorderRadius.circular(12),
                            color: color,
                            backgroundColor: color.withValues(alpha: .18))),
                  ],
                ])
              else
                LinearProgressIndicator(
                    value: progress,
                    minHeight: 13,
                    borderRadius: BorderRadius.circular(12),
                    color: color,
                    backgroundColor: color.withValues(alpha: .18)),
            ],
          );
          return Row(children: [
            ring,
            const SizedBox(width: 16),
            Expanded(child: details),
          ]);
        },
      );

  Widget _introContent(Color color, Color textColor, Color muted) {
    final lines = switch (stage) {
      LearningStage.begin => [
          'Open a concept lesson',
          'Learn key terms',
          'Review examples'
        ],
      LearningStage.evoke => ['Explore', 'Experiment', 'Discover'],
      LearningStage.actualize => ['Explore', 'Apply', 'Reflect'],
      LearningStage.conquer => [
          'Play an existing challenge',
          'Check your best score'
        ],
      LearningStage.own => ['Take a quiz', 'Review your best score'],
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
          stage == LearningStage.evoke
              ? 'Explore Through Simulation'
              : stage == LearningStage.actualize
                  ? 'Guided Simulation Activity'
                  : stage == LearningStage.begin
                      ? 'What You’ll Learn'
                      : stage == LearningStage.conquer
                          ? 'Challenge Information'
                          : 'Quiz Information',
          style: TextStyle(
              color: textColor, fontSize: 21, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final line in lines)
          Chip(
              label: Text(line),
              backgroundColor: color.withValues(alpha: .15),
              side: BorderSide(color: color.withValues(alpha: .5)),
              labelStyle: TextStyle(color: muted, fontWeight: FontWeight.w600)),
      ]),
    ]);
  }

  Widget _activityCard(BuildContext context, int session, bool dark,
      Color color, Color textColor, Color muted) {
    final locked = !state.sync.canOpenSession(session);
    final complete = state.stageCompleted(session, stage.name);
    final label = stage == LearningStage.begin
        ? 'Concept lesson'
        : stage == LearningStage.evoke
            ? 'Interactive simulation'
            : stage == LearningStage.actualize
                ? 'Guided activity'
                : stage == LearningStage.conquer
                    ? 'Game challenge'
                    : 'Quiz';
    return _panel(dark,
        child: InkWell(
          onTap: () => _openActivity(context, session),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(children: [
              Icon(
                  complete
                      ? Icons.check_circle_rounded
                      : locked
                          ? Icons.lock_rounded
                          : Icons.play_circle_fill_rounded,
                  color: complete ? const Color(0xFF0DBB65) : color,
                  size: 32),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Session $session · $label',
                        style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w800)),
                    Text(
                        locked
                            ? state.sync.sessionAccessKnown
                                ? 'Locked by teacher'
                                : 'Connect and sync to check access'
                            : complete
                                ? 'Completed'
                                : stage == LearningStage.begin &&
                                        state.conceptStepForSession(session) > 0
                                    ? '${state.conceptStepForSession(session)} of 10 steps saved'
                                    : 'Open activity',
                        style: TextStyle(color: muted, fontSize: 13)),
                  ])),
              Icon(Icons.chevron_right_rounded, color: color),
            ]),
          ),
        ));
  }
}
