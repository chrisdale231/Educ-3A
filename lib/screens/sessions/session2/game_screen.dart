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
        sessionNumber: 2,
        game: true,
        questions: conquerQuestions,
        state: state,
        audio: audio,
        nextStage: QuizScreen(state: state, audio: audio),
        title: 'Volume Quest',
        stimulusBuilder: (_, index) => VolumeQuestStimulus(
          key: ValueKey('volume-quest-$index'),
          index: index,
          state: state,
        ),
      );
}

/// The source questions and answer keys below are unchanged. These visuals
/// provide the document's inspect/rotate/zoom/submerge interactions without
/// changing the selected answer or revealing the key before submission.
class VolumeQuestStimulus extends StatefulWidget {
  const VolumeQuestStimulus(
      {super.key, required this.index, required this.state});
  final int index;
  final AppState state;

  @override
  State<VolumeQuestStimulus> createState() => _VolumeQuestStimulusState();
}

class _VolumeQuestStimulusState extends State<VolumeQuestStimulus> {
  bool submerged = false;
  bool zoomed = false;
  int inspected = 0;
  int turns = 0;
  final shapeTurns = <int>[0, 0, 0, 0];

  String tr(String en, String tl, String ceb) =>
      widget.state.languageCode == 'tl'
          ? tl
          : widget.state.languageCode == 'ceb'
              ? ceb
              : en;

  static const images = [
    'assets/images/session2_begin_01_volume.png',
    'assets/images/simulation_graduated_cylinder.png',
    'assets/images/session2_begin_03_regular_shapes.png',
    'assets/images/session2_begin_05_water_displacement.png',
    'assets/images/session2_begin_04_irregular_shapes.png',
    'assets/images/session2_begin_06_meniscus.png',
    'assets/images/session2_begin_07_displaced_volume.png',
    'assets/images/session2_begin_04_irregular_shapes.png',
    'assets/images/session2_begin_09_careful_handling.png',
    'assets/images/session2_begin_05_water_displacement.png',
  ];

  @override
  Widget build(BuildContext context) {
    final index = widget.index;
    return Column(children: [
      SizedBox(
        height: zoomed ? 195 : 130,
        width: double.infinity,
        child: Image.asset(images[index], fit: BoxFit.contain),
      ),
      if (index == 2)
        Text(tr(
            'Measure length, width, and height before choosing a formula.',
            'Sukatin muna ang haba, lapad, at taas bago pumili ng pormula.',
            'Sukda una ang gitas-on, gilapdon, ug kahabogon una mopili og pormula.')),
      if (index == 3 || index == 9)
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _readingCard(
              tr('Initial water level', 'Unang antas ng tubig',
                  'Unang lebel sa tubig'),
              '40 mL'),
          const SizedBox(width: 10),
          _readingCard(
              tr('Final water level', 'Huling antas ng tubig',
                  'Kataposang lebel sa tubig'),
              '58 mL'),
        ]),
      if (index == 3)
        Text(tr(
            'Calculate the difference before selecting an answer.',
            'Kuwentahin ang diperensiya bago pumili ng sagot.',
            'Kuwentaha ang kalainan una mopili og tubag.')),
      if (index == 4 || index == 6 || index == 8)
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Draggable<int>(
            data: index,
            feedback: const Material(
                color: Colors.transparent,
                child: Icon(Icons.category, color: Colors.blue, size: 45)),
            child: IconButton(
              tooltip:
                  tr('Inspect object', 'Suriin ang bagay', 'Susiha ang butang'),
              onPressed: () => setState(() => submerged = !submerged),
              icon: Icon(submerged ? Icons.check_circle : Icons.category,
                  color: Colors.blue, size: 39),
            ),
          ),
          DragTarget<int>(
            onAcceptWithDetails: (_) => setState(() => submerged = true),
            builder: (_, candidates, __) => AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              width: 100,
              height: 86,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: submerged
                    ? const Color(0xFF84DDF7)
                    : const Color(0xFFD8F5FF),
                border: Border.all(color: Colors.blue, width: 2),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(20)),
              ),
              child: Icon(submerged ? Icons.water : Icons.arrow_downward,
                  color: Colors.blue),
            ),
          ),
        ]),
      if (index == 4)
        TextButton.icon(
          onPressed: () => setState(() => turns = (turns + 1) % 4),
          icon: AnimatedRotation(
            turns: turns / 4,
            duration: const Duration(milliseconds: 250),
            child: Image.asset('assets/images/Pale gray jagged rock.png',
                width: 42, height: 42, fit: BoxFit.contain),
          ),
          label: Text(tr('Rotate rock', 'Iikot ang bato', 'Ituyok ang bato')),
        ),
      if (index == 5) ...[
        Wrap(spacing: 6, alignment: WrapAlignment.center, children: [
          for (var i = 0; i < 3; i++)
            ChoiceChip(
              label: Text([
                tr('Above', 'Sa itaas', 'Sa taas'),
                tr('Eye level', 'Kapantay ng mata', 'Lebel sa mata'),
                tr('Below', 'Sa ibaba', 'Sa ubos')
              ][i]),
              selected: inspected == i,
              onSelected: (_) => setState(() => inspected = i),
            ),
        ]),
        if (inspected == 1)
          Text(tr(
              'Inspect the bottom of the meniscus.',
              'Suriin ang ilalim ng meniscus.',
              'Susiha ang ubos sa meniscus.')),
      ],
      if (index == 7)
        Wrap(spacing: 6, alignment: WrapAlignment.center, children: [
          for (var i = 0; i < 4; i++)
            ActionChip(
              onPressed: () =>
                  setState(() => shapeTurns[i] = (shapeTurns[i] + 1) % 4),
              avatar: AnimatedRotation(
                turns: shapeTurns[i] / 4,
                duration: const Duration(milliseconds: 250),
                child: Icon([
                  Icons.crop_square,
                  Icons.view_in_ar,
                  Icons.category,
                  Icons.circle_outlined
                ][i]),
              ),
              label: Text([
                tr('Cube', 'Kubo', 'Kubo'),
                tr('Prism', 'Prisma', 'Prisma'),
                tr('Rock', 'Bato', 'Bato'),
                tr('Cylinder', 'Silindro', 'Silindro')
              ][i]),
            ),
        ]),
      if (index == 5 || index == 9)
        TextButton.icon(
          onPressed: () => setState(() => zoomed = !zoomed),
          icon: Icon(zoomed ? Icons.zoom_out : Icons.zoom_in),
          label: Text(tr('Zoom meniscus', 'Palakihin ang meniscus',
              'Padak-a ang meniscus')),
        ),
      if (index == 8)
        Column(children: [
          Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                const Icon(Icons.south, color: Colors.green),
                Text(tr('Gentle lowering', 'Dahan-dahang pagbaba',
                    'Hinay-hinay nga pagpaubos')),
                const SizedBox(width: 12),
                const Icon(Icons.warning_amber, color: Colors.orange),
                Text(tr('Unsafe drop', 'Di-ligtas na paghuhulog',
                    'Dili luwas nga paghulog')),
              ]),
          Text(tr(
              submerged
                  ? 'The object was lowered gently.'
                  : 'Lower the object gently.',
              submerged
                  ? 'Dahan-dahang ibinaba ang bagay.'
                  : 'Dahan-dahang ibaba ang bagay.',
              submerged
                  ? 'Hinay-hinay nga gipaubos ang butang.'
                  : 'Hinay-hinay nga ipaubos ang butang.')),
        ]),
    ]);
  }

  Widget _readingCard(String label, String value) => Flexible(
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFD8F5FF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(children: [
            Text(label, textAlign: TextAlign.center),
            Text(value)
          ]),
        ),
      );
}

const conquerQuestions = <SourceQuestion>[
  SourceQuestion(
    id: 's2-game-1',
    prompt: {
      'en': 'What is volume?',
      'tl': 'Ano ang volume?',
      'ceb': 'Unsa ang volume?'
    },
    choices: [
      {
        'en': 'The amount of matter in an object',
        'tl': 'Ang dami ng materya sa isang bagay',
        'ceb': 'Ang gidaghanon sa materya sulod sa usa ka butang'
      },
      {
        'en': 'The space occupied by an object',
        'tl': 'Ang espasyong sinasakop ng isang bagay',
        'ceb': 'Ang espasyong giokupar sa usa ka butang'
      },
      {
        'en': 'The upward force from water',
        'tl': 'Ang puwersang pataas mula sa tubig',
        'ceb': 'Ang puwersang pataas gikan sa tubig'
      },
      {
        'en': 'The object\'s temperature',
        'tl': 'Ang temperatura ng isang bagay',
        'ceb': 'Ang temperatura sa usa ka butang'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's2-game-2',
    prompt: {
      'en': 'Which instrument is commonly used to measure liquid volume?',
      'tl':
          'Aling instrumento ang karaniwang ginagamit upang sukatin ang volume ng likido?',
      'ceb':
          'Unsa nga instrumento ang kasagarang gigamit sa pagsukod sa volume sa likido?'
    },
    choices: [
      {
        'en': 'Graduated cylinder',
        'tl': 'Graduated cylinder',
        'ceb': 'Graduated cylinder'
      },
      {'en': 'Thermometer', 'tl': 'Termometro', 'ceb': 'Termometro'},
      {'en': 'Stopwatch', 'tl': 'Stopwatch', 'ceb': 'Stopwatch'},
      {
        'en': 'Digital balance',
        'tl': 'Digital na timbangan',
        'ceb': 'Digital nga timbangan'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's2-game-3',
    prompt: {
      'en': 'How can the volume of a rectangular block be calculated?',
      'tl': 'Paano makukuha ang volume ng isang parihabang bloke?',
      'ceb': 'Giunsa pagkalkula ang volume sa usa ka rectangular block?'
    },
    choices: [
      {'en': 'Mass + time', 'tl': 'Mass + oras', 'ceb': 'Mass + oras'},
      {
        'en': 'Length × width × height',
        'tl': 'Haba × lapad × taas',
        'ceb': 'Gitas-on × gilapdon × kahabogon'
      },
      {
        'en': 'Length ÷ temperature',
        'tl': 'Haba ÷ temperatura',
        'ceb': 'Gitas-on ÷ temperatura'
      },
      {'en': 'Mass × force', 'tl': 'Mass × puwersa', 'ceb': 'Mass × puwersa'},
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's2-game-4',
    prompt: {
      'en':
          'A graduated cylinder reads 40 mL before a stone is added and 58 mL after it is submerged. What is the stone\'s volume?',
      'tl':
          'Ang sukat sa graduated cylinder ay 40 mL bago ilagay ang bato at 58 mL matapos itong ilubog. Ano ang volume ng bato?',
      'ceb':
          'Ang sukod sa graduated cylinder kay 40 mL sa wala pa ibutang ang bato ug 58 mL human kini malubog. Pila ang volume sa bato?'
    },
    choices: [
      {'en': '40 mL', 'tl': '40 mL', 'ceb': '40 mL'},
      {'en': '58 mL', 'tl': '58 mL', 'ceb': '58 mL'},
      {'en': '18 mL', 'tl': '18 mL', 'ceb': '18 mL'},
      {'en': '98 mL', 'tl': '98 mL', 'ceb': '98 mL'},
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's2-game-5',
    prompt: {
      'en': 'Why is water displacement useful for measuring a rock\'s volume?',
      'tl':
          'Bakit kapaki-pakinabang ang water displacement sa pagsukat ng volume ng bato?',
      'ceb':
          'Ngano nga mapuslanon ang water displacement sa pagsukod sa volume sa bato?'
    },
    choices: [
      {
        'en':
            'A rock has an irregular shape that is difficult to measure with a simple formula',
        'tl':
            'Irregular ang hugis ng bato kaya mahirap sukatin gamit ang simpleng formula',
        'ceb':
            'Irregular ang porma sa bato busa lisod kini sukdon gamit ang yano nga pormula'
      },
      {
        'en': 'A rock has no volume',
        'tl': 'Walang volume ang bato',
        'ceb': 'Walay volume ang bato'
      },
      {
        'en': 'A ruler measures mass instead',
        'tl': 'Mass ang sinusukat ng ruler',
        'ceb': 'Ang ruler maoy mosukod sa mass'
      },
      {
        'en': 'Water changes the rock into a regular shape',
        'tl': 'Binabago ng tubig ang hugis ng bato upang maging regular ito',
        'ceb': 'Usbon sa tubig ang porma sa bato aron mahimong regular kini'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's2-game-6',
    prompt: {
      'en':
          'When reading a graduated cylinder, where should the eye be positioned for water?',
      'tl':
          'Kapag nagbabasa ng sukat sa graduated cylinder, saan dapat nakaposisyon ang mata?',
      'ceb':
          'Sa pagbasa sa sukod sa graduated cylinder, asa ipahimutang ang mata?'
    },
    choices: [
      {
        'en': 'At the level of the bottom of the meniscus',
        'tl': 'Kapantay ng ibabang bahagi ng meniscus',
        'ceb': 'Parehas sa lebel sa ubos nga bahin sa meniscus'
      },
      {
        'en': 'Far above the cylinder',
        'tl': 'Nasa mataas na bahagi sa ibabaw ng silindro',
        'ceb': 'Layo sa ibabaw sa silindro'
      },
      {
        'en': 'Below the table',
        'tl': 'Nasa ibaba ng mesa',
        'ceb': 'Ubos sa lamesa'
      },
      {
        'en': 'At any angle',
        'tl': 'Sa anumang anggulo',
        'ceb': 'Sa bisan unsang anggulo'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's2-game-7',
    prompt: {
      'en':
          'For a fully submerged object, the displaced fluid volume is equal to:',
      'tl':
          'Para sa isang bagay na lubusang nakalubog, ang volume ng nailipat na fluid ay katumbas ng:',
      'ceb':
          'Alang sa usa ka butang nga hingpit nga nalubog, ang volume sa napalhing fluid katumbas sa:'
    },
    choices: [
      {
        'en': 'The object\'s mass',
        'tl': 'Mass ng bagay',
        'ceb': 'Mass sa butang'
      },
      {
        'en': 'The container\'s mass',
        'tl': 'Mass ng lalagyan',
        'ceb': 'Mass sa sudlanan'
      },
      {
        'en': 'The water\'s temperature',
        'tl': 'Temperatura ng tubig',
        'ceb': 'Temperatura sa tubig'
      },
      {
        'en': 'The object\'s volume',
        'tl': 'Volume ng bagay',
        'ceb': 'Volume sa butang'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's2-game-8',
    prompt: {
      'en': 'Which item is an irregular object?',
      'tl': 'Alin sa mga sumusunod ang may irregular na hugis?',
      'ceb': 'Hain sa mga mosunod ang adunay irregular nga porma?'
    },
    choices: [
      {
        'en': 'A perfect cube',
        'tl': 'Perpektong cube',
        'ceb': 'Hingpit nga cube'
      },
      {
        'en': 'A rectangular prism with measured sides',
        'tl': 'Parihabang prism na nasukat ang mga gilid',
        'ceb': 'Rectangular prism nga nasukod ang mga kilid'
      },
      {
        'en': 'A natural rock',
        'tl': 'Likas na bato',
        'ceb': 'Natural nga bato'
      },
      {
        'en': 'A cylinder with uniform dimensions',
        'tl': 'Cylinder na magkakapareho ang sukat',
        'ceb': 'Cylinder nga parehas ang mga sukod'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's2-game-9',
    prompt: {
      'en':
          'How should a solid object be placed into a glass graduated cylinder?',
      'tl':
          'Paano dapat ilagay ang isang solidong bagay sa glass graduated cylinder?',
      'ceb':
          'Giunsa pagbutang ang usa ka solidong butang sulod sa glass graduated cylinder?'
    },
    choices: [
      {
        'en': 'Gently, to avoid splashing or breaking the cylinder',
        'tl':
            'Dahan-dahan upang maiwasan ang pagtalsik o pagkabasag ng silindro',
        'ceb':
            'Hinay-hinay aron malikayan ang pagsabwag o pagkabuak sa silindro'
      },
      {
        'en': 'Dropped from high above',
        'tl': 'Ihulog mula sa mataas na lugar',
        'ceb': 'Ihulog gikan sa taas nga lugar'
      },
      {
        'en': 'Thrown forcefully',
        'tl': 'Ihagis nang malakas',
        'ceb': 'Ilabay og kusog'
      },
      {
        'en': 'Pressed against the glass with a hard tool',
        'tl': 'Idiin sa salamin gamit ang matigas na kagamitan',
        'ceb': 'Pisliton batok sa bildo gamit ang gahi nga kagamitan'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's2-game-10',
    prompt: {
      'en': 'What formula finds object volume by displacement?',
      'tl':
          'Anong formula ang ginagamit upang makuha ang volume ng bagay sa pamamagitan ng displacement?',
      'ceb':
          'Unsa nga pormula ang gamiton sa pagpangita sa volume sa butang pinaagi sa displacement?'
    },
    choices: [
      {
        'en': 'Final water level − initial water level',
        'tl': 'Huling antas ng tubig − unang antas ng tubig',
        'ceb': 'Katapusang lebel sa tubig − unang lebel sa tubig'
      },
      {
        'en': 'Initial water level + final water level',
        'tl': 'Unang antas ng tubig + huling antas ng tubig',
        'ceb': 'Unang lebel sa tubig + katapusang lebel sa tubig'
      },
      {'en': 'Mass × time', 'tl': 'Mass × oras', 'ceb': 'Mass × oras'},
      {
        'en': 'Length + width + height',
        'tl': 'Haba + lapad + taas',
        'ceb': 'Gitas-on + gilapdon + kahabogon'
      },
    ],
    answer: 0,
  ),
];
