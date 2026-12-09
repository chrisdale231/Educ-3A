import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';
import 'actualize_screen.dart'
    show VolumeMeasurement, VolumeMethod, VolumeObject, VolumeObjectData;
import 'home_screen.dart';

const _navy = Color(0xFF07165F);
const _cyan = Color(0xFF03D7F5);
const _mascot = 'assets/images/Golden star scientist mascot with goggles-8.png';
const _rock = 'assets/images/Pale gray jagged rock.png';
const _cube = 'assets/sessions/session2/evoke/objects/regular_cube.png';
const _block =
    'assets/sessions/session2/evoke/objects/partly_floating_block.png';
const _overflow = 'assets/sessions/session2/evoke/equipment/overflow_can.png';

class SimulationScreen extends StatefulWidget {
  const SimulationScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  static const initialMl = 50.0;
  final initialAnswer = TextEditingController();
  final displacedAnswer = TextEditingController();
  VolumeObject object = VolumeObject.stone;
  int level = 0;
  int attempts = 0;
  int correctAnswers = 0;
  int incorrectAttempts = 0;
  bool placed = false;
  bool revealed = false;
  bool busy = false;
  String? message;

  bool get dark => !widget.state.lightMode;
  Color get ink => dark ? Colors.white : _navy;
  double get finalMl => VolumeMeasurement.expectedReading(
      object, VolumeMethod.cylinder, initialMl);
  double get displacedMl => VolumeMeasurement.displacedFromReading(
      VolumeMethod.cylinder, initialMl, finalMl);

  String tr(String en, String tl, String ceb) =>
      switch (widget.state.languageCode) {
        'tl' => tl,
        'ceb' => ceb,
        _ => en,
      };
  String objectName(VolumeObject value) => switch (value) {
        VolumeObject.cube =>
          tr('Regular cube', 'Regular na kubo', 'Regular nga kubo'),
        VolumeObject.stone =>
          tr('Irregular rock', 'Batong di-regular', 'Bato nga dili regular'),
        VolumeObject.floatingBlock => tr(
            'Partly floating block',
            'Bahagyang lumulutang na bloke',
            'Bloke nga bahin lang ang nalutaw'),
        _ => value.label,
      };
  String objectAsset(VolumeObject value) => switch (value) {
        VolumeObject.cube => _cube,
        VolumeObject.stone => _rock,
        VolumeObject.floatingBlock => _block,
        _ => _cube,
      };

  @override
  void initState() {
    super.initState();
    widget.state.addListener(refresh);
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.state.removeListener(refresh);
    initialAnswer.dispose();
    displacedAnswer.dispose();
    super.dispose();
  }

  void selectObject(VolumeObject value) {
    if (busy) return;
    widget.audio.effect('tap');
    setState(() {
      object = value;
      placed = false;
      revealed = false;
      displacedAnswer.clear();
      message = null;
    });
  }

  void placeObject(VolumeObject value) {
    if (level != 1 || busy) return;
    selectObject(value);
    setState(() => placed = true);
  }

  void reset({bool all = false}) {
    if (busy) return;
    widget.audio.effect('tap');
    setState(() {
      placed = false;
      revealed = false;
      message = null;
      initialAnswer.clear();
      displacedAnswer.clear();
      if (all) {
        level = 0;
        attempts = correctAnswers = incorrectAttempts = 0;
        object = VolumeObject.stone;
      }
    });
  }

  Future<void> checkAnswer() async {
    if (busy) return;
    final answer = double.tryParse(
        (level == 0 ? initialAnswer : displacedAnswer).text.trim());
    if (answer == null || !answer.isFinite || answer < 0 || answer > 250) {
      setState(() => message = tr(
          'Enter a valid reading in mL first.',
          'Maglagay muna ng wastong sukat sa mL.',
          'Isulod una ang hustong sukod sa mL.'));
      return;
    }
    if (level == 1 && !placed) {
      setState(() => message = tr(
          'Place the object in the cylinder first.',
          'Ilagay muna ang bagay sa silindro.',
          'Ibutang una ang butang sa silindro.'));
      return;
    }
    final expected = level == 0 ? initialMl : displacedMl;
    final correct = VolumeMeasurement.readingMatches(answer, expected);
    widget.audio.effect(correct ? 'correct' : 'wrong');
    setState(() {
      attempts++;
      if (correct) {
        correctAnswers++;
        revealed = true;
      } else {
        incorrectAttempts++;
      }
      message = null;
    });
    if (mounted) await feedback(correct, answer, expected);
  }

  Future<void> feedback(bool correct, double answer, double expected) async {
    final checkedLevel = level;
    await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: _Panel(
                    dark: dark,
                    child: SingleChildScrollView(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                      Row(children: [
                        Image.asset(_mascot, width: 84, height: 84),
                        const Spacer(),
                        CircleAvatar(
                            radius: 38,
                            backgroundColor: correct
                                ? const Color(0xFF16CC39)
                                : const Color(0xFFFF3D30),
                            child: Icon(
                                correct
                                    ? Icons.check_rounded
                                    : Icons.close_rounded,
                                size: 58,
                                color: Colors.white)),
                        const Spacer(),
                        const SizedBox(width: 84)
                      ]),
                      const SizedBox(height: 7),
                      Text(
                          correct
                              ? tr('Correct!', 'Tama!', 'Sakto!')
                              : tr('Wrong!', 'Mali!', 'Sayop!'),
                          style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              color: correct
                                  ? const Color(0xFF0C57E3)
                                  : Colors.red)),
                      Text(
                          correct
                              ? tr('Great job!', 'Mahusay!', 'Maayo kaayo!')
                              : tr('Try again!', 'Subukan muli!',
                                  'Sulayi pag-usab!'),
                          style: TextStyle(
                              fontSize: 24,
                              color: ink,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 7),
                      Text(
                          checkedLevel == 0
                              ? tr(
                                  'Read the bottom of the meniscus at eye level.',
                                  'Basahin ang ilalim ng meniscus sa lebel ng mata.',
                                  'Basaha ang ubos sa meniscus sa lebel sa mata.')
                              : tr(
                                  'Final water level minus initial water level gives displaced volume.',
                                  'Ibawas ang unang antas sa huling antas upang makuha ang nailipat na volume.',
                                  'Ibawas ang sinugdanang lebel sa kataposang lebel aron makuha ang nabalhin nga volume.'),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: ink)),
                      const SizedBox(height: 12),
                      _Panel(
                          dark: dark,
                          child: Row(children: [
                            Image.asset(objectAsset(object),
                                width: 85, height: 72, fit: BoxFit.contain),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(
                                      '${tr('Your answer', 'Iyong sagot', 'Imong tubag')}: ${fmt(answer)} mL',
                                      style: TextStyle(
                                          color: ink,
                                          fontWeight: FontWeight.w800)),
                                  Text(
                                      '${tr('Actual result', 'Tunay na resulta', 'Tinuod nga resulta')}: ${fmt(expected)} mL',
                                      style: TextStyle(
                                          color: correct
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w900)),
                                ]))
                          ])),
                      if (!correct) ...[
                        const SizedBox(height: 10),
                        Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                                color: const Color(0xFFFFF4D8),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Colors.amber)),
                            child: Row(children: [
                              const Icon(Icons.lightbulb_rounded,
                                  color: Colors.orange),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text(
                                      checkedLevel == 0
                                          ? tr(
                                              'Hint: Look at the bottom of the curved water surface.',
                                              'Pahiwatig: Tingnan ang ilalim ng kurbadong ibabaw ng tubig.',
                                              'Timaan: Tan-awa ang ubos sa kurbadong nawong sa tubig.')
                                          : tr(
                                              'Hint: Subtract ${fmt(initialMl)} mL from ${fmt(finalMl)} mL.',
                                              'Pahiwatig: Ibawas ang ${fmt(initialMl)} mL sa ${fmt(finalMl)} mL.',
                                              'Timaan: Ibawas ang ${fmt(initialMl)} mL gikan sa ${fmt(finalMl)} mL.'),
                                      style: const TextStyle(
                                          color: _navy,
                                          fontWeight: FontWeight.w700)))
                            ]))
                      ],
                      const SizedBox(height: 14),
                      _GlossyButton(
                          label: correct
                              ? tr('Next Activity', 'Susunod na Gawain',
                                  'Sunod nga Buluhaton')
                              : tr('Try Again', 'Subukan Muli',
                                  'Sulayi Pag-usab'),
                          icon: correct
                              ? Icons.arrow_forward_rounded
                              : Icons.refresh_rounded,
                          onTap: () {
                            Navigator.of(dialogContext).pop();
                            if (!correct || !mounted) return;
                            if (checkedLevel == 0) {
                              setState(() {
                                level = 1;
                                message = null;
                              });
                            } else {
                              saveCompletion();
                            }
                          }),
                    ]))))));
  }

  Future<void> saveCompletion() async {
    if (busy) return;
    setState(() => busy = true);
    final row = <String, dynamic>{
      'trial_id': const Uuid().v4(),
      'time': DateTime.now().toUtc().toIso8601String(),
      'object': object.name,
      'method': VolumeMethod.cylinder.name,
      'initial_ml': initialMl,
      'reading': finalMl,
      'displaced_ml': displacedMl,
      'floating': object.floating,
      'evoke_correct_checks': correctAnswers,
      'evoke_incorrect_checks': incorrectAttempts,
      'evoke_total_checks': attempts,
      'evoke_accuracy_percent':
          attempts == 0 ? 0 : correctAnswers * 100 / attempts,
      'notes': 'Session 2 EVOKE two-level measurement',
    };
    try {
      final prefs = await SharedPreferences.getInstance();
      final previous = prefs.getStringList('session_2_evoke_trials') ?? [];
      await prefs.setStringList(
          'session_2_evoke_trials', [...previous, jsonEncode(row)]);
      await widget.state.recordSimulationTrial(2, 'evoke', row);
      await SessionStageProgress.complete(2, 'evoke', state: widget.state);
      if (mounted) {
        setState(() {
          busy = false;
          level = 2;
          message = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          message = tr(
              'Could not save the result. Try again.',
              'Hindi naitala ang resulta. Subukan muli.',
              'Wala ma-save ang resulta. Sulayi pag-usab.');
        });
      }
    }
  }

  void home() => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) =>
          Session2HomeScreen(state: widget.state, audio: widget.audio)));

  @override
  Widget build(BuildContext context) => Scaffold(
          body: Stack(fit: StackFit.expand, children: [
        Image.asset(
            dark
                ? 'assets/images/dark_mode_background.png'
                : 'assets/images/light_mode_background.png',
            fit: BoxFit.cover),
        SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 26),
                child: Center(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 700),
                        child: Column(children: [
                          header(),
                          const SizedBox(height: 14),
                          if (level < 2) ...[
                            objectPicker(),
                            const SizedBox(height: 12),
                            if (level == 0) levelOne() else levelTwo()
                          ] else
                            result(),
                        ]))))),
      ]));

  Widget header() => Column(children: [
        Row(children: [
          IconButton.filledTonal(
              tooltip: tr('Back', 'Bumalik', 'Balik'),
              onPressed: () {
                if (level == 2) {
                  home();
                } else if (level == 1) {
                  setState(() => level = 0);
                } else {
                  Navigator.maybePop(context);
                }
              },
              icon: const Icon(Icons.arrow_back_rounded, size: 30)),
          const Spacer(),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                  color:
                      dark ? const Color(0xEF13325D) : const Color(0xEEF6FCFF),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _cyan)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Image.asset('assets/images/Glossy globe with E, T, and B.png',
                    width: 31, height: 31),
                DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                        value: widget.state.languageCode,
                        isDense: true,
                        dropdownColor:
                            dark ? const Color(0xFF13325D) : Colors.white,
                        style:
                            TextStyle(color: ink, fontWeight: FontWeight.w800),
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text('English')),
                          DropdownMenuItem(value: 'tl', child: Text('Tagalog')),
                          DropdownMenuItem(value: 'ceb', child: Text('Bisaya'))
                        ],
                        onChanged: (code) {
                          if (code != null) widget.state.setLanguage(code);
                        })),
              ]))
        ]),
        const SizedBox(height: 12),
        Container(
            width: double.infinity,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [
                  Color(0xFF034968),
                  Color(0xFF02C4DD),
                  Color(0xFF04496C)
                ]),
                border: Border.all(color: _cyan, width: 2),
                borderRadius: BorderRadius.circular(28)),
            child: Text(
                tr('SESSION 2 • EVOKE', 'SESYON 2 • EVOKE',
                    'SESIYON 2 • EVOKE'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900))),
      ]);

  Widget objectPicker() => _Panel(
      dark: dark,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('Select an object:', 'Pumili ng bagay:', 'Pilia ang butang:'),
            style: TextStyle(
                color: ink, fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Row(children: [
          for (final value in const [
            VolumeObject.cube,
            VolumeObject.stone,
            VolumeObject.floatingBlock
          ])
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _ObjectCard(
                        label: objectName(value),
                        asset: objectAsset(value),
                        dark: dark,
                        selected: value == object,
                        onTap: () => selectObject(value))))
        ]),
      ]));

  Widget levelOne() => Column(children: [
        _Panel(
            dark: dark,
            child: Column(children: [
              Row(children: [
                Image.asset(_mascot, width: 77, height: 77),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(
                        tr(
                            'Select an object. Read the initial water level at eye level.',
                            'Pumili ng bagay. Basahin ang unang antas ng tubig sa lebel ng mata.',
                            'Pilia ang butang. Basaha ang unang lebel sa tubig sa lebel sa mata.'),
                        style: TextStyle(
                            color: ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w800)))
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child: _MeniscusZoom(
                  value: initialMl,
                  dark: dark,
                  title: tr('Zoom: Meniscus', 'Palakihin: Meniscus',
                      'Padakoa: Meniscus'),
                  instruction: tr('Read at eye level',
                      'Basahin sa lebel ng mata', 'Basaha sa lebel sa mata'),
                )),
                const SizedBox(width: 8),
                Expanded(
                    child: Column(children: [
                  _Cylinder(level: initialMl, dark: dark),
                  Text(tr('Initial level', 'Unang antas', 'Sinugdanang lebel'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ink, fontWeight: FontWeight.w800))
                ])),
                const SizedBox(width: 8),
                Expanded(
                    child: Column(children: [
                  Image.asset(_overflow, height: 100, fit: BoxFit.contain),
                  Text(tr('Overflow can', 'Eureka can', 'Eureka can'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ink, fontSize: 12))
                ])),
              ]),
              const SizedBox(height: 12),
              answerField(
                  initialAnswer,
                  tr('Initial water level (mL)', 'Unang antas ng tubig (mL)',
                      'Sinugdanang lebel sa tubig (mL)'),
                  const ValueKey('evoke-initial-answer')),
            ])),
        if (message != null) error(),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: _GlossyButton(
                  label: tr('Reset', 'I-reset', 'I-reset'),
                  icon: Icons.refresh_rounded,
                  onTap: reset)),
          const SizedBox(width: 10),
          Expanded(
              child: _GlossyButton(
                  label: tr('Next', 'Susunod', 'Sunod'),
                  icon: Icons.arrow_forward_rounded,
                  onTap: checkAnswer))
        ]),
      ]);

  Widget levelTwo() => Column(children: [
        _Panel(
            dark: dark,
            child: Column(children: [
              Text(
                  tr('Water Displacement', 'Paglipat ng Tubig',
                      'Pagbalhin sa Tubig'),
                  style: TextStyle(
                      color: ink, fontSize: 23, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(
                    child: Column(children: [
                  _Cylinder(level: initialMl, dark: dark),
                  Text(
                      '${tr('Before', 'Bago', 'Sa wala pa')}: ${fmt(initialMl)} mL',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ink, fontWeight: FontWeight.w800))
                ])),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(children: [
                  _Cylinder(
                      level: placed ? finalMl : initialMl,
                      dark: dark,
                      objectAsset: placed ? objectAsset(object) : null,
                      floating: object.floating),
                  Text(
                      placed
                          ? '${tr('After', 'Pagkatapos', 'Human')}: ${fmt(finalMl)} mL'
                          : tr('Place object', 'Ilagay ang bagay',
                              'Ibutang ang butang'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ink, fontWeight: FontWeight.w800))
                ])),
              ]),
              const SizedBox(height: 10),
              DragTarget<VolumeObject>(
                  onWillAcceptWithDetails: (_) => true,
                  onAcceptWithDetails: (details) => placeObject(details.data),
                  builder: (context, candidates, rejects) => Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: _cyan.withValues(
                              alpha: candidates.isNotEmpty ? .4 : .17),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _cyan, width: 2)),
                      child: Column(children: [
                        Draggable<VolumeObject>(
                            data: object,
                            feedback:
                                Image.asset(objectAsset(object), height: 65),
                            childWhenDragging: const Icon(Icons.water_drop),
                            child:
                                Image.asset(objectAsset(object), height: 65)),
                        TextButton.icon(
                            onPressed: () => placeObject(object),
                            icon: const Icon(Icons.touch_app_rounded),
                            label: Text(tr(
                                'Drag or tap to place object',
                                'I-drag o pindutin para ilagay',
                                'I-drag o i-tap aron ibutang')))
                      ]))),
              const SizedBox(height: 10),
              _Panel(
                  dark: dark,
                  child: Text(
                      revealed
                          ? '${fmt(finalMl)} mL − ${fmt(initialMl)} mL = ${fmt(displacedMl)} mL = ${fmt(displacedMl)} cm³'
                          : tr(
                              'Displaced volume = final level − initial level',
                              'Nailipat na volume = huling antas − unang antas',
                              'Nabalhin nga volume = kataposang lebel − sinugdanang lebel'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w900))),
              const SizedBox(height: 10),
              answerField(
                  displacedAnswer,
                  tr(
                      'Displaced volume (mL or cm³)',
                      'Nailipat na volume (mL o cm³)',
                      'Nabalhin nga volume (mL o cm³)'),
                  const ValueKey('evoke-displaced-answer')),
            ])),
        const SizedBox(height: 12),
        _Panel(
            dark: dark,
            child: Row(children: [
              Image.asset(_mascot, width: 72, height: 72),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                      tr(
                          'A floating block displaces only the volume of its submerged part.',
                          'Ang lumulutang na bloke ay naglilipat lamang ng volume ng nakalubog na bahagi.',
                          'Ang molutaw nga bloke nagbalhin lamang sa volume sa nalubong nga bahin.'),
                      style:
                          TextStyle(color: ink, fontWeight: FontWeight.w700)))
            ])),
        if (revealed) ...[const SizedBox(height: 10), notebook()],
        if (message != null) error(),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: _GlossyButton(
                  label: tr('Try Again', 'Subukan Muli', 'Sulayi Pag-usab'),
                  icon: Icons.refresh_rounded,
                  onTap: reset)),
          const SizedBox(width: 10),
          Expanded(
              child: _GlossyButton(
                  label: tr(
                      'Check Answer', 'Suriin ang Sagot', 'Susihi ang Tubag'),
                  icon: Icons.check_rounded,
                  onTap: checkAnswer))
        ]),
      ]);

  Widget notebook() => _Panel(
      dark: dark,
      child: Row(children: [
        Image.asset('assets/images/Open spiral-bound lab notebook-9.png',
            width: 95, height: 78, fit: BoxFit.contain),
        Expanded(
            child: Text(
                '${tr('Record', 'Tala', 'Rekord')}\n${tr('Initial', 'Una', 'Sinugdanan')}: ${fmt(initialMl)} mL\n${tr('Final', 'Huli', 'Kataposan')}: ${fmt(finalMl)} mL\n${tr('Displaced', 'Nailipat', 'Nabalhin')}: ${fmt(displacedMl)} mL',
                style: TextStyle(color: ink, fontWeight: FontWeight.w800)))
      ]));

  Widget result() {
    final accuracy =
        attempts == 0 ? 0 : (correctAnswers * 100 / attempts).round();
    return _Panel(
        dark: dark,
        child: Column(children: [
          Image.asset('assets/images/session_star_icon.png',
              width: 100, height: 100),
          Text(
              tr('Activity Completed!', 'Tapos na ang Gawain!',
                  'Nahuman ang Buluhaton!'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: ink, fontSize: 27, fontWeight: FontWeight.w900)),
          Text(
              tr(
                  'Congratulations! You measured water displacement.',
                  'Binabati ka! Nasukat mo ang paglipat ng tubig.',
                  'Pahalipay! Nasukod nimo ang pagbalhin sa tubig.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: ink)),
          const SizedBox(height: 15),
          status(tr(
              'Level 1 — Initial Water Level',
              'Antas 1 — Unang Antas ng Tubig',
              'Lebel 1 — Sinugdanang Lebel sa Tubig')),
          status(tr('Level 2 — Water Displacement',
              'Antas 2 — Paglipat ng Tubig', 'Lebel 2 — Pagbalhin sa Tubig')),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            metric(tr('Levels', 'Mga antas', 'Mga lebel'), '2 / 2'),
            metric(tr('Correct', 'Tama', 'Sakto'), '$correctAnswers'),
            metric(tr('Incorrect', 'Mali', 'Sayop'), '$incorrectAttempts'),
            metric(tr('Attempts', 'Pagsubok', 'Pagsulay'), '$attempts'),
            metric(tr('Accuracy', 'Katumpakan', 'Katukma'), '$accuracy%')
          ]),
          const SizedBox(height: 12),
          Text(
              '${tr('Completed •', 'Nakumpleto •', 'Nahuman •')} ${objectName(object)}: ${fmt(displacedMl)} cm³',
              textAlign: TextAlign.center,
              style: TextStyle(color: ink, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          _GlossyButton(
              label: tr('Play Again', 'Maglaro Muli', 'Dula Pag-usab'),
              icon: Icons.replay_rounded,
              onTap: () => reset(all: true)),
          const SizedBox(height: 8),
          _GlossyButton(
              label: tr('Back to Home', 'Bumalik sa Home', 'Balik sa Home'),
              icon: Icons.home_rounded,
              onTap: home),
        ]));
  }

  Widget status(String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        const Icon(Icons.check_circle_rounded, color: Colors.green),
        const SizedBox(width: 8),
        Expanded(
            child: Text(label,
                style: TextStyle(color: ink, fontWeight: FontWeight.w800)))
      ]));
  Widget metric(String label, String value) => Container(
      width: 105,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
          color: _cyan.withValues(alpha: .18),
          border: Border.all(color: _cyan),
          borderRadius: BorderRadius.circular(13)),
      child: Column(children: [
        Text(value,
            style: TextStyle(
                color: ink, fontSize: 21, fontWeight: FontWeight.w900)),
        Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(color: ink, fontSize: 12))
      ]));
  Widget error() => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(message!,
          textAlign: TextAlign.center,
          style:
              const TextStyle(color: Colors.red, fontWeight: FontWeight.w800)));
  Widget answerField(TextEditingController controller, String label, Key key) =>
      TextField(
          key: key,
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
          ],
          style: TextStyle(color: ink, fontWeight: FontWeight.w800),
          decoration: InputDecoration(
              labelText: label,
              suffixText: 'mL',
              filled: true,
              fillColor: dark ? const Color(0xFF173A65) : Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: _cyan))));
}

String fmt(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(1);

class _Panel extends StatelessWidget {
  const _Panel({required this.dark, required this.child});
  final bool dark;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: dark
                  ? const [Color(0xF214345E), Color(0xF2081A38)]
                  : const [Color(0xF8FFFFFF), Color(0xE9D8F4FF)]),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _cyan, width: 1.5),
          boxShadow: const [
            BoxShadow(
                color: Color(0x500078B0), blurRadius: 11, offset: Offset(0, 5))
          ]),
      child: child);
}

class _ObjectCard extends StatelessWidget {
  const _ObjectCard(
      {required this.label,
      required this.asset,
      required this.dark,
      required this.selected,
      required this.onTap});
  final String label, asset;
  final bool dark, selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(17),
          child: Container(
              height: 138,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          colors: [Color(0xFF04D8F8), Color(0xFF0759CE)])
                      : LinearGradient(
                          colors: dark
                              ? const [Color(0xFF163B69), Color(0xFF0A264B)]
                              : const [Color(0xFFE9F9FF), Color(0xFFF7FCFF)]),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                      color: selected ? _cyan : const Color(0xFF69C5EB),
                      width: selected ? 3 : 1.2)),
              child: Column(children: [
                Stack(children: [
                  Image.asset(asset,
                      height: 81, width: double.infinity, fit: BoxFit.contain),
                  if (selected)
                    const Positioned(
                        right: 0,
                        top: 0,
                        child: Icon(Icons.check_circle_rounded,
                            color: Colors.white, size: 25))
                ]),
                Expanded(
                    child: Center(
                        child: Text(label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: selected || dark ? Colors.white : _navy,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                height: 1.05))))
              ]))));
}

class _GlossyButton extends StatelessWidget {
  const _GlossyButton(
      {required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      label: label,
      child: Material(
          color: Colors.transparent,
          child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(28),
              child: Container(
                  constraints: const BoxConstraints(minHeight: 54),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF2FF5FF),
                            Color(0xFF0299FF),
                            Color(0xFF044FE6)
                          ]),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(
                            color: Color(0xAA007DDC),
                            blurRadius: 8,
                            offset: Offset(0, 4))
                      ]),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: Colors.white, size: 23),
                        const SizedBox(width: 4),
                        Flexible(
                            child: Text(label,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900)))
                      ])))));
}

class _MeniscusZoom extends StatelessWidget {
  const _MeniscusZoom(
      {required this.value,
      required this.dark,
      required this.title,
      required this.instruction});
  final double value;
  final bool dark;
  final String title, instruction;
  @override
  Widget build(BuildContext context) => Container(
      height: 220,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
          color: dark ? const Color(0xAA092F58) : const Color(0xDDF7FDFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _cyan)),
      child: Column(children: [
        Text(title,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: dark ? Colors.white : _navy,
                fontSize: 13,
                fontWeight: FontWeight.w900)),
        Expanded(
            child: CustomPaint(
                painter: _MeniscusPainter(value),
                child: const SizedBox.expand())),
        Text(instruction,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: dark ? Colors.white : _navy,
                fontSize: 12,
                fontWeight: FontWeight.w800)),
      ]));
}

class _MeniscusPainter extends CustomPainter {
  const _MeniscusPainter(this.value);
  final double value;
  @override
  void paint(Canvas canvas, Size size) {
    final water = Paint()
      ..shader =
          const LinearGradient(colors: [Color(0xFF06CEFA), Color(0xFF0875DB)])
              .createShader(Offset.zero & size);
    canvas.drawRect(
        Rect.fromLTWH(5, size.height * .55, size.width - 10, size.height * .45),
        water);
    final path = Path()
      ..moveTo(5, size.height * .51)
      ..quadraticBezierTo(
          size.width / 2, size.height * .69, size.width - 5, size.height * .51);
    canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
    for (final y in [.25, .55, .85]) {
      canvas.drawLine(
          Offset(5, size.height * y),
          Offset(size.width * .42, size.height * y),
          Paint()
            ..color = _navy
            ..strokeWidth = 2);
    }
    final tp = TextPainter(
        text: TextSpan(
            text: fmt(value),
            style: const TextStyle(
                color: _navy, fontSize: 19, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(canvas, Offset(size.width * .57, size.height * .44));
  }

  @override
  bool shouldRepaint(covariant _MeniscusPainter oldDelegate) =>
      oldDelegate.value != value;
}

class _Cylinder extends StatelessWidget {
  const _Cylinder(
      {required this.level,
      required this.dark,
      this.objectAsset,
      this.floating = false});
  final double level;
  final bool dark, floating;
  final String? objectAsset;
  @override
  Widget build(BuildContext context) => SizedBox(
      height: 252,
      child: AspectRatio(
          aspectRatio: .58,
          child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 50, end: level),
              duration: const Duration(milliseconds: 700),
              builder: (context, animatedLevel, child) =>
                  Stack(alignment: Alignment.center, children: [
                    CustomPaint(
                        size: const Size(145, 252),
                        painter: _CylinderPainter(animatedLevel, dark)),
                    if (objectAsset != null)
                      Positioned(
                          bottom: floating ? 68 : 26,
                          child: Image.asset(objectAsset!,
                              width: 43, height: 38, fit: BoxFit.contain)),
                  ]))));
}

class _CylinderPainter extends CustomPainter {
  const _CylinderPainter(this.level, this.dark);
  final double level;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final vessel =
        Rect.fromLTWH(size.width * .1, 13, size.width * .8, size.height - 26);
    final outline = RRect.fromRectAndRadius(vessel, const Radius.circular(12));
    canvas.drawRRect(
        outline,
        Paint()
          ..shader = const LinearGradient(colors: [
            Color(0xC4FFFFFF),
            Color(0x7048D7FA),
            Color(0xC4FFFFFF)
          ]).createShader(vessel));
    final inner = Rect.fromLTRB(
        vessel.left + 9, vessel.top + 9, vessel.right - 9, vessel.bottom - 10);
    final fillHeight = inner.height * (level / 100).clamp(0.0, 1.0);
    final waterRect = Rect.fromLTWH(
        inner.left, inner.bottom - fillHeight, inner.width, fillHeight);
    canvas.save();
    canvas.clipRRect(outline);
    canvas.drawRect(
        waterRect,
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xAA04DFFD), Color(0xFF077EE7)])
              .createShader(waterRect));
    final meniscus = Path()
      ..moveTo(inner.left, waterRect.top)
      ..quadraticBezierTo(
          inner.center.dx, waterRect.top + 8, inner.right, waterRect.top);
    canvas.drawPath(
        meniscus,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
    canvas.restore();
    canvas.drawRRect(
        outline,
        Paint()
          ..color = dark ? const Color(0xFF9EEBFF) : const Color(0xFF1769AC)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(size.width / 2, vessel.top),
            width: vessel.width + 7,
            height: 16),
        Paint()
          ..color = const Color(0xFFA6E9FA)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(size.width / 2, vessel.bottom + 5),
            width: vessel.width + 20,
            height: 17),
        Paint()
          ..color = const Color(0xFF68CFF2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5);
    for (var mark = 0; mark <= 100; mark += 10) {
      final y = inner.bottom - inner.height * mark / 100;
      canvas.drawLine(
          Offset(inner.left + 2, y),
          Offset(inner.left + (mark % 20 == 0 ? 18 : 10), y),
          Paint()
            ..color = _navy
            ..strokeWidth = 1.4);
      if (mark % 20 == 0) {
        final tp = TextPainter(
            text: TextSpan(
                text: '$mark',
                style: const TextStyle(
                    color: _navy, fontSize: 10, fontWeight: FontWeight.w800)),
            textDirection: TextDirection.ltr)
          ..layout();
        tp.paint(canvas, Offset(inner.left + 21, y - 7));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CylinderPainter oldDelegate) =>
      oldDelegate.level != level || oldDelegate.dark != dark;
}
