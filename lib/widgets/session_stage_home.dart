import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../services/audio_service.dart';
import '../screens/profile.dart';
import '../screens/settings_screen.dart';
import 'fluid_ui.dart';
import 'session_access_gate.dart';
import 'session_stage_progress.dart';
import 'session_completion_screen.dart';

class SessionStageHome extends StatefulWidget {
  const SessionStageHome(
      {super.key,
      required this.sessionNumber,
      required this.state,
      required this.audio,
      required this.pages});
  final int sessionNumber;
  final AppState state;
  final AudioService audio;
  final List<Widget> pages;

  @override
  State<SessionStageHome> createState() => _SessionStageHomeState();
}

class _SessionStageHomeState extends State<SessionStageHome> {
  Map<String, bool> progress = {};
  static const stages = ['BEGIN', 'EVOKE', 'ACTUALIZE', 'CONQUER', 'OWN'];
  static const labels = ['Concept', 'Simulation', 'Simulation', 'Game', 'Quiz'];
  static const icons = [
    Icons.menu_book,
    Icons.science,
    Icons.science_outlined,
    Icons.sports_esports,
    Icons.quiz
  ];
  static const buttonAssets = [
    'assets/images/Glowing Begin pill button-2.png',
    'assets/images/Evoke luminous icy-blue button-1.png',
    'assets/images/Glowing Actualize Button.png',
    'assets/images/Conquer glowing icy-blue button-4.png',
    'assets/images/Glowing Own pill button-3.png',
  ];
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
    widget.state.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final value = await SessionStageProgress.load(widget.sessionNumber);
    if (mounted) setState(() => progress = value);
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _open(int index) async {
    if (!widget.state.sync.canOpenSession(widget.sessionNumber)) return;
    widget.audio.effect('tap');
    await Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => SessionAccessGate(
                state: widget.state,
                sessionNumber: widget.sessionNumber,
                child: widget.pages[index])));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(widget.sessionNumber)) {
      return lockedSessionScreen(context, widget.sessionNumber,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    return Scaffold(
      appBar: AppBar(title: Text('SESSION ${widget.sessionNumber}')),
      body: FluidBackdrop(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            LearnerProfileButton(state: widget.state, audio: widget.audio),
            const SizedBox(width: 8),
            Expanded(
                child: Text(
                    widget.state.learnerName.isEmpty
                        ? tr('Learner', 'Mag-aaral', 'Estudyante')
                        : widget.state.learnerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis)),
            DropdownButtonHideUnderline(
                child: DropdownButton<String>(
              value: widget.state.languageCode,
              items: const [
                DropdownMenuItem(value: 'en', child: Text('EN')),
                DropdownMenuItem(value: 'tl', child: Text('TL')),
                DropdownMenuItem(value: 'ceb', child: Text('CEB')),
              ],
              onChanged: (value) {
                if (value != null) widget.state.setLanguage(value);
              },
            )),
            IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => SettingsScreen(
                            state: widget.state, audio: widget.audio)))),
          ]),
          Text('BEACON',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(color: navy, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          for (var i = 0; i < stages.length; i++) ...[
            FluidCard(
                child: Row(children: [
              Icon(icons[i], size: 40, color: sea),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(labels[i],
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(progress[stages[i].toLowerCase()] == true
                      ? tr('Completed', 'Natapos', 'Nahuman')
                      : tr('Ready to learn', 'Handang matuto',
                          'Andam sa pagkat-on'))
                ],
              )),
              Semantics(
                  label: stages[i],
                  button: true,
                  child: InkWell(
                      onTap: () => _open(i),
                      child: Image.asset(buttonAssets[i],
                          width: 120,
                          height: 54,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true))),
            ])),
            const SizedBox(height: 12),
          ],
          if (progress['own'] == true)
            FilledButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => SessionCompletionScreen(
                            sessionNumber: widget.sessionNumber,
                            gameTotal: widget.sessionNumber == 2 ? 10 : 5,
                            quizTotal: 10,
                            state: widget.state,
                            audio: widget.audio))),
                child: const Text('NAVIGATE')),
        ]),
      ))),
    );
  }
}
