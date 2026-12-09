import 'package:flutter/material.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/source_question_screen.dart';
import '../../../widgets/source_question.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  Widget build(BuildContext context) => SourceQuestionScreen(
        sessionNumber: 4,
        game: false,
        questions: ownQuestions,
        state: state,
        audio: audio,
        showCompletion: false,
      );
}

const ownQuestions = <SourceQuestion>[
  SourceQuestion(
    id: 's4-quiz-1',
    prompt: {
      'en': 'What mathematical relationship is used to determine density?',
      'tl':
          'Anong ugnayang matematikal ang ginagamit upang matukoy ang density?',
      'ceb':
          'Unsa nga relasyon sa matematika ang gigamit aron mahibaw-an ang density?'
    },
    choices: [
      {
        'en': 'Density = Mass × Volume',
        'tl': 'Density = mass × volume',
        'ceb': 'Density = mass × voluome'
      },
      {
        'en': 'Density = Mass ÷ Volume',
        'tl': 'Density = mass ÷ volume',
        'ceb': 'Density = mass ÷ volume'
      },
      {
        'en': 'Density = Volume ÷ Mass',
        'tl': 'Density = volume ÷ mass',
        'ceb': 'Density = volume ÷ mass'
      },
      {
        'en': 'Density = Mass + Volume',
        'tl': 'Density = mass + volume',
        'ceb': 'Density = mass + volume'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-2',
    prompt: {
      'en':
          'What happens to density when mass increases while volume stays constant?',
      'tl':
          'Ano ang mangyayari sa density kapag tumaas ang mass habang nananatiling pareho ang volume?',
      'ceb':
          'Unsa ang mahitabo sa density kung modako ang mass samtang nagpabiling parehas ang volume?'
    },
    choices: [
      {
        'en': 'Density increases.',
        'tl': 'Tataas ang density.',
        'ceb': 'Modako ang density.'
      },
      {
        'en': 'Density decreases.',
        'tl': 'Bababa ang density.',
        'ceb': 'Mobaba ang density.'
      },
      {
        'en': 'Density stays the same.',
        'tl': 'Mananatiling pareho ang density.',
        'ceb': 'Magpabiling parehas ang density.'
      },
      {
        'en': 'Density becomes zero.',
        'tl': 'Magiging zero ang density.',
        'ceb': 'Mahimong zero ang density.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's4-quiz-3',
    prompt: {
      'en':
          'What happens to density when volume increases while mass stays constant?',
      'tl':
          'Ano ang mangyayari sa density kapag tumaas ang volume habang nananatiling pareho ang mass?',
      'ceb':
          'Unsa ang mahitabo sa densidad kung modako ang volume samtang nagpabiling parehas ang mass?'
    },
    choices: [
      {
        'en': 'Density increases.',
        'tl': 'Tataas ang density.',
        'ceb': 'Modako ang density.'
      },
      {
        'en': 'Density decreases.',
        'tl': 'Bababa ang density.',
        'ceb': 'Mobaba ang density.'
      },
      {
        'en': 'Density stays the same.',
        'tl': 'Mananatiling pareho ang density.',
        'ceb': 'Magpabiling parehas ang density.'
      },
      {
        'en': 'Density doubles.',
        'tl': 'Dodoble ang density.',
        'ceb': 'Modoble ang density.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-4',
    prompt: {
      'en': 'An object has a density lower than water. What will happen?',
      'tl':
          'Ang isang bagay ay may density na mas mababa kaysa sa tubig. Ano ang mangyayari dito?',
      'ceb':
          'Ang usa ka butang adunay density nga mas ubos kaysa sa tubig. Unsa ang mahitabo niini?'
    },
    choices: [
      {'en': 'It will sink.', 'tl': 'Lulubog ito.', 'ceb': 'Molubog kini.'},
      {'en': 'It will float.', 'tl': 'Lulutang ito.', 'ceb': 'Molutaw kini.'},
      {
        'en': 'It will disappear.',
        'tl': 'Mawawala ito.',
        'ceb': 'Mawala kini.'
      },
      {
        'en': 'It will break apart.',
        'tl': 'Madudurog ito.',
        'ceb': 'Madugmok kini.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-5',
    prompt: {
      'en':
          'An object has a measured mass of 250 g and a volume of 200 cm³. What is its calculated density?',
      'tl':
          'Ang isang bagay ay may mass na 250 g at volume na 200 cm³. Ano ang calculated density nito?',
      'ceb':
          'Ang usa ka butang adunay mass nga 250 g ug volume nga 200 cm³. Pila ang makuwentang density niini?'
    },
    choices: [
      {'en': '0.80 g/ cm³', 'tl': '0.80 g/ cm³', 'ceb': '0.80 g/ cm³'},
      {'en': '1.25 g/ cm³', 'tl': '1.25 g/ cm³', 'ceb': '1.25 g/ cm³'},
      {'en': '50 g/ cm³', 'tl': '50 g/ cm³', 'ceb': '50 g/ cm³'},
      {'en': '450 g/ cm³', 'tl': '450 g/ cm³', 'ceb': '450 g/ cm³'},
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-6',
    prompt: {
      'en':
          'A plastic sphere has a density of 0.88 g/ cm³. What will happen when it is placed in pure water at 4⁰C (ρ = 1.00 g/ cm³)?',
      'tl':
          'Ang plastik na bola ay may density na 0.88 g/cm³. Ano ang mangyayari kapag inilagay ito sa purong tubig na may temperaturang 4°C (ρ = 1.00 g/cm³)?',
      'ceb':
          'Ang plastik nga bola adunay density nga 0.88 g/cm³. Unsa ang mahitabo kung kini ibutang sa limpyo nga tubig nga adunay temperatura nga 4°C (ρ = 1.00 g/cm³)?'
    },
    choices: [
      {
        'en': 'It will sink to the bottom.',
        'tl': 'Lulubog ito hanggang sa ilalim.',
        'ceb': 'Molubog kini hangtod sa ilalom.'
      },
      {
        'en':
            'It will float because its density is lower than water\'s density.',
        'tl':
            'Lutang ito dahil mas mababa ang density nito kaysa sa density ng tubig.',
        'ceb':
            'Molutaw kini tungod kay mas ubos ang density niini kaysa sa density sa tubig.'
      },
      {
        'en': 'It will remain suspended mid-water.',
        'tl': 'Mananatili ito sa gitna ng tubig.',
        'ceb': 'Magpabilin kini nga naglutaw sa tunga-tunga sa tubig.'
      },
      {
        'en': 'It will dissolve immediately.',
        'tl': 'Matutunaw ito kaagad.',
        'ceb': 'Matunaw kini dayon.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-7',
    prompt: {
      'en':
          'Two objects have the same volume (100 cm³). Wooden wood has a mass of 80 g and brick has a mass of 140 g. Which object has the greater density?',
      'tl':
          'Dalawang bagay ang may magkaparehong volume (100 cm³). Ang kahoy ay may mass na 80 g at ang brick ay mass na 140 g. Aling bagay ang may mas mataas na density?',
      'ceb':
          'Duha ka butang ang adunay parehas nga volume (100 cm³). Ang kahoy adunay mass nga 80 g, samtang ang brick adunay mass nga 140 g. Asa sa duha ka butang ang adunay mas taas nga density?'
    },
    choices: [
      {
        'en': 'Wooden wood (0.80 g/ cm³)',
        'tl': 'Kahoy (0.80 g/cm³)',
        'ceb': 'Kahoy (0.80 g/cm³)'
      },
      {
        'en': 'Brick (1.40 g/ cm³)',
        'tl': 'Brick (1.40 g/cm³)',
        'ceb': 'Brick (1.40 g/cm³)'
      },
      {
        'en': 'Both have equal density.',
        'tl': 'Magkapareho ang density ng dalawa.',
        'ceb': 'Parehas ang density sa duha ka butang.'
      },
      {
        'en': 'Neither objects has density.',
        'tl': 'Walang density ang alinman sa dalawang bagay.',
        'ceb': 'Walay density ang duha ka butang.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-8',
    prompt: {
      'en':
          'What evidence is needed to explain scientifically why an object floats in seawater (1.03 g/ cm³) but sinks in rubbing alcohol (0.79 g/ cm³)?',
      'tl':
          'Anong ebidensya ang kailangan upang maipaliwanag sa paraang siyentipiko kung bakit lumulutang ang isang bagay sa tubig-dagat (1.03 g/cm³) ngunit lumulubog naman sa rubbing alcohol (0.79 g/cm³)?',
      'ceb':
          'Unsa nga ebidensya ang gikinahanglan aron matubag kung nganong ang usa ka butang molutaw sa tubig-dagat (1.03 g/cm³) apan molubog sa rubbing alcohol (0.79 g/cm³)?'
    },
    choices: [
      {
        'en': 'Its color, texture, and container shape.',
        'tl': 'Ang kulay, tekstura, at hugis ng lalagyan nito.',
        'ceb': 'Ang kolor, tekstura, ug porma sa sudlanan niini.'
      },
      {
        'en':
            'Its measured mass and volume, its calculated average density, and a comparison with each fluid\'s density.',
        'tl':
            'Ang nasukat na mass at volume nito, ang nakuwentang average density, at ang paghahambing nito sa density ng bawat fluid.',
        'ceb':
            'Ang gisukod nga mass ug volume niini, ang nakuwentang average density, ug ang pagkalahi-lahi niini sa density sa matag fluid.'
      },
      {
        'en': 'Its weight in air alone without measuring volume.',
        'tl':
            'Ang bigat nito sa hangin lamang nang hindi sinusukat ang volume.',
        'ceb':
            'Ang kabug-aton niini sa hangin lamang nga walay pagsukod sa volume.'
      },
      {
        'en': 'The temperature of the room only.',
        'tl': 'Ang temperatura ng silid lamang.',
        'ceb': 'Ang temperatura sa kwarto lamang.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-9',
    prompt: {
      'en': 'How can accurate measurements help predict floating behavior?',
      'tl':
          'Paano makatutulong ang mga tumpak na sukat sa paghula kung lulutang o lulubog ang isang bagay?',
      'ceb':
          'Sa unsang paagi makatabang ang tukmang pagsukod sa pagtag-na kung molutaw ba o molubog ang usa ka butang?a'
    },
    choices: [
      {
        'en': 'They help determine an object\'s density.',
        'tl':
            'Nakakatulong ang mga ito upang matukoy ang density ng isang bagay.',
        'ceb': 'Makatabang kini mahibal-an ang density sa usa ka butang.'
      },
      {
        'en': 'They change the object\'s mass.',
        'tl': 'Binabago ng mga ito ang mass ng isang bagay.',
        'ceb': 'Mausab niini ang mass sa usa ka butang.'
      },
      {
        'en': 'They make all objects float.',
        'tl': 'Pinapalutang ng mga ito ang lahat ng bagay.',
        'ceb': 'Makaplutaw kini sa tanang butang.'
      },
      {
        'en': 'They remove the object\'s volume.',
        'tl': 'Inaalis ng mga ito ang volume ng isang bagay.',
        'ceb': 'Tangtangon niini ang bolyum sa usa ka butang.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's4-quiz-10',
    prompt: {
      'en':
          'A stone has a mass of 150 g and displaces 60 mL of water. Based on its calculated density (2.50 g/ cm³), what will happen when placed in water (1.00 g/ cm³)?',
      'tl':
          'Ang bato ay may mass na 150 g at nakatapon nang 60 mL na tubig. Base sa calculated density (2.50 g/ cm³), anong mangyayari kapag inilagay ito sa tubig (1.00 g/ cm³)?',
      'ceb':
          'Ang bato adunay mass nga 150 g ug nakataboy og 60 mL nga tubig. Base sa nakuwentang density niini (2.50 g/cm³), unsay mahitabo kung ibutang kini sa tubig (1.00 g/cm³)?'
    },
    choices: [
      {
        'en': 'It will float on the surface.',
        'tl': 'Lulutang ito sa ibabaw ng tubig.',
        'ceb': 'Molutaw kini sa ibabaw sa tubig.'
      },
      {
        'en': 'It will remain suspended in the middle.',
        'tl': 'Mananatili ito sa gitna ng tubig.',
        'ceb': 'Magpabilin kini nga naglutaw sa tunga-tunga sa tubig.'
      },
      {
        'en': 'It will sink because 2.50 g/ cm³ > 1.00 g/ cm³.',
        'tl':
            'Lulubog ito dahil mas mataas ang 2.50 g/cm³ kaysa sa 1.00 g/cm³.',
        'ceb': 'Molubog kini tungod kay 2.50 g/ cm³ > 1.00 g/ cm³.'
      },
      {
        'en': 'It will float if the container is deeper.',
        'tl': 'Lulutang ito kung mas malalim ang lalagyan.',
        'ceb': 'Molutaw kini kung mas lawom ang sudlanan.'
      },
    ],
    answer: 2,
  ),
];
