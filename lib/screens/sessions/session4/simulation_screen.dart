import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/fluid_ui.dart';
import '../../../widgets/session_access_gate.dart';
import '../../../widgets/session_physics.dart';
import '../../../widgets/session_stage_progress.dart';
import 'session4_language_picker.dart';

class SimulationScreen extends StatefulWidget {
  const SimulationScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  static const _key = 'session_4_evoke_density_lab_observations';
  static const _fluids = <String, double>{
    'Cooking Oil': .92,
    'Water': 1.0,
    'Rubbing Alcohol': .79,
  };
  String attemptId = const Uuid().v4();
  final List<Map<String, dynamic>> observations = [];
  int experiment = 0;
  double mass = 200;
  double volume = 250;
  String fluid = 'Cooking Oil';
  String? prediction;
  String? outcome;
  String? error;
  bool busy = false;
  bool results = false;

  String get language => widget.state.languageCode;
  String tr(String en, String tl, String ceb) => language == 'tl'
      ? tl
      : language == 'ceb'
          ? ceb
          : en;
  String fluidName(String value) => switch (value) {
        'Cooking Oil' => tr('Cooking Oil', 'Mantika', 'Mantika'),
        'Water' => tr('Water', 'Tubig', 'Tubig'),
        _ => 'Rubbing Alcohol',
      };
  String get fluidLabel => fluidName(fluid);
  String label(String value) => switch (value) {
        'Floats' => tr('Float', 'Lulutang', 'Molutaw'),
        'Sinks' => tr('Sink', 'Lulubog', 'Molubog'),
        _ => tr('Suspended', 'Nakasuspinde', 'Nakasuspinde'),
      };
  double get currentMass => experiment == 0
      ? mass
      : experiment == 1
          ? 100
          : 170;
  double get currentVolume => experiment == 0
      ? 100
      : experiment == 1
          ? volume
          : 200;
  double get fluidDensity => experiment == 2 ? _fluids[fluid]! : 1;
  double get density => SessionPhysics.density(currentMass, currentVolume);
  String get behavior => SessionPhysics.behavior(density, fluidDensity);
  Set<String> get testedFluids => observations
      .where((o) => o['experiment'] == 3)
      .map((o) => o['fluid'] as String)
      .toSet();

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_refresh);
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final rows = prefs.getStringList(_key) ?? [];
    if (!mounted || rows.isEmpty) return;
    setState(() {
      observations.addAll(
          rows.map((row) => Map<String, dynamic>.from(jsonDecode(row) as Map)));
      attemptId = observations.last['attempt_id']?.toString() ?? attemptId;
      final second = observations.where((o) => o['experiment'] == 2).toList();
      final first = observations.where((o) => o['experiment'] == 1).toList();
      if (first.isNotEmpty) {
        mass = (first.last['mass_g'] as num).toDouble();
      }
      if (second.isNotEmpty) {
        volume = (second.last['volume_cm3'] as num).toDouble();
      }
      if (testedFluids.length == 3) {
        experiment = 2;
        results = true;
      } else if (second.isNotEmpty) {
        experiment = 2;
        fluid = _fluids.keys.firstWhere((f) => !testedFluids.contains(f),
            orElse: () => 'Water');
      } else if (first.isNotEmpty) {
        experiment = 1;
      }
    });
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    super.dispose();
  }

  void _reset() {
    if (outcome != null) return;
    setState(() {
      if (experiment == 0) mass = 200;
      if (experiment == 1) volume = 250;
      if (experiment == 2) {
        fluid = _fluids.keys.firstWhere((f) => !testedFluids.contains(f),
            orElse: () => 'Cooking Oil');
      }
      prediction = null;
      outcome = null;
      error = null;
    });
  }

  Future<void> _testOrNext() async {
    if (busy) return;
    if (outcome != null) {
      if (experiment < 2) {
        setState(() {
          experiment++;
          prediction = null;
          outcome = null;
          error = null;
        });
      } else if (testedFluids.length == 3) {
        setState(() => results = true);
      } else {
        setState(() {
          fluid = _fluids.keys.firstWhere((f) => !testedFluids.contains(f));
          prediction = null;
          outcome = null;
          error = null;
        });
      }
      return;
    }
    if (prediction == null) {
      setState(() => error = tr(
          'Choose a prediction before testing.',
          'Pumili muna ng hula bago sumubok.',
          'Pilia una ang tagna sa dili pa mosulay.'));
      return;
    }
    final observed = behavior;
    final row = <String, dynamic>{
      'trial_id': const Uuid().v4(),
      'attempt_id': attemptId,
      'time': DateTime.now().toUtc().toIso8601String(),
      'experiment': experiment + 1,
      'trial': experiment == 2 ? fluid : 'B',
      'mass_g': currentMass,
      'volume_cm3': currentVolume,
      'density_g_cm3': density,
      'fluid': experiment == 2 ? fluid : 'Water',
      'fluid_density_g_cm3': fluidDensity,
      'prediction': prediction,
      'observed': observed,
      'prediction_correct': prediction == observed,
      'completion_status': 'tested',
    };
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final next = [...observations, row];
      await widget.state.recordSimulationTrial(4, 'EVOKE', row);
      await prefs.setStringList(_key, next.map(jsonEncode).toList());
      if (experiment == 2 &&
          next
                  .where((o) => o['experiment'] == 3)
                  .map((o) => o['fluid'])
                  .toSet()
                  .length ==
              3) {
        await SessionStageProgress.complete(4, 'evoke', state: widget.state);
      }
      if (mounted) {
        setState(() {
          observations.add(row);
          outcome = observed;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = tr(
            'Could not save this test. Try again.',
            'Hindi na-save ang pagsubok. Subukan muli.',
            'Wala ma-save ang pagsulay. Sulayi pag-usab.'));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _retry() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    if (!mounted) return;
    setState(() {
      observations.clear();
      attemptId = const Uuid().v4();
      experiment = 0;
      mass = 200;
      volume = 250;
      fluid = 'Cooking Oil';
      prediction = null;
      outcome = null;
      results = false;
      error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(4)) {
      return lockedSessionScreen(context, 4,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    final dark = !widget.state.lightMode;
    final ink = dark ? Colors.white : const Color(0xFF07144F);
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(
            child: Image.asset(
          dark
              ? 'assets/images/dark_mode_background.png'
              : 'assets/images/light_mode_background.png',
          fit: BoxFit.cover,
        )),
        SafeArea(
            child: Center(
                child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [
              IconButton.filledTonal(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back)),
              const Spacer(),
              Session4LanguagePicker(
                value: language,
                dark: dark,
                onChanged: widget.state.setLanguage,
              ),
            ]),
            const SizedBox(height: 8),
            Center(child: _badge('SESSION 4 • EVOKE')),
            const SizedBox(height: 8),
            if (results) _results(ink) else _experiment(ink),
          ]),
        ))),
      ]),
    );
  }

  Widget _badge(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF00C6EB), Color(0xFF0044BC)]),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 19)),
      );

  Widget _experiment(Color ink) {
    final question = switch (experiment) {
      0 => tr(
          'If volume stays at 100 cm³, what happens to density when mass increases?',
          'Kung nananatili sa 100 cm³ ang volume, ano ang mangyayari sa density kapag tumaas ang mass?',
          'Kung magpabilin sa 100 cm³ ang volume, unsay mahitabo sa density kung modako ang mass?'),
      1 => tr(
          'If mass stays at 100 g, how does increasing volume change density and floating?',
          'Kung nananatili sa 100 g ang mass, paano nakaaapekto ang pagtaas ng volume sa density at paglutang?',
          'Kung magpabilin sa 100 g ang mass, unsay epekto sa pagdako sa volume sa density ug paglutaw?'),
      _ => tr(
          'The object is 0.85 g/cm³. In which fluids will it float or sink?',
          'Ang bagay ay may density na 0.85 g/cm³. Sa aling mga fluid ito lulutang o lulubog?',
          'Ang butang adunay density nga 0.85 g/cm³. Sa unsang mga fluid kini molutaw o molubog?'),
    };
    return Column(children: [
      Row(children: [
        Image.asset(
            'assets/images/Golden star scientist mascot with goggles-8.png',
            width: 72,
            height: 72,
            fit: BoxFit.contain),
        Expanded(
            child: Text(
                tr(
                    'Density Variable Lab',
                    'Laboratoryo ng Pagbabago ng Density',
                    'Laboratoryo sa Pag-usab sa Density'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: ink, fontSize: 27, fontWeight: FontWeight.w900))),
      ]),
      Text('${tr('Question', 'Tanong', 'Pangutana')} ${experiment + 1}/3',
          style:
              TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      FluidCard(
          child: Text(question,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: ink, fontSize: 20, fontWeight: FontWeight.bold))),
      const SizedBox(height: 8),
      Text(
        experiment == 0
            ? tr(
                'Choose Float or Sink, then test the object in water to see what happens.',
                'Piliin kung Lulutang o Lulubog, pagkatapos ay subukan ang bagay sa tubig upang makita ang mangyayari.',
                'Pilia ang Molutaw o Molubog, dayon sulayi ang butang sa tubig aron makita ang mahitabo.')
            : experiment == 1
                ? tr(
                    'Adjust volume, then test your prediction.',
                    'Baguhin ang volume, pagkatapos ay subukan ang iyong hula.',
                    'Usba ang volume, dayon sulayi ang imong tagna.')
                : tr(
                    'Choose a fluid, make a prediction, then test.',
                    'Pumili ng fluid, gumawa ng hula, pagkatapos ay subukan ito.',
                    'Pagpili og fluid, paghimo og tagna, dayon sulayi kini.'),
        textAlign: TextAlign.center,
        style: TextStyle(color: ink, fontStyle: FontStyle.italic),
      ),
      const SizedBox(height: 12),
      _section(
          tr('INTERACTIVE LAB', 'INTERAKTIBONG LABORATORYO',
              'INTERAKTIBONG LABORATORYO'),
          ink),
      const SizedBox(height: 8),
      Text(
          experiment == 0
              ? tr(
                  'Change Mass • Keep Volume',
                  'Baguhin ang Mass • Panatilihin ang Volume',
                  'Usba ang Mass • Ipabilin ang Volume')
              : experiment == 1
                  ? tr(
                      'Change Volume • Keep Mass',
                      'Baguhin ang Volume • Panatilihin ang Mass',
                      'Usba ang Volume • Ipabilin ang Mass')
                  : tr(
                      'Same object • Different fluids',
                      'Parehong bagay • Iba’t ibang fluid',
                      'Parehas nga butang • Lain-laing fluid'),
          textAlign: TextAlign.center,
          style: TextStyle(color: ink, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      FluidCard(
          child: Column(children: [
        Row(children: [
          Expanded(
              child: _instrument(
                  Icons.scale,
                  tr('Digital Balance', 'Digital na Timbangan',
                      'Digital nga Timbangan'),
                  '${currentMass.toStringAsFixed(0)} g')),
          Expanded(
              child: _instrument(
                  Icons.straighten,
                  tr('Volume', 'Volume', 'Volume'),
                  '${currentVolume.toStringAsFixed(0)} cm³')),
        ]),
        if (experiment == 0)
          Slider(
            value: mass,
            min: 10,
            max: 200,
            divisions: 190,
            label: '${mass.round()} g',
            onChanged: outcome == null
                ? (value) => setState(() {
                      mass = value.roundToDouble();
                      prediction = null;
                      outcome = null;
                    })
                : null,
          ),
        if (experiment == 1)
          Slider(
            value: volume,
            min: 50,
            max: 250,
            divisions: 200,
            label: '${volume.round()} cm³',
            onChanged: outcome == null
                ? (value) => setState(() {
                      volume = value.roundToDouble();
                      prediction = null;
                      outcome = null;
                    })
                : null,
          ),
        Text('ρ = m/V = ${density.toStringAsFixed(2)} g/cm³',
            style: TextStyle(
                color: ink, fontSize: 20, fontWeight: FontWeight.bold)),
      ])),
      const SizedBox(height: 12),
      if (experiment < 2) ...[
        Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _trialCard(
                  tr('Trial A', 'Pagsubok A', 'Pagsulay A'),
                  experiment == 0 ? 80 : 100,
                  experiment == 0 ? 100 : 50,
                  ink,
                  true),
              _trialCard(tr('Trial B', 'Pagsubok B', 'Pagsulay B'), currentMass,
                  currentVolume, ink, false),
            ]),
        const SizedBox(height: 12),
      ],
      if (experiment == 2) ...[
        FluidCard(
            child: Column(children: [
          Text(
              tr('Choose Fluid to Test', 'Pumili ng Fluid na Susubukan',
                  'Pagpili og Fluid nga Sulayan'),
              style: TextStyle(
                  color: ink, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(
              '${testedFluids.length}/3 ${tr('fluids tested', 'fluid ang nasubukan', 'ka fluid ang nasulayan')}',
              style: TextStyle(color: ink)),
          Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final entry in _fluids.entries)
                  ChoiceChip(
                    label: Text(
                        '${fluidName(entry.key)} ${entry.value.toStringAsFixed(2)} g/cm³${testedFluids.contains(entry.key) ? ' ✓' : ''}'),
                    selected: fluid == entry.key,
                    onSelected:
                        outcome == null && !testedFluids.contains(entry.key)
                            ? (_) => setState(() {
                                  fluid = entry.key;
                                  prediction = null;
                                  outcome = null;
                                })
                            : null,
                  ),
              ]),
        ])),
        const SizedBox(height: 12),
      ],
      FluidCard(
          child: Column(children: [
        Text(
            experiment == 2
                ? '${tr('Predict the result in', 'Hulaan ang resulta sa', 'Tag-ana ang resulta sa')} $fluidLabel.'
                : tr(
                    'Predict Trial B in water.',
                    'Hulaan ang mangyayari sa Trial B sa tubig.',
                    'Tag-ana ang mahitabo sa Trial B sa tubig.'),
            style: TextStyle(
                color: ink, fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 8),
        Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final choice in const ['Floats', 'Sinks', 'Suspended'])
                ChoiceChip(
                    label: Text(label(choice)),
                    selected: prediction == choice,
                    onSelected: outcome == null
                        ? (_) => setState(() {
                              prediction = choice;
                              error = null;
                            })
                        : null),
            ]),
        if (error != null)
          Text(error!,
              style: const TextStyle(
                  color: Colors.red, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _tank(outcome ?? 'Pending', density, fluidDensity, ink),
        if (outcome != null) ...[
          Text(
              prediction == outcome
                  ? tr(
                      'Correct! Your prediction matches the actual result.',
                      'Tama! Ang iyong hula ay tumutugma sa aktuwal na resulta.',
                      'Sakto! Ang imong tagna nagtugma sa aktuwal nga resulta.')
                  : tr(
                      'Not quite. Compare the object’s density with the fluid’s density.',
                      'Hindi pa tama. Ihambing ang density ng bagay sa density ng fluid.',
                      'Dili pa sakto. Ikumpara ang density sa butang sa density sa fluid.'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: prediction == outcome
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                  fontWeight: FontWeight.bold)),
          Text(
              '${tr('Actual Result', 'Aktuwal na Resulta', 'Aktuwal nga Resulta')}: ${label(outcome!)} • '
              '${density.toStringAsFixed(2)} g/cm³ vs ${fluidDensity.toStringAsFixed(2)} g/cm³',
              textAlign: TextAlign.center,
              style: TextStyle(color: ink)),
          const SizedBox(height: 8),
          Text(
            experiment == 0
                ? tr(
                    'At constant volume, increasing mass increases density. An object with a density lower than water floats, while an object with a density higher than water sinks.',
                    'Kapag pareho ang volume, ang pagtaas ng mass ay nagpapataas ng density. Ang bagay na may density na mas mababa kaysa sa tubig ay lulutang, samantalang ang bagay na may mas mataas na density ay lulubog.',
                    'Kung parehas ang volume, ang pagdako sa mass makapadako sa density. Ang butang nga adunay density nga mas ubos kaysa sa tubig molutaw, samtang ang butang nga adunay mas taas nga density molubog.')
                : experiment == 1
                    ? tr(
                        'At constant mass, increasing volume decreases average density. A hollow clay boat can float because its average density is lower than the density of water.',
                        'Kapag pareho ang mass, ang pagtaas ng volume ay nagpapababa sa average density. Maaaring lumutang ang hungkag na bangkang gawa sa clay dahil mas mababa ang average density nito kaysa sa density ng tubig.',
                        'Kung parehas ang mass, ang pagdako sa volume makapakunhod sa average density. Ang haw-ang nga bangka nga hinimo sa clay mahimong molutaw tungod kay mas ubos ang average density niini kaysa sa density sa tubig.')
                    : tr(
                        'The same object can float in water and cooking oil but sink in rubbing alcohol because each fluid has a different density.',
                        'Ang parehong bagay ay maaaring lumutang sa tubig at mantika ngunit lulubog sa rubbing alcohol dahil magkakaiba ang density ng bawat fluid.',
                        'Ang parehas nga butang mahimong molutaw sa tubig ug mantika apan molubog sa rubbing alcohol tungod kay lain-lain ang density sa matag fluid.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: ink, height: 1.35),
          ),
        ],
      ])),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(
            child: OutlinedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh),
                label: Text(tr('Reset', 'I-reset', 'I-reset')))),
        const SizedBox(width: 8),
        Expanded(
            child: FilledButton.icon(
          onPressed: busy ? null : _testOrNext,
          icon: const Icon(Icons.arrow_forward),
          label: Text(outcome == null
              ? tr('Test', 'Subukan', 'Sulayi')
              : experiment == 2 && testedFluids.length == 3
                  ? tr('Check Result', 'Tingnan ang Resulta',
                      'Tan-awa ang Resulta')
                  : tr('Test & Next', 'Subukan at Magpatuloy',
                      'Sulayi ug Padayon')),
        )),
      ]),
    ]);
  }

  Widget _trialCard(
          String title, double m, double v, Color ink, bool reference) =>
      SizedBox(
        width: 220,
        child: FluidCard(
            child: Column(children: [
          Text(title,
              style: TextStyle(
                  color: ink, fontSize: 18, fontWeight: FontWeight.bold)),
          Text('${m.toStringAsFixed(0)} g • ${v.toStringAsFixed(0)} cm³',
              style: TextStyle(color: ink)),
          Text('ρ = ${SessionPhysics.density(m, v).toStringAsFixed(2)} g/cm³',
              style: TextStyle(color: ink, fontWeight: FontWeight.bold)),
          if (reference)
            Text(
                label(SessionPhysics.behavior(SessionPhysics.density(m, v), 1)),
                style: TextStyle(color: ink)),
        ])),
      );

  Widget _instrument(IconData icon, String title, String value) =>
      Column(children: [
        Icon(icon, color: Colors.blue, size: 40),
        Text(title,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ]);

  Widget _section(String text, Color ink) => FluidCard(
      child: Text(text,
          style: TextStyle(
              color: ink, fontWeight: FontWeight.bold, fontSize: 20)));

  Widget _tank(
      String result, double objectDensity, double waterDensity, Color ink) {
    final submerged = result == 'Floats'
        ? SessionPhysics.submergedFraction(objectDensity, waterDensity)
        : 1.0;
    final top = result == 'Pending'
        ? 0.0
        : result == 'Floats'
            ? 38.0 - (1 - submerged) * 52.0
            : result == 'Suspended'
                ? 52.0
                : 95.0;
    return Column(children: [
      SizedBox(
          height: 160,
          width: 220,
          child: Stack(children: [
            Positioned.fill(
                child: Container(
                    decoration: BoxDecoration(
              color: (fluid == 'Cooking Oil' && experiment == 2
                      ? Colors.amber
                      : Colors.cyan)
                  .withValues(alpha: .32),
              border: Border.all(color: Colors.blue, width: 3),
              borderRadius: BorderRadius.circular(12),
            ))),
            Positioned(
                top: 38,
                left: 0,
                right: 0,
                child: Container(height: 3, color: Colors.cyan.shade700)),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOut,
              top: top,
              left: 84,
              child: Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: Colors.brown.shade300,
                    border: Border.all(color: Colors.brown.shade700)),
                child: Text(
                    result == 'Pending' ? '' : '${(submerged * 100).round()}%',
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ),
          ])),
      if (result != 'Pending')
        Text(
            '${label(result)} • ${tr('submerged', 'nakalubog', 'nalubog')}: ${(submerged * 100).round()}%',
            style: TextStyle(color: ink)),
    ]);
  }

  Widget _results(Color ink) {
    final first = observations.lastWhere((o) => o['experiment'] == 1);
    final second = observations.lastWhere((o) => o['experiment'] == 2);
    return Column(children: [
      Text(
          tr('Simulation Results', 'Mga Resulta ng Simulation',
              'Mga Resulta sa Simulation'),
          textAlign: TextAlign.center,
          style:
              TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 29)),
      Text(
          tr('3/3 experiments completed', '3/3 eksperimento ang natapos',
              '3/3 ka eksperimento ang nahuman'),
          style: TextStyle(color: ink, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      FluidCard(
          child: Column(children: [
        const Icon(Icons.check_circle, color: Colors.blue, size: 75),
        Text(tr('Great work!', 'Magaling!', 'Maayo kaayo!'),
            style: TextStyle(
                color: ink, fontWeight: FontWeight.bold, fontSize: 27)),
        Text(
            tr(
                'You tested how mass, volume, and fluid density affect floating.',
                'Nasubukan mo kung paano nakaaapekto ang mass, volume, at density ng fluid sa paglutang.',
                'Nasulayan nimo kung giunsa pag-apekto sa mass, volume, ug density sa fluid ang paglutaw.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: ink)),
      ])),
      const SizedBox(height: 10),
      _resultCard(
          tr('Keep volume at 100 cm³', 'Panatilihin ang volume sa 100 cm³',
              'Ipabilin ang volume sa 100 cm³'),
          '80 g ÷ 100 cm³ = 0.80 g/cm³ • ${label('Floats')}\n'
          '${(first['mass_g'] as num).toStringAsFixed(0)} g ÷ 100 cm³ = '
          '${(first['density_g_cm3'] as num).toStringAsFixed(2)} g/cm³ • ${label(first['observed'] as String)}',
          ink),
      const SizedBox(height: 8),
      _resultCard(
          tr('Keep mass at 100 g', 'Panatilihin ang mass sa 100 g',
              'Ipabilin ang mass sa 100 g'),
          '100 g ÷ 50 cm³ = 2.00 g/cm³ • ${label('Sinks')}\n'
          '100 g ÷ ${(second['volume_cm3'] as num).toStringAsFixed(0)} cm³ = '
          '${(second['density_g_cm3'] as num).toStringAsFixed(2)} g/cm³ • ${label(second['observed'] as String)}',
          ink),
      const SizedBox(height: 8),
      _resultCard(
          tr(
              'Same object, different fluids',
              'Parehong bagay, iba’t ibang fluid',
              'Parehas nga butang, lain-laing fluid'),
          observations
              .where((o) => o['experiment'] == 3)
              .map((o) =>
                  '${fluidName(o['fluid'] as String)}: 0.85 g/cm³ vs ${(o['fluid_density_g_cm3'] as num).toStringAsFixed(2)} g/cm³ • ${label(o['observed'] as String)}')
              .join('\n'),
          ink),
      const SizedBox(height: 10),
      FluidCard(
          child: Text(
              'ρ = m ÷ V\n${tr('An object floats when its average density is lower than the fluid’s density.', 'Ang isang bagay ay lulutang kapag ang average density nito ay mas mababa kaysa sa density ng fluid.', 'Ang usa ka butang molutaw kung ang average density niini mas ubos kaysa sa density sa fluid.')}',
              textAlign: TextAlign.center,
              style: TextStyle(color: ink, fontWeight: FontWeight.bold))),
      const SizedBox(height: 12),
      SizedBox(
          width: double.infinity,
          child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr('CONTINUE', 'MAGPATULOY', 'PADAYON')))),
      SizedBox(
          width: double.infinity,
          child: OutlinedButton(
              onPressed: _retry,
              child: Text(tr('RETRY SIMULATION', 'ULITIN ANG SIMULATION',
                  'BALIKA ANG SIMULATION')))),
    ]);
  }

  Widget _resultCard(String title, String detail, Color ink) => FluidCard(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  color: ink, fontWeight: FontWeight.bold, fontSize: 19)),
          const SizedBox(height: 5),
          Text(detail, style: TextStyle(color: ink, height: 1.5)),
        ],
      ));
}
