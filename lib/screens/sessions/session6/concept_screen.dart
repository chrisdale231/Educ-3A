import 'package:flutter/material.dart';
import '../../../services/app_state.dart';
import '../../../widgets/source_concept_screen.dart';
import '../../../widgets/fluid_ui.dart';
import 'simulation_screen.dart';
import '../../../services/audio_service.dart';

class ConceptScreen extends StatelessWidget {
  const ConceptScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  Widget build(BuildContext context) => SourceConceptScreen(
      sessionNumber: 6,
      state: state,
      pages: conceptPages,
      interactiveBuilder: (context, language) => _InvestigationComparison(
            language: language,
          ),
      nextStage: SimulationScreen(state: state, audio: audio));
}

class _InvestigationComparison extends StatelessWidget {
  const _InvestigationComparison({required this.language});
  final String language;

  String tr(String en, String tl, String ceb) => language == 'tl'
      ? tl
      : language == 'ceb'
          ? ceb
          : en;

  @override
  Widget build(BuildContext context) => FluidCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              tr('Compare two procedures', 'Ihambing ang dalawang pamamaraan',
                  'Itandi ang duha ka pamaagi'),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Image.asset('assets/images/concept/floating_and_sinking_tank.png',
              height: 165, width: double.infinity, fit: BoxFit.contain),
          const SizedBox(height: 8),
          Text(tr(
              'Fair: change the mass of one wooden block, keep its volume and the water the same, then record floating height each time.',
              'Patas: baguhin ang mass ng isang bloke ng kahoy, panatilihing pareho ang volume at tubig, at itala ang taas ng paglutang sa bawat pagsubok.',
              'Patas: usba ang mass sa usa ka bloke sa kahoy, ipabiling pareho ang volume ug tubig, ug irekord ang gitas-on sa paglutaw matag pagsulay.')),
          const SizedBox(height: 6),
          Text(tr(
              'Unfair: change both mass and volume, or switch from wood to metal; the cause of a changed result is unclear.',
              'Hindi patas: baguhin ang mass at volume, o palitan ang kahoy ng metal; hindi malinaw ang sanhi ng pagbabago sa resulta.',
              'Dili patas: usba ang mass ug volume, o ilisan ang kahoy og metal; dili klaro ang hinungdan sa nausab nga resulta.')),
        ]),
      );
}

// Source text transcribed from Activity/Step 1; UI instructions excluded.
const conceptPages = <Map<String, String>>[
  {
    'en':
        'Students will learn how to identify variables and evaluate fair-test procedures when investigating floating objects. Through concise explanations, illustrations, and real-life examples, students will review how mass, volume, shape, and displaced fluid can affect floating. They will focus on changing one variable at a time, controlling other factors, and using observations as evidence to judge whether a procedure is suitable.\nInvestigating Floating Objects: Variables and Fair Tests\nVariables in an Investigation\n1. Independent variable: the factor deliberately changed, such as mass or volume.',
    'tl':
        'Variables in an Investigation\n1. Independent variable: ang factor na sadyang binabago, gaya ng mass o volume.\n2. Dependent variable: ang kondisyong inoobserbahan sa paglutang, gaya ng mas mataas na paglutang, mas mababang paglutang, o paglubog.',
    'ceb':
        'Variables in an Investigation\n1. Independent variable: ang factor nga tinuyo nga usbon, sama sa mass o volume.\n2. Dependent variable: ang kahimtang sa paglutaw nga obserbahan, sama sa mas taas nga paglutaw, mas ubos nga paglutaw, o paglubog.',
  },
  {
    'en':
        '2. Dependent variable: the floating condition observed, such as floating higher, floating lower, or sinking.\n3. Controlled variables: factors kept the same, such as the type of liquid, container, and testing method.\nEvaluating a Procedure',
    'tl':
        '3. Controlled variables: mga factor na pinananatiling pareho, gaya ng uri ng liquid, lalagyan, at paraan ng testing.\nEvaluating a Procedure\n• Sa isang fair test, isang independent variable lamang ang binabago sa bawat pagkakataon.',
    'ceb':
        '3. Controlled variables: mga factor nga ipabiling pareho, sama sa klase sa liquid, container, ug pamaagi sa testing.\nEvaluating a Procedure\n• Ang fair test mag-usab lamang og usa ka independent variable matag higayon.',
  },
  {
    'en':
        '- A fair test changes only one independent variable at a time.\n- Other relevant variables should be kept constant.\n- Measurements and observations should be recorded consistently.\n- A useful procedure should be safe, clear, repeatable, and able to answer the investigation question.',
    'tl':
        '• Dapat panatilihing constant ang iba pang mahahalagang variables.\n• Dapat pare-pareho ang paraan ng pagtatala ng measurements at observations.\n• Ang mahusay na procedure ay dapat safe, malinaw, maaaring ulitin, at kayang sagutin ang investigation question.',
    'ceb':
        '• Ang ubang importanteng variables kinahanglan ipabiling constant.\n• Ang measurements ug observations kinahanglan i-record sa parehas nga paagi.\n• Ang maayong procedure kinahanglan safe, klaro, masubli, ug makatubag sa investigation question.',
  },
];
