import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';
import 'home_screen.dart';

const _navy = Color(0xFF071052),
    _cyan = Color(0xFF08D7E9),
    _blue = Color(0xFF075CFF);
const _masses = [25, 50, 100];
const _weightAssets = [
  'assets/images/Silver 25 g calibration weight-6.png',
  'assets/images/Silver 50 g calibration weight-7.png',
  'assets/images/Silver 100 g calibration weight-5.png',
];
const _cubeAsset = 'assets/images/Glossy white equal-volume cube-3.png';
const _scaleAsset = 'assets/images/Aqua Glossy Digital Scale-2.png';
const _tankAsset = 'assets/images/Empty transparent glass aquarium tank.png';
const _mascotAsset = 'assets/images/Goggled Water-Drop Mascot-4.png';

// A single translation table supplies every visible activity label and hint.
const _copy = <String, Map<String, String>>{
  'en': {
    'question': 'How does increasing mass affect floating?',
    'volume': 'Same volume: 50 cm³ each',
    'measure': 'Measurement: Digital Balance',
    'water': 'Water Test: Water Tank',
    'log': 'Observation Log',
    'block': 'Block',
    'mass': 'Mass',
    'outcome': 'Floats or sinks',
    'floats': 'Floats',
    'suspended': 'Suspended',
    'sinks': 'Sinks',
    'steps': 'Choose a block → Weigh → Place in water → Observe',
    'reset': 'Reset',
    'next': 'Next',
    'actualize': 'Next: ACTUALIZE',
    'record': 'Record mass',
    'onScale': 'Tap a block to weigh it',
    'moveBlock': 'Drag the block into the water tank',
    'inTank': 'Tap the tank to test in water',
    'guide0': 'Measure each block first, then test it in water.',
    'guide1': 'Record the mass, then place the block in water.',
    'guide2': 'The 25 g block floats. Try the 50 g block next.',
    'guide3': 'At 50 g, the block stays suspended. Test 100 g next.',
    'guide4': 'Same volume, more mass: floating → suspended → sinking.',
    'compare': 'Compare the results',
    'choose': 'Choose the highlighted block first.',
    'weighFirst': 'Place the selected block on the balance first.',
    'recordFirst': 'Record its mass before testing it in water.',
    'testFirst': 'Test the block in water before continuing.',
    'chooseFirst': 'Select a block and weigh it to begin.',
    'back': 'Back',
    'language': 'Language',
    'waterDensity': 'Pure water · 1.00 g/cm³',
    'great': 'Great work!',
    'completed': 'You completed EVOKE',
    'lesson': 'Increasing mass at constant volume increases density.',
    'completeBadge': 'EVOKE ✓ COMPLETE',
    'done': 'Done',
    'replay': 'Replay EVOKE',
  },
  'tl': {
    'question': 'Paano naaapektuhan ng pagtaas ng mass ang paglutang?',
    'volume': 'Pare-parehong volume: 50 cm³ bawat isa',
    'measure': 'Pagsukat: Digital na Timbangan',
    'water': 'Pagsubok sa Tubig: Tangke ng Tubig',
    'log': 'Talaan ng Obserbasyon',
    'block': 'Bloke',
    'mass': 'Mass',
    'outcome': 'Lumulutang o lumulubog',
    'floats': 'Lumulutang',
    'suspended': 'Nananatiling nakalubog',
    'sinks': 'Lumulubog',
    'steps': 'Pumili ng bloke → Timbangin → Ilagay sa tubig → Obserbahan',
    'reset': 'I-reset',
    'next': 'Susunod',
    'actualize': 'Susunod: ACTUALIZE',
    'record': 'Itala ang mass',
    'onScale': 'Pindutin ang bloke upang timbangin',
    'moveBlock': 'Hilahin ang bloke papunta sa tangke ng tubig',
    'inTank': 'Pindutin ang tangke upang subukan sa tubig',
    'guide0': 'Timbangin muna ang bawat bloke, saka subukan ito sa tubig.',
    'guide1': 'Itala ang mass, saka ilagay ang bloke sa tubig.',
    'guide2': 'Lumulutang ang blokeng 25 g. Subukan naman ang blokeng 50 g.',
    'guide3':
        'Nananatiling nakalubog sa gitna ang blokeng 50 g. Subukan ang 100 g.',
    'guide4':
        'Pareho ang volume; habang tumataas ang mass: lumulutang → nananatiling nakalubog → lumulubog.',
    'compare': 'Ihambing ang mga resulta',
    'choose': 'Piliin muna ang nakamarkang bloke.',
    'weighFirst': 'Ilagay muna sa timbangan ang napiling bloke.',
    'recordFirst': 'Itala ang mass bago subukan sa tubig.',
    'testFirst': 'Subukan ang bloke sa tubig bago magpatuloy.',
    'chooseFirst': 'Pumili ng bloke at timbangin ito upang magsimula.',
    'back': 'Bumalik',
    'language': 'Wika',
    'waterDensity': 'Purong tubig · 1.00 g/cm³',
    'great': 'Magaling!',
    'completed': 'Natapos mo ang EVOKE',
    'lesson':
        'Ang pagtaas ng mass sa parehong volume ay nagpapataas ng density.',
    'completeBadge': 'EVOKE ✓ TAPOS NA',
    'done': 'Tapos na',
    'replay': 'Ulitin ang EVOKE',
  },
  'ceb': {
    'question': 'Giunsa pag-apekto sa pagdaghan sa mass ang paglutaw?',
    'volume': 'Parehas og volume: 50 cm³ ang matag usa',
    'measure': 'Pagsukod: Digital nga Timbangan',
    'water': 'Pagsulay sa Tubig: Tangke sa Tubig',
    'log': 'Talaan sa Obserbasyon',
    'block': 'Bloke',
    'mass': 'Mass',
    'outcome': 'Molutaw o molubog',
    'floats': 'Molutaw',
    'suspended': 'Magpabiling nalubog sa tunga',
    'sinks': 'Molubog',
    'steps': 'Pagpili og bloke → Timbanga → Ibutang sa tubig → Obserbahi',
    'reset': 'I-reset',
    'next': 'Sunod',
    'actualize': 'Sunod: ACTUALIZE',
    'record': 'Irekord ang mass',
    'onScale': 'Pindota ang bloke aron timbangon',
    'moveBlock': 'I-drag ang bloke ngadto sa tangke sa tubig',
    'inTank': 'Pindota ang tangke aron sulayan sa tubig',
    'guide0': 'Timbanga una ang matag bloke, dayon sulayi kini sa tubig.',
    'guide1': 'Irekord ang mass, dayon ibutang ang bloke sa tubig.',
    'guide2': 'Molutaw ang 25 g nga bloke. Sulayi sunod ang 50 g nga bloke.',
    'guide3':
        'Magpabiling nalubog sa tunga ang 50 g nga bloke. Sulayi ang 100 g.',
    'guide4':
        'Pareho ang volume; samtang modaghan ang mass: molutaw → magpabiling nalubog sa tunga → molubog.',
    'compare': 'Itandi ang mga resulta',
    'choose': 'Pilia una ang gimarkahang bloke.',
    'weighFirst': 'Ibutang una sa timbangan ang napiling bloke.',
    'recordFirst': 'Irekord ang mass sa dili pa sulayan sa tubig.',
    'testFirst': 'Sulayi ang bloke sa tubig sa dili pa mopadayon.',
    'chooseFirst': 'Pagpili og bloke ug timbangon kini aron magsugod.',
    'back': 'Balik',
    'language': 'Pinulongan',
    'waterDensity': 'Putli nga tubig · 1.00 g/cm³',
    'great': 'Maayong trabaho!',
    'completed': 'Nahuman nimo ang EVOKE',
    'lesson':
        'Ang pagdugang sa mass sa parehas nga volume mopataas sa density.',
    'completeBadge': 'EVOKE ✓ NAHUMAN',
    'done': 'Human na',
    'replay': 'Usba ang EVOKE',
  },
};

class SimulationScreen extends StatefulWidget {
  const SimulationScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen>
    with SingleTickerProviderStateMixin {
  final _prefs = SharedPreferencesAsync();
  late final AnimationController _waterRipple;
  int step = 0, recordedMask = 0, observedMask = 0;
  int? selected, weighed;
  bool _powerPressed = false;
  int _powerPressToken = 0;
  String language = 'en';
  String? hintKey;
  String t(String key) => _copy[language]![key]!;
  int get requiredBlock => step <= 1
      ? 0
      : step == 2
          ? 1
          : 2;
  bool recorded(int i) => recordedMask & (1 << i) != 0;
  bool observed(int i) => observedMask & (1 << i) != 0;
  bool get blockOnScale =>
      weighed != null && !(weighed == requiredBlock && observed(requiredBlock));
  bool get canPlaceBlock =>
      blockOnScale &&
      weighed == requiredBlock &&
      selected == requiredBlock &&
      recorded(requiredBlock);

  void _pressPower() {
    _powerPressToken++;
    setState(() => _powerPressed = true);
  }

  Future<void> _releasePower() async {
    final token = _powerPressToken;
    await Future<void>.delayed(const Duration(milliseconds: 160));
    if (mounted && token == _powerPressToken) {
      setState(() => _powerPressed = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _waterRipple = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900), value: 1);
    language = widget.state.languageCode;
    if (!_copy.containsKey(language)) language = 'en';
    _restore();
  }

  @override
  void dispose() {
    _waterRipple.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final values = await Future.wait<int?>([
      _prefs.getInt('session3_evoke_step'),
      _prefs.getInt('session3_evoke_selected'),
      _prefs.getInt('session3_evoke_weighed'),
      _prefs.getInt('session3_evoke_recorded'),
      _prefs.getInt('session3_evoke_observed'),
    ]);
    final savedLanguage = await _prefs.getString('session3_evoke_language');
    if (!mounted) return;
    setState(() {
      step = (values[0] ?? 0).clamp(0, 4);
      selected = values[1] == null || values[1]! < 0 || values[1]! > 2
          ? null
          : values[1];
      weighed = values[2] == null || values[2]! < 0 || values[2]! > 2
          ? null
          : values[2];
      recordedMask = (values[3] ?? 0) & 7;
      observedMask = (values[4] ?? 0) & 7;
      if (_copy.containsKey(savedLanguage)) language = savedLanguage!;
    });
  }

  Future<void> _save() => Future.wait([
        _prefs.setInt('session3_evoke_step', step),
        _prefs.setInt('session3_evoke_selected', selected ?? -1),
        _prefs.setInt('session3_evoke_weighed', weighed ?? -1),
        _prefs.setInt('session3_evoke_recorded', recordedMask),
        _prefs.setInt('session3_evoke_observed', observedMask),
      ]);

  void _hint(String key) => setState(() => hintKey = key);
  void _select(int index) {
    if (step == 4) return;
    setState(() {
      selected = index;
      weighed = index;
      if (step == 0 && index == requiredBlock) step = 1;
      hintKey = index == requiredBlock ? null : 'choose';
    });
    _save();
  }

  void _weigh() {
    if (step == 4) return;
    if (selected == null) return _hint('chooseFirst');
    if (selected != requiredBlock) return _hint('choose');
    setState(() {
      weighed = selected;
      if (step == 0) step = 1;
      hintKey = null;
    });
    _save();
  }

  void _record() {
    if (weighed != requiredBlock) return _hint('weighFirst');
    setState(() {
      recordedMask |= 1 << requiredBlock;
      hintKey = null;
    });
    _save();
  }

  void _test() {
    if (step == 0 || selected != requiredBlock || weighed != requiredBlock) {
      return _hint('weighFirst');
    }
    if (!recorded(requiredBlock)) return _hint('recordFirst');
    if (observed(requiredBlock)) return;
    setState(() {
      observedMask |= 1 << requiredBlock;
      hintKey = null;
    });
    _waterRipple.forward(from: 0);
    _save();
  }

  void _dropBlock(int index) {
    if (step == 0 || index != requiredBlock || selected != index) {
      return _hint('choose');
    }
    if (observed(index)) return;
    setState(() {
      recordedMask |= 1 << index;
      observedMask |= 1 << index;
      hintKey = null;
    });
    _waterRipple.forward(from: 0);
    _save();
  }

  Future<void> _next() async {
    if (step == 4) {
      await SessionStageProgress.complete(3, 'evoke', state: widget.state);
      if (!mounted) return;
      widget.audio.effect('tap');
      Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => _EvokeCompleteScreen(
                  state: widget.state,
                  audio: widget.audio,
                  initialLanguage: language,
                  onReplay: _reset)));
      return;
    }
    if (step == 0) {
      return _hint(selected == null ? 'chooseFirst' : 'weighFirst');
    }
    if (weighed != requiredBlock) return _hint('weighFirst');
    if (!recorded(requiredBlock)) return _hint('recordFirst');
    if (!observed(requiredBlock)) return _hint('testFirst');
    setState(() {
      step++;
      selected = null;
      weighed = null;
      hintKey = null;
    });
    widget.audio.effect('tap');
    _save();
  }

  void _reset() {
    _waterRipple.value = 1;
    setState(() {
      step = 0;
      selected = null;
      weighed = null;
      recordedMask = 0;
      observedMask = 0;
      hintKey = null;
    });
    widget.audio.effect('tap');
    _save();
  }

  void _setLanguage(String value) {
    setState(() => language = value);
    _prefs.setString('session3_evoke_language', value);
    if (value != 'ceb') widget.state.setLanguage(value);
  }

  @override
  Widget build(BuildContext context) {
    final dark = !widget.state.lightMode;
    final foreground = dark ? Colors.white : _navy;
    final panel = dark ? const Color(0xE0092B59) : const Color(0xEFFFFFFF);
    final waterBlock = step == 4
        ? 2
        : step == 3
            ? 1
            : 0;
    return Scaffold(
        body: Stack(children: [
      Positioned.fill(
          child: Image.asset(
              dark
                  ? 'assets/images/concept/Electric blue aquatic study backdrop-2.png'
                  : 'assets/images/concept/Luminous aquatic learning background-1.png',
              fit: BoxFit.cover)),
      SafeArea(
          child: Column(children: [
        _header(foreground, panel),
        Expanded(
            child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 28),
          child: Center(
              child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(children: [
              if (step == 4)
                Text(t('compare'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: foreground,
                        fontSize: 20,
                        fontWeight: FontWeight.w800)),
              Text(t('question'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: foreground,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      height: 1.12)),
              const SizedBox(height: 8),
              Row(children: [
                const _GuideIcon(),
                const SizedBox(width: 6),
                Expanded(
                    child: _Pill(
                        text: hintKey == null ? t('guide$step') : t(hintKey!),
                        color: foreground,
                        fill: panel,
                        italic: true)),
              ]),
              const SizedBox(height: 10),
              _Panel(
                  fill: panel,
                  child: Column(children: [
                    Row(children: [
                      Expanded(
                          child: _Pill(
                              text: t('measure'),
                              color: foreground,
                              fill: panel,
                              small: true)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _Pill(
                              text: t('water'),
                              color: foreground,
                              fill: panel,
                              small: true)),
                    ]),
                    const SizedBox(height: 8),
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _scale()),
                          const SizedBox(width: 8),
                          Expanded(
                              child: _tank(waterBlock, observed(waterBlock))),
                        ]),
                    Row(children: [
                      Expanded(
                          child: Text(
                              blockOnScale && weighed == requiredBlock
                                  ? t('moveBlock')
                                  : t('onScale'),
                              textAlign: TextAlign.center,
                              style:
                                  TextStyle(color: foreground, fontSize: 10))),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(t('inTank'),
                              textAlign: TextAlign.center,
                              style:
                                  TextStyle(color: foreground, fontSize: 10))),
                    ]),
                    if (weighed == requiredBlock &&
                        !recorded(requiredBlock)) ...[
                      const SizedBox(height: 6),
                      OutlinedButton.icon(
                          key: const ValueKey('evoke_record'),
                          onPressed: _record,
                          icon: const Icon(Icons.edit_note_rounded),
                          label: Text(t('record'))),
                    ],
                    Text(t('waterDensity'),
                        style: TextStyle(color: foreground, fontSize: 12)),
                  ])),
              const SizedBox(height: 10),
              _Panel(
                  fill: panel,
                  child: Column(children: [
                    _Pill(text: t('volume'), color: foreground, fill: panel),
                    const SizedBox(height: 8),
                    Row(children: [
                      for (var i = 0; i < 3; i++)
                        Expanded(
                            child: Padding(
                                padding: EdgeInsets.only(left: i == 0 ? 0 : 5),
                                child: _blockCard(i, foreground, panel))),
                    ]),
                  ])),
              const SizedBox(height: 10),
              _log(foreground, panel),
              const SizedBox(height: 10),
              _Pill(
                  text: t('steps'),
                  color: foreground,
                  fill: panel,
                  small: true),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    flex: 2,
                    child: _action(
                        t('reset'),
                        dark
                            ? 'assets/images/simulation_reset_dark.png'
                            : 'assets/images/simulation_reset_light.png',
                        _reset,
                        primary: false)),
                const SizedBox(width: 8),
                Expanded(
                    flex: 3,
                    child: _action(
                        t('next'), 'assets/images/Next_button.png', _next,
                        primary: true)),
              ]),
            ]),
          )),
        )),
      ])),
    ]));
  }

  Widget _header(Color foreground, Color fill) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
        child: Column(children: [
          SizedBox(
              height: 54,
              child: Stack(alignment: Alignment.center, children: [
                Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                        tooltip: t('back'),
                        onPressed: () => Navigator.maybePop(context),
                        icon: Icon(Icons.arrow_back_rounded,
                            color: foreground, size: 32))),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.water_drop_outlined, color: _blue, size: 29),
                  Text('EVOKE',
                      style: TextStyle(
                          color: foreground,
                          fontSize: 27,
                          fontWeight: FontWeight.w900)),
                ]),
                Align(
                    alignment: Alignment.centerRight,
                    child: PopupMenuButton<String>(
                      key: const ValueKey('evoke_language'),
                      tooltip: t('language'),
                      initialValue: language,
                      onSelected: _setLanguage,
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'en', child: Text('English')),
                        PopupMenuItem(value: 'tl', child: Text('Tagalog')),
                        PopupMenuItem(value: 'ceb', child: Text('Bisaya')),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 6),
                        decoration: BoxDecoration(
                            color: fill,
                            border: Border.all(color: _cyan, width: 2),
                            borderRadius: BorderRadius.circular(28)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Image.asset(
                              'assets/images/Glossy globe with E, T, and B.png',
                              width: 23,
                              height: 23),
                          const SizedBox(width: 3),
                          Text(
                              language == 'tl'
                                  ? 'Tagalog'
                                  : language == 'ceb'
                                      ? 'Bisaya'
                                      : 'English',
                              style: TextStyle(
                                  color: foreground,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700)),
                          const Icon(Icons.keyboard_arrow_down_rounded,
                              color: _blue, size: 17),
                        ]),
                      ),
                    )),
              ])),
          ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 172),
              child: _Pill(text: 'SESSION 3', color: foreground, fill: fill)),
          Text('${step + 1} / 5',
              style: TextStyle(
                  color: foreground,
                  fontSize: 22,
                  fontWeight: FontWeight.w900)),
        ]),
      );

  Widget _scale() => Semantics(
        button: true,
        label: blockOnScale && weighed == requiredBlock
            ? t('moveBlock')
            : t('onScale'),
        child: InkWell(
          key: const ValueKey('evoke_scale'),
          onTap: canPlaceBlock ? _test : _weigh,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
              height: 160,
              child: LayoutBuilder(builder: (context, constraints) {
                const scaleRatio = 1774 / 887;
                final imageWidth =
                    math.min(constraints.maxWidth, 160 * scaleRatio);
                final imageHeight = imageWidth / scaleRatio;
                final imageLeft = (constraints.maxWidth - imageWidth) / 2;
                final imageTop = (160 - imageHeight) / 2;
                final powerSize = imageWidth * .095;
                return Stack(alignment: Alignment.center, children: [
                  Positioned.fill(
                      child: Image.asset(_scaleAsset, fit: BoxFit.contain)),
                  if (blockOnScale)
                    Positioned(
                        top: imageTop + imageHeight * .36 - 76 * .805,
                        child: Draggable<int>(
                            key: const ValueKey('evoke_scale_block'),
                            data: weighed!,
                            feedback: const Material(
                                type: MaterialType.transparency,
                                child: _Cube(size: 76)),
                            childWhenDragging:
                                const SizedBox(width: 76, height: 76),
                            child: const _Cube(size: 76))),
                  Positioned(
                      left: imageLeft + imageWidth * .25,
                      top: imageTop + imageHeight * .52,
                      width: imageWidth * .43,
                      height: imageHeight * .21,
                      child: Center(
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                  '${blockOnScale ? _masses[weighed!] : 0} g',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900))))),
                  Positioned(
                      left: imageLeft + imageWidth * .758 - 22,
                      top: imageTop + imageHeight * .628 - 22,
                      width: 44,
                      height: 44,
                      child: Semantics(
                          button: true,
                          label: t('onScale'),
                          child: GestureDetector(
                              key: const ValueKey('evoke_scale_power'),
                              behavior: HitTestBehavior.opaque,
                              onTapDown: (_) => _pressPower(),
                              onTapUp: (_) => _releasePower(),
                              onTapCancel: _releasePower,
                              onTap: _weigh,
                              child: Center(
                                  child: AnimatedScale(
                                      scale: _powerPressed ? 1.2 : 1,
                                      duration:
                                          const Duration(milliseconds: 140),
                                      curve: Curves.easeOutBack,
                                      child: _ScalePowerImage(
                                          imageWidth: imageWidth,
                                          imageHeight: imageHeight,
                                          size: powerSize)))))),
                ]);
              })),
        ),
      );

  Widget _tank(int index, bool showBlock) => DragTarget<int>(
        onWillAcceptWithDetails: (details) =>
            blockOnScale && details.data == weighed,
        onAcceptWithDetails: (details) => _dropBlock(details.data),
        builder: (context, candidateData, rejectedData) => Semantics(
            button: true,
            label: t('inTank'),
            child: InkWell(
              key: const ValueKey('evoke_tank'),
              onTap: _test,
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                  height: 160,
                  child: Stack(alignment: Alignment.center, children: [
                    Positioned.fill(
                        child: AnimatedBuilder(
                            animation: _waterRipple,
                            builder: (context, _) => CustomPaint(
                                painter: _TankWaterPainter(
                                    rippleProgress: _waterRipple.value)))),
                    if (showBlock)
                      AnimatedBuilder(
                          animation: _waterRipple,
                          builder: (context, _) {
                            final progress = _waterRipple.value;
                            final targetTop = index == 0
                                ? 49.0
                                : index == 1
                                    ? 62.0
                                    : 75.0;
                            final double top;
                            if (index == 0 && progress > .68) {
                              // The lighter block briefly dips, then floats up.
                              final rise = Curves.easeOut.transform(
                                  ((progress - .68) / .32).clamp(0.0, 1.0));
                              top = 75 - (75 - targetTop) * rise;
                            } else {
                              final fall = Curves.easeInCubic.transform(
                                  (progress / (index == 0 ? .68 : 1.0))
                                      .clamp(0.0, 1.0));
                              top = -60 +
                                  ((index == 0 ? 75.0 : targetTop) + 60) * fall;
                            }
                            return Positioned(
                                top: top, child: const _Cube(size: 60));
                          }),
                    Positioned.fill(
                        child: Image.asset(_tankAsset, fit: BoxFit.contain)),
                    if (showBlock)
                      Positioned(
                          right: 4,
                          bottom: 31,
                          child: Icon(
                              index == 2
                                  ? Icons.arrow_downward_rounded
                                  : index == 0
                                      ? Icons.arrow_upward_rounded
                                      : Icons.drag_handle_rounded,
                              size: 23,
                              color: _blue)),
                  ])),
            )),
      );

  Widget _blockCard(int index, Color foreground, Color fill) {
    final active = selected == index, done = observed(index);
    return Semantics(
      button: true,
      selected: active,
      label: '${t('block')} ${index + 1}, ${_masses[index]} g, 50 cm³',
      child: InkWell(
        key: ValueKey('evoke_block_$index'),
        onTap: () => _select(index),
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          decoration: BoxDecoration(
              color: done ? const Color(0xB7B7FFE8) : fill,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: active
                      ? _blue
                      : done
                          ? const Color(0xFF16C976)
                          : _cyan,
                  width: active ? 3 : 2),
              boxShadow: active
                  ? const [BoxShadow(color: Color(0x7700D6F6), blurRadius: 10)]
                  : null),
          child: Column(children: [
            SizedBox(
                height: 72,
                child: Stack(alignment: Alignment.center, children: [
                  const _Cube(size: 70),
                  if (done)
                    const Positioned(
                        right: 3,
                        top: 0,
                        child: Icon(Icons.check_circle_rounded,
                            color: Color(0xFF12BD64), size: 19)),
                ])),
            SizedBox(
                width: double.infinity,
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(_weightAssets[index],
                              width: 28, height: 30, fit: BoxFit.contain),
                          const SizedBox(width: 2),
                          Text('${_masses[index]} g',
                              style: TextStyle(
                                  color: foreground,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900)),
                        ]))),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                    'ρ = ${(_masses[index] / 50).toStringAsFixed(2)} g/cm³',
                    style: TextStyle(color: foreground, fontSize: 10))),
            if (done)
              FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(t(['floats', 'suspended', 'sinks'][index]),
                      style: TextStyle(
                          color: foreground,
                          fontSize: 12,
                          fontWeight: FontWeight.w800))),
          ]),
        ),
      ),
    );
  }

  Widget _log(Color foreground, Color fill) => _Panel(
      fill: fill,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Pill(text: t('log'), color: foreground, fill: fill),
        const SizedBox(height: 6),
        Table(
          border: TableBorder.all(
              color: _cyan,
              width: 1.4,
              borderRadius: BorderRadius.circular(10)),
          columnWidths: const {
            0: FlexColumnWidth(1),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(1.4)
          },
          children: [
            TableRow(
                decoration: const BoxDecoration(color: Color(0x9954E9F2)),
                children: [t('block'), t('mass'), t('outcome')]
                    .map((x) => _cell(x, foreground, header: true))
                    .toList()),
            for (var i = 0; i < 3; i++)
              TableRow(children: [
                _cell('${t('block')} ${i + 1}', foreground),
                _cell(recorded(i) ? '${_masses[i]} g' : '—', foreground),
                _cell(
                    observed(i) ? t(['floats', 'suspended', 'sinks'][i]) : '—',
                    foreground),
              ]),
          ],
        ),
      ]));

  Widget _cell(String value, Color color, {bool header = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      child: Text(value,
          textAlign: TextAlign.center,
          style: TextStyle(
              color: color,
              fontSize: header ? 11 : 12,
              fontWeight: header ? FontWeight.w900 : FontWeight.w700)));

  Widget _action(String label, String imagePath, VoidCallback onTap,
          {required bool primary}) =>
      Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: ValueKey(primary ? 'evoke_next' : 'evoke_reset'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(40),
            child: SizedBox(
              height: 58,
              width: double.infinity,
              child: Image.asset(imagePath,
                  fit: primary ? BoxFit.contain : BoxFit.fill,
                  excludeFromSemantics: true),
            ),
          ),
        ),
      );
}

class _EvokeCompleteScreen extends StatefulWidget {
  const _EvokeCompleteScreen({
    required this.state,
    required this.audio,
    required this.initialLanguage,
    required this.onReplay,
  });

  final AppState state;
  final AudioService audio;
  final String initialLanguage;
  final VoidCallback onReplay;

  @override
  State<_EvokeCompleteScreen> createState() => _EvokeCompleteScreenState();
}

class _EvokeCompleteScreenState extends State<_EvokeCompleteScreen> {
  late String language = widget.initialLanguage;
  String t(String key) => _copy[language]![key]!;

  void _done() {
    widget.audio.effect('tap');
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) =>
            Session3HomeScreen(state: widget.state, audio: widget.audio),
      ),
      (_) => false,
    );
  }

  void _replay() {
    widget.audio.effect('tap');
    widget.onReplay();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dark = !widget.state.lightMode;
    final foreground = dark ? Colors.white : _navy;
    final panel = dark ? const Color(0xEA101E49) : const Color(0xF2FFFFFF);
    final background = dark
        ? 'assets/images/simulation_background_dark.png'
        : 'assets/images/simulation_background_light.png';
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Image.asset(background, fit: BoxFit.cover),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(children: [
                  SizedBox(
                    height: 56,
                    child: Stack(alignment: Alignment.center, children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          tooltip: t('back'),
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back_rounded,
                              color: foreground, size: 32),
                        ),
                      ),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.water_drop_outlined,
                            color: _blue, size: 30),
                        Text('EVOKE',
                            style: TextStyle(
                                color: foreground,
                                fontSize: 28,
                                fontWeight: FontWeight.w900)),
                      ]),
                      Align(
                        alignment: Alignment.centerRight,
                        child: PopupMenuButton<String>(
                          tooltip: t('language'),
                          initialValue: language,
                          onSelected: (value) {
                            setState(() => language = value);
                            SharedPreferencesAsync()
                                .setString('session3_evoke_language', value);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'en', child: Text('English')),
                            PopupMenuItem(value: 'tl', child: Text('Tagalog')),
                            PopupMenuItem(value: 'ceb', child: Text('Bisaya')),
                          ],
                          child: _Pill(
                            text: language == 'tl'
                                ? 'Tagalog'
                                : language == 'ceb'
                                    ? 'Bisaya'
                                    : 'English',
                            color: foreground,
                            fill: panel,
                            small: true,
                          ),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  _Pill(text: 'SESSION 3', color: foreground, fill: panel),
                  const SizedBox(height: 28),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(t('great'),
                        style: const TextStyle(
                            color: _blue,
                            fontSize: 52,
                            fontWeight: FontWeight.w900)),
                  ),
                  Text(t('completed'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: foreground,
                          fontSize: 26,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(10, 18, 10, 18),
                    decoration: BoxDecoration(
                      color: panel,
                      border: Border.all(color: _cyan, width: 2.5),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(children: [
                      for (var i = 0; i < 3; i++)
                        Expanded(
                          child: _CompleteResult(
                            index: i,
                            label: '${_masses[i]} g · '
                                '${t(['floats', 'suspended', 'sinks'][i])}',
                            foreground: foreground,
                            fill: panel,
                          ),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 18),
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xE928665F)
                          : const Color(0xCCDCFFF6),
                      border:
                          Border.all(color: const Color(0xFF00DDAE), width: 2),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(children: [
                      const Icon(Icons.water_drop_rounded,
                          color: _blue, size: 38),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(t('lesson'),
                            style: TextStyle(
                                color: foreground,
                                fontSize: 20,
                                fontWeight: FontWeight.w800)),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 25, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xAA74EDF7),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(t('completeBadge'),
                        style: TextStyle(
                            color: foreground,
                            fontSize: 19,
                            fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 470),
                    child: SizedBox(
                      width: double.infinity,
                      height: 67,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF00E6F4), Color(0xFF0645F2)],
                          ),
                          border: Border.all(color: _cyan, width: 3),
                          borderRadius: BorderRadius.circular(40),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x66006EFF),
                                blurRadius: 15,
                                offset: Offset(0, 6)),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: const ValueKey('evoke_done'),
                            onTap: _done,
                            borderRadius: BorderRadius.circular(40),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(t('done'),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 31,
                                        fontWeight: FontWeight.w900)),
                                const SizedBox(width: 12),
                                const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 36),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    key: const ValueKey('evoke_replay'),
                    onPressed: _replay,
                    icon: const Icon(Icons.refresh_rounded, color: _blue),
                    label: Text(t('replay'),
                        style: const TextStyle(
                            color: _blue,
                            fontSize: 18,
                            decoration: TextDecoration.underline)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _CompleteResult extends StatelessWidget {
  const _CompleteResult({
    required this.index,
    required this.label,
    required this.foreground,
    required this.fill,
  });

  final int index;
  final String label;
  final Color foreground;
  final Color fill;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: LayoutBuilder(builder: (context, constraints) {
          final tankHeight = math.min(128.0, constraints.maxWidth * .63);
          final cubeSize = math.min(48.0, constraints.maxWidth * .37);
          return Column(children: [
            _Cube(size: cubeSize),
            const Icon(Icons.arrow_downward_rounded, color: _blue, size: 27),
            SizedBox(
              height: tankHeight,
              child: Stack(alignment: Alignment.center, children: [
                const Positioned.fill(
                  child: CustomPaint(
                      painter: _TankWaterPainter(rippleProgress: 1)),
                ),
                Positioned(
                  top: tankHeight *
                      (index == 0
                          ? .29
                          : index == 1
                              ? .43
                              : .58),
                  child: _Cube(size: cubeSize * .75),
                ),
                Positioned.fill(
                    child: Image.asset(_tankAsset, fit: BoxFit.contain)),
              ]),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: _Pill(
                  text: label, color: foreground, fill: fill, small: true),
            ),
          ]);
        }),
      );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.fill, required this.child});
  final Color fill;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: Colors.white, width: 2),
          borderRadius: BorderRadius.circular(25),
          boxShadow: const [
            BoxShadow(color: Color(0x330087B9), blurRadius: 12)
          ]),
      child: child);
}

class _Pill extends StatelessWidget {
  const _Pill(
      {required this.text,
      required this.color,
      required this.fill,
      this.small = false,
      this.italic = false});
  final String text;
  final Color color, fill;
  final bool small, italic;
  @override
  Widget build(BuildContext context) => Container(
      padding: EdgeInsets.symmetric(
          horizontal: small ? 7 : 14, vertical: small ? 5 : 6),
      decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: _cyan, width: 2),
          borderRadius: BorderRadius.circular(30)),
      child: Text(text,
          textAlign: TextAlign.center,
          style: TextStyle(
              color: color,
              fontSize: small ? 12 : 17,
              fontStyle: italic ? FontStyle.italic : null,
              fontWeight: FontWeight.w800)));
}

class _GuideIcon extends StatelessWidget {
  const _GuideIcon();
  @override
  Widget build(BuildContext context) => SizedBox(
      width: 58,
      height: 62,
      child: Image.asset(_mascotAsset, fit: BoxFit.contain));
}

class _Cube extends StatelessWidget {
  const _Cube({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
      dimension: size, child: Image.asset(_cubeAsset, fit: BoxFit.contain));
}

class _ScalePowerImage extends StatelessWidget {
  const _ScalePowerImage(
      {required this.imageWidth,
      required this.imageHeight,
      required this.size});

  final double imageWidth;
  final double imageHeight;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
      dimension: size,
      child: ClipOval(
          child: OverflowBox(
              alignment: Alignment.center,
              minWidth: imageWidth,
              maxWidth: imageWidth,
              minHeight: imageHeight,
              maxHeight: imageHeight,
              child: Transform.translate(
                  offset: Offset(-.258 * imageWidth, -.128 * imageHeight),
                  child: Image.asset(_scaleAsset,
                      width: imageWidth,
                      height: imageHeight,
                      fit: BoxFit.fill,
                      excludeFromSemantics: true)))));
}

class _TankWaterPainter extends CustomPainter {
  const _TankWaterPainter({required this.rippleProgress});

  final double rippleProgress;

  @override
  void paint(Canvas canvas, Size size) {
    const imageRatio = 1653 / 952;
    final imageWidth = math.min(size.width, size.height * imageRatio);
    final imageHeight = imageWidth / imageRatio;
    final imageLeft = (size.width - imageWidth) / 2;
    final imageTop = (size.height - imageHeight) / 2;
    final left = imageLeft + imageWidth * .16;
    final right = imageLeft + imageWidth * .84;
    final surface = imageTop + imageHeight * .43;
    final bottom = imageTop + imageHeight * .85;
    final ripple = 1 - rippleProgress;

    double waveAt(double x) {
      final distance = (x - left) / (right - left);
      return 1.2 * math.sin(distance * math.pi * 4) +
          4.5 *
              ripple *
              math.sin(distance * math.pi * 5 - rippleProgress * math.pi * 4);
    }

    final water = Path()..moveTo(left, surface + waveAt(left));
    for (var x = left + 3.0; x < right; x += 3) {
      water.lineTo(x, surface + waveAt(x));
    }
    water
      ..lineTo(right, surface + waveAt(right))
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..close();
    canvas.drawPath(
        water,
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xBB70F5FF), Color(0xBB16BDEB)])
              .createShader(Rect.fromLTRB(left, surface, right, bottom)));

    final waterline = Path()..moveTo(left, surface + waveAt(left));
    for (var x = left + 3.0; x < right; x += 3) {
      waterline.lineTo(x, surface + waveAt(x));
    }
    waterline.lineTo(right, surface + waveAt(right));
    canvas.drawPath(
        waterline,
        Paint()
          ..color = const Color(0xFFDCFFFF)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke);

    if (ripple > 0) {
      final center = Offset((left + right) / 2, surface);
      for (var i = 0; i < 2; i++) {
        final spread = (rippleProgress + i * .28).clamp(0.0, 1.0);
        canvas.drawOval(
            Rect.fromCenter(
                center: center,
                width: imageWidth * (.13 + spread * .37),
                height: imageHeight * (.025 + spread * .085)),
            Paint()
              ..color = Color.fromRGBO(255, 255, 255, ripple * .7)
              ..strokeWidth = 1.6
              ..style = PaintingStyle.stroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TankWaterPainter oldDelegate) =>
      oldDelegate.rippleProgress != rippleProgress;
}
