import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/app_state.dart';
import '../services/audio_service.dart';
import 'fluid_ui.dart';
import 'session_access_gate.dart';
import 'source_question.dart';
import 'session_stage_progress.dart';
import 'session_completion_screen.dart';

/// A stable-ID, choice-order-preserving player for the supplied CONQUER and OWN
/// items. UI instructions here are developer-authored supplemental translations.
class SourceQuestionScreen extends StatefulWidget {
  const SourceQuestionScreen({
    super.key,
    required this.sessionNumber,
    required this.game,
    required this.questions,
    required this.state,
    required this.audio,
    this.title,
    this.nextStage,
    this.showCompletion = true,
    this.stimulusBuilder,
  });

  final int sessionNumber;
  final bool game;
  final List<SourceQuestion> questions;
  final AppState state;
  final AudioService audio;
  final String? title;
  final Widget? nextStage;
  final bool showCompletion;
  final Widget Function(BuildContext context, int questionIndex)?
      stimulusBuilder;

  @override
  State<SourceQuestionScreen> createState() => _SourceQuestionScreenState();
}

class _SourceQuestionScreenState extends State<SourceQuestionScreen> {
  SharedPreferences? prefs;
  int setIndex = 0;
  int index = 0;
  int? selected;
  Map<int, int> answers = {};
  bool started = false;
  bool finished = false;
  bool saving = false;

  int get setCount => (widget.questions.length / 10).ceil();
  int get startIndex => setIndex * 10;
  int get questionCount => setCount > 1 ? 10 : widget.questions.length;
  SourceQuestion get question => widget.questions[startIndex + index];
  int get score => answers.entries
      .where((entry) =>
          widget.questions[startIndex + entry.key].answer == entry.value)
      .length;
  String get prefix =>
      'session_${widget.sessionNumber}_${widget.game ? 'game' : 'own'}_set$setIndex';
  String get language => widget.state.languageCode;
  static const _volumeImages = [
    'assets/images/session2_begin_01_volume.png',
    'assets/images/session2_begin_03_regular_shapes.png',
    'assets/images/session2_begin_04_irregular_shapes.png',
    'assets/images/session2_begin_05_water_displacement.png',
    'assets/images/session2_begin_06_meniscus.png',
    'assets/images/session2_begin_07_displaced_volume.png',
    'assets/images/session2_begin_08_overflow_can.png',
    'assets/images/session2_begin_02_fluid_displacement.png',
    'assets/images/session2_begin_09_careful_handling.png',
  ];
  static const _densityImages = [
    'assets/images/Aqua Glossy Digital Scale-2.png',
    'assets/images/Brushed silver cube specimen-4.png',
    'assets/images/Open-top turquoise glass water tank-2.png',
    'assets/images/Glossy white equal-volume cube-3.png',
    'assets/images/simulation_beaker_scale_light.png',
  ];
  static const _buoyancyImages = [
    'assets/images/concept/floating_and_sinking_tank.png',
    'assets/images/concept/floating_boat.png',
    'assets/images/concept/weight_in_water.png',
    'assets/images/concept/floating_block_beaker.png',
    'assets/images/concept/floating_bottle.png',
  ];
  static const _investigationImages = [
    'assets/images/Open spiral-bound lab notebook-9.png',
    'assets/images/Empty transparent glass test tank-6.png',
    'assets/images/Aqua Glossy Digital Scale-2.png',
    'assets/images/Blue chemistry flask icon-13.png',
    'assets/images/concept/floating_and_sinking_tank.png',
  ];
  List<String> get gameImages => switch (widget.sessionNumber) {
        2 => _volumeImages,
        4 => _densityImages,
        5 => _buoyancyImages,
        _ => _investigationImages,
      };

  String tr(String en, String tl, String ceb) => language == 'tl'
      ? tl
      : language == 'ceb'
          ? ceb
          : en;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_refresh);
    _load();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final savedSet =
        prefs!.getInt('session_${widget.sessionNumber}_own_selected_set') ?? 0;
    setIndex = widget.game ? 0 : savedSet.clamp(0, setCount - 1);
    _restoreSet();
  }

  void _restoreSet() {
    final list = prefs?.getStringList('${prefix}_answers') ?? [];
    answers = {};
    for (var i = 0; i < list.length && i < questionCount; i++) {
      final value = int.tryParse(list[i]);
      if (value != null && value >= 0 && value < 4) answers[i] = value;
    }
    index = 0;
    while (index < questionCount - 1 && answers.containsKey(index)) {
      index++;
    }
    selected = answers[index];
    finished = answers.length == questionCount;
    started = answers.isNotEmpty || finished;
    setState(() {});
  }

  Future<void> _chooseSet(int value) async {
    if (setIndex == value) return;
    setIndex = value;
    await prefs?.setInt(
        'session_${widget.sessionNumber}_own_selected_set', value);
    if (mounted) _restoreSet();
  }

  Future<void> _persist() async {
    final list = List<String>.generate(
        questionCount, (i) => answers[i]?.toString() ?? '-1');
    await prefs?.setStringList('${prefix}_answers', list);
  }

  Future<void> _submit() async {
    if (selected == null || answers.containsKey(index) || saving) return;
    setState(() => answers[index] = selected!);
    widget.audio.effect('tap');
    await _persist();
  }

  Future<void> _next() async {
    if (!answers.containsKey(index) || saving) return;
    if (index < questionCount - 1) {
      setState(() {
        index++;
        selected = answers[index];
      });
      return;
    }
    setState(() => saving = true);
    if (prefs?.getBool('${prefix}_recorded') != true) {
      if (widget.game) {
        await widget.state.recordGame(score,
            sessionNumber: widget.sessionNumber, total: questionCount);
      } else {
        await widget.state
            .recordSessionQuiz(widget.sessionNumber, score, questionCount, [
          for (var i = 0; i < questionCount; i++)
            {
              'question_id': widget.questions[startIndex + i].id,
              'answer_id': String.fromCharCode(65 + answers[i]!),
              'correct': answers[i] == widget.questions[startIndex + i].answer,
            },
        ]);
      }
      await prefs?.setBool('${prefix}_recorded', true);
    }
    await prefs?.setInt('${prefix}_score', score);
    final ownComplete = widget.game ||
        widget.sessionNumber != 6 ||
        List.generate(
                5,
                (set) =>
                    prefs?.getBool('session_6_own_set${set}_recorded') == true)
            .every((done) => done);
    if (ownComplete) {
      await SessionStageProgress.complete(
          widget.sessionNumber, widget.game ? 'conquer' : 'own',
          state: widget.state);
    }
    if (mounted) {
      setState(() {
        saving = false;
        finished = true;
      });
      if (!widget.game && ownComplete && widget.showCompletion) {
        await Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => SessionCompletionScreen(
                    sessionNumber: widget.sessionNumber,
                    gameTotal: widget.sessionNumber == 2 ? 10 : 5,
                    quizTotal: questionCount,
                    state: widget.state,
                    audio: widget.audio)));
      }
    }
  }

  Future<void> _retry() async {
    await prefs?.remove('${prefix}_answers');
    await prefs?.remove('${prefix}_recorded');
    if (mounted) {
      setState(() {
        index = 0;
        selected = null;
        answers = {};
        started = false;
        finished = false;
      });
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(widget.sessionNumber)) {
      return lockedSessionScreen(context, widget.sessionNumber,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    final game = widget.game;
    final stage = game ? 'CONQUER' : 'OWN';
    return Scaffold(
      appBar: AppBar(
        title: Text('SESSION ${widget.sessionNumber} · $stage'),
        actions: [
          DropdownButtonHideUnderline(
              child: DropdownButton<String>(
            value: language,
            onChanged: (value) {
              if (value != null) widget.state.setLanguage(value);
            },
            items: const [
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'tl', child: Text('Tagalog')),
              DropdownMenuItem(value: 'ceb', child: Text('Bisaya')),
            ],
          )),
          const SizedBox(width: 12),
        ],
      ),
      body: FluidBackdrop(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          if (widget.title != null) ...[
            Text(widget.title!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
          ],
          if (!game && setCount > 1)
            FluidCard(
                child: Column(children: [
              Text(tr('Choose a quiz set', 'Pumili ng quiz set',
                  'Pilia ang quiz set')),
              Wrap(spacing: 6, children: [
                for (var i = 0; i < setCount; i++)
                  ChoiceChip(
                      label: Text('Set ${i + 1}'),
                      selected: setIndex == i,
                      onSelected: (_) => _chooseSet(i)),
              ]),
            ])),
          if (!started && game) ...[
            FluidCard(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('How to Play', 'Paano Maglaro', 'Unsaon Pagdula'),
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(tr(
                    'Read each question, select one answer, then press Check Answer. Review feedback before moving to the next level.',
                    'Basahin ang tanong, pumili ng isang sagot, at pindutin ang Suriin ang Sagot. Basahin ang feedback bago magpatuloy.',
                    'Basaha ang pangutana, pili og usa ka tubag, ug pindota ang Susiha ang Tubag. Basaha ang feedback sa dili pa mopadayon.')),
                const SizedBox(height: 12),
                FilledButton(
                    onPressed: () => setState(() => started = true),
                    child: Text(tr('Start Activity', 'Simulan', 'Sugdi'))),
              ],
            )),
          ] else if (finished) ...[
            FluidCard(
                child: Column(children: [
              Text(tr('Result', 'Resulta', 'Resulta'),
                  style: Theme.of(context).textTheme.headlineSmall),
              Text('$score / $questionCount',
                  style: Theme.of(context).textTheme.displaySmall),
              if (!game && setCount > 1)
                Text(tr(
                    'Complete all five quiz sets to finish OWN.',
                    'Tapusin ang limang quiz set para makumpleto ang OWN.',
                    'Humanon ang lima ka quiz set aron makompleto ang OWN.')),
              const SizedBox(height: 8),
              FilledButton(
                  onPressed: _retry,
                  child:
                      Text(tr('Try Again', 'Subukan Muli', 'Sulayi Pag-usab'))),
              if (game && widget.nextStage != null)
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => SessionAccessGate(
                              state: widget.state,
                              sessionNumber: widget.sessionNumber,
                              child: widget.nextStage!))),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(tr('Continue to OWN', 'Magpatuloy sa OWN',
                      'Padayon sa OWN')),
                ),
            ])),
            const SizedBox(height: 12),
            for (var i = 0; i < questionCount; i++)
              Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FluidCard(
                    child: Text(
                        '${i + 1}. ${widget.questions[startIndex + i].question(language)}\n'
                        '${tr('Your answer', 'Iyong sagot', 'Imong tubag')}: '
                        '${answers[i] == null ? '—' : String.fromCharCode(65 + answers[i]!)}  '
                        '${answers[i] == widget.questions[startIndex + i].answer ? '✓' : '✗'}\n'
                        '${tr('Correct answer', 'Tamang sagot', 'Hustong tubag')}: '
                        '${String.fromCharCode(65 + widget.questions[startIndex + i].answer)}'),
                  )),
          ] else ...[
            LinearProgressIndicator(value: (index + 1) / questionCount),
            const SizedBox(height: 10),
            Text(
                '${game ? tr('Level', 'Antas', 'Lebel') : tr('Question', 'Tanong', 'Pangutana')} '
                '${game ? (index ~/ (questionCount == 10 ? 2 : 1)) + 1 : index + 1}'
                '${game ? '/5' : '/$questionCount'}',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            FluidCard(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (question.categoryFor(language).isNotEmpty)
                  Text(question.categoryFor(language),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                if (game) ...[
                  if (widget.stimulusBuilder != null)
                    widget.stimulusBuilder!(context, index)
                  else
                    SizedBox(
                        height: 130,
                        width: double.infinity,
                        child: Image.asset(
                            gameImages[index % gameImages.length],
                            fit: BoxFit.contain)),
                  const SizedBox(height: 12),
                ],
                Text(question.question(language),
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                for (var choice = 0; choice < 4; choice++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: OutlinedButton(
                      onPressed: answers.containsKey(index)
                          ? null
                          : () => setState(() => selected = choice),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: answers.containsKey(index) &&
                                choice == question.answer
                            ? Colors.green.withValues(alpha: .2)
                            : selected == choice
                                ? cyan.withValues(alpha: .25)
                                : null,
                        minimumSize: const Size(double.infinity, 48),
                      ),
                      child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('${String.fromCharCode(65 + choice)}. '
                              '${question.choice(choice, language)}')),
                    ),
                  ),
                if (answers.containsKey(index))
                  Text(
                      selected == question.answer
                          ? tr('Excellent work!', 'Magaling!', 'Maayo kaayo!')
                          : tr(
                              'Good try! The correct answer is ${String.fromCharCode(65 + question.answer)}.',
                              'Magandang pagsubok! Tamang sagot: ${String.fromCharCode(65 + question.answer)}.',
                              'Maayong pagsulay! Hustong tubag: ${String.fromCharCode(65 + question.answer)}.'),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            )),
            const SizedBox(height: 12),
            FilledButton(
                onPressed: saving
                    ? null
                    : answers.containsKey(index)
                        ? _next
                        : selected == null
                            ? null
                            : _submit,
                child: Text(answers.containsKey(index)
                    ? index == questionCount - 1
                        ? tr('Finish', 'Tapusin', 'Humanon')
                        : tr('Next', 'Susunod', 'Sunod')
                    : tr('Check Answer', 'Suriin ang Sagot',
                        'Susiha ang Tubag'))),
          ],
        ]),
      ))),
    );
  }
}
