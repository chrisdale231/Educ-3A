import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';

const _navy = Color(0xFF071657);
const _blue = Color(0xFF075DFF);
const _cyan = Color(0xFF13DCEB);
const _rock = 'assets/images/simulation_object_rock.png';
const _wood = 'assets/images/simulation_object_cube.png';
const _sphere = 'assets/images/simulation_object_sphere.png';
const _tank = 'assets/images/simulation_test_tank.png';
const _cylinder = 'assets/images/simulation_graduated_cylinder.png';
const _scale = 'assets/images/simulation_scale_light.png';
const _mascot = 'assets/images/property_detective_mascot.png';
const _buttonShell = 'assets/images/Glossy blue pill-shaped button-4.png';
const _resetButton = 'assets/images/Glossy ice-blue reset button-1.png';
const _checkAnswerButton = 'assets/images/Glossy blue Check Answer button.png';
const _nextQuestionButton =
    'assets/images/Glossy royal-blue Next Question button.png';

enum _View { station, question, trophy }

enum _GameLanguage { english, tagalog, bisaya }

enum _QuestionVisual {
  rockScale,
  volume,
  sphereScale,
  liquid,
  density,
  force,
  floatTank,
  sinkTank
}

class _QuestionVariant {
  const _QuestionVariant(this.text, this.choices);
  final String text;
  final List<String> choices;
}

class _Question {
  const _Question({
    required this.id,
    required this.english,
    required this.tagalog,
    required this.bisaya,
    required this.correct,
    this.visual = _QuestionVisual.rockScale,
  });
  final int id;
  final _QuestionVariant english;
  final _QuestionVariant tagalog;
  final _QuestionVariant bisaya;
  final int correct;
  final _QuestionVisual visual;

  _QuestionVariant variant(_GameLanguage language) => switch (language) {
        _GameLanguage.english => english,
        _GameLanguage.tagalog => tagalog,
        _GameLanguage.bisaya => bisaya,
      };
}

const _questions = <_Question>[
  _Question(
    id: 1,
    english: _QuestionVariant('What is mass?', [
      'The amount of matter in an object',
      'The space occupied by an object',
      'The upward force from a fluid',
      'The shape of an object',
    ]),
    tagalog: _QuestionVariant('Ano ang mass?', [
      'Dami ng materyang bumubuo sa isang bagay',
      'Espasyong sinasakop ng isang bagay',
      'Puwersang pataas mula sa fluid',
      'Hugis ng isang bagay',
    ]),
    bisaya: _QuestionVariant('Unsa ang mass?', [
      'Gidaghanon sa materyang naglangkob sa usa ka butang',
      'Espasyong giokupar sa usa ka butang',
      'Puwersang pataas gikan sa fluid',
      'Porma sa usa ka butang',
    ]),
    correct: 0,
  ),
  _Question(
    id: 2,
    english: _QuestionVariant('What does volume describe?', [
      'The amount of matter',
      'The space occupied by an object',
      'The upward force of water',
      "The object's temperature",
    ]),
    tagalog: _QuestionVariant('Ano ang inilalarawan ng volume?', [
      'Dami ng materya',
      'Espasyong sinasakop ng isang bagay',
      'Puwersang pataas ng tubig',
      'Temperatura ng isang bagay',
    ]),
    bisaya: _QuestionVariant('Unsa ang gihulagway sa volume?', [
      'Gidaghanon sa materya',
      'Espasyong giokupar sa usa ka butang',
      'Puwersang pataas sa tubig',
      'Temperatura sa usa ka butang',
    ]),
    correct: 1,
    visual: _QuestionVisual.volume,
  ),
  _Question(
    id: 3,
    english: _QuestionVariant(
        'Which unit can be used to measure the mass of a small object?',
        ['Liter (L)', 'Milliliter (mL)', 'Gram (g)', 'Cubic meter (m³)']),
    tagalog: _QuestionVariant(
        'Aling yunit ang maaaring gamitin sa pagsukat ng mass ng isang maliit na bagay?',
        ['Litro (L)', 'Mililitro (mL)', 'Gramo (g)', 'Metro kubiko (m³)']),
    bisaya: _QuestionVariant(
        'Unsa nga yunit ang mahimong gamiton sa pagsukod sa mass sa usa ka gamay nga butang?',
        ['Litro (L)', 'Mililitro (mL)', 'Gramo (g)', 'Metro kubiko (m³)']),
    correct: 2,
    visual: _QuestionVisual.sphereScale,
  ),
  _Question(
    id: 4,
    english: _QuestionVariant(
        'Which unit is commonly used to measure the volume of a liquid?',
        ['Kilogram (kg)', 'Newton (N)', 'Gram (g)', 'Milliliter (mL)']),
    tagalog: _QuestionVariant(
        'Aling yunit ang karaniwang ginagamit sa pagsukat ng volume ng liquid?',
        ['Kilogramo (kg)', 'Newton (N)', 'Gramo (g)', 'Mililitro (mL)']),
    bisaya: _QuestionVariant(
        'Unsa nga yunit ang kasagarang gigamit sa pagsukod sa volume sa liquid?',
        ['Kilogramo (kg)', 'Newton (N)', 'Gramo (g)', 'Mililitro (mL)']),
    correct: 3,
    visual: _QuestionVisual.liquid,
  ),
  _Question(
    id: 5,
    english: _QuestionVariant('What does density describe?', [
      'Mass in a given volume',
      'The color of an object',
      'The temperature of water',
      'The shape of a container',
    ]),
    tagalog: _QuestionVariant('Ano ang inilalarawan ng density?', [
      'Mass sa isang takdang volume',
      'Kulay ng isang bagay',
      'Temperatura ng tubig',
      'Hugis ng lalagyan',
    ]),
    bisaya: _QuestionVariant('Unsa ang gihulagway sa density?', [
      'Mass sa usa ka gitakdang volume',
      'Kolor sa usa ka butang',
      'Temperatura sa tubig',
      'Porma sa sudlanan',
    ]),
    correct: 0,
    visual: _QuestionVisual.density,
  ),
  _Question(
    id: 6,
    english: _QuestionVariant('What is buoyant force?', [
      'A downward force from gravity',
      'An upward force exerted by a fluid',
      'The mass of the container',
      'The space occupied by an object',
    ]),
    tagalog: _QuestionVariant('Ano ang buoyant force o puwersang pataas?', [
      'Pababang puwersa mula sa grabidad',
      'Puwersang pataas na ginagawa ng fluid',
      'Mass ng lalagyan',
      'Espasyong sinasakop ng isang bagay',
    ]),
    bisaya: _QuestionVariant('Unsa ang buoyant force o puwersang pataas?', [
      'Puwersang paubos gikan sa grabidad',
      'Puwersang pataas nga gihimo sa fluid',
      'Mass sa sudlanan',
      'Espasyong giokupar sa usa ka butang',
    ]),
    correct: 1,
    visual: _QuestionVisual.force,
  ),
  _Question(
    id: 7,
    english: _QuestionVariant(
        'What usually happens when an object has a lower average density than the fluid?',
        ['It floats', 'It always dissolves', 'It sinks', 'It disappears']),
    tagalog: _QuestionVariant(
        'Ano ang karaniwang nangyayari kapag mas mababa ang average na density ng isang bagay kaysa sa density ng fluid?',
        [
          'Lumulutang ito',
          'Palagi itong natutunaw',
          'Lumulubog ito',
          'Nawawala ito'
        ]),
    bisaya: _QuestionVariant(
        'Unsa ang kasagarang mahitabo kung mas ubos ang average density sa usa ka butang kaysa density sa fluid?',
        [
          'Molutaw kini',
          'Kanunay kini nga matunaw',
          'Molubog kini',
          'Mawagtang kini'
        ]),
    correct: 0,
    visual: _QuestionVisual.floatTank,
  ),
  _Question(
    id: 8,
    english: _QuestionVariant(
        "What usually happens when an object's density is greater than the fluid's density?",
        [
          'It floats at the surface',
          'It becomes weightless',
          'It sinks',
          'It changes into a liquid'
        ]),
    tagalog: _QuestionVariant(
        'Ano ang karaniwang nangyayari kapag mas mataas ang density ng isang bagay kaysa sa density ng fluid?',
        [
          'Lumulutang ito sa ibabaw',
          'Nawawalan ito ng bigat',
          'Lumulubog ito',
          'Nagiging liquid ito'
        ]),
    bisaya: _QuestionVariant(
        'Unsa ang kasagarang mahitabo kung mas taas ang density sa usa ka butang kaysa density sa fluid?',
        [
          'Molutaw kini sa ibabaw',
          'Mawad-an kini og gibug-aton',
          'Molubog kini',
          'Mahimong liquid kini'
        ]),
    correct: 2,
    visual: _QuestionVisual.sinkTank,
  ),
  _Question(
    id: 9,
    english: _QuestionVariant(
        'Which observation shows that an object is floating?', [
      'It rests at the bottom',
      "It stays supported at the fluid's surface",
      'It is outside the container',
      'It disappears in the fluid',
    ]),
    tagalog: _QuestionVariant(
        'Aling obserbasyon ang nagpapakita na lumulutang ang isang bagay?', [
      'Nasa ilalim ito',
      'Nananatili itong nakalutang sa ibabaw ng likido',
      'Nasa labas ito ng lalagyan',
      'Nawawala ito sa fluid',
    ]),
    bisaya: _QuestionVariant(
        'Hain sa mosunod nga obserbasyon ang nagpakita nga ang usa ka butang naglutaw?',
        [
          'Anaa kini sa ilawom',
          'Nagpabilin kini nga naglutaw sa ibabaw sa liquid',
          'Anaa kini sa gawas sa sudlanan',
          'Mawagtang kini sa fluid',
        ]),
    correct: 1,
    visual: _QuestionVisual.floatTank,
  ),
  _Question(
    id: 10,
    english:
        _QuestionVariant('Which observation shows that an object is sinking?', [
      'It stays at the surface',
      'It moves down toward the bottom',
      'It remains supported at the surface',
      'It stays outside the fluid',
    ]),
    tagalog: _QuestionVariant(
        'Aling obserbasyon ang nagpapakita na lumulubog ang isang bagay?', [
      'Nananatili ito sa ibabaw',
      'Gumagalaw ito pababa patungo sa ilalim',
      'Nananatili itong nakalutang sa ibabaw',
      'Nasa labas ito ng fluid',
    ]),
    bisaya: _QuestionVariant(
        'Hain sa mosunod nga obserbasyon ang nagpakita nga ang usa ka butang naglubog?',
        [
          'Nagpabilin kini sa ibabaw',
          'Naglihok kini paubos padulong sa ilawom',
          'Nagpabilin kini nga naglutaw sa ibabaw',
          'Anaa kini sa gawas sa fluid',
        ]),
    correct: 1,
    visual: _QuestionVisual.sinkTank,
  ),
];

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController motion;
  late final AnimationController doors;
  Timer? readingTimer;
  SharedPreferences? prefs;
  _View view = _View.station;
  int level = 0, unlocked = 0, questionInLevel = 0;
  int? selectedAnswer;
  final Map<int, int> submittedAnswers = {};
  bool answerChecked = false, stationDone = false, playing = false;
  bool firstRecorded = false, secondRecorded = false;
  int movingMass = 12, movingVolume = 95;
  bool massStopped = false, volumeStopped = false;
  String? massUnit, volumeUnit;
  bool woodObserved = false, rockObserved = false;
  bool? woodPrediction, rockPrediction;
  bool filedFloat = false, filedSink = false;
  _GameLanguage language = _GameLanguage.english;

  bool get dark => !widget.state.lightMode;
  int get questionIndex => level * 2 + questionInLevel;
  int get correctAnswers => submittedAnswers.entries
      .where((entry) =>
          entry.key >= 0 &&
          entry.key < _questions.length &&
          entry.value == _questions[entry.key].correct)
      .length;
  int get wrongAnswers => submittedAnswers.length - correctAnswers;

  String _tr(String english, String tagalog, String bisaya) =>
      switch (language) {
        _GameLanguage.english => english,
        _GameLanguage.tagalog => tagalog,
        _GameLanguage.bisaya => bisaya,
      };

  String get _languageName => switch (language) {
        _GameLanguage.english => 'English',
        _GameLanguage.tagalog => 'Tagalog',
        _GameLanguage.bisaya => 'Bisaya',
      };

  @override
  void initState() {
    super.initState();
    assert(() {
      const answerKey = [0, 1, 2, 3, 0, 1, 0, 2, 1, 1];
      return _questions.length == 10 &&
          List.generate(10, (index) => index + 1)
              .every((id) => _questions[id - 1].id == id) &&
          List.generate(10, (index) => index).every((index) {
            final question = _questions[index];
            return question.correct == answerKey[index] &&
                question.english.choices.length == 4 &&
                question.tagalog.choices.length == 4 &&
                question.bisaya.choices.length == 4;
          });
    }(),
        'Each language must have 10 questions, four choices, and the shared answer key.');
    WidgetsBinding.instance.addObserver(this);
    motion =
        AnimationController(vsync: this, duration: const Duration(seconds: 5))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) {
              setState(() => playing = false);
            }
          });
    doors = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _restore();
  }

  Future<void> _restore() async {
    prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      unlocked = (prefs!.getInt('conquer_unlocked_level') ?? 0).clamp(0, 4);
      level = (prefs!.getInt('conquer_current_level') ?? unlocked)
          .clamp(0, unlocked);
      questionInLevel =
          (prefs!.getInt('conquer_question_in_level') ?? 0).clamp(0, 1);
      submittedAnswers
        ..clear()
        ..addEntries((prefs!.getStringList('conquer_submitted_answers') ?? [])
            .map((value) => value.split(':'))
            .where((parts) => parts.length == 2)
            .map((parts) => MapEntry(
                  int.tryParse(parts[0]) ?? -1,
                  int.tryParse(parts[1]) ?? -1,
                ))
            .where((entry) =>
                entry.key >= 0 &&
                entry.key < _questions.length &&
                entry.value >= 0 &&
                entry.value < _questions[entry.key].english.choices.length));
      view = switch (prefs!.getString('conquer_view')) {
        'question' => _View.question,
        'trophy' => _View.trophy,
        _ => _View.station,
      };
      if (view == _View.question &&
          submittedAnswers.containsKey(questionIndex)) {
        selectedAnswer = submittedAnswers[questionIndex];
        answerChecked = true;
      }
    });
  }

  Future<void> _save() async {
    final store = prefs ?? await SharedPreferences.getInstance();
    await Future.wait([
      store.setInt('conquer_unlocked_level', unlocked),
      store.setInt('conquer_current_level', level),
      store.setInt('conquer_question_in_level', questionInLevel),
      store.setString('conquer_view', view.name),
      store.setStringList(
          'conquer_submitted_answers',
          submittedAnswers.entries
              .map((entry) => '${entry.key}:${entry.value}')
              .toList()),
    ]);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      motion.stop();
      readingTimer?.cancel();
      playing = false;
      _save();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    readingTimer?.cancel();
    motion.dispose();
    doors.dispose();
    super.dispose();
  }

  void _tap() => widget.audio.effect('tap');
  void _togglePlay() {
    _tap();
    setState(() => playing = !playing);
    playing ? motion.forward() : motion.stop();
  }

  void _replay() {
    _tap();
    readingTimer?.cancel();
    motion.reset();
    doors.reset();
    setState(() {
      playing = stationDone = firstRecorded = secondRecorded = false;
      woodObserved = rockObserved = filedFloat = filedSink = false;
    });
  }

  void _startReadings() {
    _tap();
    readingTimer?.cancel();
    setState(() {
      massStopped = volumeStopped = false;
      massUnit = volumeUnit = null;
    });
    readingTimer = Timer.periodic(const Duration(milliseconds: 90), (_) {
      if (!mounted) return;
      setState(() {
        if (!massStopped) movingMass = movingMass >= 75 ? 10 : movingMass + 1;
        if (!volumeStopped) {
          movingVolume = movingVolume >= 190 ? 90 : movingVolume + 2;
        }
      });
    });
  }

  void _checkLabelDone() {
    if (massStopped && volumeStopped && massUnit == 'g' && volumeUnit == 'mL') {
      readingTimer?.cancel();
      setState(() => stationDone = true);
      widget.audio.effect('correct');
    }
  }

  Future<void> _openDoors() async {
    if (woodPrediction == null ||
        rockPrediction == null ||
        doors.isAnimating ||
        stationDone) {
      return;
    }
    _tap();
    final animation = doors.forward(from: 0);
    if (mounted) setState(() {});
    await animation;
    if (mounted) setState(() => stationDone = true);
  }

  Future<void> _continueToQuestions() async {
    if (!stationDone) return;
    _tap();
    setState(() => view = _View.question);
    await _save();
  }

  void _checkAnswer() {
    if (selectedAnswer == null || answerChecked) return;
    final correct = selectedAnswer == _questions[questionIndex].correct;
    setState(() {
      submittedAnswers.putIfAbsent(questionIndex, () => selectedAnswer!);
      selectedAnswer = submittedAnswers[questionIndex];
      answerChecked = true;
    });
    widget.audio.effect(correct ? 'correct' : 'wrong');
    _save();
  }

  Future<void> _questionAction() async {
    if (!answerChecked) return;
    if (questionInLevel == 0) {
      setState(() {
        questionInLevel = 1;
        selectedAnswer = null;
        answerChecked = false;
      });
      await _save();
      return;
    }
    if (level == 4) {
      await widget.state
          .recordGame(correctAnswers * 10, sessionNumber: 1, total: 100);
      await SessionStageProgress.complete(1, 'conquer', state: widget.state);
      await (prefs ?? await SharedPreferences.getInstance())
          .setBool('conquer_complete', true);
      if (mounted) setState(() => view = _View.trophy);
      await _save();
      return;
    }
    unlocked = math.max(unlocked, level + 1);
    level++;
    _resetStationState();
    setState(() => view = _View.station);
    await _save();
  }

  void _resetStationState() {
    readingTimer?.cancel();
    motion.reset();
    doors.reset();
    questionInLevel = 0;
    selectedAnswer = null;
    answerChecked =
        stationDone = playing = firstRecorded = secondRecorded = false;
    massStopped = volumeStopped = woodObserved = rockObserved = false;
    filedFloat = filedSink = false;
    massUnit = volumeUnit = null;
    woodPrediction = rockPrediction = null;
  }

  @override
  Widget build(BuildContext context) {
    final background = dark
        ? 'assets/images/simulation_background_dark.png'
        : 'assets/images/simulation_background_light.png';
    return Scaffold(
        body: Stack(fit: StackFit.expand, children: [
      Image.asset(background, fit: BoxFit.cover),
      SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
          child: Column(children: [
            _hud(),
            const SizedBox(height: 12),
            if (view == _View.station) _station(),
            if (view == _View.question) _question(),
            if (view == _View.trophy) _trophy(),
          ]),
        ),
      ))),
    ]));
  }

  Widget _hud() => _Glass(
      dark: dark,
      child: Column(children: [
        Row(children: [
          IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back_rounded, size: 32),
              color: dark ? Colors.white : _navy),
          const Icon(Icons.sports_esports_rounded, color: _blue, size: 38),
          const SizedBox(width: 8),
          Expanded(
              child: Text('Property Detective',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: dark ? Colors.white : _navy,
                      fontSize: 27,
                      fontWeight: FontWeight.w900))),
          const SizedBox(width: 8),
          _languageButton(),
        ]),
        Row(children: [
          Text('${_tr('Level', 'Antas', 'Lebel')} ${level + 1} / 5',
              style: TextStyle(
                  color: dark ? Colors.white : _navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w900)),
          const SizedBox(width: 10),
          Expanded(
              child: Row(
                  children: List.generate(
                      5,
                      (index) => Expanded(
                              child: Container(
                            height: 17,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                                gradient: index <= level
                                    ? const LinearGradient(
                                        colors: [_cyan, _blue])
                                    : null,
                                color: index <= level
                                    ? null
                                    : (dark
                                        ? const Color(0xFF244878)
                                        : const Color(0xFFBBD7E9)),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: index <= level
                                        ? _blue
                                        : Colors.transparent)),
                          ))))),
        ]),
      ]));

  Widget _languageButton() => PopupMenuButton<_GameLanguage>(
        tooltip: _tr('Language', 'Wika', 'Pinulongan'),
        initialValue: language,
        onSelected: (value) {
          widget.audio.effect('tap');
          setState(() => language = value);
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: _GameLanguage.english, child: Text('English')),
          PopupMenuItem(value: _GameLanguage.tagalog, child: Text('Tagalog')),
          PopupMenuItem(value: _GameLanguage.bisaya, child: Text('Bisaya')),
        ],
        child: Container(
          width: 132,
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: dark ? const Color(0xDD102A58) : const Color(0xEEFFFFFF),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _cyan, width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x4400BFEF), blurRadius: 8),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.language_rounded, color: _blue, size: 25),
              const SizedBox(width: 5),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _languageName,
                    style: TextStyle(
                      color: dark ? Colors.white : _navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded,
                  color: dark ? Colors.white : _navy, size: 20),
            ],
          ),
        ),
      );

  Widget _station() {
    final titles = [
      _tr('Cargo Scanner', 'Cargo Scanner', 'Cargo Scanner'),
      _tr('Repair the Labels', 'Ayusin ang mga Label', 'Ayuhon ang mga Label'),
      _tr('Force Balance', 'Balanse ng Puwersa', 'Balanse sa Puwersa'),
      _tr('Mystery Tank Doors', 'Mahiwagang Pinto ng Tangke',
          'Misteryosong mga Pultahan sa Tangke'),
      _tr('Evidence Replay', 'Pag-ulit ng Ebidensya', 'Pag-usab sa Ebidensya')
    ];
    final instructions = [
      _tr(
          'Start the conveyor. Weigh, submerge, and record both clues.',
          'Simulan ang conveyor. Timbangin, ilubog, at itala ang dalawang clue.',
          'Sugdi ang conveyor. Timbanga, ituslob, ug itala ang duha ka clue.'),
      _tr(
          'Stop each moving reading and stamp its correct unit.',
          'Ihinto ang bawat gumagalaw na reading at piliin ang tamang yunit.',
          'Hunonga ang matag naglihok nga reading ug pilia ang hustong yunit.'),
      _tr(
          'Release each object, pause, and inspect the forces.',
          'Pakawalan ang bawat bagay, ihinto, at suriin ang mga puwersa.',
          'Buhi-i ang matag butang, ihunong, ug susiha ang mga puwersa.'),
      _tr(
          'Predict Float or Sink, then open both tank doors.',
          'Hulaan kung Lulutang o Lulubog, saka buksan ang dalawang pinto.',
          'Tagna kung Molutaw o Molubog, dayon ablihi ang duha ka pultahan.'),
      _tr(
          'Scrub the replay and file one floating and one sinking frame.',
          'Suriin ang replay at itala ang isang lumulutang at lumulubog na frame.',
          'Susiha ang replay ug itala ang usa ka molutaw ug molubog nga frame.')
    ];
    return Column(children: [
      _StationTitle(level: level, title: titles[level], dark: dark),
      const SizedBox(height: 8),
      Text(instructions[level],
          textAlign: TextAlign.center,
          style: TextStyle(
              color: dark ? Colors.white : _navy,
              fontSize: 17,
              fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      switch (level) {
        0 => _cargoStation(),
        1 => _labelStation(),
        2 => _forceStation(),
        3 => _doorStation(),
        _ => _evidenceStation()
      },
      const SizedBox(height: 12),
      _Mascot(
          message: stationDone
              ? _tr('Evidence secured!', 'Nakuha ang ebidensya!',
                  'Nakuha ang ebidensya!')
              : _mascotHint(),
          dark: dark),
      const SizedBox(height: 10),
      _GradientButton(
          label:
              '${_tr('Continue to Questions', 'Magpatuloy sa mga Tanong', 'Padayon sa mga Pangutana')} ${level * 2 + 1}–${level * 2 + 2}',
          icon: Icons.arrow_forward_rounded,
          enabled: stationDone,
          continueStyle: true,
          onPressed: _continueToQuestions),
      const SizedBox(height: 8),
      if (level == 0 || level == 3)
        _ResetImageButton(onPressed: _replay)
      else
        OutlinedButton.icon(
            onPressed: _replay,
            icon: const Icon(Icons.replay_rounded),
            label: Text(_tr('Replay', 'Ulitin', 'Usba'))),
    ]);
  }

  String _mascotHint() => switch (level) {
        0 => _tr('Record both clues!', 'Itala ang dalawang clue!',
            'Itala ang duha ka clue!'),
        1 => _tr(
            'Catch the reading, then stamp its unit!',
            'Kunin ang reading, saka piliin ang yunit!',
            'Kuhaa ang reading, dayon pilia ang yunit!'),
        2 => _tr('Watch the push of water!', 'Panoorin ang tulak ng tubig!',
            'Tan-awa ang tulod sa tubig!'),
        3 => _tr('Predict before you reveal!', 'Manghula bago buksan!',
            'Tagna sa dili pa ablihan!'),
        _ => _tr('Pause at the clue and file it!',
            'Ihinto sa clue at itala ito!', 'Ihunong sa clue ug itala kini!')
      };

  Widget _cargoStation() => _Glass(
      dark: dark,
      child: Column(children: [
        SizedBox(
            height: 255,
            child: AnimatedBuilder(
                animation: motion,
                builder: (_, __) {
                  final t = motion.value;
                  return LayoutBuilder(
                      builder: (_, box) => Stack(children: [
                            Positioned(
                                left: 4,
                                bottom: 18,
                                width: 145,
                                height: 112,
                                child:
                                    Image.asset(_scale, fit: BoxFit.contain)),
                            Positioned(
                                left: 130,
                                right: 105,
                                bottom: 43,
                                child: _Conveyor(progress: t)),
                            Positioned(
                                right: 0,
                                bottom: 4,
                                width: 105,
                                height: 220,
                                child: _CylinderVisual(
                                    level: .10 + .10 * t,
                                    objectVisible: t > .78)),
                            Positioned(
                                left: 35 + math.max(0, box.maxWidth - 210) * t,
                                bottom: 103 - 45 * math.sin(t * math.pi),
                                child:
                                    Image.asset(_rock, width: 75, height: 75)),
                            Positioned(
                                left: 15,
                                bottom: 12,
                                child: _Readout(
                                    label: _tr('Mass', 'Masa', 'Masa'),
                                    value: t > .18 ? '0.250 kg' : '— kg')),
                            Positioned(
                                right: 0,
                                top: 0,
                                child: _Readout(
                                    label:
                                        _tr('Displaced', 'Nailis', 'Nabalhin'),
                                    value:
                                        '${(.10 * t).toStringAsFixed(2)} L')),
                          ]));
                })),
        Row(children: [
          Expanded(
              child: FilledButton.icon(
                  onPressed: _togglePlay,
                  icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                  label: Text(playing
                      ? _tr('Pause', 'Ihinto', 'Ihunong')
                      : _tr('Start conveyor', 'Simulan ang conveyor',
                          'Sugdi ang conveyor')))),
          const SizedBox(width: 8),
          IconButton.outlined(
              onPressed: _replay, icon: const Icon(Icons.replay)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: _RecordTile(
                  label: _tr('Mass', 'Masa', 'Masa'),
                  value: '0.250 kg',
                  recorded: firstRecorded,
                  onTap: motion.value > .25
                      ? () => setState(() => firstRecorded = true)
                      : null)),
          const SizedBox(width: 8),
          Expanded(
              child: _RecordTile(
                  label: _tr('Volume', 'Bolyum', 'Bolyum'),
                  value: '0.10 L',
                  recorded: secondRecorded,
                  onTap: motion.value >= 1
                      ? () => setState(() {
                            secondRecorded = true;
                            stationDone = firstRecorded;
                          })
                      : null)),
        ]),
        if (firstRecorded && secondRecorded && !stationDone)
          TextButton(
              onPressed: () => setState(() => stationDone = true),
              child: const Text('File evidence')),
      ]));

  Widget _labelStation() => _Glass(
      dark: dark,
      child: Column(children: [
        Row(children: [
          Expanded(
              child: _MeasurementLane(
                  asset: _sphere,
                  reading: massStopped ? '45' : '$movingMass',
                  unit: massUnit,
                  label: 'Mass reading',
                  onStop: () {
                    setState(() {
                      massStopped = true;
                      movingMass = 45;
                    });
                    _checkLabelDone();
                  },
                  onUnit: (unit) {
                    setState(() => massUnit = unit);
                    _checkLabelDone();
                  },
                  units: const ['g', 'mL'])),
          const SizedBox(width: 8),
          Expanded(
              child: _MeasurementLane(
                  asset: _cylinder,
                  reading: volumeStopped ? '150' : '$movingVolume',
                  unit: volumeUnit,
                  label: 'Liquid volume',
                  onStop: () {
                    setState(() {
                      volumeStopped = true;
                      movingVolume = 150;
                    });
                    _checkLabelDone();
                  },
                  onUnit: (unit) {
                    setState(() => volumeUnit = unit);
                    _checkLabelDone();
                  },
                  units: const ['g', 'mL'])),
        ]),
        const SizedBox(height: 10),
        FilledButton.icon(
            onPressed: _startReadings,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start moving readings')),
        if ((massUnit != null && massUnit != 'g') ||
            (volumeUnit != null && volumeUnit != 'mL'))
          const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Check the units and try again.',
                  style: TextStyle(
                      color: Colors.red, fontWeight: FontWeight.bold))),
      ]));

  Widget _forceStation() => _Glass(
      dark: dark,
      child: Column(children: [
        SizedBox(
            height: 280,
            child: AnimatedBuilder(
                animation: motion,
                builder: (_, __) => Row(children: [
                      Expanded(
                          child: _ForceTank(
                              asset: _wood,
                              name: 'Wood',
                              mass: '0.060 kg',
                              y: Alignment(0, .65 - 1.3 * motion.value),
                              reveal: !playing && motion.value > 0)),
                      const VerticalDivider(color: _cyan),
                      Expanded(
                          child: _ForceTank(
                              asset: _rock,
                              name: 'Rock',
                              mass: '0.250 kg',
                              y: Alignment(0, -.55 + 1.25 * motion.value),
                              reveal: !playing && motion.value > 0,
                              sinking: true)),
                    ]))),
        Row(children: [
          Expanded(
              child: FilledButton.icon(
                  onPressed: _togglePlay,
                  icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                  label: Text(playing
                      ? 'Pause & inspect'
                      : motion.value == 0
                          ? 'Release'
                          : 'Resume'))),
          const SizedBox(width: 8),
          IconButton.outlined(
              onPressed: _replay, icon: const Icon(Icons.replay)),
        ]),
        CheckboxListTile(
            value: woodObserved,
            title: const Text('Wood rises and floats'),
            onChanged: motion.value > .5
                ? (v) => setState(() {
                      woodObserved = v ?? false;
                      stationDone = (v ?? false) && rockObserved;
                    })
                : null),
        CheckboxListTile(
            value: rockObserved,
            title: const Text('Rock moves down and sinks'),
            onChanged: motion.value > .5
                ? (v) => setState(() {
                      rockObserved = v ?? false;
                      stationDone = woodObserved && (v ?? false);
                    })
                : null),
      ]));

  Widget _doorStation() => _Glass(
      dark: dark,
      child: Column(children: [
        Row(children: [
          Expanded(
              child: _MysteryTank(
                  name: 'Tank A · Wood',
                  asset: _wood,
                  prediction: woodPrediction,
                  doors: doors,
                  floats: true,
                  onPrediction: (v) => setState(() => woodPrediction = v))),
          const SizedBox(width: 8),
          Expanded(
              child: _MysteryTank(
                  name: 'Tank B · Rock',
                  asset: _rock,
                  prediction: rockPrediction,
                  doors: doors,
                  floats: false,
                  onPrediction: (v) => setState(() => rockPrediction = v))),
        ]),
        const SizedBox(height: 12),
        _GradientButton(
            label: 'Open Doors & Run Test',
            icon: Icons.play_arrow,
            enabled: woodPrediction != null &&
                rockPrediction != null &&
                !doors.isAnimating &&
                !stationDone,
            onPressed: _openDoors),
        if (stationDone)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                  'Wood: ${woodPrediction == true ? 'correct' : 'review'} · Rock: ${rockPrediction == false ? 'correct' : 'review'}',
                  style: TextStyle(
                      color: dark ? Colors.white : _navy,
                      fontWeight: FontWeight.w900))),
      ]));

  Widget _evidenceStation() => _Glass(
      dark: dark,
      child: Column(children: [
        SizedBox(
            height: 250,
            child: AnimatedBuilder(
                animation: motion,
                builder: (_, __) => _ReplayTank(progress: motion.value))),
        Row(children: [
          IconButton.filled(
              onPressed: _togglePlay,
              icon: Icon(playing ? Icons.pause : Icons.play_arrow)),
          Expanded(
              child: Slider(
                  value: motion.value,
                  onChanged: (v) {
                    motion.value = v;
                    setState(() {});
                  })),
          IconButton.outlined(
              onPressed: _replay, icon: const Icon(Icons.replay)),
        ]),
        Row(children: [
          Expanded(
              child: _EvidenceFolder(
                  label: 'Floating Evidence',
                  filed: filedFloat,
                  onTap: motion.value >= .25
                      ? () => setState(() {
                            filedFloat = true;
                            stationDone = filedSink;
                          })
                      : null)),
          const SizedBox(width: 8),
          Expanded(
              child: _EvidenceFolder(
                  label: 'Sinking Evidence',
                  filed: filedSink,
                  onTap: motion.value >= .7
                      ? () => setState(() {
                            filedSink = true;
                            stationDone = filedFloat;
                          })
                      : null)),
        ]),
      ]));

  Widget _question() {
    final q = _questions[questionIndex];
    final variant = q.variant(language);
    final correct = selectedAnswer == q.correct;
    return Column(children: [
      _Mascot(message: _questionFeedback(correct), dark: dark),
      const SizedBox(height: 10),
      _Glass(
          dark: dark,
          child: Column(children: [
            Text(
                '${_tr('QUESTION', 'TANONG', 'PANGUTANA')} ${questionInLevel + 1} ${_tr('OF', 'NG', 'SA')} 2',
                style: TextStyle(
                    color: dark ? Colors.white : _navy,
                    fontSize: 22,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(variant.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: dark ? Colors.white : _navy,
                    fontSize: 28,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            SizedBox(height: 230, child: _QuestionIllustration(q.visual)),
          ])),
      const SizedBox(height: 10),
      for (var i = 0; i < variant.choices.length; i++) ...[
        _AnswerCard(
            letter: String.fromCharCode(65 + i),
            text: variant.choices[i],
            selected: selectedAnswer == i,
            correct: answerChecked ? i == q.correct : null,
            disabled: answerChecked,
            dark: dark,
            onTap: () => setState(() => selectedAnswer = i)),
        const SizedBox(height: 8),
      ],
      if (answerChecked)
        _Glass(
            dark: dark,
            child: Row(children: [
              Icon(correct ? Icons.check_circle : Icons.cancel,
                  color: correct ? Colors.green : Colors.red, size: 38),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(_questionFeedback(correct),
                      style: TextStyle(
                          color: dark ? Colors.white : _navy,
                          fontWeight: FontWeight.w700))),
            ])),
      const SizedBox(height: 10),
      _GradientButton(
        label: answerChecked
            ? (questionInLevel == 0
                ? _tr(
                    'Next Question', 'Susunod na Tanong', 'Sunod nga Pangutana')
                : level == 4
                    ? _tr('See Results', 'Tingnan ang Resulta',
                        'Tan-awa ang Resulta')
                    : _tr('Unlock Next Level', 'Buksan ang Susunod na Antas',
                        'Ablihi ang Sunod nga Lebel'))
            : _tr('Check Answer', 'Suriin ang Sagot', 'Susiha ang Tubag'),
        icon: answerChecked ? Icons.arrow_forward : Icons.fact_check,
        enabled: selectedAnswer != null,
        questionStyle: true,
        onPressed: answerChecked ? _questionAction : _checkAnswer,
      ),
      TextButton(
          onPressed: () {
            setState(() => view = _View.station);
            _save();
          },
          child: Text(_tr('Back to Game', 'Bumalik sa Laro', 'Balik sa Dula'))),
    ]);
  }

  String _questionFeedback(bool correct) {
    if (!answerChecked) {
      return _tr(
        'Look closely, Detective!',
        'Tumingin nang mabuti, Detective!',
        'Tan-awa pag-ayo, Detective!',
      );
    }
    if (correct) {
      return _tr(
        'Excellent work! You found the correct property!',
        'Mahusay! Natukoy mo ang tamang katangian!',
        'Maayo kaayo! Nakit-an nimo ang hustong pisikal nga kabtangan!',
      );
    }
    return _tr(
      "Good try! Let's learn from this discovery!",
      'Magandang pagsubok! May matututuhan tayo mula sa pagtuklas na ito!',
      'Maayo nga pagsulay! Aduna kitay makat-unan gikan niining nadiskobrehan!',
    );
  }

  Widget _trophy() => _Glass(
      dark: dark,
      child: Column(children: [
        const Icon(Icons.emoji_events_rounded,
            color: Color(0xFFFFC107), size: 130),
        Text(
            _tr('Master Science Explorer', 'Dalubhasang Science Explorer',
                'Ekspertong Science Explorer'),
            textAlign: TextAlign.center,
            style: TextStyle(
                color: dark ? Colors.white : _navy,
                fontSize: 34,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(
            _tr(
                'You solved all five flooded-lab cases and secured every piece of evidence.',
                'Nalutas mo ang limang kaso sa laboratoryo at nakuha ang lahat ng ebidensya.',
                'Nasulbad nimo ang lima ka kaso sa laboratoryo ug nakuha ang tanang ebidensya.'),
            textAlign: TextAlign.center,
            style:
                TextStyle(color: dark ? Colors.white70 : _navy, fontSize: 18)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
              child: _ResultCount(
                  label: _tr('Correct', 'Tama', 'Sakto'),
                  value: correctAnswers,
                  color: const Color(0xFF20B955))),
          const SizedBox(width: 12),
          Expanded(
              child: _ResultCount(
                  label: _tr('Wrong', 'Mali', 'Sayop'),
                  value: wrongAnswers,
                  color: const Color(0xFFFF4B43))),
        ]),
        const SizedBox(height: 10),
        Text(
          '${_tr('Score', 'Iskor', 'Iskor')}: $correctAnswers / ${_questions.length}',
          style: TextStyle(
            color: dark ? Colors.white : _navy,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        Image.asset(_mascot, height: 220),
        _GradientButton(
            label: _tr('Return to Session 1', 'Bumalik sa Sesyon 1',
                'Balik sa Sesyon 1'),
            icon: Icons.home_rounded,
            enabled: true,
            onPressed: () => Navigator.maybePop(context)),
      ]));
}

class _ResultCount extends StatelessWidget {
  const _ResultCount(
      {required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(children: [
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ]),
      );
}

class _Glass extends StatelessWidget {
  const _Glass({required this.dark, required this.child});
  final bool dark;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: dark
              ? const Color(0xDD061B43)
              : Colors.white.withValues(alpha: .82),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: _cyan, width: 1.7),
          boxShadow: const [
            BoxShadow(color: Color(0x3313DCEB), blurRadius: 15)
          ]),
      child: child);
}

class _StationTitle extends StatelessWidget {
  const _StationTitle(
      {required this.level, required this.title, required this.dark});
  final int level;
  final String title;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
          color: dark
              ? const Color(0xDD072454)
              : Colors.white.withValues(alpha: .84),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: _cyan, width: 2)),
      child: Text('Station ${level + 1} · $title',
          textAlign: TextAlign.center,
          style: TextStyle(
              color: dark ? Colors.white : const Color(0xFF0828D7),
              fontSize: 27,
              fontWeight: FontWeight.w900)));
}

class _GradientButton extends StatelessWidget {
  const _GradientButton(
      {required this.label,
      required this.icon,
      required this.enabled,
      this.continueStyle = false,
      this.questionStyle = false,
      required this.onPressed});
  final String label;
  final IconData icon;
  final bool enabled;
  final bool continueStyle;
  final bool questionStyle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (continueStyle) {
      return Opacity(
        opacity: enabled ? 1 : .62,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: AspectRatio(
              aspectRatio: 3,
              child: Semantics(
                button: true,
                enabled: enabled,
                label: label,
                child: InkWell(
                  onTap: enabled ? onPressed : null,
                  borderRadius: BorderRadius.circular(70),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          _buttonShell,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              enabled ? icon : Icons.lock_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (questionStyle) {
      final imageAsset = switch (label) {
        'Check Answer' => _checkAnswerButton,
        'Next Question' => _nextQuestionButton,
        _ => null,
      };
      return Opacity(
        opacity: enabled ? 1 : .68,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: AspectRatio(
              aspectRatio: 3,
              child: Semantics(
                button: true,
                enabled: enabled,
                label: label,
                child: InkWell(
                  onTap: enabled ? onPressed : null,
                  borderRadius: BorderRadius.circular(70),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          imageAsset ?? _buttonShell,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                      if (imageAsset != null)
                        ExcludeSemantics(
                          child: Opacity(
                            opacity: 0,
                            child: Text(label),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(icon, color: Colors.white, size: 22),
                              const SizedBox(width: 8),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Opacity(
      opacity: enabled ? 1 : .45,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [_cyan, _blue],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55005DFF),
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResetImageButton extends StatelessWidget {
  const _ResetImageButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Reset',
        child: SizedBox(
          width: 140,
          height: 48,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(28),
            child: Image.asset(
              _resetButton,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      );
}

class _Mascot extends StatelessWidget {
  const _Mascot({required this.message, required this.dark});
  final String message;
  final bool dark;
  @override
  Widget build(BuildContext context) => Row(children: [
        Image.asset(_mascot, width: 105, height: 105),
        const SizedBox(width: 4),
        Expanded(
            child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: dark ? const Color(0xFF082758) : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _cyan, width: 2)),
                child: Text(message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: dark ? Colors.white : _navy,
                        fontSize: 19,
                        fontWeight: FontWeight.w900))))
      ]);
}

class _Conveyor extends StatelessWidget {
  const _Conveyor({required this.progress});
  final double progress;
  @override
  Widget build(BuildContext context) => Container(
      height: 55,
      decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFBDEFFF), Color(0xFF278DCE)]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _cyan, width: 2)),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(
              4,
              (i) => Transform.translate(
                  offset: Offset((progress * 35 + i * 4) % 18, 0),
                  child: const Icon(Icons.chevron_right_rounded,
                      color: Colors.white, size: 34)))));
}

class _Readout extends StatelessWidget {
  const _Readout({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: const Color(0xFF041B42),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _cyan)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
        Text(value,
            style: const TextStyle(color: _cyan, fontWeight: FontWeight.w900))
      ]));
}

class _CylinderVisual extends StatelessWidget {
  const _CylinderVisual({required this.level, required this.objectVisible});
  final double level;
  final bool objectVisible;
  @override
  Widget build(BuildContext context) =>
      Stack(alignment: Alignment.bottomCenter, children: [
        Positioned(
            left: 28,
            right: 28,
            bottom: 27,
            height: 125 * (level / .25),
            child: Container(color: const Color(0xAA159BFF))),
        if (objectVisible)
          Positioned(
              bottom: 35, child: Image.asset(_rock, width: 45, height: 45)),
        Positioned.fill(
            child: IgnorePointer(
                child: Image.asset(_cylinder, fit: BoxFit.contain)))
      ]);
}

class _RecordTile extends StatelessWidget {
  const _RecordTile(
      {required this.label,
      required this.value,
      required this.recorded,
      required this.onTap});
  final String label, value;
  final bool recorded;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(recorded ? Icons.check_circle : Icons.edit_note),
      label: Text(recorded ? '$label: $value' : 'Record $label'));
}

class _MeasurementLane extends StatelessWidget {
  const _MeasurementLane(
      {required this.asset,
      required this.reading,
      required this.unit,
      required this.label,
      required this.onStop,
      required this.onUnit,
      required this.units});
  final String asset, reading, label;
  final String? unit;
  final VoidCallback onStop;
  final ValueChanged<String> onUnit;
  final List<String> units;
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
        Image.asset(asset, height: 105),
        _Readout(label: 'Reading', value: '$reading ${unit ?? ''}'),
        TextButton.icon(
            onPressed: onStop,
            icon: const Icon(Icons.stop),
            label: const Text('STOP')),
        Wrap(
            spacing: 5,
            children: units
                .map((u) => ChoiceChip(
                    label: Text(u),
                    selected: unit == u,
                    onSelected: (_) => onUnit(u)))
                .toList())
      ]);
}

class _ForceTank extends StatelessWidget {
  const _ForceTank(
      {required this.asset,
      required this.name,
      required this.mass,
      required this.y,
      required this.reveal,
      this.sinking = false});
  final String asset, name, mass;
  final Alignment y;
  final bool reveal, sinking;
  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(
            child: Container(
                decoration: BoxDecoration(
                    color: const Color(0x66159BFF),
                    border: Border.all(color: _cyan),
                    borderRadius: BorderRadius.circular(20)))),
        Align(alignment: y, child: Image.asset(asset, width: 80, height: 80)),
        Align(
            alignment: Alignment.topCenter,
            child: _Readout(label: name, value: '$mass · 0.10 L')),
        if (reveal) ...[
          Align(
              alignment: const Alignment(-.55, .1),
              child: Icon(Icons.arrow_upward_rounded,
                  color: _cyan, size: sinking ? 45 : 70)),
          Align(
              alignment: const Alignment(.55, .25),
              child: Icon(Icons.arrow_downward_rounded,
                  color: _blue, size: sinking ? 78 : 42))
        ]
      ]);
}

class _MysteryTank extends StatelessWidget {
  const _MysteryTank(
      {required this.name,
      required this.asset,
      required this.prediction,
      required this.doors,
      required this.floats,
      required this.onPrediction});
  final String name, asset;
  final bool? prediction;
  final bool floats;
  final Animation<double> doors;
  final ValueChanged<bool> onPrediction;
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900)),
        SizedBox(
          height: 210,
          child: AnimatedBuilder(
            animation: doors,
            builder: (_, __) => Stack(children: [
              Positioned.fill(
                child: _SimpleTank(
                    asset: asset,
                    floats: floats,
                    reveal: doors.value > .18,
                    progress: doors.value),
              ),
              if (doors.value < 1)
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(doors.value * 180, 0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xEE71B5DD),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _blue, width: 2),
                      ),
                      child: const Icon(Icons.lock_rounded,
                          color: Colors.white, size: 52),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('FLOAT')),
            ButtonSegment(value: false, label: Text('SINK')),
          ],
          emptySelectionAllowed: true,
          selected: prediction == null ? <bool>{} : {prediction!},
          onSelectionChanged: doors.value <= .001 && !doors.isAnimating
              ? (values) {
                  if (values.isNotEmpty) onPrediction(values.first);
                }
              : null,
        ),
      ]);
}

class _SimpleTank extends StatelessWidget {
  const _SimpleTank(
      {required this.asset,
      required this.floats,
      required this.reveal,
      this.progress = 1});
  final String asset;
  final bool floats, reveal;
  final double progress;
  @override
  Widget build(BuildContext context) {
    final t = Curves.easeInOut.transform(progress.clamp(0.0, 1.0));
    final objectAlignment = Alignment.lerp(
      const Alignment(0, -.82),
      Alignment(0, floats ? -.25 : .20),
      t,
    )!;
    final waveOffset = math.sin(t * math.pi * 5) * 3;

    return Stack(alignment: Alignment.center, children: [
      Align(
        alignment: const Alignment(0, .10),
        child: FractionallySizedBox(
          widthFactor: .58,
          heightFactor: .30,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
            child: Stack(fit: StackFit.expand, children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xAA55C8FF), Color(0xCC168FE8)],
                  ),
                ),
              ),
              Positioned(
                left: -18 + waveOffset,
                right: -18 - waveOffset,
                top: -5,
                height: 13,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .42),
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
      if (reveal)
        Align(
          alignment: objectAlignment,
          child: Opacity(
            opacity: t,
            child: Image.asset(asset, width: 58, height: 58),
          ),
        ),
      Positioned.fill(
        child: IgnorePointer(child: Image.asset(_tank, fit: BoxFit.contain)),
      ),
    ]);
  }
}

class _ReplayTank extends StatelessWidget {
  const _ReplayTank({required this.progress});
  final double progress;
  @override
  Widget build(BuildContext context) {
    final t = Curves.easeInOut.transform(progress.clamp(0.0, 1.0));
    final wavePhase = t * math.pi * 8;
    final waveHeight = 2 + math.sin(t * math.pi).abs() * 8;
    final woodProgress = math.min(t * 2, 1);
    final woodY = .40 - woodProgress * .68;
    final rockY = -.28 + t * .70;

    return Stack(alignment: Alignment.center, children: [
      Align(
        alignment: const Alignment(0, .12),
        child: FractionallySizedBox(
          widthFactor: .58,
          heightFactor: .58,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(38),
              bottomRight: Radius.circular(38),
            ),
            child: Stack(fit: StackFit.expand, children: [
              ClipPath(
                clipper: _WaterWaveClipper(
                  phase: wavePhase,
                  amplitude: waveHeight,
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xAA55C8FF), Color(0xCC168FE8)],
                    ),
                  ),
                ),
              ),
              CustomPaint(
                painter: _WaterSurfacePainter(
                  phase: wavePhase,
                  amplitude: waveHeight,
                ),
              ),
            ]),
          ),
        ),
      ),
      Align(
          alignment: Alignment(-.36, woodY),
          child: Image.asset(_wood, width: 62, height: 62)),
      Align(
          alignment: Alignment(.36, rockY),
          child: Image.asset(_rock, width: 68, height: 68)),
      Positioned.fill(
          child: IgnorePointer(child: Image.asset(_tank, fit: BoxFit.contain)))
    ]);
  }
}

class _WaterWaveClipper extends CustomClipper<Path> {
  const _WaterWaveClipper({required this.phase, required this.amplitude});

  final double phase;
  final double amplitude;

  @override
  Path getClip(Size size) {
    final path = Path();
    for (double x = 0; x <= size.width; x += 3) {
      final y = amplitude +
          math.sin((x / size.width) * math.pi * 2 + phase) * amplitude * .65;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(_WaterWaveClipper oldClipper) =>
      oldClipper.phase != phase || oldClipper.amplitude != amplitude;
}

class _WaterSurfacePainter extends CustomPainter {
  const _WaterSurfacePainter({required this.phase, required this.amplitude});

  final double phase;
  final double amplitude;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (double x = 0; x <= size.width; x += 3) {
      final y = amplitude +
          math.sin((x / size.width) * math.pi * 2 + phase) * amplitude * .65;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: .65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_WaterSurfacePainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.amplitude != amplitude;
}

class _EvidenceFolder extends StatelessWidget {
  const _EvidenceFolder(
      {required this.label, required this.filed, required this.onTap});
  final String label;
  final bool filed;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      child: Container(
          height: 100,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: const Color(0xFFFFE48A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFB000), width: 2)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(filed ? Icons.photo_rounded : Icons.folder_open_rounded,
                color: _blue, size: 38),
            Text(label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: _navy, fontWeight: FontWeight.w900))
          ])));
}

class _QuestionIllustration extends StatelessWidget {
  const _QuestionIllustration(this.visual);
  final _QuestionVisual visual;
  @override
  Widget build(BuildContext context) => switch (visual) {
        _QuestionVisual.rockScale =>
          const _ScaleQuestion(asset: _rock, reading: '0.250 kg'),
        _QuestionVisual.sphereScale =>
          const _ScaleQuestion(asset: _sphere, reading: '45 g'),
        _QuestionVisual.volume => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(_cylinder, height: 210),
                Image.asset(_wood, width: 100)
              ]),
        _QuestionVisual.liquid => Stack(alignment: Alignment.center, children: [
            Image.asset(_cylinder, height: 220),
            const Positioned(
                bottom: 30, child: _Readout(label: 'Volume', value: '150 mL'))
          ]),
        _QuestionVisual.density =>
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Image.asset(_wood, width: 105),
              const Text('0.060 kg / 0.10 L')
            ]),
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Image.asset(_rock, width: 105),
              const Text('0.250 kg / 0.10 L')
            ])
          ]),
        _QuestionVisual.force => Stack(alignment: Alignment.center, children: [
            const Icon(Icons.water, color: Color(0xFF159BFF), size: 220),
            Image.asset(_rock, width: 100),
            const Positioned(
                bottom: 5,
                child: Icon(Icons.arrow_upward_rounded, color: _cyan, size: 85))
          ]),
        _QuestionVisual.floatTank =>
          const _SimpleTank(asset: _wood, floats: true, reveal: true),
        _QuestionVisual.sinkTank =>
          const _SimpleTank(asset: _rock, floats: false, reveal: true),
      };
}

class _ScaleQuestion extends StatelessWidget {
  const _ScaleQuestion({required this.asset, required this.reading});
  final String asset, reading;
  @override
  Widget build(BuildContext context) =>
      Stack(alignment: Alignment.bottomCenter, children: [
        Positioned(
            bottom: 0,
            width: 280,
            height: 210,
            child: Image.asset(_scale, fit: BoxFit.contain)),
        Positioned(
            bottom: 125, child: Image.asset(asset, width: 115, height: 100)),
        Positioned(bottom: 33, child: _Readout(label: 'Mass', value: reading))
      ]);
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard(
      {required this.letter,
      required this.text,
      required this.selected,
      required this.correct,
      required this.disabled,
      required this.dark,
      required this.onTap});
  final String letter, text;
  final bool selected, disabled, dark;
  final bool? correct;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final color = correct == true
        ? Colors.green
        : correct == false && selected
            ? Colors.red
            : selected
                ? _blue
                : _cyan;
    return InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
                color: dark
                    ? const Color(0xDD061B43)
                    : Colors.white.withValues(alpha: .86),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: color,
                    width: selected || correct == true ? 3 : 1.5)),
            child: Text('$letter. $text',
                style: TextStyle(
                    color: dark ? Colors.white : _navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w800))));
  }
}
