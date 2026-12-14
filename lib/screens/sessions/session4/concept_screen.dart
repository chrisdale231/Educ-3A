import 'package:flutter/material.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/fluid_ui.dart';
import '../../../widgets/session_access_gate.dart';
import '../../../widgets/session_stage_progress.dart';
import 'source_concepts.dart';
import 'session4_language_picker.dart';

/// Session 4 BEGIN is a reading lesson; completion never awards a score.
class ConceptScreen extends StatefulWidget {
  const ConceptScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;

  @override
  State<ConceptScreen> createState() => _ConceptScreenState();
}

class _ConceptScreenState extends State<ConceptScreen> {
  static const _slideImages = <String>[
    'assets/session4/begin/Density demo_ floating and sinking blocks-1.png',
    'assets/session4/begin/Same Clay, Different Shapes_ Sink or Float-2.png',
    'assets/session4/begin/Tan block density calculation-4.png',
    'assets/session4/begin/Float, sink, or stay suspended-3.png',
    'assets/session4/begin/Density and buoyancy in three beakers-5.png',
  ];
  static const _imageRatios = <double>[
    1672 / 941,
    1672 / 941,
    1672 / 941,
    2,
    1.5
  ];
  int page = 0;
  final Set<int> viewed = {0};
  bool complete = false;
  bool saving = false;

  String get language => widget.state.languageCode;
  String tr(String en, String tl, String ceb) => language == 'tl'
      ? tl
      : language == 'ceb'
          ? ceb
          : en;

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

  Future<void> _next() async {
    if (saving) return;
    if (page < conceptPages.length - 1) {
      setState(() {
        page++;
        viewed.add(page);
      });
      await widget.state.saveConceptStep(4, page);
      return;
    }
    if (viewed.length != conceptPages.length) return;
    setState(() => saving = true);
    try {
      await SessionStageProgress.complete(4, 'begin', state: widget.state);
      if (mounted) setState(() => complete = true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(4)) {
      return lockedSessionScreen(context, 4,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    final dark = !widget.state.lightMode;
    final ink = dark ? Colors.white : const Color(0xFF07144F);
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(
          child: Image.asset(
            dark
                ? 'assets/images/dark_mode_background.png'
                : 'assets/images/light_mode_background.png',
            fit: BoxFit.cover,
          ),
        ),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 750),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Row(children: [
                    IconButton.filledTonal(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const Spacer(),
                    Session4LanguagePicker(
                      value: language,
                      dark: dark,
                      onChanged: widget.state.setLanguage,
                    ),
                  ]),
                  SizedBox(
                    height: 110,
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Image.asset(
                            'assets/images/Golden star scientist mascot with goggles-8.png',
                            height: 110,
                            width: 110,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Align(
                          alignment: Alignment.topCenter,
                          child: _badge('SESSION 4 • BEGIN'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (complete)
                    _completion(context, ink)
                  else
                    _lesson(context, ink),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _badge(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF00C8E7), Color(0xFF0041B9)]),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 20)),
      );

  Widget _lesson(BuildContext context, Color ink) {
    final item = conceptPages[page];
    final title = item['title_$language'] ?? item['title_en']!;
    return Column(children: [
      Text('${page + 1}/5',
          style:
              TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(title,
          textAlign: TextAlign.center,
          style: TextStyle(
              color: ink,
              fontSize: 29,
              height: 1.13,
              fontWeight: FontWeight.w900)),
      const SizedBox(height: 18),
      FluidCard(
        child: InkWell(
          onTap: () => _zoomImage(context),
          child: Column(children: [
            AspectRatio(
              aspectRatio: _imageRatios[page],
              child: Image.asset(_slideImages[page],
                  fit: BoxFit.contain, filterQuality: FilterQuality.high),
            ),
            const SizedBox(height: 4),
            Text(
                tr('Tap to zoom', 'Pindutin para palakihin',
                    'I-tap aron padak-on'),
                style: TextStyle(color: ink)),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      _explanation('EN', item['body_en']!, ink),
      _explanation('TL', item['body_tl']!, ink),
      _explanation('BIS', item['body_ceb']!, ink),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: page == 0 ? null : () => setState(() => page--),
            icon: const Icon(Icons.arrow_back),
            label: Text(tr('Back', 'Bumalik', 'Balik')),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: saving ? null : _next,
            icon: const Icon(Icons.arrow_forward),
            label: Text(page == 4
                ? tr('Finish', 'Tapusin', 'Humanon')
                : tr('Next', 'Susunod', 'Sunod')),
          ),
        ),
      ]),
    ]);
  }

  Widget _explanation(String languageLabel, String message, Color ink) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: FluidCard(
          child: Row(children: [
            Container(
              width: 55,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: languageLabel ==
                        (language == 'tl'
                            ? 'TL'
                            : language == 'ceb'
                                ? 'BIS'
                                : 'EN')
                    ? const Color(0xFFFFED84)
                    : const Color(0xFFD5F3FC),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(languageLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Color(0xFF07144F), fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Text(message,
                    style: TextStyle(
                        color: ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700))),
          ]),
        ),
      );

  void _zoomImage(BuildContext context) {
    final image = _slideImages[page];
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(8),
        child: Stack(children: [
          InteractiveViewer(
            minScale: 1,
            maxScale: 5,
            child: Image.asset(image,
                fit: BoxFit.contain, filterQuality: FilterQuality.high),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton.filled(
              tooltip: 'Close image',
              onPressed: () => Navigator.pop(dialogContext),
              icon: const Icon(Icons.close),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _completion(BuildContext context, Color ink) => FluidCard(
        child: Column(children: [
          Text(
              tr('Lesson Complete', 'Tapos na ang Aralin',
                  'Nahuman na ang Leksyon'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: ink, fontSize: 29, fontWeight: FontWeight.w800)),
          const SizedBox(height: 15),
          const Stack(alignment: Alignment.bottomRight, children: [
            Icon(Icons.menu_book_rounded, size: 100, color: Color(0xFF008BEB)),
            Icon(Icons.check_circle, size: 44, color: Colors.green),
          ]),
          const SizedBox(height: 12),
          Text(
              tr('ALL SLIDES READ', 'NABASA NA ANG LAHAT NG SLIDES',
                  'NABASA NA ANG TANANG SLIDES'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: ink, fontSize: 22, fontWeight: FontWeight.bold)),
          Text('5 / 5',
              style: TextStyle(
                  color: ink, fontSize: 68, fontWeight: FontWeight.w900)),
          Text(
              tr(
                  'Session 4 Begin lesson complete',
                  'Natapos na ang BEGIN na aralin ng Session 4.',
                  'Nahuman na ang BEGIN nga leksyon sa Session 4.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: ink, fontSize: 17)),
          const SizedBox(height: 16),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _summary(
                    Icons.science,
                    tr(
                        'Mass and volume set density',
                        'Ang mass at volume ang tumutukoy sa density.',
                        'Ang mass ug volume maoy magdeterminar sa density.')),
                _summary(Icons.functions, 'ρ = m ÷ V'),
                _summary(
                    Icons.water,
                    tr(
                        'Compare object and fluid densities',
                        'Ihambing ang density ng bagay at fluid.',
                        'Ikumpara ang density sa butang ug fluid.')),
              ]),
          const SizedBox(height: 18),
          Text(
              tr(
                  'You’re ready to test what floats and sinks.',
                  'Handa ka nang subukan kung ano ang lulutang at lulubog.',
                  'Andam ka nang mosulay kung unsay molutaw ug molubog.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: ink, fontSize: 18)),
          const SizedBox(height: 18),
          SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(tr('CONTINUE', 'MAGPATULOY', 'PADAYON')),
              )),
          SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => setState(() {
                  page = 0;
                  complete = false;
                  viewed.add(0);
                }),
                icon: const Icon(Icons.menu_book),
                label: Text(
                    tr('REVIEW SLIDES', 'BALIK-ARAL', 'BALIKA ANG MGA SLIDE')),
              )),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('BACK TO SESSION 4', 'BUMALIK SA SESSION 4',
                'BALIK SA SESSION 4')),
          ),
        ]),
      );

  Widget _summary(IconData icon, String label) => Container(
        width: 180,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFC9F2FF),
          border: Border.all(color: const Color(0xFF00C8E7), width: 2),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(children: [
          Icon(icon, color: const Color(0xFF0076E5), size: 42),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Color(0xFF07144F), fontWeight: FontWeight.bold)),
        ]),
      );
}
