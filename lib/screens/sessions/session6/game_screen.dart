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
        sessionNumber: 6,
        game: true,
        questions: conquerQuestions,
        state: state,
        audio: audio,
        nextStage: QuizScreen(state: state, audio: audio),
        title: 'Floating Investigation Challenge',
      );
}

const conquerQuestions = <SourceQuestion>[
  SourceQuestion(
    id: 's6-game-1',
    prompt: {
      'en':
          'A student wants to find out how mass affects floating but changes both mass and volume. What is the main problem?',
      'tl':
          'Nais malaman ng isang estudyante kung paano naaapektuhan ng mass ang paglutang, ngunit binabago niya ang mass at volume. Ano ang pangunahing problema?',
      'ceb':
          'Gusto mahibal-an sa usa ka estudyante kung giunsa pag-apekto sa mass ang paglutaw, apan iyang giusab ang mass ug volume. Unsa ang pangunang problema?'
    },
    choices: [
      {
        'en': 'The procedure changes two variables at once',
        'tl': 'Dalawang variables ang binabago nang sabay.',
        'ceb': 'Duha ka variables ang giusab sa samang higayon.'
      },
      {
        'en': 'The water is in a container',
        'tl': 'Nasa loob ng container ang tubig.',
        'ceb': 'Naa sa container ang tubig.'
      },
      {
        'en': 'The student observes the object',
        'tl': 'O inoobserbahan ng estudyante ang object.',
        'ceb': 'Giobserbahan sa estudyante ang object.'
      },
      {
        'en': 'The student records results',
        'tl': 'Itinatala ng estudyante ang results.',
        'ceb': 'Iyang gi-record ang results.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-game-2',
    prompt: {
      'en':
          'To test how mass affects floating, which variable should be changed?',
      'tl':
          'Upang masubukan kung paano naaapektuhan ng mass ang paglutang, aling variable ang dapat baguhin?',
      'ceb':
          'Aron masulayan kung giunsa pag-apekto sa mass ang paglutaw, unsang variable ang angay usbon?'
    },
    choices: [
      {
        'en': 'The mass of the object',
        'tl': 'Mass ng object',
        'ceb': 'Ang mass sa object'
      },
      {
        'en': 'The type of liquid and the mass',
        'tl': 'Uri ng liquid at mass',
        'ceb': 'Ang klase sa liquid ug ang mass'
      },
      {
        'en': 'The container and the object',
        'tl': 'Container at object',
        'ceb': 'Ang container ug ang object'
      },
      {
        'en': 'Every variable at the same time',
        'tl': 'Lahat ng variables nang sabay-sabay',
        'ceb': 'Tanang variables sa samang higayon'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-game-3',
    prompt: {
      'en': 'Which is a dependent variable in an investigation of floating?',
      'tl': 'Alin ang dependent variable sa investigation tungkol sa floating?',
      'ceb': 'Hain ang dependent variable sa investigation bahin sa floating?'
    },
    choices: [
      {
        'en': 'The floating condition observed',
        'tl': 'Ang naobserbahang floating condition',
        'ceb': 'Ang floating condition nga naobserbahan'
      },
      {
        'en': 'The name of the student',
        'tl': 'Pangalan ng estudyante',
        'ceb': 'Ang ngalan sa estudyante'
      },
      {
        'en': 'The classroom wall color',
        'tl': 'Kulay ng classroom wall',
        'ceb': 'Ang kolor sa classroom wall'
      },
      {
        'en': 'The time of day, when irrelevant',
        'tl': 'Oras ng araw, kung hindi ito mahalaga',
        'ceb': 'Ang oras sa adlaw, kon dili kini relevant'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-game-4',
    prompt: {
      'en': 'Why should other relevant variables be controlled?',
      'tl': 'Bakit kailangang i-control ang iba pang relevant variables?',
      'ceb': 'Ngano nga kinahanglan kontrolon ang ubang relevant variables?'
    },
    choices: [
      {
        'en':
            'To make it easier to identify the effect of the variable being tested',
        'tl':
            'Upang mas madaling matukoy ang epekto ng variable na sinusubukan.',
        'ceb': 'Aron mas sayon mailhan ang epekto sa variable nga gisulayan.'
      },
      {
        'en': 'To make every object sink',
        'tl': 'Upang lumubog ang lahat ng object.',
        'ceb': 'Aron malunod ang tanang object.'
      },
      {
        'en': 'To avoid recording observations',
        'tl': 'Upang hindi na magtala ng observations.',
        'ceb': 'Aron dili na magrekord og observations.'
      },
      {
        'en': 'To change the investigation question',
        'tl': 'Upang baguhin ang investigation question.',
        'ceb': 'Aron usbon ang investigation question.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-game-5',
    prompt: {
      'en': 'A procedure gives unclear results. What should the group do?',
      'tl':
          'Hindi malinaw ang results na nakuha sa isang procedure. Ano ang dapat gawin ng grupo?',
      'ceb':
          'Dili klaro ang results sa usa ka procedure. Unsa ang angay buhaton sa grupo?'
    },
    choices: [
      {
        'en': 'Ignore the results',
        'tl': 'Balewalain ang results.',
        'ceb': 'Pasagdan ang results.'
      },
      {
        'en': 'Improve the procedure and explain the reason for the change',
        'tl':
            'Pagbutihin ang procedure at ipaliwanag ang dahilan ng pagbabago.',
        'ceb': 'Paayohon ang procedure ug ipasabot ang rason sa pag-usab.'
      },
      {
        'en': 'Change all variables at once',
        'tl': 'Baguhin ang lahat ng variables nang sabay-sabay.',
        'ceb': 'Usbon ang tanang variables sa samang higayon.'
      },
      {
        'en': 'Record results without testing',
        'tl': 'Itala ang results nang hindi nagsasagawa ng testing.',
        'ceb': 'Irekord ang results nga walay testing.'
      },
    ],
    answer: 1,
  ),
];
