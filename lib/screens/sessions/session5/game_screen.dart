import 'package:flutter/material.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/source_question_screen.dart';
import '../../../widgets/source_question.dart';
import 'quiz_screen.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  Widget build(BuildContext context) => SourceQuestionScreen(
        sessionNumber: 5,
        game: true,
        questions: conquerQuestions,
        state: state,
        audio: audio,
        nextStage: QuizScreen(state: state, audio: audio),
        title: 'FloatQuest: Crack the Buoyancy Code',
        stimulusBuilder: (context, index) => _BuoyancyScenario(
          key: ValueKey('floatquest-$index'),
          index: index,
          language: state.languageCode,
        ),
      );
}

class _BuoyancyScenario extends StatefulWidget {
  const _BuoyancyScenario(
      {super.key, required this.index, required this.language});
  final int index;
  final String language;

  @override
  State<_BuoyancyScenario> createState() => _BuoyancyScenarioState();
}

class _BuoyancyScenarioState extends State<_BuoyancyScenario> {
  double mass = 100;
  double volume = 70;
  bool hollow = false;

  String tr(String en, String tl, String ceb) => widget.language == 'tl'
      ? tl
      : widget.language == 'ceb'
          ? ceb
          : en;

  @override
  Widget build(BuildContext context) {
    final overallVolume = hollow ? volume * 2.5 : volume;
    final density = mass / overallVolume;
    final floats = density < 1;
    final displaced = floats ? mass : overallVolume;
    final force = displaced * .00981;
    final weight = mass * .00981;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Image.asset(
            hollow
                ? 'assets/images/concept/floating_boat.png'
                : 'assets/images/concept/floating_and_sinking_tank.png',
            key: ValueKey(hollow),
            height: 115,
            fit: BoxFit.contain,
          ),
        ),
      ),
      if (widget.index == 1 || widget.index == 4)
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(
                value: false, label: Text(tr('Solid', 'Solid', 'Solid'))),
            ButtonSegment(
                value: true, label: Text(tr('Hollow', 'Hungkag', 'Haw-ang'))),
          ],
          selected: {hollow},
          onSelectionChanged: (values) => setState(() => hollow = values.first),
        ),
      if (widget.index == 0 || widget.index == 2) ...[
        Text('${tr('Mass', 'Mass', 'Mass')}: ${mass.round()} g'),
        Slider(
            value: mass,
            min: 40,
            max: 180,
            divisions: 14,
            onChanged: (value) => setState(() => mass = value)),
      ],
      if (widget.index == 0 || widget.index == 3) ...[
        Text('${tr('Volume', 'Volume', 'Volume')}: ${volume.round()} cm³'),
        Slider(
            value: volume,
            min: 40,
            max: 160,
            divisions: 12,
            onChanged: (value) => setState(() => volume = value)),
      ],
      Text(
          'ρ = ${density.toStringAsFixed(2)} g/cm³ · Fᵦ = ${force.toStringAsFixed(3)} N · W = ${weight.toStringAsFixed(3)} N'),
      Text(floats
          ? tr('Floats in water', 'Lumulutang sa tubig', 'Molutaw sa tubig')
          : tr('Sinks in water', 'Lumulubog sa tubig', 'Molubog sa tubig')),
    ]);
  }
}

const conquerQuestions = <SourceQuestion>[
  SourceQuestion(
    id: 's5-game-1',
    prompt: {
      'en': 'What is buoyant force, and what determines its strength?',
      'tl': 'Ano ang buoyant force, at ano ang nagtatakda ng lakas nito?',
      'ceb': 'Unsa ang buoyant force, ug unsay magtino sa kakusog niini?'
    },
    choices: [
      {
        'en': 'A downward pull; determined by object color.',
        'tl': 'Pababang pwersa; nakabatay sa kulay.',
        'ceb': 'Puwersang paubos; base sa kolor.'
      },
      {
        'en':
            'An upward force exerted by a fluid; increases as more fluid is displaced.',
        'tl':
            'Puwersang pataas mula sa fluid; lumalakas habang dumarami ang fluid na naitutulak (displaced).',
        'ceb':
            'Puwersang pataas gikan sa fluid; mokusog samtang modaghan ang fluid nga maduso (displaced).'
      },
      {
        'en': 'The mass of the container.',
        'tl': 'Mass ng lalagyan.',
        'ceb': 'Mass sa sudlanan.'
      },
      {
        'en': 'Friction between the object and air.',
        'tl': 'Friction sa pagitan ng bagay at hangin.',
        'ceb': 'Friction sa butang og hangin.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's5-game-2',
    prompt: {
      'en':
          'A 100 g solid ball of clay sinks in water, but when shaped into a hollow boat, the same 100 g clay floats. Why?',
      'tl':
          'Lumulubog ang 100 g na solidong bola na clay sa tubig, ngunit kapag hinubog ito na hollow boat, lumulutang ang parehong 100 g na clay. Bakit?',
      'ceb':
          'Molutaw ang 100 g nga solidong bola nga clay sa tubig, apan kon pormahon nga haw-ang na bangka, molutaw ang parehong 100 g nga clay. Ngano?'
    },
    choices: [
      {
        'en': 'Shaping it into a boat removes its mass.',
        'tl': 'Nawawala ang mass nito kapag ginawang bangka.',
        'ceb': 'Mawala ang mass niini kon himuong bangka.'
      },
      {
        'en':
            'The hollow boat shape displaces a larger volume of water, increasing the upward buoyant force to balance its weight.',
        'tl':
            'Ang hollow boat ay nakapagtutulak (displace) ng mas maraming tubig, kaya lumalakas ang buoyant force upang mabalanse ang bigat nito.',
        'ceb':
            'Ang haw-ang nga bangka makapahawa (displace) og mas daghang tubig, busa mokusog ang buoyant force aron mabalanse ang kabug-aton niini.'
      },
      {
        'en': 'Water becomes denser around boat shapes.',
        'tl': 'Nagiging mas dense ang tubig sa paligid ng bangka.',
        'ceb': 'Mas modense ang tubig palibot sa bangka.'
      },
      {
        'en': 'Gravity stops acting on hollow shapes.',
        'tl': 'Nawawala ang gravity sa mga hollow na hugis.',
        'ceb': 'Mawala ang gravity sa mga haw-ang nga porma.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's5-game-3',
    prompt: {
      'en':
          'If an object\'s mass increases while its volume and shape stay the same, what happens?',
      'tl':
          'Kapag nadagdagan ang mass ng isang bagay habang nananatiling pareho ang volume at hugis nito, ano ang mangyayari?',
      'ceb':
          'Kon modaghan ang mass sa usa ka butang samtang magpabiling parehas ang volume ug porma niini, unsay mahitabo?'
    },
    choices: [
      {
        'en':
            'Its weight increases beyond the available buoyant force, making it more likely to sink.',
        'tl':
            'Lalaki ang bigat nito nang higit sa buoyant force, kaya mas malamang na lumubog.',
        'ceb':
            'Modako ang kabug-aton niini labaw pa sa buoyant force, busa mas lagmit nga mounlod.'
      },
      {
        'en': 'It displaces less water and floats higher.',
        'tl':
            'Mas kaunting tubig ang maitutulak (displace) nito at lulutang nang mas mataas.',
        'ceb':
            'Mas gamay nga tubig ang mapahawa (displace) niini ug molutaw og mas taas.'
      },
      {
        'en': 'Its buoyant force disappears.',
        'tl': 'Mawawala ang buoyant force nito.',
        'ceb': 'Mawala ang buoyant force niini.'
      },
      {
        'en': 'Its volume automatically doubles.',
        'tl': 'Awtomatikong dodoble ang volume nito.',
        'ceb': 'Awtomatikong modoble ang volume niini.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's5-game-4',
    prompt: {
      'en':
          'Two objects have the exact same mass (80 g), but Object B has a much larger overall volume than Object A. Which statement is true?',
      'tl':
          'Dalawang bagay ang may parehong mass (80 g), ngunit mas malaki ang kabuuang volume ng Bagay B kaysa sa Bagay A. Aling pahayag ang totoo?',
      'ceb':
          'Kon modako ang volume ug pareho ang mass, unsay mahitabo sa average density?'
    },
    choices: [
      {
        'en': 'Object B can displace more water and is more likely to float.',
        'tl':
            'Mas maraming tubig ang na displace ng Bagay B at mas malamang na lumutang ito.',
        'ceb':
            'Mas daghang tubig ang ma-displace sa Butang B ug mas lagmit nga molutaw kini.'
      },
      {
        'en': 'Object A displaces more water than Object B.',
        'tl': 'Mas maraming tubig ang na displace ng Bagay A.',
        'ceb': 'Mas daghang tubig ang na displace sa Butang A.'
      },
      {
        'en': 'Both objects displace the exact same amount of water.',
        'tl': 'Parehong dami ng tubig ang na displace ng dalawa.',
        'ceb': 'Parehas nga kadaghanon sa tubig ang ma-displace sa duha.'
      },
      {
        'en': 'Volume has no effect on fluid displacement.',
        'tl': 'Walang epekto ang volume sa fluid displacement.',
        'ceb': 'Walay epekto ang volume sa fluid displacement.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's5-game-5',
    prompt: {
      'en':
          'During a guided comparison of how shape affects floating, which variable must remain constant?',
      'tl':
          'Sa ginabayang paghahambing kung paano nakaaapekto ang hugis sa paglutang, aling variable ang dapat manatiling pareho?',
      'ceb':
          'Sa giyahan nga pagkumpara kon unsay apekto sa porma sa paglutaw, unsang variable ang kinahanglang magpabiling parehas?'
    },
    choices: [
      {
        'en': 'The shape of the material.',
        'tl': 'Ang hugis ng material.',
        'ceb': 'Ang porma sa material.'
      },
      {
        'en': 'The mass of the material and the type of fluid.',
        'tl': 'Ang mass ng materyal at uri ng fluid.',
        'ceb': 'Ang mass sa materyal ug klase sa fluid.'
      },
      {
        'en': 'The amount of displaced water.',
        'tl': 'Ang dami ng na displace na tubig.',
        'ceb': 'Ang kadaghanon sa na displace nga tubig.'
      },
      {
        'en': 'The final floating position.',
        'tl': 'Ang huling posisyon sa paglutang.',
        'ceb': 'Ang kataposang posisyon sa paglutaw.'
      },
    ],
    answer: 1,
  ),
];
