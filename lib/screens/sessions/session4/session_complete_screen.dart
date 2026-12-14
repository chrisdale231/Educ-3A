import 'package:flutter/material.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../session1/sessions.dart';

/// A read-only view of the five recorded Session 4 stage completions.
class Session4CompleteScreen extends StatelessWidget {
  const Session4CompleteScreen(
      {super.key, required this.state, required this.audio});

  final AppState state;
  final AudioService audio;

  String _tr(String en, String tl, String ceb) => switch (state.languageCode) {
        'tl' => tl,
        'ceb' => ceb,
        _ => en,
      };

  void _sessions(BuildContext context) {
    audio.effect('tap');
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
          builder: (_) => SessionsScreen(state: state, audio: audio)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final dark = !state.lightMode;
          final ink = dark ? Colors.white : const Color(0xFF09135E);
          final completed = state.completedStagesInSession(4);
          return Scaffold(
            backgroundColor:
                dark ? const Color(0xFF052447) : const Color(0xFFB9F6FF),
            body: Stack(children: [
              Positioned.fill(
                  child: Image.asset(
                dark
                    ? 'assets/images/dark_mode_background.png'
                    : 'assets/images/light_mode_background.png',
                fit: BoxFit.cover,
              )),
              SafeArea(child: LayoutBuilder(builder: (context, constraints) {
                final narrow = constraints.maxWidth < 490;
                return Center(
                    child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Column(children: [
                      Row(children: [
                        IconButton.filledTonal(
                          key: const ValueKey('s4-complete-back'),
                          tooltip: _tr('Back', 'Bumalik', 'Balik'),
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const Spacer(),
                        _panel(
                          dark: dark,
                          expand: false,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                            key: const ValueKey('s4-complete-language'),
                            value: state.languageCode,
                            dropdownColor:
                                dark ? const Color(0xFF15345B) : Colors.white,
                            style: TextStyle(
                                color: ink,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                            items: const [
                              DropdownMenuItem(
                                  value: 'en', child: Text('English')),
                              DropdownMenuItem(
                                  value: 'tl', child: Text('Tagalog')),
                              DropdownMenuItem(
                                  value: 'ceb', child: Text('Bisaya')),
                            ],
                            onChanged: (value) {
                              if (value != null) state.setLanguage(value);
                            },
                          )),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      _bluePill('SESSION 4 • NAVIGATE', size: narrow ? 21 : 28),
                      const SizedBox(height: 6),
                      Text(
                          _tr(
                              'Physics of Fluids • Grade 11',
                              'Pisika ng mga Fluid • Baitang 11',
                              'Pisika sa mga Fluid • Grade 11'),
                          style: TextStyle(
                              color: ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 14),
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                                'assets/images/Golden star scientist mascot with goggles-8.png',
                                width: narrow ? 108 : 155,
                                height: narrow ? 138 : 180,
                                fit: BoxFit.contain),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(
                                    _tr(
                                        'Session 4 Completed!',
                                        'Natapos na ang Session 4!',
                                        'Nahuman na ang Session 4!'),
                                    key: const ValueKey('s4-complete-title'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: ink,
                                        fontSize: narrow ? 32 : 48,
                                        fontWeight: FontWeight.w900,
                                        height: 1.03))),
                          ]),
                      const SizedBox(height: 6),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final stage in AppState.stages)
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  child: Icon(
                                    state.stageCompleted(4, stage)
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    key: ValueKey('s4-star-$stage'),
                                    size: narrow ? 45 : 60,
                                    color: state.stageCompleted(4, stage)
                                        ? const Color(0xFFFFC400)
                                        : Colors.blueGrey,
                                    shadows: const [
                                      Shadow(
                                          color: Colors.orange, blurRadius: 5)
                                    ],
                                  ))
                          ]),
                      const SizedBox(height: 4),
                      _bluePill(
                          _tr(
                              'Progress: $completed/5',
                              'Progreso: $completed/5',
                              'Progreso: $completed/5'),
                          size: 23,
                          key: const ValueKey('s4-complete-progress')),
                      const SizedBox(height: 18),
                      _panel(
                          dark: dark,
                          child: Text(
                              _tr(
                                  'Great job! You analyzed how mass, volume, and density influence floating behavior!',
                                  'Magaling! Nasuri mo kung paano nakaaapekto ang mass, volume, at density sa paglutang o paglubog ng mga bagay!',
                                  'Maayo kaayo! Nasusi nimo kung giunsa sa mass, volume, ug density pag-apekto sa paglutaw o paglubog sa mga butang!'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: ink,
                                  fontSize: narrow ? 20 : 24,
                                  fontWeight: FontWeight.w800))),
                      const SizedBox(height: 18),
                      if (narrow)
                        Column(children: [
                          _summaryCard(dark, ink, 1),
                          const SizedBox(height: 9),
                          _summaryCard(dark, ink, 2),
                          const SizedBox(height: 9),
                          _summaryCard(dark, ink, 3),
                        ])
                      else
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 1; i <= 3; i++)
                                Expanded(
                                    child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        child: _summaryCard(dark, ink, i))),
                            ]),
                      const SizedBox(height: 18),
                      _timeline(dark, ink),
                      const SizedBox(height: 18),
                      SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            key: const ValueKey('s4-navigate-sessions'),
                            onPressed: () => _sessions(context),
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(Icons.arrow_forward_rounded,
                                size: 30),
                            label: Text(
                                _tr(
                                    'Navigate another Session',
                                    'Pumunta sa Ibang Session',
                                    'Adto sa Laing Session'),
                                textAlign: TextAlign.center),
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: const Color(0xFF0069DE),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 16),
                              textStyle: TextStyle(
                                  fontSize: narrow ? 19 : 25,
                                  fontWeight: FontWeight.w900),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(35),
                                  side: const BorderSide(
                                      color: Colors.cyanAccent, width: 3)),
                            ),
                          )),
                    ]),
                  ),
                ));
              })),
            ]),
          );
        },
      );

  Widget _bluePill(String label, {double size = 20, Key? key}) => Container(
        key: key,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [
            Color(0xFF00CCED),
            Color(0xFF0075CE),
            Color(0xFF003B9F)
          ]),
          borderRadius: BorderRadius.circular(36),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(
                color: Color(0x77006DC5), blurRadius: 9, offset: Offset(0, 4))
          ],
        ),
        child: Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white,
                fontSize: size,
                fontWeight: FontWeight.w900)),
      );

  Widget _panel(
          {required bool dark,
          required Widget child,
          bool expand = true,
          EdgeInsetsGeometry padding = const EdgeInsets.all(12)}) =>
      Container(
        width: expand ? double.infinity : null,
        padding: padding,
        decoration: BoxDecoration(
          color: dark ? const Color(0xE810345B) : const Color(0xDDF2FCFF),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x440098CE), blurRadius: 8, offset: Offset(0, 4))
          ],
        ),
        child: child,
      );

  Widget _summaryCard(bool dark, Color ink, int card) {
    final title = switch (card) {
      1 => _tr('Mass & volume → density', 'Mass at volume → density',
          'Mass ug volume → density'),
      2 => _tr(
          'Compare object and fluid densities',
          'Ihambing ang density ng bagay at fluid',
          'Ikumpara ang density sa butang ug fluid'),
      _ => _tr('Predict float or sink', 'Hulaan kung lulutang o lulubog',
          'Tag-ana kung molutaw o molubog'),
    };
    return _panel(
        dark: dark,
        child: Column(children: [
          SizedBox(
              height: 92,
              child: switch (card) {
                1 =>
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.scale_rounded, size: 57, color: ink),
                    const SizedBox(width: 6),
                    Image.asset('assets/images/concept/cube_icon.png',
                        width: 64, fit: BoxFit.contain),
                  ]),
                2 =>
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Image.asset('assets/images/concept/sinking_rock_beaker.png',
                        width: 64, fit: BoxFit.contain),
                    Image.asset(
                        'assets/images/concept/floating_block_beaker.png',
                        width: 64,
                        fit: BoxFit.contain),
                  ]),
                _ => Image.asset(
                    'assets/images/concept/floating_and_sinking_tank.png',
                    fit: BoxFit.contain),
              }),
          if (card == 1)
            Text('ρ = m / V',
                style: TextStyle(
                    color: ink,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic)),
          const SizedBox(height: 5),
          Text(title,
              key: ValueKey('s4-summary-$card'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: ink, fontSize: 17, fontWeight: FontWeight.w800)),
        ]));
  }

  Widget _timeline(bool dark, Color ink) => _panel(
      dark: dark,
      child: Column(children: [
        Row(children: [
          for (var session = 1; session <= 4; session++) ...[
            Icon(
              state.completedStagesInSession(session) == AppState.stages.length
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              key: ValueKey('s4-session-$session-status'),
              size: 32,
              color: state.completedStagesInSession(session) ==
                      AppState.stages.length
                  ? (session == 4 ? Colors.blue : Colors.green)
                  : Colors.blueGrey,
            ),
            if (session < 4)
              Expanded(
                  child: Container(
                key: ValueKey('s4-connector-$session'),
                height: 4,
                color: state.completedStagesInSession(session) ==
                            AppState.stages.length &&
                        state.completedStagesInSession(session + 1) ==
                            AppState.stages.length
                    ? Colors.green
                    : Colors.blueGrey.shade300,
              )),
          ],
        ]),
        const SizedBox(height: 4),
        Row(children: [
          for (var session = 1; session <= 4; session++)
            Expanded(
                child: Text('Session $session',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: ink,
                        fontWeight: FontWeight.bold,
                        fontSize: 13))),
        ]),
      ]));
}
