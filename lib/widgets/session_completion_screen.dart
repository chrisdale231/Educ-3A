import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/sessions/session1/sessions.dart';
import '../services/app_state.dart';
import '../services/audio_service.dart';
import 'fluid_ui.dart';
import 'session_access_gate.dart';
import 'session_stage_progress.dart';

class SessionCompletionScreen extends StatefulWidget {
  const SessionCompletionScreen(
      {super.key,
      required this.sessionNumber,
      required this.gameTotal,
      required this.quizTotal,
      required this.state,
      required this.audio});
  final int sessionNumber;
  final int gameTotal;
  final int quizTotal;
  final AppState state;
  final AudioService audio;
  @override
  State<SessionCompletionScreen> createState() =>
      _SessionCompletionScreenState();
}

class _SessionCompletionScreenState extends State<SessionCompletionScreen> {
  Map<String, bool> progress = {};
  int? gameScore;
  int? quizScore;
  List<int?> quizSetScores = [];
  String tr(String en, String tl, String ceb) =>
      widget.state.languageCode == 'tl'
          ? tl
          : widget.state.languageCode == 'ceb'
              ? ceb
              : en;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = await SessionStageProgress.load(widget.sessionNumber);
    final ownSet =
        prefs.getInt('session_${widget.sessionNumber}_own_selected_set') ?? 0;
    if (mounted) {
      setState(() {
        progress = completed;
        gameScore =
            prefs.getInt('session_${widget.sessionNumber}_game_set0_score');
        quizScore = prefs
            .getInt('session_${widget.sessionNumber}_own_set${ownSet}_score');
        if (widget.sessionNumber == 6) {
          quizSetScores = [
            for (var set = 0; set < 5; set++)
              prefs.getInt('session_6_own_set${set}_score')
          ];
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(widget.sessionNumber)) {
      return lockedSessionScreen(context, widget.sessionNumber,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    final completed = progress.values.where((value) => value).length;
    final next = [
      for (var i = widget.sessionNumber + 1; i <= 8; i++)
        if (widget.state.sync.canOpenSession(i)) i
    ].firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('NAVIGATE')),
      body: FluidBackdrop(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FluidCard(
              child: Column(children: [
            Text(
                '${tr('Session', 'Sesyon', 'Sesyon')} ${widget.sessionNumber} ${completed == 5 ? tr('Completed!', 'Natapos!', 'Nahuman!') : tr('Progress', 'Pag-unlad', 'Pag-uswag')}',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(
                '$completed / 5 ${tr('activities complete', 'aktibidad ang natapos', 'ka kalihokan ang nahuman')}',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: completed / 5),
            const SizedBox(height: 16),
            Text(
                'CONQUER: ${gameScore == null ? tr('Not completed', 'Hindi pa tapos', 'Wala pa mahuman') : '$gameScore / ${widget.gameTotal}'}'),
            Text(
                'OWN: ${quizScore == null ? tr('Not completed', 'Hindi pa tapos', 'Wala pa mahuman') : '$quizScore / ${widget.quizTotal}'}'),
            if (widget.sessionNumber == 6)
              for (var set = 0; set < quizSetScores.length; set++)
                Text(
                    '${tr('Quiz set', 'Quiz set', 'Quiz set')} ${set + 1}: ${quizSetScores[set] == null ? '-' : '${quizSetScores[set]} / 10'}'),
            Text(
                '${tr('Stars earned', 'Nakitang bituin', 'Nakuha nga bituon')}: —'),
            const SizedBox(height: 16),
            FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(tr('Back to Session', 'Bumalik sa Sesyon',
                    'Balik sa Sesyon'))),
            if (next != null)
              Text(
                  '${tr('Next accessible session', 'Susunod na bukas na sesyon', 'Sunod nga maablihan nga sesyon')}: $next'),
            OutlinedButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => SessionsScreen(
                            state: widget.state, audio: widget.audio))),
                child: Text(tr('Choose Another Session',
                    'Pumili ng Ibang Sesyon', 'Pili og Laing Sesyon'))),
          ])),
        ]),
      ))),
    );
  }
}
