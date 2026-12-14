import 'package:flutter/material.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_physics.dart';
import '../../../widgets/session_stage_progress.dart';
import '../../../widgets/source_question.dart';
import 'session4_language_picker.dart';

/// The two practice sorters and the five scored questions share one sequence.
/// The question data itself stays in game_screen.dart.
class CargoLevel {
  const CargoLevel(
      this.mass, this.volume, this.fluid, this.fluidDensity, this.color);
  final double mass, volume, fluidDensity;
  final List<String> fluid;
  final Color color;
  double get density => SessionPhysics.density(mass, volume);
  String get route => SessionPhysics.behavior(density, fluidDensity);
}

const cargoLevels = <CargoLevel>[
  CargoLevel(
      340, 500, ['Gasoline', 'Gasolina', 'Gasolina'], .75, Color(0xFFFFC830)),
  CargoLevel(
      340,
      400,
      ['Rubbing Alcohol', 'Rubbing Alcohol', 'Rubbing Alcohol'],
      .79,
      Color(0xFFC7ADFF)),
  CargoLevel(
      440, 500, ['Cooking Oil', 'Mantika', 'Mantika'], .92, Color(0xFFFFCA23)),
  CargoLevel(525, 500, ['Pure Water', 'Purong Tubig', 'Limpyo nga Tubig'], 1,
      Color(0xFF00C5F5)),
  CargoLevel(606, 600, ['Seawater', 'Tubig-dagat', 'Tubig sa Dagat'], 1.03,
      Color(0xFF27D9DA)),
];

/// Later learning retries never overwrite the first graded answer.
void recordCargoAnswer(Map<int, Map<String, Object?>> answers, int index,
    int choice, SourceQuestion question, CargoLevel level) {
  final existing = answers[index];
  if (existing != null) {
    existing['retry_count'] = (existing['retry_count'] as int) + 1;
    return;
  }
  answers[index] = {
    'question_id': question.id,
    'question_number': index + 1,
    'selected_answer_index': choice,
    'correct_answer_index': question.answer,
    'correct': choice == question.answer,
    'original_submitted_answer': String.fromCharCode(65 + choice),
    'retry_count': 0,
    'submitted_at': DateTime.now().toUtc().toIso8601String(),
    'object_density_g_cm3': level.density,
    'fluid_density_g_cm3': level.fluidDensity,
    'correct_route': level.route,
    'calculation':
        '${level.mass.toInt()} ÷ ${level.volume.toInt()} = ${level.density.toStringAsFixed(2)} g/cm³',
  };
}

int cargoCorrectCount(Map<int, Map<String, Object?>> answers) =>
    answers.values.where((answer) => answer['correct'] == true).length;

class ConquerCargoScreen extends StatefulWidget {
  const ConquerCargoScreen(
      {super.key,
      required this.state,
      required this.audio,
      required this.questions});
  final AppState state;
  final AudioService audio;
  final List<SourceQuestion> questions;
  @override
  State<ConquerCargoScreen> createState() => _ConquerCargoScreenState();
}

class _ConquerCargoScreenState extends State<ConquerCargoScreen> {
  // 0 start, 1 practice 1, 2–4 questions 1–3, 5 practice 2,
  // 6–7 questions 4–5, 8 results, 9 review.
  int phase = 0, reviewIndex = 0;
  int? selectedAnswer;
  String densityInput = '';
  String? selectedRoute, notice;
  bool onConveyor = false,
      delivered = false,
      saving = false,
      saved = false,
      scoreSaved = false,
      feedbackOpen = false;
  final firstAnswers = <int, Map<String, Object?>>{};
  final practiceAttempts = <Map<String, Object?>>[];
  late String attemptId;

  @override
  void initState() {
    super.initState();
    attemptId = DateTime.now().microsecondsSinceEpoch.toString();
  }

  int get lang => widget.state.languageCode == 'tl'
      ? 1
      : widget.state.languageCode == 'ceb'
          ? 2
          : 0;
  String get langCode => widget.state.languageCode;
  String tr(String en, String tl, String ceb) => [en, tl, ceb][lang];
  String local(List<String> values) => values[lang];
  int get questionIndex => phase >= 6 ? phase - 3 : phase - 2;
  bool get practice => phase == 1 || phase == 5;
  bool get question => phase >= 2 && phase <= 7 && phase != 5;
  CargoLevel get level =>
      cargoLevels[practice ? (phase == 1 ? 0 : 1) : questionIndex];
  String routeName(String value) => value == 'Floats'
      ? tr('Surface Deck • Float', 'Ibabaw • Lulutang', 'Ibabaw • Molutaw')
      : value == 'Sinks'
          ? tr('Deep Hold • Sink', 'Ilalim • Lulubog', 'Ilalom • Molubog')
          : tr('Suspended', 'Nakasuspinde', 'Nakasuspinde');
  int get correctCount => cargoCorrectCount(firstAnswers);

  void restart() => setState(() {
        phase = 0;
        reviewIndex = 0;
        selectedAnswer = null;
        densityInput = '';
        selectedRoute = null;
        notice = null;
        delivered = false;
        onConveyor = false;
        saving = false;
        saved = false;
        scoreSaved = false;
        feedbackOpen = false;
        firstAnswers.clear();
        practiceAttempts.clear();
        attemptId = DateTime.now().microsecondsSinceEpoch.toString();
      });

  void advance() => setState(() {
        phase++;
        selectedAnswer = null;
        densityInput = '';
        selectedRoute = null;
        notice = null;
        delivered = false;
        onConveyor = false;
      });

  void key(String value) => setState(() {
        if (value == '⌫') {
          if (densityInput.isNotEmpty) {
            densityInput = densityInput.substring(0, densityInput.length - 1);
          }
        } else if (value != '.' || !densityInput.contains('.')) {
          densityInput += value;
        }
        notice = null;
      });

  Future<void> checkPractice() async {
    if (feedbackOpen) return;
    final entered = double.tryParse(densityInput);
    if (entered == null || selectedRoute == null) {
      setState(() => notice = tr(
          'Enter density and choose a route.',
          'Ilagay ang density at pumili ng ruta.',
          'Isulod ang density ug pagpili og ruta.'));
      return;
    }
    final correct = (entered - level.density).abs() < .00001 &&
        selectedRoute == level.route;
    feedbackOpen = true;
    practiceAttempts.add({
      'practice': phase == 1 ? 1 : 2,
      'density_entered': entered,
      'route_selected': selectedRoute,
      'correct': correct,
      'time': DateTime.now().toUtc().toIso8601String(),
    });
    if (correct) {
      setState(() => onConveyor = true);
      await Future<void>.delayed(const Duration(milliseconds: 260));
      if (!mounted) return;
      setState(() => delivered = true);
      await Future<void>.delayed(const Duration(milliseconds: 520));
      if (!mounted) return;
    }
    await feedback(correct, isPractice: true);
  }

  Future<void> checkQuestion() async {
    if (selectedAnswer == null || saving || feedbackOpen) return;
    feedbackOpen = true;
    final index = questionIndex;
    final item = widget.questions[index];
    final correct = selectedAnswer == item.answer;
    recordCargoAnswer(firstAnswers, index, selectedAnswer!, item, level);
    if (correct) {
      setState(() => onConveyor = true);
      await Future<void>.delayed(const Duration(milliseconds: 260));
      if (!mounted) return;
      setState(() => delivered = true);
      await Future<void>.delayed(const Duration(milliseconds: 520));
      if (!mounted) return;
    }
    await feedback(correct, isPractice: false);
  }

  Future<void> feedback(bool correct, {required bool isPractice}) async {
    if (!mounted) return;
    final current = level;
    final next = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: Colors.cyan, width: 3)),
        backgroundColor: const Color(0xFFE6FAFF),
        title: Column(children: [
          Icon(correct ? Icons.check_circle : Icons.cancel,
              color: correct ? Colors.green : Colors.red, size: 68),
          Text(
              correct
                  ? tr('Correct!', 'Tama!', 'Sakto!')
                  : tr('Try Again', 'Subukan Muli', 'Sulayi Pag-usab'),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
        content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
              '${current.mass.toInt()} g ÷ ${current.volume.toInt()} cm³ = ${current.density.toStringAsFixed(2)} g/cm³',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
              '${current.density.toStringAsFixed(2)} ${current.route == 'Floats' ? '<' : current.route == 'Sinks' ? '>' : '='} ${current.fluidDensity.toStringAsFixed(2)} (${local(current.fluid)})',
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(routeName(current.route),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: correct ? Colors.green : Colors.red,
                  fontSize: 21,
                  fontWeight: FontWeight.bold)),
          Text(
              current.route == 'Floats'
                  ? tr(
                      'The crate is less dense than the fluid, so it floats.',
                      'Mas mababa ang density ng kahon kaya lulutang ito.',
                      'Mas ubos ang density sa kahon busa molutaw kini.')
                  : tr(
                      'The crate is denser than the fluid, so it sinks.',
                      'Mas mataas ang density ng kahon kaya lulubog ito.',
                      'Mas taas ang density sa kahon busa molubog kini.'),
              textAlign: TextAlign.center),
        ])),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
              onPressed: () => showDialog<void>(
                  context: dialogContext,
                  builder: (context) => AlertDialog(
                          title: Text(
                              tr('Review Calculation', 'Balikan ang Pagkuwenta',
                                  'Balika ang Pagkuwenta')),
                          content: Text(
                              'ρ = m ÷ V\n${current.mass.toInt()} g ÷ ${current.volume.toInt()} cm³ = ${current.density.toStringAsFixed(2)} g/cm³\n${current.density.toStringAsFixed(2)} ${current.route == 'Floats' ? '<' : '>'} ${current.fluidDensity.toStringAsFixed(2)} g/cm³'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('OK'))
                          ])),
              child: Text(tr('REVIEW CALCULATION', 'BALIKAN ANG PAGKUWENTA',
                  'BALIKA ANG PAGKUWENTA'))),
          if (!correct)
            TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'retry'),
                child:
                    Text(tr('TRY AGAIN', 'SUBUKAN MULI', 'SULAYI PAG-USAB'))),
          if (correct || !isPractice)
            ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, 'next'),
                child: Text(isPractice
                    ? tr('NEXT LEVEL', 'SUSUNOD NA LEVEL', 'SUNOD NGA LEVEL')
                    : phase == 7
                        ? tr('VIEW RESULTS', 'TINGNAN ANG RESULTA',
                            'TAN-AWA ANG RESULTA')
                        : tr('NEXT QUESTION', 'SUSUNOD NA TANONG',
                            'SUNOD NGA PANGUTANA'))),
        ],
      ),
    );
    if (!mounted) return;
    feedbackOpen = false;
    if (next == 'next') {
      if (phase == 7) {
        await finish();
      } else {
        advance();
      }
    } else if (next == 'retry') {
      setState(() {
        densityInput = '';
        selectedRoute = null;
        selectedAnswer = null;
        delivered = false;
        onConveyor = false;
      });
    }
  }

  Future<void> finish() async {
    if (saving || saved || firstAnswers.length != 5) return;
    setState(() => saving = true);
    try {
      // The existing game attempt stores the graded 0–5 score in SQLite and
      // queues the matching Supabase game_attempt. The observation carries
      // per-question details without inventing additional assessment points.
      if (!scoreSaved) {
        await widget.state.recordGame(correctCount, sessionNumber: 4, total: 5);
        scoreSaved = true;
      }
      await widget.state.recordSimulationTrial(4, 'CONQUER', {
        'trial_id': 's4-conquer-$attemptId',
        'activity_id': 'session4_cargo_sorter',
        'time': DateTime.now().toUtc().toIso8601String(),
        'practice_attempts': practiceAttempts,
        'questions': [for (var i = 0; i < 5; i++) firstAnswers[i]],
        'correct_count': correctCount,
        'incorrect_count': 5 - correctCount,
        'total': 5,
        'percentage': correctCount * 20,
        'completed_levels': 5,
        'completion_status': 'completed',
      });
      await SessionStageProgress.complete(4, 'conquer', state: widget.state);
      if (mounted) {
        setState(() {
          saved = true;
          saving = false;
          phase = 8;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          notice = tr('Could not save the game. Tap View Results to retry.',
              'Hindi na-save. Subukan muli.', 'Wala ma-save. Sulayi pag-usab.');
        });
      }
    }
  }

  Widget panel(Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF12324D)
            : const Color(0xFFECFAFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF00C6F5), width: 2),
        boxShadow: const [BoxShadow(color: Color(0x44047DCC), blurRadius: 10)],
      ),
      child: child);

  Widget heading(String title) => Text(title,
      textAlign: TextAlign.center,
      style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : const Color(0xFF06145C)));

  Widget action(String label, VoidCallback? onTap, {bool secondary = false}) =>
      ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
              backgroundColor:
                  secondary ? Colors.white : const Color(0xFF0667E8),
              foregroundColor:
                  secondary ? const Color(0xFF06145C) : Colors.white,
              minimumSize: const Size(0, 52),
              side: const BorderSide(color: Colors.cyan, width: 2),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30))),
          child: Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold)));

  Widget fluidCard(CargoLevel current) => Container(
      width: 130,
      height: 192,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue, width: 3)),
      child: Stack(children: [
        Align(
            alignment: Alignment.bottomCenter,
            child: Container(
                height: 135, color: current.color.withValues(alpha: .75))),
        Center(
            child: Container(
                padding: const EdgeInsets.all(5),
                color: Colors.white,
                child: Text(
                    '${local(current.fluid)}\nρ = ${current.fluidDensity.toStringAsFixed(2)} g/cm³',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF06145C))))),
      ]));

  Widget cargoScene(CargoLevel current) => panel(Column(children: [
        Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              fluidCard(current),
              SizedBox(
                  width: 140,
                  height: 192,
                  child: Stack(children: [
                    AnimatedAlign(
                        duration: const Duration(milliseconds: 500),
                        alignment: delivered
                            ? current.route == 'Floats'
                                ? Alignment.topRight
                                : Alignment.bottomRight
                            : onConveyor
                                ? Alignment.center
                                : Alignment.centerLeft,
                        child: Container(
                            width: 115,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                color: const Color(0xFFCD853B),
                                border: Border.all(
                                    color: const Color(0xFF86400C), width: 3),
                                borderRadius: BorderRadius.circular(9)),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.inventory_2,
                                      color: Color(0xFFFFD68A), size: 38),
                                  Text(
                                      '${current.mass.toInt()} g\n${current.volume.toInt()} cm³',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold)),
                                ]))),
                  ])),
              Column(mainAxisSize: MainAxisSize.min, children: [
                _routeTile('Floats', Icons.waves, enabled: practice),
                const SizedBox(height: 10),
                _routeTile('Sinks', Icons.arrow_downward, enabled: practice),
              ]),
            ]),
        if (delivered)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                  tr('✓ Cargo delivered', '✓ Naihahatid ang kargamento',
                      '✓ Naabot ang kargamento'),
                  style: const TextStyle(
                      color: Colors.green, fontWeight: FontWeight.bold))),
      ]));

  Widget _routeTile(String route, IconData icon, {required bool enabled}) =>
      InkWell(
        onTap: enabled
            ? () => setState(() {
                  selectedRoute = route;
                  notice = null;
                })
            : null,
        child: Container(
            width: 160,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
                color: selectedRoute == route
                    ? const Color(0xFFB1F1FF)
                    : Colors.white,
                border: Border.all(
                    color: selectedRoute == route ? Colors.blue : Colors.cyan,
                    width: selectedRoute == route ? 3 : 1),
                borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              Icon(icon, color: Colors.blue),
              const SizedBox(width: 5),
              Expanded(
                  child: Text(routeName(route),
                      style: const TextStyle(
                          color: Color(0xFF06145C),
                          fontWeight: FontWeight.bold)))
            ])),
      );

  Widget startPage() => Column(children: [
        cargoScene(cargoLevels[0]),
        const SizedBox(height: 12),
        panel(Column(children: [
          Text(
              tr(
                  '1. Read the crate’s mass and volume.\n2. Calculate ρ = m ÷ V.\n3. Compare with the fluid and choose a route.',
                  '1. Basahin ang mass at volume.\n2. Kuwentahin ang ρ = m ÷ V.\n3. Ihambing sa fluid at pumili ng ruta.',
                  '1. Basaha ang mass ug volume.\n2. Kuwentaha ang ρ = m ÷ V.\n3. Itandi sa fluid ug pagpili og ruta.'),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(),
          Wrap(spacing: 7, runSpacing: 7, children: [
            for (final level in cargoLevels)
              Chip(
                  label: Text(
                      '${local(level.fluid)} ${level.fluidDensity.toStringAsFixed(2)} g/cm³')),
          ]),
        ])),
        const SizedBox(height: 14),
        SizedBox(
            width: double.infinity,
            child: action(
                tr('START GAME', 'SIMULAN ANG LARO', 'SUGDI ANG DULA'),
                advance)),
      ]);

  Widget practicePage() => Column(children: [
        panel(Text(
            tr(
                'Practice Game ${phase == 1 ? 1 : 2}/2 • Calculate density, then sort the crate.',
                'Pagsasanay ${phase == 1 ? 1 : 2}/2 • Kuwentahin ang density at ayusin ang kahon.',
                'Praktis ${phase == 1 ? 1 : 2}/2 • Kuwentaha ang density ug han-aya ang kahon.'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        const SizedBox(height: 10),
        cargoScene(level),
        const SizedBox(height: 10),
        panel(Column(children: [
          Text(
              '${tr('Mass', 'Mass', 'Mass')}: ${level.mass.toInt()} g     ${tr('Volume', 'Volume', 'Volume')}: ${level.volume.toInt()} cm³'),
          const Text('ρ = m ÷ V',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(
              '${tr('Enter density', 'Ilagay ang density', 'Isulod ang density')}: $densityInput g/cm³',
              style: const TextStyle(fontSize: 20)),
          for (final row in const <List<String>>[
            ['1', '2', '3', '4', '5', '.'],
            ['6', '7', '8', '9', '0', '⌫']
          ])
            Row(children: [
              for (final value in row)
                Expanded(
                    child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: OutlinedButton(
                            onPressed: () => key(value), child: Text(value))))
            ]),
        ])),
        const SizedBox(height: 10),
        if (notice != null)
          Text(notice!, style: const TextStyle(color: Colors.red)),
        SizedBox(
            width: double.infinity,
            child: action(
                tr('CHECK ROUTE', 'SURIIN ANG RUTA', 'SUSIHA ANG RUTA'),
                checkPractice)),
      ]);

  Widget questionPage() {
    final item = widget.questions[questionIndex];
    return Column(children: [
      cargoScene(level),
      const SizedBox(height: 10),
      panel(Text(item.question(langCode),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
      const SizedBox(height: 10),
      LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth >= 510
            ? (constraints.maxWidth - 10) / 2
            : constraints.maxWidth;
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (var i = 0; i < 4; i++)
            InkWell(
                onTap: () => setState(() {
                      selectedAnswer = i;
                      notice = null;
                    }),
                child: SizedBox(
                    width: width,
                    child: panel(Row(children: [
                      CircleAvatar(child: Text(String.fromCharCode(65 + i))),
                      const SizedBox(width: 9),
                      Expanded(
                          child: Text(item.choice(i, langCode),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold))),
                      if (selectedAnswer == i)
                        const Icon(Icons.check_circle, color: Colors.blue),
                    ]))))
        ]);
      }),
      const SizedBox(height: 14),
      SizedBox(
          width: double.infinity,
          child: action(
              tr('CHECK ANSWER', 'SURIIN ANG SAGOT', 'SUSIHA ANG TUBAG'),
              selectedAnswer == null ? null : checkQuestion)),
      if (notice != null)
        Text(notice!, style: const TextStyle(color: Colors.red)),
    ]);
  }

  Widget resultsPage() => Column(children: [
        panel(Column(children: [
          const Icon(Icons.emoji_events, color: Colors.amber, size: 70),
          heading(tr('Cargo Sorter Complete!', 'Tapos na ang Cargo Sorter!',
              'Nahuman na ang Cargo Sorter!')),
          Text(tr('5/5 levels completed', '5/5 level ang natapos',
              '5/5 ka level ang nahuman')),
          Text('$correctCount/5 ${tr('correct', 'tama', 'sakto')}',
              style:
                  const TextStyle(fontSize: 29, fontWeight: FontWeight.bold)),
          Text(
              '${tr('Incorrect', 'Mali', 'Sayop')}: ${5 - correctCount}  •  ${tr('Score', 'Iskor', 'Iskor')}: ${correctCount * 20}%'),
          if (correctCount == 5)
            Text(tr(
                'Excellent! Every crate was sorted correctly.',
                'Napakahusay! Tama ang lahat ng kahon.',
                'Maayo kaayo! Sakto ang tanang kahon.')),
        ])),
        const SizedBox(height: 12),
        panel(Column(children: [
          heading(tr(
              'Cargo Results Manifest',
              'Talaan ng Resulta ng Kargamento',
              'Talaan sa Resulta sa Kargamento')),
          for (var i = 0; i < 5; i++)
            ListTile(
                onTap: () => setState(() {
                      reviewIndex = i;
                      phase = 9;
                    }),
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(
                    '${local(cargoLevels[i].fluid)} • ${cargoLevels[i].density.toStringAsFixed(2)} g/cm³'),
                subtitle: Text(routeName(cargoLevels[i].route)),
                trailing: Icon(
                    firstAnswers[i]?['correct'] == true
                        ? Icons.check_circle
                        : Icons.cancel,
                    color: firstAnswers[i]?['correct'] == true
                        ? Colors.green
                        : Colors.red)),
          const Divider(),
          Text(tr(
              'ρ = m ÷ V. Compare object density with fluid density to decide float or sink.',
              'ρ = m ÷ V. Ihambing ang density ng bagay at fluid.',
              'ρ = m ÷ V. Itandi ang density sa butang ug fluid.')),
        ])),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: action(tr('CONTINUE', 'MAGPATULOY', 'PADAYON'),
                  saved ? () => Navigator.pop(context) : null)),
          const SizedBox(width: 8),
          Expanded(
              child: action(
                  tr('PLAY AGAIN', 'MAGLARO MULI', 'DULA PAG-USAB'), restart,
                  secondary: true))
        ]),
        const SizedBox(height: 8),
        SizedBox(
            width: double.infinity,
            child: action(
                tr('REVIEW QUESTIONS', 'BALIKAN ANG MGA TANONG',
                    'BALIKA ANG MGA PANGUTANA'),
                () => setState(() {
                      phase = 9;
                      reviewIndex = 0;
                    }),
                secondary: true)),
      ]);

  Widget reviewPage() {
    final item = widget.questions[reviewIndex];
    final original = firstAnswers[reviewIndex]!['selected_answer_index'] as int;
    final current = cargoLevels[reviewIndex];
    return Column(children: [
      panel(Column(children: [
        heading(tr('Review Questions', 'Balikan ang mga Tanong',
            'Balika ang mga Pangutana')),
        Text(
            '${tr('Question', 'Tanong', 'Pangutana')} ${reviewIndex + 1}/5 • $correctCount/5 ${tr('correct', 'tama', 'sakto')} • ${correctCount * 20}%'),
        const SizedBox(height: 10),
        Text(item.question(langCode),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        for (var i = 0; i < 4; i++)
          Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  color: i == item.answer
                      ? const Color(0xFFB5F3C4)
                      : i == original
                          ? const Color(0xFFFFC8C8)
                          : Colors.white),
              child: Text(
                  '${String.fromCharCode(65 + i)}. ${item.choice(i, langCode)}')),
        Text(
            '${tr('Your Answer', 'Iyong Sagot', 'Imong Tubag')}: ${String.fromCharCode(65 + original)}  •  ${tr('Correct Answer', 'Tamang Sagot', 'Saktong Tubag')}: ${String.fromCharCode(65 + item.answer)}'),
        Text(
            '${tr('Density Calculation', 'Pagkuwenta ng Density', 'Pagkuwenta sa Density')}: ${current.mass.toInt()} ÷ ${current.volume.toInt()} = ${current.density.toStringAsFixed(2)} g/cm³'),
        Text(
            '${tr('Fluid Density', 'Density ng Fluid', 'Density sa Fluid')}: ${current.fluidDensity.toStringAsFixed(2)} g/cm³'),
        Text(
            '${tr('Correct Route', 'Tamang Ruta', 'Saktong Ruta')}: ${routeName(current.route)}'),
        Text(current.route == 'Floats'
            ? tr(
                'The crate is less dense than this fluid, so it floats.',
                'Mas mababa ang density ng kahon kaysa sa fluid kaya lulutang ito.',
                'Mas ubos ang density sa kahon kaysa sa fluid busa molutaw kini.')
            : tr(
                'The crate is denser than this fluid, so it sinks.',
                'Mas mataas ang density ng kahon kaysa sa fluid kaya lulubog ito.',
                'Mas taas ang density sa kahon kaysa sa fluid busa molubog kini.')),
      ])),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
            child: action(tr('PREVIOUS', 'NAUNA', 'MIAGI'),
                reviewIndex == 0 ? null : () => setState(() => reviewIndex--),
                secondary: true)),
        const SizedBox(width: 8),
        Expanded(
            child: action(tr('NEXT', 'SUSUNOD', 'SUNOD'),
                reviewIndex == 4 ? null : () => setState(() => reviewIndex++),
                secondary: true))
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(
            child: action(
                tr('BACK TO RESULTS', 'BALIK SA RESULTA', 'BALIK SA RESULTA'),
                () => setState(() => phase = 8),
                secondary: true)),
        const SizedBox(width: 8),
        Expanded(
            child: action(tr('CONTINUE', 'MAGPATULOY', 'PADAYON'),
                saved ? () => Navigator.pop(context) : null))
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final background = widget.state.lightMode
        ? 'assets/images/sessions_light_background.png'
        : 'assets/images/sessions_dark_background.png';
    return Scaffold(
        body: Stack(fit: StackFit.expand, children: [
      Image.asset(background, fit: BoxFit.cover),
      SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Column(children: [
          Row(children: [
            IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, size: 30)),
            const Spacer(),
            Session4LanguagePicker(
                value: langCode,
                dark: Theme.of(context).brightness == Brightness.dark,
                onChanged: (value) async {
                  await widget.state.setLanguage(value);
                  if (mounted) setState(() {});
                }),
          ]),
          Expanded(
              child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
                  children: [
                Row(children: [
                  Image.asset(
                      'assets/images/Golden star scientist mascot with goggles-8.png',
                      width: 75,
                      height: 88,
                      fit: BoxFit.contain),
                  Expanded(
                      child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                              color: const Color(0xFF0069B1),
                              borderRadius: BorderRadius.circular(25)),
                          child: const Text('SESSION 4 • CONQUER',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold))))
                ]),
                const SizedBox(height: 5),
                Center(
                    child: Text(
                        phase == 0
                            ? tr('5 Levels', '5 Level', '5 ka Level')
                            : practice
                                ? '${tr('Practice Game', 'Pagsasanay na Laro', 'Praktis nga Dula')} ${phase == 1 ? 1 : 2}/2'
                                : question
                                    ? '${tr('Level', 'Level', 'Level')} ${questionIndex + 1}/5'
                                    : tr(
                                        '5/5 levels completed',
                                        '5/5 level ang natapos',
                                        '5/5 ka level ang nahuman'),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold))),
                heading(phase == 8 || phase == 9
                    ? tr('Cargo Sorter Complete!', 'Tapos na ang Cargo Sorter!',
                        'Nahuman na ang Cargo Sorter!')
                    : tr(
                        'Float or Sink Detective',
                        'Detektib ng Lulutang o Lulubog',
                        'Detektib sa Molutaw o Molubog')),
                Center(
                    child: Text(
                        tr(
                            'Multi-Fluid Cargo Sorter',
                            'Tagapag-ayos ng Kargamento sa Iba’t Ibang Fluid',
                            'Paghan-ay sa Kargamento sa Lain-laing Fluid'),
                        style: const TextStyle(
                            fontSize: 19, fontWeight: FontWeight.bold))),
                const SizedBox(height: 14),
                if (phase == 0)
                  startPage()
                else if (practice)
                  practicePage()
                else if (question)
                  questionPage()
                else if (phase == 8)
                  resultsPage()
                else
                  reviewPage(),
                if (saving) const Center(child: CircularProgressIndicator()),
                if (notice != null && phase == 7)
                  Text(notice!, style: const TextStyle(color: Colors.red)),
              ])),
        ]),
      ))),
    ]));
  }
}
