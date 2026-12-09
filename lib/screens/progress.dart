import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../services/audio_service.dart';
import '../widgets/session_access_gate.dart';
import 'progress/begin_details_screen.dart';
import 'progress/evoke_details_screen.dart';
import 'progress/actualize_details_screen.dart';
import 'progress/conquer_details_screen.dart';
import 'progress/own_details_screen.dart';
import 'home_screen.dart';
import 'sessions/session2/home_screen.dart';
import 'sessions/session3/home_screen.dart';
import 'sessions/session4/home_screen.dart';
import 'sessions/session5/home_screen.dart';
import 'sessions/session6/home_screen.dart';
import 'sessions/session7/home_screen.dart';
import 'sessions/session8/home_screen.dart';
import 'sessions.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.state, required this.audio});

  final AppState state;
  final AudioService audio;

  void _openStage(BuildContext context, Widget details) {
    audio.effect('tap');
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => details));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final dark = !state.lightMode;
        final unlocked = state.multipleChoiceUnlockedLevel.clamp(1, 5);
        final overall = state.overallProgress * 100;
        final fg = dark ? Colors.white : const Color(0xFF071747);
        final secondary =
            dark ? const Color(0xFFB9D9FF) : const Color(0xFF45689E);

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
              child: LayoutBuilder(
                builder: (context, constraints) => ListView(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 34),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 940),
                        child: Column(
                          children: [
                            _Header(
                              dark: dark,
                              onBack: () {
                                audio.effect('tap');
                                Navigator.pop(context);
                              },
                              onTheme: () {
                                audio.effect('tap');
                                state.setLightMode(!state.lightMode);
                              },
                            ),
                            const SizedBox(height: 8),
                            _Hero(dark: dark),
                            const SizedBox(height: 14),
                            _OverviewCard(
                              dark: dark,
                              overall: overall,
                              foreground: fg,
                              secondary: secondary,
                              completedSessions: state.completedSessions,
                              quizzesPassed: null,
                              simulationTasks: state.simulationTasksDone,
                              gameChallenges: state.gameChallengesCleared,
                            ),
                            const SizedBox(height: 16),
                            _StageCards(
                              dark: dark,
                              onBegin: () => _openStage(
                                  context,
                                  BeginDetailsScreen(
                                      state: state, audio: audio)),
                              onEvoke: () => _openStage(
                                  context,
                                  EvokeDetailsScreen(
                                      state: state, audio: audio)),
                              onActualize: () => _openStage(
                                  context,
                                  ActualizeDetailsScreen(
                                      state: state, audio: audio)),
                              onConquer: () => _openStage(
                                  context,
                                  ConquerDetailsScreen(
                                      state: state, audio: audio)),
                              onOwn: () => _openStage(context,
                                  OwnDetailsScreen(state: state, audio: audio)),
                            ),
                            const SizedBox(height: 16),
                            _LearningSets(
                              dark: dark,
                              unlocked: unlocked,
                              state: state,
                              audio: audio,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(
      {required this.dark, required this.onBack, required this.onTheme});
  final bool dark;
  final VoidCallback onBack;
  final VoidCallback onTheme;
  @override
  Widget build(BuildContext context) => Row(children: [
        _GlassIcon(
            dark: dark,
            onTap: onBack,
            icon: Icons.arrow_back_rounded,
            size: 58),
        const SizedBox(width: 14),
        Expanded(
            child: Text('My Progress',
                style: TextStyle(
                    color: dark ? Colors.white : const Color(0xFF060B3E),
                    fontSize: 34,
                    fontWeight: FontWeight.w900))),
        _ThemePill(dark: dark, onTap: onTheme),
      ]);
}

class _ThemePill extends StatelessWidget {
  const _ThemePill({required this.dark, required this.onTap});
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: 92,
          height: 46,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: dark ? const Color(0xCC071945) : const Color(0xEFFFFFFF),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFF62CFFF), width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x5500AEEF), blurRadius: 10)
            ],
          ),
          child: Stack(
            children: [
              AnimatedAlign(
                duration: const Duration(milliseconds: 240),
                alignment: dark ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dark ? const Color(0xFF6E36F5) : Colors.white,
                    boxShadow: const [
                      BoxShadow(color: Color(0x6600C8FF), blurRadius: 8)
                    ],
                  ),
                ),
              ),
              const Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                      width: 36,
                      child: Icon(Icons.light_mode_rounded,
                          color: Color(0xFFFFC400), size: 23))),
              const Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                      width: 36,
                      child: Icon(Icons.dark_mode_rounded,
                          color: Color(0xFF7EA5FF), size: 22))),
            ],
          ),
        ),
      );
}

class _GlassIcon extends StatelessWidget {
  const _GlassIcon(
      {required this.dark,
      required this.onTap,
      required this.icon,
      required this.size});
  final bool dark;
  final VoidCallback onTap;
  final IconData icon;
  final double size;
  @override
  Widget build(BuildContext context) => Material(
      color: Colors.transparent,
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(size),
          child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      dark ? const Color(0xCC082B67) : const Color(0xDDF6FCFF),
                  border: Border.all(color: const Color(0xFF54CFFF), width: 2),
                  boxShadow: const [
                    BoxShadow(color: Color(0x5500AEEF), blurRadius: 12)
                  ]),
              child: Icon(icon,
                  color: dark ? Colors.white : const Color(0xFF071747),
                  size: size * .55))));
}

class _Hero extends StatelessWidget {
  const _Hero({required this.dark});
  final bool dark;
  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        return SizedBox(
            height: compact ? 160 : 150,
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                    Text('KEEP LEARNING.\nGO FURTHER.',
                        style: TextStyle(
                            color:
                                dark ? Colors.white : const Color(0xFF071747),
                            fontSize: compact ? 22 : 27,
                            height: .95,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 9),
                    Text('Your journey in Senior High starts here.',
                        style: TextStyle(
                            color: dark
                                ? const Color(0xFFB9E4FF)
                                : const Color(0xFF45689E),
                            fontSize: compact ? 14 : 17,
                            fontWeight: FontWeight.w600))
                  ])),
              Image.asset('assets/images/progress_header_cap.png',
                  width: compact ? constraints.maxWidth * .34 : 190,
                  height: 150,
                  fit: BoxFit.contain),
            ]));
      });
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard(
      {required this.dark,
      required this.overall,
      required this.foreground,
      required this.secondary,
      required this.completedSessions,
      required this.quizzesPassed,
      required this.simulationTasks,
      required this.gameChallenges});
  final bool dark;
  final double overall;
  final int completedSessions, simulationTasks, gameChallenges;
  final int? quizzesPassed;
  final Color foreground, secondary;
  @override
  Widget build(BuildContext context) => _Panel(
      dark: dark,
      child: Column(children: [
        Row(children: [
          SizedBox(
              width: 150,
              height: 150,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox(
                    width: 132,
                    height: 132,
                    child: CircularProgressIndicator(
                        value: overall / 100,
                        strokeWidth: 15,
                        backgroundColor: dark
                            ? const Color(0xFF183363)
                            : const Color(0xFFD7E7F4),
                        valueColor:
                            const AlwaysStoppedAnimation(Color(0xFF12CFF2)))),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(
                      overall % 1 == 0
                          ? '${overall.round()}%'
                          : '${overall.toStringAsFixed(1)}%',
                      style: TextStyle(
                          color: foreground,
                          fontSize: 35,
                          fontWeight: FontWeight.w900)),
                  Text('Overall\nCompletion',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: secondary,
                          height: 1.05,
                          fontWeight: FontWeight.w700))
                ])
              ])),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text("You're Making Great Progress!",
                    style: TextStyle(
                        color: foreground,
                        fontSize: 22,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 7),
                Text(
                    'Stay consistent. Every effort brings you closer to your goals.',
                    style:
                        TextStyle(color: secondary, fontSize: 16, height: 1.2)),
                const SizedBox(height: 14),
                ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                        value: overall / 100,
                        minHeight: 18,
                        backgroundColor: dark
                            ? const Color(0xFF102852)
                            : const Color(0xFFD5E6F5),
                        valueColor:
                            const AlwaysStoppedAnimation(Color(0xFF16CDEA))))
              ]))
        ]),
        const SizedBox(height: 16),
        _MetricsImagePanel(
          dark: dark,
          values: [
            '$completedSessions',
            quizzesPassed?.toString() ?? '—',
            '$simulationTasks',
            '$gameChallenges'
          ],
        ),
      ]));
}

class _Panel extends StatelessWidget {
  const _Panel({required this.dark, required this.child});
  final bool dark;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: dark ? const Color(0xE60A214E) : const Color(0xEFFFFFFF),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFF55CFFF), width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x440087D4), blurRadius: 18)
          ]),
      child: child);
}

class _MetricsImagePanel extends StatelessWidget {
  const _MetricsImagePanel({required this.dark, required this.values});

  final bool dark;
  final List<String> values;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxWidth / 3;
          return SizedBox(
            width: constraints.maxWidth,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  dark
                      ? 'assets/images/Glowing dark-blue rounded UI panel.png'
                      : 'assets/images/Crisp Four-Metric Progress Dashboard.png',
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: height * .47,
                  child: Row(
                    children: values
                        .map(
                          (value) => Expanded(
                            child: Text(
                              value,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: dark
                                    ? Colors.white
                                    : const Color(0xFF071747),
                                fontSize: (constraints.maxWidth * .038)
                                    .clamp(16.0, 30.0),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _StageCards extends StatelessWidget {
  const _StageCards({
    required this.dark,
    required this.onBegin,
    required this.onEvoke,
    required this.onActualize,
    required this.onConquer,
    required this.onOwn,
  });

  final bool dark;
  final VoidCallback onBegin, onEvoke, onActualize, onConquer, onOwn;

  @override
  Widget build(BuildContext context) => Column(children: [
        Row(children: [
          Expanded(
              child: _StageCard(name: 'Begin', dark: dark, onTap: onBegin)),
          const SizedBox(width: 8),
          Expanded(
              child: _StageCard(name: 'Evoke', dark: dark, onTap: onEvoke)),
          const SizedBox(width: 8),
          Expanded(
              child: _StageCard(
                  name: 'Actualize', dark: dark, onTap: onActualize)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
              child: _StageCard(name: 'Conquer', dark: dark, onTap: onConquer)),
          const SizedBox(width: 8),
          Expanded(child: _StageCard(name: 'Own', dark: dark, onTap: onOwn)),
        ]),
      ]);
}

class _StageCard extends StatelessWidget {
  const _StageCard(
      {required this.name, required this.dark, required this.onTap});

  final String name;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final assetName = name.toLowerCase();
          return AspectRatio(
            aspectRatio: 2 / 3,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset(
                'assets/progress_cards/${dark ? 'dark' : 'light'}/$assetName.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                semanticLabel: '$name learning stage',
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: width * .48,
                child: Semantics(
                  button: true,
                  label: 'View $name details',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: width * .08),
                        child: Image.asset(
                          name == 'Own'
                              ? 'assets/images/Neon purple View Details button-7.png'
                              : 'assets/images/Glossy blue View Details button-6.png',
                          width: width * .88,
                          height: width * .30,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ]),
          );
        },
      );
}

class _LearningSets extends StatelessWidget {
  const _LearningSets({
    required this.dark,
    required this.unlocked,
    required this.state,
    required this.audio,
  });

  final bool dark;
  final int unlocked;
  final AppState state;
  final AudioService audio;

  static const _titles = [
    'Introduction to Concepts',
    'Key Theories and Models',
    'Applications and Examples',
    'Practice and Problem Solving',
    'Advanced Exploration',
    'Real-World Connections',
    'Integrated Activities',
    'Review and Assessment',
  ];

  @override
  Widget build(BuildContext context) => _Panel(
        dark: dark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Image.asset('assets/images/progress_sessions_icon.png',
                  width: 52, height: 52),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Learning Sessions',
                  style: TextStyle(
                    color: dark ? Colors.white : const Color(0xFF071747),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 230,
                childAspectRatio: 1.82,
                crossAxisSpacing: 9,
                mainAxisSpacing: 9,
              ),
              itemCount: 3,
              itemBuilder: (context, index) {
                final sessionIndex = index;
                final available = state.sync.canOpenSession(sessionIndex + 1);
                final sessionNumber = sessionIndex + 1;
                final teacherLocked = !state.sync.canOpenSession(sessionNumber);
                final paddedNumber = sessionNumber.toString().padLeft(2, '0');
                final cardAsset =
                    'assets/images/session_${paddedNumber}_${dark ? 'dark' : 'light'}.png';
                final progress = state.sessionProgress(sessionNumber);

                return _AnimatedSessionCard(
                  available: available,
                  teacherLocked: teacherLocked,
                  semanticLabel: teacherLocked
                      ? state.sync.sessionAccessKnown
                          ? 'Session $sessionNumber, locked by teacher'
                          : 'Session $sessionNumber, access not synchronized'
                      : available
                          ? 'Play Session $sessionNumber, ${_titles[sessionIndex]}'
                          : 'Session $sessionNumber, ${_titles[sessionIndex]}, locked',
                  cardAsset: cardAsset,
                  progress: progress,
                  dark: dark,
                  onTap: () {
                    if (!state.sync.canOpenSession(sessionNumber)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                          state.sync.sessionAccessKnown
                              ? teacherLockedMessage
                              : sessionAccessUnknownMessage,
                        )),
                      );
                      return;
                    }
                    audio.effect('tap');
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => switch (sessionNumber) {
                          1 => HomeScreen(state: state, audio: audio),
                          2 => Session2HomeScreen(state: state, audio: audio),
                          3 => Session3HomeScreen(state: state, audio: audio),
                          4 => Session4HomeScreen(state: state, audio: audio),
                          5 => Session5HomeScreen(state: state, audio: audio),
                          6 => Session6HomeScreen(state: state, audio: audio),
                          7 => Session7HomeScreen(state: state, audio: audio),
                          8 => Session8HomeScreen(state: state, audio: audio),
                          _ => SessionsScreen(state: state, audio: audio),
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      );
}

class _AnimatedSessionCard extends StatefulWidget {
  const _AnimatedSessionCard({
    required this.available,
    required this.teacherLocked,
    required this.semanticLabel,
    required this.cardAsset,
    required this.progress,
    required this.dark,
    required this.onTap,
  });

  final bool available;
  final bool teacherLocked;
  final String semanticLabel;
  final String cardAsset;
  final double progress;
  final bool dark;
  final VoidCallback onTap;

  @override
  State<_AnimatedSessionCard> createState() => _AnimatedSessionCardState();
}

class _AnimatedSessionCardState extends State<_AnimatedSessionCard> {
  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (_pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: widget.available,
        enabled: widget.available && !widget.teacherLocked,
        label: widget.semanticLabel,
        child: AnimatedScale(
          scale: _pressed ? 1.05 : 1,
          duration: const Duration(milliseconds: 130),
          curve: _pressed ? Curves.easeOutBack : Curves.easeOutCubic,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.available ? widget.onTap : null,
              onHighlightChanged: widget.available ? _setPressed : null,
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    widget.cardAsset,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.high,
                    excludeFromSemantics: true,
                  ),
                  if (widget.teacherLocked)
                    Positioned.fill(
                        child: Container(
                      color: Colors.white.withValues(alpha: .64),
                      child: const Center(
                          child: Icon(Icons.lock_rounded,
                              color: Color(0xFF7892B2), size: 34)),
                    )),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _SessionProgressPainter(
                        dark: widget.dark,
                        progress: widget.progress,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _SessionProgressPainter extends CustomPainter {
  const _SessionProgressPainter({
    required this.dark,
    required this.progress,
  });

  final bool dark;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final trackRect = Rect.fromLTWH(
      size.width * .31,
      size.height * .77,
      size.width * .54,
      size.height * .075,
    );
    final track = RRect.fromRectAndRadius(
      trackRect,
      Radius.circular(size.height * .04),
    );
    canvas.drawRRect(
      track,
      Paint()..color = dark ? const Color(0xFF2B5D88) : const Color(0xFFB2D3E4),
    );
    canvas.drawRRect(
      track,
      Paint()
        ..color = Colors.white.withValues(alpha: .9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    if (progress > 0) {
      final fillRect = Rect.fromLTWH(
        trackRect.left,
        trackRect.top,
        trackRect.width * progress,
        trackRect.height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          fillRect,
          Radius.circular(size.height * .04),
        ),
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF42D9FF), Color(0xFF0879E8)],
          ).createShader(fillRect),
      );
    }

    final textPainter = TextPainter(
      text: TextSpan(
        text: '${(progress * 100).round()}%',
        style: TextStyle(
          color: dark ? Colors.white : const Color(0xFF07316E),
          fontSize: size.height * .095,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(size.width * .88, size.height * .745),
    );
  }

  @override
  bool shouldRepaint(covariant _SessionProgressPainter oldDelegate) =>
      oldDelegate.dark != dark || oldDelegate.progress != progress;
}
