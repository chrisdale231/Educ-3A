import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/app_state.dart';
import '../services/audio_service.dart';
import '../widgets/session_access_gate.dart';
import 'exit.dart';
import 'profile.dart';
import 'settings_screen.dart';
import 'sessions/session1/Actualize_screen.dart';
import 'sessions/session1/concept_screen.dart';
import 'sessions/session1/game_screen.dart';
import 'sessions/session1/quiz_screen.dart';
import 'sessions/session1/simulation_screen.dart';
import 'sessions/session2/home_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state, required this.audio});

  final AppState state;
  final AudioService audio;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _passShownKey = 'session_1_pass_message_shown';
  bool _checkingPass = false;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showPassIfReady());
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) => _showPassIfReady());
    }
  }

  Future<void> _showPassIfReady() async {
    if (!mounted ||
        _checkingPass ||
        ModalRoute.of(context)?.isCurrent != true ||
        widget.state.completedStagesInSession(1) < 5) {
      return;
    }
    _checkingPass = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted ||
          ModalRoute.of(context)?.isCurrent != true ||
          prefs.getBool(_passShownKey) == true) {
        return;
      }
      await prefs.setBool(_passShownKey, true);
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => _SessionOnePassDialog(
          onContinue: () {
            Navigator.of(dialogContext).pop();
            _go(Session2HomeScreen(state: widget.state, audio: widget.audio),
                learning: false);
          },
          onHome: () => Navigator.of(dialogContext).pop(),
        ),
      );
    } finally {
      _checkingPass = false;
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _go(Widget page, {bool learning = true}) async {
    widget.audio.effect('tap');
    widget.audio.syncMusic();
    await Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => learning
                ? SessionAccessGate(
                    state: widget.state, sessionNumber: 1, child: page)
                : page));
    if (mounted) _showPassIfReady();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(1)) {
      return lockedSessionScreen(context, 1,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    final background = widget.state.lightMode
        ? 'assets/images/light_mode_background.png'
        : 'assets/images/dark_mode_background.png';

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(background, fit: BoxFit.cover),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      LearnerProfileButton(
                        state: widget.state,
                        audio: widget.audio,
                      ),
                      _ImageIconButton(
                        tooltip: 'Settings',
                        asset: 'assets/images/settings_icon.png',
                        onTap: () => _go(
                            SettingsScreen(
                              state: widget.state,
                              audio: widget.audio,
                            ),
                            learning: false),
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
                          height: 1020,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const _BeaconHomeLogo(),
                                const SizedBox(height: 32),
                                _HomeAssetButton(
                                  semanticsLabel: 'Begin, Concept',
                                  asset:
                                      'assets/images/Glowing Begin pill button-2.png',
                                  onTap: () => _go(
                                    ConceptScreen(state: widget.state),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _HomeAssetButton(
                                  semanticsLabel: 'Evoke, Simulation',
                                  asset:
                                      'assets/images/Evoke luminous icy-blue button-1.png',
                                  onTap: () => _go(
                                    SimulationScreen(
                                      state: widget.state,
                                      audio: widget.audio,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _HomeAssetButton(
                                  semanticsLabel: 'Actualize',
                                  asset:
                                      'assets/images/Glowing Actualize Button.png',
                                  onTap: () => _go(
                                    ActualizeScreen(
                                      state: widget.state,
                                      audio: widget.audio,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _HomeAssetButton(
                                  semanticsLabel: 'Own, Quiz',
                                  asset:
                                      'assets/images/Glowing Own pill button-3.png',
                                  onTap: () => _go(QuizScreen(
                                    state: widget.state,
                                    audio: widget.audio,
                                  )),
                                ),
                                const SizedBox(height: 8),
                                _HomeAssetButton(
                                  semanticsLabel: 'Conquer, Game',
                                  asset:
                                      'assets/images/Conquer glowing icy-blue button-4.png',
                                  onTap: () => _go(GameScreen(
                                    state: widget.state,
                                    audio: widget.audio,
                                  )),
                                ),
                                const SizedBox(height: 8),
                                _HomeAssetButton(
                                  semanticsLabel: 'Exit',
                                  asset: 'assets/images/exit_button.png',
                                  onTap: () => requestAppExit(
                                    context,
                                    widget.audio,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionOnePassDialog extends StatelessWidget {
  const _SessionOnePassDialog({required this.onContinue, required this.onHome});

  final VoidCallback onContinue;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: const Color(0xFF02D8F5), width: 3),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE2F8FF),
                  Color(0xFFF9FDFF),
                  Color(0xFFC9EDFF)
                ],
              ),
              boxShadow: const [
                BoxShadow(color: Color(0x990061A8), blurRadius: 24)
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Image.asset(
                    'assets/images/Glossy green success checkmark icon-24.png',
                    width: 110,
                    height: 110,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 8),
                  Image.asset(
                    'assets/images/Golden star scientist mascot with goggles-8.png',
                    width: 105,
                    height: 110,
                    fit: BoxFit.contain,
                  ),
                ]),
                const SizedBox(height: 12),
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Session 1 Passed!',
                      style: TextStyle(
                          color: Color(0xFF0554B7),
                          fontSize: 34,
                          fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 16),
                const Text(
                    'Great work! You completed\nSession 1: Fluid Properties.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Color(0xFF123B87),
                        fontSize: 21,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                const Text('Session 2 is ready for you.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF2763B2), fontSize: 19)),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: const LinearGradient(
                          colors: [Color(0xFF00C9ED), Color(0xFF0860EB)]),
                    ),
                    child: TextButton.icon(
                      onPressed: onContinue,
                      icon: const Icon(Icons.arrow_forward_rounded,
                          color: Colors.white),
                      label: const Text('Continue to Session 2',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900)),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: onHome,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFE9FCFF),
                      side:
                          const BorderSide(color: Color(0xFF00CBE9), width: 2),
                    ),
                    child: const Text('Back to Home',
                        style: TextStyle(
                            color: Color(0xFF094A9D),
                            fontSize: 18,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
}

class _BeaconHomeLogo extends StatelessWidget {
  const _BeaconHomeLogo();

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/images/home_screen_logo.png',
        height: 280,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
}

class _ImageIconButton extends StatefulWidget {
  const _ImageIconButton({
    required this.tooltip,
    required this.asset,
    required this.onTap,
  });

  final String tooltip;
  final String asset;
  final VoidCallback onTap;

  @override
  State<_ImageIconButton> createState() => _ImageIconButtonState();
}

class _ImageIconButtonState extends State<_ImageIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.tooltip,
        child: Tooltip(
          message: widget.tooltip,
          child: GestureDetector(
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            child: AnimatedScale(
              scale: _pressed ? 1.1 : 1,
              duration: const Duration(milliseconds: 110),
              child: Image.asset(
                widget.asset,
                width: 66,
                height: 66,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      );
}

class _HomeAssetButton extends StatefulWidget {
  const _HomeAssetButton({
    required this.semanticsLabel,
    required this.asset,
    required this.onTap,
  });

  final String semanticsLabel;
  final String asset;
  final VoidCallback onTap;

  @override
  State<_HomeAssetButton> createState() => _HomeAssetButtonState();
}

class _HomeAssetButtonState extends State<_HomeAssetButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.semanticsLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 1.035 : 1,
            duration: const Duration(milliseconds: 110),
            curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: AspectRatio(
                  aspectRatio: 3,
                  child: Image.asset(
                    widget.asset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
