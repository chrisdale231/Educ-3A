import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';
import 'concept_screen.dart';

const _navy = Color(0xFF07165F);
const _blue = Color(0xFF075EFF);
const _cyan = Color(0xFF18D9F2);
const _tankAsset = 'assets/images/simulation_test_tank.png';
const _cylinderAsset = 'assets/images/simulation_graduated_cylinder.png';

enum _Behavior { float, sink, suspend }

class SimulationScreen extends StatefulWidget {
  const SimulationScreen({
    super.key,
    required this.state,
    required this.audio,
  });

  final AppState state;
  final AudioService audio;

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen>
    with SingleTickerProviderStateMixin {
  static const objects = <_ObjectData>[
    _ObjectData('Rock', 'assets/images/simulation_object_rock.png', .250, .10),
    _ObjectData('Cube', 'assets/images/simulation_object_cube.png', .060, .10),
    _ObjectData(
        'Cylinder', 'assets/images/simulation_object_cylinder.png', .080, .08),
    _ObjectData(
        'Sphere', 'assets/images/simulation_object_sphere.png', .080, .10),
  ];
  static const fluids = <_FluidData>[
    _FluidData('Water', 'assets/images/simulation_fluid_water_card.png', 1.00,
        Color(0xFF079BFF)),
    _FluidData('Oil', 'assets/images/simulation_fluid_oil_card.png', .85,
        Color(0xFFFFB000)),
    _FluidData('Honey', 'assets/images/simulation_fluid_honey_card.png', 1.42,
        Color(0xFFE66B00)),
    _FluidData('Mercury', 'assets/images/simulation_fluid_mercury_card.png',
        13.55, Color(0xFF9EADC2)),
  ];

  late final AnimationController animation;
  late final TextEditingController observation;
  int activity = 0;
  int objectIndex = 0;
  int fluidIndex = 0;
  int compareA = 0;
  int compareB = 1;
  double fluidLitres = .7;
  _Behavior? prediction;
  bool objectPlaced = false;
  bool tested = false;
  String guidance = 'Drag or tap an object to begin.';
  String language = 'English';

  String _t(String english, String tagalog, String bisaya) =>
      switch (language) {
        'Tagalog' => tagalog,
        'Bisaya' => bisaya,
        _ => english,
      };

  String _behaviorLabel(_Behavior value) => switch (value) {
        _Behavior.float => _t('Float', 'Lumutang', 'Molutaw'),
        _Behavior.sink => _t('Sink', 'Lumubog', 'Molunod'),
        _Behavior.suspend =>
          _t('Suspend', 'Manatili sa gitna', 'Magpabilin sa tunga'),
      };

  _ObjectData get object => objects[objectIndex];
  _FluidData get fluid => fluids[fluidIndex];
  _Behavior get outcome => _classify(object, fluid);

  @override
  void initState() {
    super.initState();
    animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    observation = TextEditingController();
  }

  @override
  void dispose() {
    animation.dispose();
    observation.dispose();
    super.dispose();
  }

  _Behavior _classify(_ObjectData item, _FluidData liquid) {
    final density = item.massKg / item.volumeL;
    final difference = density - liquid.densityKgPerL;
    if (difference.abs() <= .02) return _Behavior.suspend;
    return difference < 0 ? _Behavior.float : _Behavior.sink;
  }

  void _selectObject(int index) {
    widget.audio.effect('tap');
    animation.reset();
    setState(() {
      objectIndex = index;
      prediction = null;
      objectPlaced = false;
      tested = false;
      guidance = '${objects[index].name} selected. Make your prediction.';
    });
  }

  void _selectFluid(int index) {
    widget.audio.effect('tap');
    animation.reset();
    setState(() {
      fluidIndex = index;
      tested = false;
      guidance = '${fluids[index].name} selected. Predict the outcome.';
    });
  }

  Future<void> _runTest() async {
    final selectedPrediction = prediction;
    final testedActivity = activity;
    final testedObjectIndex = objectIndex;
    final testedFluidIndex = fluidIndex;
    if (selectedPrediction == null && testedActivity < 2) {
      setState(() => guidance = 'Choose Float, Sink, or Suspend first.');
      return;
    }
    if (activity == 0 && !objectPlaced) {
      setState(() => guidance = 'Drag the selected object into the cylinder.');
      return;
    }
    widget.audio.effect('tap');
    final actual =
        testedActivity == 0 ? _classify(object, fluids.first) : outcome;
    final correct = selectedPrediction == actual;
    setState(() {
      tested = correct;
      guidance = activity == 0
          ? 'Water rose by ${object.volumeL.toStringAsFixed(2)} L. '
              'Your prediction was ${correct ? 'correct' : 'not correct'}.'
          : 'The ${object.name.toLowerCase()} ${_behaviorText(outcome).toLowerCase()}s '
              'in ${fluid.name.toLowerCase()}. '
              'Your prediction was ${correct ? 'correct' : 'not correct'}.';
    });
    if (testedActivity != 0) await animation.forward(from: 0);
    if (testedActivity < 2 &&
        mounted &&
        activity == testedActivity &&
        objectIndex == testedObjectIndex &&
        fluidIndex == testedFluidIndex &&
        prediction == selectedPrediction) {
      await _showPredictionResult(
        correct,
        actual,
        comparing: false,
        selectedPrediction: selectedPrediction,
      );
    }
  }

  Future<void> _showPredictionResult(
    bool correct,
    _Behavior? actualResult, {
    required bool comparing,
    _Behavior? selectedPrediction,
  }) async {
    final dark = !widget.state.lightMode;
    final compareAnswer = observation.text.trim();
    final compareCorrectAnswer = _compareCorrectAnswer;
    final compareObject = _heavierCompareObject;
    final resultColor =
        correct ? const Color(0xFF14C93F) : const Color(0xFFFF3B30);
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          decoration: BoxDecoration(
            color: dark ? const Color(0xF2071D45) : const Color(0xF7F7FDFF),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: _cyan, width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x5518D9F2), blurRadius: 24),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: correct
                          ? const [Color(0xFF7BFF28), Color(0xFF00B82F)]
                          : const [Color(0xFFFF8068), Color(0xFFFF1616)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: resultColor.withValues(alpha: .45),
                        blurRadius: 22,
                      ),
                    ],
                  ),
                  child: Icon(
                    correct ? Icons.check_rounded : Icons.close_rounded,
                    color: Colors.white,
                    size: 76,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  correct
                      ? _t('Correct!', 'Tama!', 'Sakto!')
                      : _t('Wrong!', 'Mali!', 'Sayop!'),
                  style: TextStyle(
                    color: correct
                        ? (dark ? Colors.white : const Color(0xFF1235D5))
                        : resultColor,
                    fontSize: 42,
                    height: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  correct
                      ? _t('Great job!', 'Mahusay!', 'Maayo kaayo!')
                      : _t('Try again!', 'Subukan muli!', 'Sulayi pag-usab!'),
                  style: TextStyle(
                    color: dark ? Colors.white : _navy,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  comparing
                      ? (correct
                          ? _t('Your answer is correct.',
                              'Tama ang iyong sagot.', 'Sakto ang imong tubag.')
                          : _t(
                              'Your answer is not correct yet.',
                              'Hindi pa tama ang iyong sagot.',
                              'Dili pa sakto ang imong tubag.',
                            ))
                      : (correct
                          ? _t('Your prediction is correct.',
                              'Tama ang iyong hula.', 'Sakto ang imong tagna.')
                          : _t(
                              'Your prediction is not correct yet.',
                              'Hindi pa tama ang iyong hula.',
                              'Dili pa sakto ang imong tagna.',
                            )),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: dark ? Colors.white70 : _navy,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xAA062858)
                        : Colors.white.withValues(alpha: .82),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _cyan),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        comparing ? compareObject.asset : object.asset,
                        width: 82,
                        height: 72,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              comparing
                                  ? _t(
                                      'Which object has more mass?',
                                      'Aling bagay ang may mas malaking masa?',
                                      'Hain nga butang ang adunay mas dakong masa?',
                                    )
                                  : object.name,
                              style: TextStyle(
                                color: dark ? Colors.white : _navy,
                                fontWeight: FontWeight.w900,
                                fontSize: 19,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              comparing
                                  ? '${_t('Your answer', 'Ang iyong sagot', 'Imong tubag')}: $compareAnswer'
                                  : '${_t('Your prediction', 'Ang iyong hula', 'Imong tagna')}: ${selectedPrediction == null ? '—' : _behaviorLabel(selectedPrediction)}',
                              style: TextStyle(
                                  color: dark ? Colors.white70 : _navy),
                            ),
                            Text(
                              comparing
                                  ? '${_t('Correct answer', 'Tamang sagot', 'Saktong tubag')}: $compareCorrectAnswer'
                                  : '${_t('Actual result', 'Tunay na resulta', 'Tinuod nga resulta')}: ${actualResult == null ? '—' : _behaviorLabel(actualResult)}',
                              style: TextStyle(
                                color: correct
                                    ? const Color(0xFF0EAB42)
                                    : resultColor,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (!correct) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0x995B3B0A)
                          : const Color(0xFFFFF6D9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFFB000)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb_rounded,
                            color: Color(0xFFFFA000), size: 30),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _t(
                              comparing
                                  ? 'Hint: Compare the mass values shown for both objects.'
                                  : 'Hint: Compare the object density with the selected fluid.',
                              comparing
                                  ? 'Pahiwatig: Ihambing ang mga halagang masa ng dalawang bagay.'
                                  : 'Pahiwatig: Ihambing ang densidad ng bagay sa napiling likido.',
                              comparing
                                  ? 'Timaan: Itandi ang mga kantidad sa masa sa duha ka butang.'
                                  : 'Timaan: Itandi ang densidad sa butang ug sa gipiling fluid.',
                            ),
                            style: TextStyle(
                              color: dark ? Colors.white : _navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: correct
                      ? _ActionButton(
                          label: _t('Next Activity', 'Susunod na Gawain',
                              'Sunod nga Kalihokan'),
                          asset:
                              'assets/images/Glossy blue Next Activity button.png',
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            _primaryAction();
                          },
                        )
                      : _ActionButton(
                          label: _t(
                              'Try Again', 'Subukan Muli', 'Sulayi Pag-usab'),
                          asset:
                              'assets/images/Glossy blue Try Again button.png',
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            setState(() {
                              tested = false;
                              if (comparing) {
                                guidance =
                                    'Review both mass values and try again.';
                              } else {
                                prediction = null;
                                guidance =
                                    'Choose another prediction and try again.';
                              }
                            });
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _dropIntoMeasureGlass(_ObjectData item) async {
    if (prediction == null) {
      setState(() => guidance = 'Choose Float, Sink, or Suspend first.');
      return;
    }
    widget.audio.effect('tap');
    animation.reset();
    setState(() {
      objectIndex = objects.indexOf(item);
      objectPlaced = true;
      tested = false;
      guidance = '${item.name} displaced ${item.volumeL.toStringAsFixed(2)} L '
          'of water. Tap Test prediction.';
    });
    await animation.forward(from: 0);
  }

  Future<void> _dropIntoTank(_ObjectData item) async {
    widget.audio.effect('tap');
    animation.reset();
    setState(() {
      objectIndex = objects.indexOf(item);
      objectPlaced = true;
      tested = false;
      guidance = '${item.name} placed in ${fluid.name.toLowerCase()}. '
          'Tap Test prediction.';
    });
    await animation.forward(from: 0);
  }

  void _reset() {
    widget.audio.effect('tap');
    animation.reset();
    setState(() {
      objectIndex = 0;
      fluidIndex = 0;
      fluidLitres = .7;
      prediction = null;
      objectPlaced = false;
      tested = false;
      compareA = 0;
      compareB = 1;
      observation.clear();
      guidance = 'Drag or tap an object to begin.';
    });
  }

  void _previous() {
    widget.audio.effect('tap');
    if (activity == 0) {
      Navigator.maybePop(context);
      return;
    }
    animation.reset();
    setState(() {
      activity--;
      prediction = null;
      objectPlaced = false;
      tested = false;
      guidance = 'Drag or tap an object to begin.';
    });
  }

  Future<void> _primaryAction() async {
    if (!tested) {
      if (activity == 2) {
        final answer = observation.text.trim();
        if (answer.isEmpty) {
          setState(() => guidance = 'Enter your observation first.');
          return;
        }
        widget.audio.effect('tap');
        final correct = _isCompareAnswerCorrect(answer);
        setState(() {
          tested = correct;
          guidance = correct
              ? _compareCorrectAnswer
              : 'Review both mass values and try again.';
        });
        if (mounted) {
          await _showPredictionResult(correct, null, comparing: true);
        }
      } else {
        await _runTest();
      }
      return;
    }

    if (activity < 2) {
      await widget.state.saveConceptStep(1, activity + 1);
      if (!mounted) return;
      animation.reset();
      setState(() {
        activity++;
        prediction = null;
        objectPlaced = false;
        tested = false;
        guidance = 'Drag or tap an object to begin.';
      });
      return;
    }

    await widget.state.saveConceptStep(1, 3);
    await SessionStageProgress.complete(1, 'evoke', state: widget.state);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ConceptScreen(state: widget.state),
      ),
    );
  }

  void _chooseCompare(int index) {
    widget.audio.effect('tap');
    setState(() {
      tested = false;
      if (index == compareA) return;
      if (index == compareB) {
        compareB = compareA;
        compareA = index;
      } else {
        compareA = compareB;
        compareB = index;
      }
      guidance = 'Compare both readings, then enter your observation.';
    });
  }

  _ObjectData get _heavierCompareObject {
    final a = objects[compareA];
    final b = objects[compareB];
    return a.massKg >= b.massKg ? a : b;
  }

  String get _compareCorrectAnswer {
    final a = objects[compareA];
    final b = objects[compareB];
    if ((a.massKg - b.massKg).abs() < .0005) {
      return _t(
        '${a.name} and ${b.name} have the same mass.',
        'Magkapareho ang masa ng ${a.name} at ${b.name}.',
        'Pareho ang masa sa ${a.name} ug ${b.name}.',
      );
    }
    final heavier = a.massKg > b.massKg ? a.name : b.name;
    return _t(
      '$heavier has more mass.',
      'Mas malaki ang masa ng $heavier.',
      'Mas dako ang masa sa $heavier.',
    );
  }

  bool _isCompareAnswerCorrect(String answer) {
    final a = objects[compareA];
    final b = objects[compareB];
    final normalized = answer.toLowerCase().trim();
    if ((a.massKg - b.massKg).abs() < .0005) {
      return const ['same', 'equal', 'pareho', 'magkapareho', 'patas']
          .any(normalized.contains);
    }

    final heavier = (a.massKg > b.massKg ? a.name : b.name).toLowerCase();
    if (normalized == heavier) return true;
    final comparesMass = const [
      'more mass',
      'heavier',
      'mas malaki',
      'mas mabigat',
      'mas dako',
      'mas bug-at',
    ].any(normalized.contains);
    return normalized.contains(heavier) && comparesMass;
  }

  @override
  Widget build(BuildContext context) {
    final dark = !widget.state.lightMode;
    final background = dark
        ? 'assets/images/simulation_background_dark.png'
        : 'assets/images/simulation_background_light.png';

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(background, fit: BoxFit.cover),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 26),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(
                          dark: dark,
                          activity: activity,
                          language: language,
                          title: _t('Simulation', 'Simulasyon', 'Simulasyon'),
                          onLanguageChanged: (value) {
                            widget.audio.effect('tap');
                            setState(() {
                              language = value;
                              guidance = _t(
                                'Drag or tap an object to begin.',
                                'I-drag o pindutin ang bagay para magsimula.',
                                'I-drag o i-tap ang butang aron magsugod.',
                              );
                            });
                          },
                          onBack: _previous,
                        ),
                        const SizedBox(height: 12),
                        if (activity == 0) _measureActivity(dark),
                        if (activity == 1) _tankActivity(dark),
                        if (activity == 2) _compareActivity(dark),
                        const SizedBox(height: 12),
                        _Guidance(text: guidance, dark: dark),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _ActionButton(
                                label: _t('Reset', 'I-reset', 'I-reset'),
                                asset: dark
                                    ? 'assets/images/Glowing dark mode reset button.png'
                                    : 'assets/images/Glossy ice-blue reset button-1.png',
                                onPressed: _reset,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ActionButton(
                                label: tested
                                    ? _t('Next', 'Susunod', 'Sunod')
                                    : switch (activity) {
                                        0 => _t(
                                            'Test prediction',
                                            'Subukan ang hula',
                                            'Sulayi ang tagna'),
                                        1 => _t(
                                            'Test prediction',
                                            'Subukan ang hula',
                                            'Sulayi ang tagna'),
                                        _ =>
                                          _t('Compare', 'Ihambing', 'Itandi'),
                                      },
                                asset: tested
                                    ? 'assets/images/Glossy blue Next Activity button.png'
                                    : 'assets/images/Glossy blue Test prediction button-2.png',
                                onPressed: _primaryAction,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityIntro(bool dark, String title, String subtitle) {
    final foreground = dark ? Colors.white : _navy;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                decoration: BoxDecoration(
                  color: _cyan.withValues(alpha: .22),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text('STEP 2 · EVOKE',
                    style: TextStyle(
                        color: foreground, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 7),
              Text(title,
                  style: TextStyle(
                      color: dark
                          ? const Color(0xFFB8FFFF)
                          : const Color(0xFF0828D7),
                      fontSize: 29,
                      height: 1,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 7),
              Text(subtitle,
                  style:
                      TextStyle(color: foreground, fontSize: 16, height: 1.25)),
            ],
          ),
        ),
        IconButton.filled(
          onPressed: () => _showInfo(title),
          icon: const Icon(Icons.info_outline_rounded),
          style: IconButton.styleFrom(
            minimumSize: const Size(48, 48),
            backgroundColor: _blue,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  void _showInfo(String title) {
    widget.audio.effect('tap');
    final infoActivity = activity;
    final body = switch (infoActivity) {
      1 => _t(
          'Choose an object and a fluid. Predict whether it will sink or float, then place it in the tank to test your prediction.',
          'Pumili ng isang bagay at likido. Hulaan kung lulubog o lulutang ito, pagkatapos ay ilagay ito sa tangke upang subukan ang iyong hula.',
          'Pagpili og usa ka butang ug fluid. Tagnaa kon molunod ba kini o molutaw, dayon ibutang kini sa tangke aron sulayan ang imong tagna.',
        ),
      2 => _t(
          'Select two objects. Compare their mass, volume, and behavior in water, then record what you observe.',
          'Pumili ng dalawang bagay. Ihambing ang kanilang masa, bolyum, at kilos sa tubig, pagkatapos ay itala ang iyong napansin.',
          'Pagpili og duha ka butang. Itandi ang ilang masa, bolyum, ug lihok sa tubig, dayon isulat ang imong naobserbahan.',
        ),
      _ => _t(
          'Tap an object or drag it with one finger. Make a prediction before testing, then compare the measured result with your prediction.',
          'Pindutin o i-drag ang bagay gamit ang isang daliri. Humula bago subukan, saka ihambing ang resulta sa iyong hula.',
          'I-tap o i-drag ang butang gamit ang usa ka tudlo. Pagtagna una sa pagsulay, dayon itandi ang resulta sa imong tagna.',
        ),
    };
    showDialog<void>(
      context: context,
      barrierColor: const Color(0xA608405E),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: 680,
              maxHeight: MediaQuery.sizeOf(dialogContext).height * .9,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FDFF),
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: const Color(0xFF08BFE5), width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x7A064B70),
                  blurRadius: 32,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: Stack(
                children: [
                  const Positioned(
                    top: 0,
                    right: 0,
                    width: 360,
                    height: 112,
                    child: CustomPaint(
                      painter: _InfoWavePainter(topWave: true),
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 92,
                    child: CustomPaint(
                      painter: _InfoWavePainter(topWave: false),
                    ),
                  ),
                  const Positioned(
                    right: 46,
                    top: 30,
                    child: _InfoBubble(size: 38),
                  ),
                  const Positioned(
                    right: 22,
                    top: 72,
                    child: _InfoBubble(size: 22),
                  ),
                  const Positioned(
                    left: 22,
                    bottom: 66,
                    child: _InfoBubble(size: 25),
                  ),
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(30, 42, 30, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF073B8C),
                            fontSize: 36,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          body,
                          style: const TextStyle(
                            color: Color(0xFF102357),
                            fontSize: 20,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 220,
                          child: infoActivity == 1
                              ? _TestTankInfoIllustration(
                                  rockAsset: objects.first.asset,
                                )
                              : infoActivity == 2
                                  ? _CompareInfoIllustration(
                                      rockAsset: objects.first.asset,
                                      cubeAsset: objects[1].asset,
                                    )
                                  : Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: _TouchObjectStep(
                                              asset: object.asset),
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.only(bottom: 94),
                                          child: Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Color(0xFF08AEEB),
                                            size: 34,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 5,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Positioned(
                                                left: 0,
                                                right: 0,
                                                bottom: 8,
                                                height: 165,
                                                child: Image.asset(
                                                  'assets/images/simulation_scale_light.png',
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                              Positioned(
                                                top: 8,
                                                child: Image.asset(
                                                  object.asset,
                                                  width: 105,
                                                  height: 92,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                              Positioned(
                                                bottom: 25,
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 13,
                                                    vertical: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFF002C59),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                    border: Border.all(
                                                      color: const Color(
                                                          0xFF02D8F4),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    '${object.massKg.toStringAsFixed(3)} kg',
                                                    style: const TextStyle(
                                                      color: Color(0xFF21E9FF),
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.only(bottom: 94),
                                          child: Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Color(0xFF08AEEB),
                                            size: 34,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 4,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Positioned.fill(
                                                child: Image.asset(
                                                  _cylinderAsset,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                              Positioned(
                                                bottom: 28,
                                                child: Image.asset(
                                                  object.asset,
                                                  width: 68,
                                                  height: 62,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                              const Positioned(
                                                right: 2,
                                                top: 24,
                                                child: Icon(
                                                  Icons.auto_awesome,
                                                  color: Color(0xFF05AEEA),
                                                  size: 25,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                        ),
                        const SizedBox(height: 10),
                        Semantics(
                          button: true,
                          label: 'OK',
                          child: Center(
                            child: InkWell(
                              onTap: () => Navigator.pop(dialogContext),
                              borderRadius: BorderRadius.circular(60),
                              child: SizedBox(
                                width: 400,
                                height: 96,
                                child: Image.asset(
                                  'assets/images/session1_simulation_ok.png',
                                  fit: BoxFit.contain,
                                  semanticLabel: 'OK',
                                ),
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
        );
      },
    );
  }

  Widget _measureActivity(bool dark) => Column(
        children: [
          _Panel(
            dark: dark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _activityIntro(
                    dark,
                    _t('Measure and Predict', 'Sukatin at Hulaan',
                        'Sukda ug Tagna'),
                    _t(
                        'Measure the object, then predict how it behaves in water.',
                        'Sukatin ang bagay, saka hulaan ang kilos nito sa tubig.',
                        'Sukda ang butang, dayon tagnaa ang lihok niini sa tubig.')),
                const SizedBox(height: 12),
                Text(
                    _t(
                        'Drag an object to the scale or cylinder.',
                        'I-drag ang bagay sa timbangan o silindro.',
                        'I-drag ang butang sa timbangan o silindro.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: dark ? Colors.white : _navy,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                _MeasureScene(
                  dark: dark,
                  object: object,
                  tested: objectPlaced,
                  animation: animation,
                  onScaleDrop: (item) => _selectObject(objects.indexOf(item)),
                  onGlassDrop: _dropIntoMeasureGlass,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _objectPicker(dark),
          const SizedBox(height: 12),
          _predictionPicker(dark),
        ],
      );

  Widget _tankActivity(bool dark) => Column(
        children: [
          _Panel(
            dark: dark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _activityIntro(
                    dark,
                    _t('Test Tank', 'Tangke ng Pagsubok', 'Tangke sa Pagsulay'),
                    _t(
                        'Predict, place an object in a fluid, and watch what happens.',
                        'Humula, ilagay ang bagay sa likido, at obserbahan.',
                        'Tagna, ibutang ang butang sa likido, ug obserbahi.')),
                const SizedBox(height: 12),
                _TankScene(
                  dark: dark,
                  object: object,
                  fluid: fluid,
                  litres: fluidLitres,
                  outcome: outcome,
                  placed: objectPlaced,
                  tested: tested,
                  animation: animation,
                  onScaleDrop: (item) => _selectObject(objects.indexOf(item)),
                  onDrop: _dropIntoTank,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _objectPicker(dark),
          const SizedBox(height: 12),
          _fluidPicker(dark),
          const SizedBox(height: 12),
          _predictionPicker(dark),
          const SizedBox(height: 12),
          _Panel(
            dark: dark,
            child: Row(
              children: [
                Image.asset('assets/images/simulation_fluid_water_drop.png',
                    width: 42),
                const SizedBox(width: 8),
                Expanded(
                  child: Slider(
                    value: fluidLitres,
                    min: .3,
                    max: 1,
                    divisions: 7,
                    label: '${fluidLitres.toStringAsFixed(1)} L',
                    onChanged: (value) {
                      animation.reset();
                      setState(() {
                        fluidLitres = value;
                        tested = false;
                      });
                    },
                  ),
                ),
                Text('${fluidLitres.toStringAsFixed(1)} L',
                    style: TextStyle(
                        color: dark ? Colors.white : _navy,
                        fontSize: 19,
                        fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      );

  Widget _compareActivity(bool dark) {
    final a = objects[compareA];
    final b = objects[compareB];
    return Column(
      children: [
        _Panel(
          dark: dark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _activityIntro(
                  dark,
                  _t('Compare Two Objects', 'Ihambing ang Dalawang Bagay',
                      'Itandi ang Duha ka Butang'),
                  _t(
                      'Compare mass, volume, and behavior in water.',
                      'Ihambing ang masa, bolyum, at kilos sa tubig.',
                      'Itandi ang masa, bolyum, ug lihok sa tubig.')),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: _ComparisonCard(
                          label: 'Object A', item: a, dark: dark)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _ComparisonCard(
                          label: 'Object B', item: b, dark: dark)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Panel(
          dark: dark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Title(
                  _t('Choose two objects', 'Pumili ng dalawang bagay',
                      'Pilia ang duha ka butang'),
                  dark),
              const SizedBox(height: 10),
              _ObjectGrid(
                objects: objects,
                dark: dark,
                selected: {compareA, compareB},
                onTap: _chooseCompare,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Panel(
          dark: dark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Title(
                  _t(
                      'Which object has more mass?',
                      'Aling bagay ang may mas malaking masa?',
                      'Hain nga butang ang mas bug-at?'),
                  dark),
              const SizedBox(height: 8),
              TextField(
                controller: observation,
                minLines: 3,
                maxLines: 5,
                style: TextStyle(color: dark ? Colors.white : _navy),
                decoration: InputDecoration(
                  hintText: 'Enter your observation…',
                  filled: true,
                  fillColor: dark
                      ? const Color(0xCC061B42)
                      : Colors.white.withValues(alpha: .9),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _objectPicker(bool dark) => _Panel(
        dark: dark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Title(
                _t('Choose an object', 'Pumili ng bagay', 'Pilia ang butang'),
                dark),
            const SizedBox(height: 10),
            _ObjectGrid(
              objects: objects,
              dark: dark,
              selected: {objectIndex},
              onTap: _selectObject,
            ),
          ],
        ),
      );

  Widget _fluidPicker(bool dark) => _Panel(
        dark: dark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Title(_t('Choose fluid', 'Pumili ng likido', 'Pilia ang likido'),
                dark),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < fluids.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _ChoiceCard(
                      label: fluids[i].name,
                      asset: fluids[i].asset,
                      selected: i == fluidIndex,
                      dark: dark,
                      onTap: () => _selectFluid(i),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );

  Widget _predictionPicker(bool dark) => _Panel(
        dark: dark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Title(
                _t('Your prediction', 'Ang iyong hula', 'Imong tagna'), dark),
            const SizedBox(height: 5),
            Text(
                _t(
                    'What will happen in ${activity == 1 ? fluid.name.toLowerCase() : 'water'}?',
                    'Ano ang mangyayari sa ${activity == 1 ? fluid.name.toLowerCase() : 'tubig'}?',
                    'Unsay mahitabo sa ${activity == 1 ? fluid.name.toLowerCase() : 'tubig'}?'),
                style: TextStyle(color: dark ? Colors.white70 : _navy)),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final behavior in _Behavior.values) ...[
                  if (behavior != _Behavior.values.first)
                    const SizedBox(width: 7),
                  Expanded(
                    child: _PredictionCard(
                      behavior: behavior,
                      label: _behaviorLabel(behavior),
                      selected: prediction == behavior,
                      dark: dark,
                      onTap: () {
                        widget.audio.effect('tap');
                        setState(() {
                          prediction = behavior;
                          tested = false;
                          guidance =
                              '${_behaviorText(behavior)} predicted. Tap the test button.';
                        });
                      },
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
}

class _TestTankInfoIllustration extends StatelessWidget {
  const _TestTankInfoIllustration({required this.rockAsset});

  final String rockAsset;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            flex: 4,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  height: 172,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAFBFF),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF18D5EC),
                      width: 2.5,
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x2200A9E8), blurRadius: 10),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        rockAsset,
                        width: 115,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                      const Text(
                        'Rock',
                        style: TextStyle(
                          color: _navy,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  right: 8,
                  top: 38,
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: Color(0xFF0877E8),
                    child: Icon(Icons.check, color: Colors.white, size: 23),
                  ),
                ),
                Positioned(
                  left: -5,
                  bottom: 18,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: .92),
                      border:
                          Border.all(color: const Color(0xFF0ACAE9), width: 2),
                    ),
                    child: const Icon(
                      Icons.touch_app_rounded,
                      color: Color(0xFF0877D7),
                      size: 33,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.arrow_forward_rounded,
              color: Color(0xFF08AEEB),
              size: 42,
            ),
          ),
          Expanded(
            flex: 6,
            child: _PopupWaterTank(
              objectAsset: rockAsset,
              objectFloats: false,
            ),
          ),
        ],
      );
}

class _CompareInfoIllustration extends StatelessWidget {
  const _CompareInfoIllustration({
    required this.rockAsset,
    required this.cubeAsset,
  });

  final String rockAsset;
  final String cubeAsset;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: _PopupWaterTank(
              objectAsset: rockAsset,
              objectFloats: false,
              withBase: true,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.compare_arrows_rounded,
              color: Color(0xFF08AEEB),
              size: 45,
            ),
          ),
          Expanded(
            child: _PopupWaterTank(
              objectAsset: cubeAsset,
              objectFloats: true,
              withBase: true,
            ),
          ),
        ],
      );
}

class _PopupWaterTank extends StatelessWidget {
  const _PopupWaterTank({
    required this.objectAsset,
    required this.objectFloats,
    this.withBase = false,
  });

  final String objectAsset;
  final bool objectFloats;
  final bool withBase;

  @override
  Widget build(BuildContext context) {
    final tankBottom = withBase ? 0.0 : 10.0;
    final tankHeight = withBase ? 184.0 : 190.0;
    final waterBottom = tankBottom + (withBase ? 58 : 34);
    final waterHeight = withBase ? 60.0 : 78.0;
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(
          left: withBase ? 47 : 34,
          right: withBase ? 47 : 34,
          bottom: waterBottom,
          height: waterHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x9937CFF5),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        Positioned(
          bottom: objectFloats
              ? waterBottom + waterHeight - (withBase ? 43 : 48)
              : waterBottom + (withBase ? 10 : 18),
          child: Image.asset(
            objectAsset,
            width: withBase ? 64 : 76,
            height: withBase ? 58 : 68,
            fit: BoxFit.contain,
          ),
        ),
        Positioned(
          left: withBase ? 0 : 2,
          right: withBase ? 0 : 2,
          bottom: tankBottom,
          height: tankHeight,
          child: Image.asset(
            _tankAsset,
            fit: BoxFit.contain,
          ),
        ),
        if (withBase)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 68,
            child: Image.asset(
              'assets/images/simulation_scale_light.png',
              fit: BoxFit.contain,
            ),
          ),
        Positioned(
          right: 4,
          top: withBase ? 18 : 6,
          child: const Icon(
            Icons.auto_awesome,
            color: Color(0xFF03AEE8),
            size: 24,
          ),
        ),
      ],
    );
  }
}

class _InfoWavePainter extends CustomPainter {
  const _InfoWavePainter({required this.topWave});

  final bool topWave;

  @override
  void paint(Canvas canvas, Size size) {
    if (topWave) {
      final back = Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height * .70)
        ..cubicTo(
          size.width * .72,
          size.height * .84,
          size.width * .43,
          size.height * .40,
          0,
          size.height * .24,
        )
        ..close();
      canvas.drawPath(back, Paint()..color = const Color(0x5538D6F1));

      final front = Path()
        ..moveTo(size.width * .12, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height * .55)
        ..cubicTo(
          size.width * .70,
          size.height * .72,
          size.width * .50,
          size.height * .30,
          size.width * .12,
          size.height * .12,
        )
        ..close();
      canvas.drawPath(front, Paint()..color = const Color(0x3369E5F7));
      return;
    }

    final back = Path()
      ..moveTo(0, size.height * .52)
      ..cubicTo(
        size.width * .25,
        size.height * .18,
        size.width * .48,
        size.height * .82,
        size.width * .70,
        size.height * .42,
      )
      ..cubicTo(
        size.width * .84,
        size.height * .18,
        size.width * .94,
        size.height * .30,
        size.width,
        size.height * .12,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(back, Paint()..color = const Color(0x6637D7F2));

    final front = Path()
      ..moveTo(0, size.height * .70)
      ..cubicTo(
        size.width * .24,
        size.height * .38,
        size.width * .48,
        size.height * .92,
        size.width * .72,
        size.height * .58,
      )
      ..cubicTo(
        size.width * .84,
        size.height * .42,
        size.width * .94,
        size.height * .55,
        size.width,
        size.height * .36,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(front, Paint()..color = const Color(0x554B9FF3));
  }

  @override
  bool shouldRepaint(covariant _InfoWavePainter oldDelegate) =>
      oldDelegate.topWave != topWave;
}

class _InfoBubble extends StatelessWidget {
  const _InfoBubble({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFF72E7FF)],
          ),
          border: Border.all(color: const Color(0xFF079DEB), width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0x55009AEF), blurRadius: 8),
          ],
        ),
      );
}

class _TouchObjectStep extends StatelessWidget {
  const _TouchObjectStep({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: 118,
            height: 118,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0xFFECFDFF), Color(0xFFBEF4FC)],
              ),
            ),
          ),
          Image.asset(asset, width: 102, height: 92, fit: BoxFit.contain),
          const Positioned(
            top: 29,
            right: 2,
            child: Icon(
              Icons.auto_awesome,
              color: Color(0xFF04AEE7),
              size: 26,
            ),
          ),
          Positioned(
            right: 4,
            bottom: 39,
            child: Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .88),
                border: Border.all(color: const Color(0xFF04C6EF), width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x7700BCEB), blurRadius: 10),
                ],
              ),
              child: const Icon(
                Icons.touch_app_rounded,
                color: Color(0xFF0575CE),
                size: 29,
              ),
            ),
          ),
        ],
      );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.dark,
    required this.activity,
    required this.language,
    required this.title,
    required this.onLanguageChanged,
    required this.onBack,
  });
  final bool dark;
  final int activity;
  final String language;
  final String title;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => _Panel(
        dark: dark,
        padding: const EdgeInsets.fromLTRB(8, 8, 14, 12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded, size: 32),
                  color: dark ? Colors.white : _navy,
                ),
                Expanded(
                  child: Text(title,
                      style: TextStyle(
                          color: dark ? Colors.white : _navy,
                          fontSize: 27,
                          fontWeight: FontWeight.w900)),
                ),
                PopupMenuButton<String>(
                  initialValue: language,
                  onSelected: onLanguageChanged,
                  tooltip: 'Language',
                  color: dark ? const Color(0xFF082758) : Colors.white,
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'English', child: Text('English')),
                    PopupMenuItem(value: 'Tagalog', child: Text('Tagalog')),
                    PopupMenuItem(value: 'Bisaya', child: Text('Bisaya')),
                  ],
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xCC082758)
                          : Colors.white.withValues(alpha: .75),
                      border: Border.all(color: _cyan),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.translate_rounded,
                            color: _blue, size: 20),
                        const SizedBox(width: 4),
                        Text(language,
                            style: TextStyle(
                                color: dark ? Colors.white : _navy,
                                fontWeight: FontWeight.w800)),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            color: dark ? Colors.white : _navy, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: List.generate(
                      3,
                      (i) => Expanded(
                        child: Container(
                          height: 9,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: i <= activity
                                ? (i == activity
                                    ? _cyan
                                    : const Color(0xFF08A7F1))
                                : (dark
                                    ? const Color(0xFF193668)
                                    : const Color(0xFFBBD7EA)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                  decoration: BoxDecoration(
                    border: Border.all(color: _cyan),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${activity + 1} / 3',
                      style: TextStyle(
                          color: dark ? Colors.white : _navy,
                          fontSize: 17,
                          fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ],
        ),
      );
}

class _MeasureScene extends StatelessWidget {
  const _MeasureScene({
    required this.dark,
    required this.object,
    required this.tested,
    required this.animation,
    required this.onScaleDrop,
    required this.onGlassDrop,
  });
  final bool dark;
  final _ObjectData object;
  final bool tested;
  final Animation<double> animation;
  final ValueChanged<_ObjectData> onScaleDrop;
  final ValueChanged<_ObjectData> onGlassDrop;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 535,
        child: Row(
          children: [
            Expanded(
              child: DragTarget<_ObjectData>(
                onAcceptWithDetails: (details) => onScaleDrop(details.data),
                builder: (_, __, ___) => _ScaleDisplay(
                  object: object,
                  dark: dark,
                  showObject: !tested,
                ),
              ),
            ),
            Expanded(
              child: DragTarget<_ObjectData>(
                onAcceptWithDetails: (details) => onGlassDrop(details.data),
                builder: (_, __, ___) => _CylinderDisplay(
                  object: object,
                  dark: dark,
                  tested: tested,
                  animation: animation,
                ),
              ),
            ),
          ],
        ),
      );
}

class _ScaleDisplay extends StatelessWidget {
  const _ScaleDisplay({
    required this.object,
    required this.dark,
    this.showObject = true,
  });
  final _ObjectData object;
  final bool dark;
  final bool showObject;

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            child: Image.asset(
              dark
                  ? 'assets/images/simulation_scale_dark.png'
                  : 'assets/images/simulation_scale_light.png',
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
            ),
          ),
          if (showObject)
            Positioned(
              bottom: 103,
              child: _ObjectDrag(data: object, size: 105),
            ),
          Positioned(
            bottom: 20,
            child: _Reading(
              label: 'Mass',
              value: showObject
                  ? '${object.massKg.toStringAsFixed(3)} kg'
                  : '0.000 kg',
            ),
          ),
        ],
      );
}

class _CylinderDisplay extends StatelessWidget {
  const _CylinderDisplay({
    required this.object,
    required this.dark,
    required this.tested,
    required this.animation,
  });
  final _ObjectData object;
  final bool dark;
  final bool tested;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    const before = .15;
    final after = before + object.volumeL;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final vesselHeight = math.min(constraints.maxHeight, 500.0);
              final vesselWidth = vesselHeight / 2;
              final level = ((tested ? after : before) / .35).clamp(0.0, 1.0);
              return Center(
                child: SizedBox(
                  width: vesselWidth,
                  height: vesselHeight,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: vesselWidth * .25,
                        right: vesselWidth * .29,
                        bottom: vesselHeight * .13,
                        height: vesselHeight * .72 * level,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color(0xAA159BFF),
                            borderRadius: BorderRadius.vertical(
                              top: Radius.elliptical(30, 6),
                              bottom: Radius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      if (tested)
                        AnimatedBuilder(
                          animation: animation,
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: _ObjectDrag(data: object, size: 90),
                          ),
                          builder: (_, child) {
                            final t = Curves.easeInOutCubic
                                .transform(animation.value);
                            return Positioned(
                              left: vesselWidth * .28,
                              right: vesselWidth * .25,
                              top: vesselHeight * (.02 + (.58 * t)),
                              height: vesselHeight * .24,
                              child: Opacity(
                                opacity: animation.value == 0 ? 0 : 1,
                                child: child,
                              ),
                            );
                          },
                        ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Image.asset(
                            _cylinderAsset,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        _Reading(
          label: tested ? 'Displaced volume' : 'Initial water',
          value: tested
              ? '${(after - before).toStringAsFixed(2)} L'
              : '${before.toStringAsFixed(2)} L',
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _TankScene extends StatelessWidget {
  const _TankScene({
    required this.dark,
    required this.object,
    required this.fluid,
    required this.litres,
    required this.outcome,
    required this.placed,
    required this.tested,
    required this.animation,
    required this.onScaleDrop,
    required this.onDrop,
  });
  final bool dark;
  final _ObjectData object;
  final _FluidData fluid;
  final double litres;
  final _Behavior outcome;
  final bool placed;
  final bool tested;
  final Animation<double> animation;
  final ValueChanged<_ObjectData> onScaleDrop;
  final ValueChanged<_ObjectData> onDrop;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 280,
        child: Row(
          children: [
            Expanded(
              child: DragTarget<_ObjectData>(
                onAcceptWithDetails: (details) => onScaleDrop(details.data),
                builder: (_, __, ___) => Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 8,
                      height: 145,
                      child: Image.asset(
                        dark
                            ? 'assets/images/simulation_scale_dark.png'
                            : 'assets/images/simulation_scale_light.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    if (!placed)
                      Positioned(
                        bottom: 93,
                        child: _ObjectDrag(data: object, size: 78),
                      ),
                    Positioned(
                      bottom: 28,
                      child: _Reading(
                        label: 'Mass',
                        value: placed
                            ? '0.000 kg'
                            : '${object.massKg.toStringAsFixed(3)} kg',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: DragTarget<_ObjectData>(
                onAcceptWithDetails: (details) => onDrop(details.data),
                builder: (_, __, ___) => Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 8,
                      height: 125,
                      child: Image.asset(
                        dark
                            ? 'assets/images/simulation_scale_dark.png'
                            : 'assets/images/simulation_scale_light.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                    Positioned(
                      left: 8,
                      right: 8,
                      top: 60,
                      child: AspectRatio(
                        aspectRatio: 2,
                        child: LayoutBuilder(
                          builder: (context, tank) => Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                left: tank.maxWidth * .22,
                                right: tank.maxWidth * .21,
                                bottom: tank.maxHeight * .15,
                                height: tank.maxHeight * (.18 + litres * .55),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: fluid.color.withValues(alpha: .68),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.elliptical(70, 8),
                                      bottom: Radius.circular(13),
                                    ),
                                  ),
                                ),
                              ),
                              if (placed)
                                AnimatedBuilder(
                                  animation: animation,
                                  builder: (_, child) {
                                    final t = Curves.easeInOut
                                        .transform(animation.value);
                                    final endY = switch (outcome) {
                                      _Behavior.float => -.25,
                                      _Behavior.suspend => .12,
                                      _Behavior.sink => .58,
                                    };
                                    return Align(
                                      alignment:
                                          Alignment(0, -1 + (endY + 1) * t),
                                      child: child,
                                    );
                                  },
                                  child: _ObjectDrag(data: object, size: 67),
                                ),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: Image.asset(
                                    _tankAsset,
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.high,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 4,
                      top: 5,
                      child: Text('${litres.toStringAsFixed(1)} L',
                          style: TextStyle(
                              color: dark ? Colors.white : _navy,
                              fontWeight: FontWeight.w900)),
                    ),
                    if (tested)
                      Positioned(
                        bottom: 27,
                        child: _Reading(
                            label: 'Result', value: _behaviorText(outcome)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard(
      {required this.label, required this.item, required this.dark});
  final String label;
  final _ObjectData item;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final result = _classifyStatic(item, _SimulationScreenState.fluids.first);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: _cyan),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text('$label · ${item.name}',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: dark ? Colors.white : _navy,
                  fontWeight: FontWeight.w900)),
          SizedBox(height: 165, child: _MiniTank(item: item, outcome: result)),
          _DataRow(
              label: 'Mass',
              value: '${item.massKg.toStringAsFixed(3)} kg',
              dark: dark),
          _DataRow(
              label: 'Volume',
              value: '${item.volumeL.toStringAsFixed(2)} L',
              dark: dark),
          _DataRow(label: 'Result', value: _behaviorText(result), dark: dark),
        ],
      ),
    );
  }
}

class _MiniTank extends StatelessWidget {
  const _MiniTank({required this.item, required this.outcome});
  final _ObjectData item;
  final _Behavior outcome;

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: 2,
            child: LayoutBuilder(
              builder: (context, tank) => Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: tank.maxWidth * .22,
                    right: tank.maxWidth * .21,
                    bottom: tank.maxHeight * .15,
                    height: tank.maxHeight * .55,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xAA159BFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment(
                        0,
                        switch (outcome) {
                          _Behavior.float => -.25,
                          _Behavior.suspend => .15,
                          _Behavior.sink => .55,
                        }),
                    child: Image.asset(item.asset, width: 50, height: 50),
                  ),
                  Positioned.fill(
                    child: Image.asset(_tankAsset, fit: BoxFit.contain),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

class _ObjectGrid extends StatelessWidget {
  const _ObjectGrid({
    required this.objects,
    required this.dark,
    required this.selected,
    required this.onTap,
  });
  final List<_ObjectData> objects;
  final bool dark;
  final Set<int> selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (var i = 0; i < objects.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: LongPressDraggable<_ObjectData>(
                data: objects[i],
                maxSimultaneousDrags: 1,
                rootOverlay: true,
                dragAnchorStrategy: childDragAnchorStrategy,
                delay: const Duration(milliseconds: 250),
                hitTestBehavior: HitTestBehavior.opaque,
                feedback: Material(
                  color: Colors.transparent,
                  child: Image.asset(objects[i].asset, width: 72, height: 72),
                ),
                childWhenDragging: Opacity(
                  opacity: 0,
                  child: _ChoiceCard(
                    label: objects[i].name,
                    asset: objects[i].asset,
                    selected: selected.contains(i),
                    dark: dark,
                    onTap: () => onTap(i),
                  ),
                ),
                child: _ChoiceCard(
                  label: objects[i].name,
                  asset: objects[i].asset,
                  selected: selected.contains(i),
                  dark: dark,
                  onTap: () => onTap(i),
                ),
              ),
            ),
          ],
        ],
      );
}

class _ObjectDrag extends StatefulWidget {
  const _ObjectDrag({required this.data, required this.size});
  final _ObjectData data;
  final double size;

  @override
  State<_ObjectDrag> createState() => _ObjectDragState();
}

class _ObjectDragState extends State<_ObjectDrag> {
  bool _dragging = false;

  void _setDragging(bool value) {
    if (mounted && _dragging != value) setState(() => _dragging = value);
  }

  @override
  Widget build(BuildContext context) => Draggable<_ObjectData>(
        data: widget.data,
        maxSimultaneousDrags: 1,
        rootOverlay: true,
        dragAnchorStrategy: childDragAnchorStrategy,
        hitTestBehavior: HitTestBehavior.opaque,
        onDragStarted: () => _setDragging(true),
        onDragEnd: (_) => _setDragging(false),
        onDragCompleted: () => _setDragging(false),
        onDraggableCanceled: (_, __) => _setDragging(false),
        feedback: Material(
          color: Colors.transparent,
          child: Image.asset(
            widget.data.asset,
            width: widget.size,
            height: widget.size,
          ),
        ),
        childWhenDragging: SizedBox(width: widget.size, height: widget.size),
        child: _dragging
            ? SizedBox(width: widget.size, height: widget.size)
            : Image.asset(
                widget.data.asset,
                width: widget.size,
                height: widget.size,
              ),
      );
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.label,
    required this.asset,
    required this.selected,
    required this.dark,
    required this.onTap,
  });
  final String label;
  final String asset;
  final bool selected;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 112),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xCC071C48)
                : Colors.white.withValues(alpha: .82),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
                color: selected ? _cyan : const Color(0xFF159BFF),
                width: selected ? 3 : 1.5),
            boxShadow: selected
                ? const [BoxShadow(color: Color(0x6618D9F2), blurRadius: 10)]
                : null,
          ),
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 78,
                    width: double.infinity,
                    child: Image.asset(asset, fit: BoxFit.contain),
                  ),
                  Text(label,
                      maxLines: 1,
                      style: TextStyle(
                          color: dark ? Colors.white : _navy,
                          fontWeight: FontWeight.w900)),
                ],
              ),
              if (selected)
                const Positioned(
                    right: 0,
                    top: 0,
                    child: Icon(Icons.check_circle, color: _blue, size: 21)),
            ],
          ),
        ),
      );
}

class _PredictionCard extends StatelessWidget {
  const _PredictionCard(
      {required this.behavior,
      required this.label,
      required this.selected,
      required this.dark,
      required this.onTap});
  final _Behavior behavior;
  final String label;
  final bool selected;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 100),
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xCC071C48)
                : Colors.white.withValues(alpha: .84),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: selected ? _cyan : const Color(0xFF159BFF),
                width: selected ? 3 : 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                  switch (behavior) {
                    _Behavior.float => Icons.arrow_upward_rounded,
                    _Behavior.sink => Icons.arrow_downward_rounded,
                    _Behavior.suspend => Icons.drag_handle_rounded,
                  },
                  color: _blue,
                  size: 38),
              Text(label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: dark ? Colors.white : _navy,
                      fontWeight: FontWeight.w900)),
              if (selected)
                const Icon(Icons.check_circle, color: _blue, size: 20),
            ],
          ),
        ),
      );
}

class _Reading extends StatelessWidget {
  const _Reading({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 120),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xEE04183D),
          border: Border.all(color: _cyan),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
            Text(value,
                style: const TextStyle(
                    color: Color(0xFF49F5FF),
                    fontSize: 17,
                    fontWeight: FontWeight.w900)),
          ],
        ),
      );
}

class _DataRow extends StatelessWidget {
  const _DataRow(
      {required this.label, required this.value, required this.dark});
  final String label;
  final String value;
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 5),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
        decoration: BoxDecoration(
          color: dark
              ? const Color(0xAA071C48)
              : Colors.white.withValues(alpha: .8),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            Expanded(
                child: Text(label,
                    style: TextStyle(
                        color: dark ? Colors.white70 : _navy,
                        fontWeight: FontWeight.w700))),
            Text(value,
                style: TextStyle(
                    color: dark ? Colors.white : _navy,
                    fontWeight: FontWeight.w900)),
          ],
        ),
      );
}

class _Guidance extends StatelessWidget {
  const _Guidance({required this.text, required this.dark});
  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: dark
              ? const Color(0xDD061B42)
              : Colors.white.withValues(alpha: .9),
          border: Border.all(color: _cyan),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.tips_and_updates_rounded, color: _blue),
            const SizedBox(width: 8),
            Expanded(
                child: Text(text,
                    style: TextStyle(
                        color: dark ? Colors.white : _navy,
                        fontWeight: FontWeight.w700))),
          ],
        ),
      );
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.label,
    required this.asset,
    required this.onPressed,
  });

  final String label;
  final String asset;
  final VoidCallback onPressed;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) => AnimatedScale(
        scale: pressed ? 1.06 : 1,
        duration: Duration(milliseconds: pressed ? 110 : 180),
        curve: pressed ? Curves.easeOutBack : Curves.easeOutCubic,
        child: Semantics(
          button: true,
          label: widget.label,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: (value) {
                if (pressed == value) return;
                setState(() => pressed = value);
              },
              borderRadius: BorderRadius.circular(48),
              child: SizedBox(
                height: 88,
                child: Image.asset(
                  widget.asset,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      );
}

class _Title extends StatelessWidget {
  const _Title(this.text, this.dark);
  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) => Text(text,
      style: TextStyle(
          color: dark ? Colors.white : const Color(0xFF0828D7),
          fontSize: 22,
          fontWeight: FontWeight.w900));
}

class _Panel extends StatelessWidget {
  const _Panel(
      {required this.dark,
      required this.child,
      this.padding = const EdgeInsets.all(15)});
  final bool dark;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: dark
                ? const [Color(0xEE061C42), Color(0xEB020D28)]
                : const [Color(0xF8FFFFFF), Color(0xEAF2FCFF)],
          ),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: _cyan, width: 1.4),
          boxShadow: const [
            BoxShadow(
                color: Color(0x3318D9F2), blurRadius: 12, offset: Offset(0, 4))
          ],
        ),
        child: child,
      );
}

class _ObjectData {
  const _ObjectData(this.name, this.asset, this.massKg, this.volumeL);
  final String name;
  final String asset;
  final double massKg;
  final double volumeL;
}

class _FluidData {
  const _FluidData(this.name, this.asset, this.densityKgPerL, this.color);
  final String name;
  final String asset;
  final double densityKgPerL;
  final Color color;
}

_Behavior _classifyStatic(_ObjectData object, _FluidData fluid) {
  final difference = object.massKg / object.volumeL - fluid.densityKgPerL;
  if (difference.abs() <= .02) return _Behavior.suspend;
  return difference < 0 ? _Behavior.float : _Behavior.sink;
}

String _behaviorText(_Behavior value) => switch (value) {
      _Behavior.float => 'Float',
      _Behavior.sink => 'Sink',
      _Behavior.suspend => 'Suspend',
    };
