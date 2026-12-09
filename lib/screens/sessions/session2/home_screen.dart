import 'package:flutter/material.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_access_gate.dart';
import '../../profile.dart';
import '../../settings_screen.dart';
import 'actualize_screen.dart';
import 'concept_screen.dart';
import 'game_screen.dart';
import 'quiz_screen.dart';
import 'simulation_screen.dart';

/// The six buttons match the approved portrait menu. Educational progress
/// still follows BEGIN → EVOKE → ACTUALIZE → CONQUER → OWN.
class Session2HomeScreen extends StatefulWidget {
  const Session2HomeScreen(
      {super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;

  @override
  State<Session2HomeScreen> createState() => _Session2HomeScreenState();
}

class _Session2HomeScreenState extends State<Session2HomeScreen> {
  @override
  void initState() {
    super.initState();
    widget.state.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    super.dispose();
  }

  void _open(Widget page) {
    if (!widget.state.sync.canOpenSession(2)) return;
    widget.audio.effect('tap');
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SessionAccessGate(
          state: widget.state,
          sessionNumber: 2,
          child: page,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(2)) {
      return lockedSessionScreen(context, 2,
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
                    child: SizedBox(
                      width: 66,
                      height: 66,
                      child: IconButton(
                        tooltip: 'Settings',
                        padding: EdgeInsets.zero,
                        icon: Image.asset(
                          'assets/images/settings_icon.png',
                          width: 66,
                          height: 66,
                          fit: BoxFit.contain,
                        ),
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
                  ),
                ],
              ),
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
                              onTap: () =>
                                  _open(ConceptScreen(state: widget.state)),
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
