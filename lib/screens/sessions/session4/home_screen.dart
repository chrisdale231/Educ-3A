import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_access_gate.dart';
import '../../profile.dart';
import '../../settings_screen.dart';
import 'actualize_screen.dart';
import 'concept_screen.dart';
import 'game_screen.dart';
import 'quiz_screen.dart';
import 'session_complete_screen.dart';
import 'simulation_screen.dart';

/// The six buttons match the approved portrait menu. Educational progress
/// still follows BEGIN → EVOKE → ACTUALIZE → CONQUER → OWN.
class Session4HomeScreen extends StatefulWidget {
  const Session4HomeScreen(
      {super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;

  @override
  State<Session4HomeScreen> createState() => _Session4HomeScreenState();
}

class _Session4HomeScreenState extends State<Session4HomeScreen> {
  bool _checkingCompletion = false;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkCompletion());
  }

  Future<void> _checkCompletion() async {
    if (_checkingCompletion ||
        !mounted ||
        !widget.state.sync.canOpenSession(4) ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _checkingCompletion = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (widget.state.completedStagesInSession(4) != AppState.stages.length) {
        await prefs.remove('session_4_completion_shown');
        return;
      }
      if (prefs.getBool('session_4_completion_shown') == true) {
        return;
      }
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        await prefs.setBool('session_4_completion_shown', true);
      }
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        _showCompletion();
      }
    } finally {
      _checkingCompletion = false;
    }
  }

  void _showCompletion() {
    if (!mounted ||
        !widget.state.sync.canOpenSession(4) ||
        widget.state.completedStagesInSession(4) != AppState.stages.length) {
      return;
    }
    Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) =>
              Session4CompleteScreen(state: widget.state, audio: widget.audio),
        ));
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _open(Widget page) async {
    if (!widget.state.sync.canOpenSession(4)) return;
    widget.audio.effect('tap');
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SessionAccessGate(
          state: widget.state,
          sessionNumber: 4,
          child: page,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
      await _checkCompletion();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(4)) {
      return lockedSessionScreen(context, 4,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    final background = widget.state.lightMode
        ? 'assets/images/light_mode_background.png'
        : 'assets/images/dark_mode_background.png';
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Image.asset(background, fit: BoxFit.cover),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LearnerProfileButton(
                    state: widget.state,
                    audio: widget.audio,
                  ),
                  Semantics(
                    button: true,
                    label: 'Settings',
                    child: IconButton(
                      tooltip: 'Settings',
                      icon: SizedBox(
                        width: 56,
                        height: 56,
                        child: Image.asset(
                          'assets/images/settings_icon.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      iconSize: 56,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => SettingsScreen(
                            state: widget.state,
                            audio: widget.audio,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.state.completedStagesInSession(4) ==
                AppState.stages.length)
              TextButton.icon(
                key: const ValueKey('s4-view-completion'),
                onPressed: _showCompletion,
                icon: const Icon(Icons.verified_rounded),
                label: Text(switch (widget.state.languageCode) {
                  'tl' => 'Tingnan ang Pagkumpleto',
                  'ceb' => 'Tan-awa ang Pagkahuman',
                  _ => 'View Completion',
                }),
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 470),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 430,
                      height: 1000,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Image.asset(
                              'assets/images/home_screen_logo.png',
                              height: 278,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                            _HomeButton(
                              label: 'Begin',
                              asset:
                                  'assets/images/Glowing Begin pill button-2.png',
                              onTap: () => _open(ConceptScreen(
                                  state: widget.state, audio: widget.audio)),
                            ),
                            _HomeButton(
                              label: 'Evoke',
                              asset:
                                  'assets/images/Evoke luminous icy-blue button-1.png',
                              onTap: () => _open(SimulationScreen(
                                  state: widget.state, audio: widget.audio)),
                            ),
                            _HomeButton(
                              label: 'Actualize',
                              asset:
                                  'assets/images/Glowing Actualize Button.png',
                              onTap: () => _open(ActualizeScreen(
                                  state: widget.state, audio: widget.audio)),
                            ),
                            _HomeButton(
                              label: 'Own',
                              asset:
                                  'assets/images/Glowing Own pill button-3.png',
                              onTap: () => _open(QuizScreen(
                                  state: widget.state, audio: widget.audio)),
                            ),
                            _HomeButton(
                              label: 'Conquer',
                              asset:
                                  'assets/images/Conquer glowing icy-blue button-4.png',
                              onTap: () => _open(GameScreen(
                                  state: widget.state, audio: widget.audio)),
                            ),
                            _HomeButton(
                              label: 'Exit',
                              asset: 'assets/images/exit_button.png',
                              onTap: () => Navigator.maybePop(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _HomeButton extends StatefulWidget {
  const _HomeButton(
      {required this.label, required this.asset, required this.onTap});
  final String label;
  final String asset;
  final VoidCallback onTap;

  @override
  State<_HomeButton> createState() => _HomeButtonState();
}

class _HomeButtonState extends State<_HomeButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => pressed = true),
          onTapUp: (_) => setState(() => pressed = false),
          onTapCancel: () => setState(() => pressed = false),
          child: AnimatedScale(
            scale: pressed ? 1.035 : 1,
            duration: const Duration(milliseconds: 110),
            child: SizedBox(
              width: 320,
              height: 105,
              child: Image.asset(widget.asset,
                  fit: BoxFit.contain, filterQuality: FilterQuality.high),
            ),
          ),
        ),
      );
}
