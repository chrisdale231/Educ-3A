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
        sessionNumber: 4,
        game: true,
        questions: conquerQuestions,
        state: state,
        audio: audio,
        nextStage: QuizScreen(state: state, audio: audio),
        title: 'Float or Sink Detective: Multi-Fluid Cargo Sorter',
        stimulusBuilder: (context, index) => _CargoSorter(
          key: ValueKey('cargo-$index'),
          index: index,
          language: state.languageCode,
        ),
      );
}

/// A movable crate lets learners make a visual prediction before choosing the
/// matching calculation in the source question below.
class _CargoSorter extends StatefulWidget {
  const _CargoSorter({super.key, required this.index, required this.language});
  final int index;
  final String language;

  @override
  State<_CargoSorter> createState() => _CargoSorterState();
}

class _CargoSorterState extends State<_CargoSorter> {
  bool onDeck = true;

  static const masses = [340, 340, 440, 525, 606];
  static const volumes = [500, 400, 500, 500, 600];
  static const fluids = [
    'Gasoline',
    'Rubbing alcohol',
    'Cooking oil',
    'Pure water',
    'Seawater',
  ];

  String tr(String en, String tl, String ceb) => widget.language == 'tl'
      ? tl
      : widget.language == 'ceb'
          ? ceb
          : en;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(
              '${masses[widget.index]} g ÷ ${volumes[widget.index]} cm³ · ${fluids[widget.index]}'),
          const SizedBox(height: 6),
          Container(
            height: 130,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE7F9FF),
                  Color(0xFF37C7F7),
                  Color(0xFF07519D)
                ],
              ),
            ),
            child: Stack(
              children: [
                AnimatedAlign(
                  alignment:
                      onDeck ? const Alignment(0, -.7) : const Alignment(0, .7),
                  duration: const Duration(milliseconds: 350),
                  child: const Icon(Icons.inventory_2_rounded,
                      size: 46, color: Color(0xFFCC8744)),
                ),
                Align(
                  alignment: Alignment.topLeft,
                  child: TextButton(
                    onPressed: () => setState(() => onDeck = true),
                    child: Text(
                        tr('Surface Deck', 'Surface Deck', 'Surface Deck')),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: TextButton(
                    onPressed: () => setState(() => onDeck = false),
                    child: Text(tr('Deep Hold', 'Deep Hold', 'Deep Hold')),
                  ),
                ),
              ],
            ),
          ),
          Text(tr(
              'Tap a destination, then select your calculated answer.',
              'Pumili ng lugar, saka piliin ang nakuwentang sagot.',
              'Pilia ang dapit, dayon pilia ang nakuwentang tubag.')),
        ],
      );
}

const conquerQuestions = <SourceQuestion>[
  SourceQuestion(
    id: 's4-game-1',
    prompt: {
      'en':
          'A cargo crate has a mass of 340g and a volume of 500cm³. What is its average density, and will it float or sink in gasoline?',
      'tl':
          'Ang isang kahon ay may mass na 340g at volume na 500cm³. Ano ang average density nito, at lulutang ba ito o lulubog sa gasolina?',
      'ceb':
          'Ang usa ka kahon adunay mass nga 340g ug volume nga 500cm³. Unsa ang average density niini, ug molutaw ba kini o molubog sa gasolina?'
    },
    choices: [
      {
        'en': '0.68 g/cm³ → surface deck (float)',
        'tl': '0.68 g/cm³ → surface deck (lulutang)',
        'ceb': '0.68 g/cm³ → surface deck (molutaw)'
      },
      {
        'en': '1.47 g/cm³ → deep hold (sink)',
        'tl': '1.47 g/cm³ → deep hold (lulubog)',
        'ceb': '1.47 g/cm³ → deep hold (molubog)'
      },
      {
        'en': '0.68 g/cm³ → deep hold (sink)',
        'tl': '0.68 g/cm³ → deep hold (lulubog)',
        'ceb': '0.68 g/cm³ → deep hold (molubog)'
      },
      {
        'en': '0.75 g/cm³ → surface deck (float)',
        'tl': '0.75 g/cm³ → surface deck (lulutang)',
        'ceb': '0.75 g/cm³ → surface deck (molutaw)'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's4-game-2',
    prompt: {
      'en':
          'A cargo crate has a mass of 340g and a volume of 400cm³. What is its average density, and will it float or sink in rubbing alcohol?',
      'tl':
          'Ang isang kahon ay may mass na 340g at volume na 400cm³. Ano ang average density nito, at lulutang ba ito o lulubog sa rubbing alcohol?',
      'ceb':
          'Ang usa ka kahon adunay mass nga 340g ug volume nga 400cm³. Unsa ang average density niini, ug molutaw ba kini o molubog sa rubbing alcohol?'
    },
    choices: [
      {
        'en': '0.85 g/cm³ → surface deck (float)',
        'tl': '0.85 g/cm³ → surface deck (lulutang)',
        'ceb': '0.85 g/cm³ → surface deck (molutaw)'
      },
      {
        'en': '0.85 g/cm³ → deep hold (sink)',
        'tl': '0.85 g/cm³ → deep hold (lulubog)',
        'ceb': '0.85 g/cm³ → deep hold (molubog)'
      },
      {
        'en': '1.18 g/cm³ → deep hold (sink)',
        'tl': '1.18 g/cm³ → deep hold (lulubog)',
        'ceb': '1.18 g/cm³ → deep hold (molubog)'
      },
      {
        'en': '0.74 g/cm³ → surface deck (float)',
        'tl': '0.74 g/cm³ → surface deck (lulutang)',
        'ceb': '0.74 g/cm³ → surface deck (molutaw)'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-game-3',
    prompt: {
      'en':
          'A cargo crate has a mass of 440g and a volume of 500cm³. What is its average density, and will it float or sink in cooking oil?',
      'tl':
          'Ang isang kahon ay may mass na 440g at volume na 500cm³. Ano ang average density nito, at lulutang ba ito o lulubog sa mantika?',
      'ceb':
          'Ang usa ka kahon adunay mass nga 440g ug volume nga 500cm³. Unsa ang average density niini, ug molutaw ba kini o molubog sa mantika?'
    },
    choices: [
      {
        'en': '0.88 g/cm³ → deep hold (sink)',
        'tl': '0.88 g/cm³ → deep hold (lulubog)',
        'ceb': '0.88 g/cm³ → deep hold (molubog)'
      },
      {
        'en': '1.14 g/cm³ → deep hold (sink)',
        'tl': '1.14 g/cm³ → deep hold (lulubog)',
        'ceb': '1.14 g/cm³ → deep hold (molubog)'
      },
      {
        'en': '0.88 g/cm³ → surface deck (float)',
        'tl': '0.88 g/cm³ → surface deck (lulutang)',
        'ceb': '0.88 g/cm³ → surface deck (molutaw)'
      },
      {
        'en': '0.96 g/cm³ → surface deck (float)',
        'tl': '0.96 g/cm³ → surface deck (lulutang)',
        'ceb': '0.96 g/cm³ → surface deck (molutaw)'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's4-game-4',
    prompt: {
      'en':
          'A cargo crate has a mass of 525g and a volume of 500cm³. What is its average density, and will it float or sink in pure water?',
      'tl':
          'Ang isang kahon ay may mass na 525g at volume na 500cm³. Ano ang average density nito, at lulutang ba ito o lulubog sa purong tubig?',
      'ceb':
          'Ang usa ka kahon adunay mass nga 525g ug volume nga 500cm³. Unsa ang average density niini, ug molutaw ba kini o molubog sa limpyo nga tubig?'
    },
    choices: [
      {
        'en': '0.95 g/cm³ → surface deck (float)',
        'tl': '0.95 g/cm³ → surface deck (lulutang)',
        'ceb': '0.95 g/cm³ → surface deck (molutaw)'
      },
      {
        'en': '1.05 g/cm³ → deep hold (sink)',
        'tl': '1.05 g/cm³ → deep hold (lulubog)',
        'ceb': '1.05 g/cm³ → deep hold (molubog)'
      },
      {
        'en': '1.05 g/cm³ → surface deck (float)',
        'tl': '1.05 g/cm³ → surface deck (lulutang)',
        'ceb': '1.05 g/cm³ → surface deck (molutaw)'
      },
      {
        'en': '1.25 g/cm³ → deep hold (sink)',
        'tl': '1.25 g/cm³ → deep hold (lulubog)',
        'ceb': '1.25 g/cm³ → deep hold (molubog)'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-game-5',
    prompt: {
      'en':
          'A cargo crate has a mass of 606g and a volume of 600cm³. What is its average density, and will it float or sink in seawater?',
      'tl':
          'Ang isang kahon ay may mass na 606g at volume na 600cm³. Ano ang average density nito, at lulutang ba ito o lulubog sa tubig-dagat?',
      'ceb':
          'Ang isang kahon ay may mass na 606g at volume na 600cm³. Unsa ang average density niini, ug molutaw ba kini o molubog sa tubig sa dagat?'
    },
    choices: [
      {
        'en': '1.01 g/cm³ → deep hold (sink)',
        'tl': '1.01 g/cm³ → deep hold (lulubog)',
        'ceb': '1.01 g/cm³ → deep hold (molubog)'
      },
      {
        'en': '0.99 g/cm³ → surface deck (float)',
        'tl': '0.99 g/cm³ → surface deck (lulutang)',
        'ceb': '0.99 g/cm³ → surface deck (molutaw)'
      },
      {
        'en': '1.01 g/cm³ → surface deck (float)',
        'tl': '1.01 g/cm³ → surface deck (lulutang)',
        'ceb': '1.01 g/cm³ → surface deck (molutaw)'
      },
      {
        'en': '1.06 g/cm³ → deep hold (sink)',
        'tl': '1.06 g/cm³ → deep hold (lulubog)',
        'ceb': '1.06 g/cm³ → deep hold (molubog)'
      },
    ],
    answer: 2,
  ),
];
