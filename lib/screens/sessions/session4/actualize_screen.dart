import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_physics.dart';
import '../../../widgets/session_stage_progress.dart';
import 'session4_language_picker.dart';

class LabObject {
  const LabObject(this.id, this.names, this.icon, this.mass, this.volume);
  final String id;
  final List<String> names;
  final IconData icon;
  final double mass, volume;
  double get density => SessionPhysics.density(mass, volume);
}

const labObjects = <LabObject>[
  LabObject('wood', ['Wooden Block', 'Bloke ng Kahoy', 'Bloke sa Kahoy'],
      Icons.view_in_ar, 170, 200),
  LabObject('duck', ['Rubber Duck', 'Goma na Pato', 'Goma nga Pato'],
      Icons.toys, 40, 80),
  LabObject('marble', ['Marble', 'Holen', 'Holen'], Icons.circle, 25, 10),
  LabObject('cube', ['Cube', 'Kubo', 'Kubo'], Icons.crop_square, 100, 100),
  LabObject(
      'bottle',
      ['Plastic Bottle', 'Plastik na Bote', 'Plastik nga Botelya'],
      Icons.water_drop,
      30,
      250),
];

class LabFluid {
  const LabFluid(this.id, this.names, this.density, this.color);
  final String id;
  final List<String> names;
  final double density;
  final Color color;
}

const labFluids = <LabFluid>[
  LabFluid('oil', ['Cooking Oil', 'Mantika', 'Mantika'], .92, Colors.amber),
  LabFluid('water', ['Water', 'Tubig', 'Tubig'], 1, Colors.cyan),
  LabFluid('alcohol', ['Rubbing Alcohol', 'Rubbing Alcohol', 'Rubbing Alcohol'],
      .79, Color(0xFFACDBED)),
];

class ActualizeScreen extends StatefulWidget {
  const ActualizeScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  State<ActualizeScreen> createState() => _ActualizeScreenState();
}

class _ActualizeScreenState extends State<ActualizeScreen> {
  int step = 0;
  LabObject? selected;
  LabFluid fluid = labFluids[1];
  bool tared = false,
      placed = false,
      submerged = false,
      complete = false,
      busy = false;
  double? recordedMass, recordedVolume, recordedDensity;
  String? prediction, observed, message;
  String display = '', lhs = '', operator = '';
  final tests = <String, Map<String, Object?>>{};
  final massField = TextEditingController();
  final beforeField = TextEditingController();
  final afterField = TextEditingController();
  final volumeField = TextEditingController();
  late String attemptId;

  @override
  void initState() {
    super.initState();
    attemptId = DateTime.now().microsecondsSinceEpoch.toString();
  }

  @override
  void dispose() {
    massField.dispose();
    beforeField.dispose();
    afterField.dispose();
    volumeField.dispose();
    super.dispose();
  }

  int get language => widget.state.languageCode == 'tl'
      ? 1
      : widget.state.languageCode == 'ceb'
          ? 2
          : 0;
  String tr(String en, String tl, String ceb) => [en, tl, ceb][language];
  String local(List<String> values) => values[language];
  String fmt(double n) =>
      n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toStringAsFixed(2);
  String get objectName => selected == null ? '—' : local(selected!.names);
  double get finalReading => 100 + (selected?.volume ?? 0);
  String outcomeName(String value) => value == 'Floats'
      ? tr('Floats', 'Lulutang', 'Molutaw')
      : value == 'Sinks'
          ? tr('Sinks', 'Lulubog', 'Molubog')
          : tr('Suspended', 'Nakasuspinde', 'Nakasuspinde');
  void advance() => setState(() {
        step++;
        message = null;
      });
  void back() => setState(() {
        if (complete) {
          complete = false;
          step = 4;
        } else if (step > 0) {
          step--;
        }
        message = null;
      });
  void reset() => setState(() {
        step = 0;
        selected = null;
        fluid = labFluids[1];
        tared = false;
        placed = false;
        submerged = false;
        complete = false;
        busy = false;
        recordedMass = null;
        recordedVolume = null;
        recordedDensity = null;
        prediction = null;
        observed = null;
        message = null;
        display = '';
        lhs = '';
        operator = '';
        tests.clear();
        massField.clear();
        beforeField.clear();
        afterField.clear();
        volumeField.clear();
        attemptId = DateTime.now().microsecondsSinceEpoch.toString();
      });
  void saveMass() {
    final n = double.tryParse(massField.text.trim());
    if (!tared || !placed || n == null || (n - selected!.mass).abs() > .05) {
      setState(() => message = tr('Enter the stable balance reading.',
          'Ilagay ang tamang sukat.', 'Isulod ang husto nga sukod.'));
      return;
    }
    recordedMass = n;
    advance();
  }

  void saveVolume() {
    final a = double.tryParse(beforeField.text.trim()),
        b = double.tryParse(afterField.text.trim()),
        v = double.tryParse(volumeField.text.trim());
    if (!submerged ||
        a == null ||
        b == null ||
        v == null ||
        (a - 100).abs() > .05 ||
        (b - finalReading).abs() > .05 ||
        (b - a - v).abs() > .05) {
      setState(() => message = tr(
          'Read both menisci and record the displaced volume.',
          'Basahin ang mga meniscus at itala ang volume.',
          'Basaha ang mga meniscus ug isulat ang volume.'));
      return;
    }
    recordedVolume = v;
    advance();
  }

  void keyPress(String key) => setState(() {
        message = null;
        if (key == 'C') {
          display = '';
          lhs = '';
          operator = '';
          recordedDensity = null;
          return;
        }
        if ('0123456789.'.contains(key) && key.length == 1) {
          if (key == '.' && display.contains('.')) return;
          display += key;
          return;
        }
        if (['+', '−', '×', '÷'].contains(key)) {
          if (double.tryParse(display) == null) return;
          lhs = display;
          operator = key;
          display = '';
          return;
        }
        if (key == '=') {
          final a = double.tryParse(lhs), b = double.tryParse(display);
          if (a == null || b == null || (operator == '÷' && b == 0)) {
            message = tr('Invalid calculation.', 'Maling kalkulasyon.',
                'Sayop nga kalkulasyon.');
            return;
          }
          final value = switch (operator) {
            '+' => a + b,
            '−' => a - b,
            '×' => a * b,
            '÷' => a / b,
            _ => double.nan
          };
          if (!value.isFinite) {
            message = tr('Invalid calculation.', 'Maling kalkulasyon.',
                'Sayop nga kalkulasyon.');
            return;
          }
          display = fmt(value);
          lhs = '';
          operator = '';
          if (a == recordedMass &&
              b == recordedVolume &&
              value > 0 &&
              (value - selected!.density).abs() < .0051) {
            recordedDensity = value;
            message = tr(
                'Correct! Average density calculated.',
                'Tama! Nakuwenta ang average density.',
                'Sakto! Nakuwenta ang average density.');
          } else {
            recordedDensity = null;
            message = tr(
                'Try again. Divide mass by volume.',
                'Subukan muli. Hatiin ang mass sa volume.',
                'Sulayi pag-usab. Bahina ang mass sa volume.');
          }
        }
      });
  Future<void> test() async {
    if (prediction == null || busy) return;
    final answer = SessionPhysics.behavior(selected!.density, fluid.density);
    setState(() {
      busy = true;
      observed = answer;
      message = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      tests[fluid.id] = {
        'fluid': fluid.id,
        'fluid_density_g_cm3': fluid.density,
        'prediction': prediction,
        'observed': answer,
        'prediction_correct': prediction == answer,
        'submerged_fraction':
            SessionPhysics.submergedFraction(selected!.density, fluid.density)
      };
      busy = false;
      message = prediction == answer
          ? tr('Correct prediction!', 'Tamang hula!', 'Sakto nga tagna!')
          : tr(
              'Compare object and fluid densities.',
              'Ihambing ang density ng bagay at fluid.',
              'Itandi ang density sa butang ug fluid.');
    });
    if (tests.length == 3) await finish();
  }

  Future<void> finish() async {
    if (recordedMass == null ||
        recordedVolume == null ||
        recordedDensity == null ||
        tests.length != 3) {
      return;
    }
    setState(() => busy = true);
    try {
      await widget.state.recordSimulationTrial(4, 'ACTUALIZE', {
        'trial_id': 's4-actualize-$attemptId',
        'activity_id': 'session4_density_lab',
        'time': DateTime.now().toUtc().toIso8601String(),
        'object': selected!.id,
        'mass_g': recordedMass,
        'initial_ml': 100,
        'final_ml': finalReading,
        'volume_cm3': recordedVolume,
        'density_g_cm3': selected!.density,
        'tare_correct': tared,
        'mass_correct': true,
        'meniscus_correct': true,
        'volume_correct': true,
        'density_correct': true,
        'completed_steps': 5,
        'fluid_tests': labFluids.map((f) => tests[f.id]).toList(),
        'completion_status': 'completed'
      });
      await SessionStageProgress.complete(4, 'actualize', state: widget.state);
      if (mounted) {
        setState(() {
          complete = true;
          busy = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          message = tr('Could not save locally. Retry.',
              'Hindi na-save. Subukan muli.', 'Wala ma-save. Sulayi pag-usab.');
        });
      }
    }
  }

  Widget card(Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF143453)
              : const Color(0xFFECFAFF),
          border: Border.all(color: Colors.cyan, width: 2),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(color: Color(0x330078D2), blurRadius: 10)
          ]),
      child: child);
  Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text,
          style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : const Color(0xFF07125F))));
  Widget button(String text, VoidCallback? callback,
          {bool secondary = false}) =>
      Expanded(
          child: ElevatedButton(
              onPressed: callback,
              style: ElevatedButton.styleFrom(
                  backgroundColor:
                      secondary ? Colors.white : const Color(0xFF066DE4),
                  foregroundColor:
                      secondary ? const Color(0xFF06145C) : Colors.white,
                  minimumSize: const Size(0, 52),
                  side: const BorderSide(color: Colors.cyan, width: 2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28))),
              child: Text(text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold))));
  Widget input(TextEditingController c, String label, String unit) => TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          border: const OutlineInputBorder()));
  Widget selection() =>
      card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading(tr('Select an Object', 'Pumili ng Bagay', 'Pagpili og Butang')),
        Text(tr(
            'Which object will you measure and test across fluids?',
            'Aling bagay ang iyong susukatin at susubukan?',
            'Unsang butang ang imong sukdon ug sulayan?')),
        const SizedBox(height: 12),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            children: labObjects
                .map((o) => InkWell(
                    onTap: () => setState(() => selected = o),
                    child: Container(
                        width: 112,
                        height: 126,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                            color: selected == o
                                ? const Color(0xFFBDF1FF)
                                : Colors.white,
                            border: Border.all(
                                color:
                                    selected == o ? Colors.blue : Colors.cyan,
                                width: selected == o ? 3 : 1),
                            borderRadius: BorderRadius.circular(18)),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(o.icon, size: 52, color: Colors.blue),
                              Text(local(o.names),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              if (selected == o)
                                const Icon(Icons.check_circle,
                                    color: Colors.blue, size: 17)
                            ]))))
                .toList()),
        const SizedBox(height: 18),
        Text(tr(
            'Digital Balance • Graduated Cylinder • Water Tank • Calculator • Fluid Chart',
            'Timbangan • Silindro • Tangke • Kalkulador • Talaan',
            'Timbangan • Silindro • Tangke • Kalkulador • Talaan')),
        const SizedBox(height: 12),
        Text('${tr('Selected', 'Napili', 'Napili')}: $objectName',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))
      ]));
  Widget mass() => card(Column(children: [
        heading(tr('Measure Mass', 'Sukatin ang Mass', 'Sukda ang Mass')),
        Text(tr(
            'Tare the balance, place the object, then record the stable reading.',
            'I-zero ang timbangan, ilagay ang bagay, at itala ang sukat.',
            'I-zero ang timbangan, ibutang ang butang, ug isulat ang sukod.')),
        const SizedBox(height: 15),
        Icon(selected!.icon, size: 85, color: Colors.brown),
        Container(
            width: 250,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: const Color(0xFFB7EDFF),
                border: Border.all(color: Colors.blue, width: 3),
                borderRadius: BorderRadius.circular(18)),
            child: Text(
                !tared
                    ? '— g'
                    : placed
                        ? '${fmt(selected!.mass)} g'
                        : '0 g',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 32, fontWeight: FontWeight.bold))),
        Wrap(spacing: 8, children: [
          OutlinedButton(
              onPressed: placed ? null : () => setState(() => tared = true),
              child: const Text('TARE / ZERO')),
          OutlinedButton(
              onPressed: !tared ? null : () => setState(() => placed = true),
              child: Text(
                  tr('Place object', 'Ilagay ang bagay', 'Ibutang ang butang')))
        ]),
        Text(
            '${tared ? '✓' : '○'} TARE   ${placed ? '✓' : '○'} ${tr('Stable reading', 'Matatag na sukat', 'Stable nga sukod')}'),
        const SizedBox(height: 12),
        input(massField, tr('Record mass', 'Itala ang mass', 'Isulat ang mass'),
            'g')
      ]));
  Widget cylinder(double level, String label) => Column(children: [
        Text(label),
        Container(
            width: 115,
            height: 225,
            decoration: BoxDecoration(
                border: Border.all(color: Colors.blue, width: 3),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(20))),
            child: Stack(children: [
              Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      height: 205 * math.min(1, level / 500),
                      color: Colors.cyan.withValues(alpha: .55))),
              Positioned(
                  left: 3,
                  top: 4,
                  child: Column(
                      children: List.generate(
                          10,
                          (i) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('${500 - 50 * i}',
                                  style: const TextStyle(fontSize: 10)))))),
              if (label == tr('After', 'Pagkatapos', 'Pagkahuman') && submerged)
                Center(
                    child: Icon(selected!.icon, size: 38, color: Colors.brown)),
            ])),
        Text('${fmt(level)} mL',
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ]);
  Widget volume() => card(Column(children: [
        heading(tr('Measure Volume', 'Sukatin ang Volume', 'Sukda ang Volume')),
        Text(tr(
            'Read the bottom of each meniscus at eye level. Fully submerge floating objects with the virtual rod.',
            'Basahin ang ilalim ng meniscus sa antas ng mata.',
            'Basaha ang ubos sa meniscus sa lebel sa mata.')),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          cylinder(100, tr('Before', 'Bago', 'Sa wala pa')),
          cylinder(submerged ? finalReading : 100,
              tr('After', 'Pagkatapos', 'Pagkahuman'))
        ]),
        OutlinedButton(
            onPressed:
                submerged ? null : () => setState(() => submerged = true),
            child: Text(tr(
                'Submerge object', 'Ilubog ang bagay', 'Ilubog ang butang'))),
        if (submerged)
          Text(
              '${fmt(finalReading)} − 100 = ${fmt(selected!.volume)} mL = ${fmt(selected!.volume)} cm³'),
        const SizedBox(height: 12),
        input(beforeField,
            tr('Initial meniscus', 'Unang meniscus', 'Unang meniscus'), 'mL'),
        const SizedBox(height: 8),
        input(
            afterField,
            tr('Final meniscus', 'Huling meniscus', 'Katapusang meniscus'),
            'mL'),
        const SizedBox(height: 8),
        input(
            volumeField,
            tr('Displaced volume', 'Naitulak na volume', 'Naduso nga volume'),
            'cm³')
      ]));
  Widget calculator() => card(Column(children: [
        heading(tr('Calculate Average Density',
            'Kuwentahin ang Average Density', 'Kuwentaha ang Average Density')),
        Text(
            'ρ = m ÷ V     ${fmt(recordedMass!)} g ÷ ${fmt(recordedVolume!)} cm³'),
        const SizedBox(height: 12),
        Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: const Color(0xFFB5F4F5),
            child: Text('$lhs $operator $display',
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 26))),
        for (final row in <List<String>>[
          ['7', '8', '9', '÷'],
          ['4', '5', '6', '×'],
          ['1', '2', '3', '−'],
          ['0', '.', 'C', '+'],
          ['=']
        ])
          Row(children: [
            for (final key in row)
              Expanded(
                  child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: OutlinedButton(
                          onPressed: () => keyPress(key),
                          child:
                              Text(key, style: const TextStyle(fontSize: 21)))))
          ]),
        if (message != null) Text(message!)
      ]));
  Widget testing() => Column(children: [
        card(Column(children: [
          heading(tr('Select Fluid & Predict', 'Pumili ng Fluid at Hulaan',
              'Pagpili og Fluid ug Tagna')),
          Text('$objectName • ${fmt(selected!.density)} g/cm³'),
          for (final f in labFluids)
            ListTile(
                leading: Icon(
                    fluid == f
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: Colors.blue),
                title: Text(
                    '${local(f.names)} • ${f.density.toStringAsFixed(2)} g/cm³'),
                onTap: () => setState(() {
                      fluid = f;
                      prediction = null;
                      observed = null;
                      message = null;
                    })),
          Container(
              width: 260,
              height: 180,
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue, width: 4),
                  borderRadius: BorderRadius.circular(16)),
              child: Stack(children: [
                Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                        height: 125, color: fluid.color.withValues(alpha: .6))),
                AnimatedAlign(
                    duration: const Duration(milliseconds: 650),
                    alignment: observed == 'Sinks'
                        ? Alignment.bottomCenter
                        : observed == 'Suspended'
                            ? Alignment.center
                            : Alignment.topCenter,
                    child: Icon(selected!.icon, size: 57, color: Colors.brown))
              ])),
          const SizedBox(height: 12),
          Text(tr(
              'Will $objectName float, sink, or stay suspended?',
              'Lulutang, lulubog, o mananatiling nakasuspinde ang $objectName?',
              'Molutaw, molubog, o magpabiling nakasuspinde ang $objectName?')),
          Wrap(
              spacing: 6,
              children: ['Floats', 'Sinks', 'Suspended']
                  .map((v) => ChoiceChip(
                      label: Text(outcomeName(v)),
                      selected: prediction == v,
                      onSelected: (_) => setState(() {
                            prediction = v;
                            observed = null;
                            message = null;
                          })))
                  .toList()),
          if (observed != null)
            Text('${outcomeName(observed!)} • ${message ?? ''}'),
          Text(
              '${tests.length}/3 ${tr('fluids tested', 'fluid ang nasubukan', 'fluid ang nasulayan')}')
        ])),
        const SizedBox(height: 12),
        Row(children: [
          button(tr('TEST PREDICTION', 'SUBUKAN ANG HULA', 'SULAYI ANG TAGNA'),
              prediction == null || busy ? null : test)
        ]),
        const SizedBox(height: 10),
        Row(children: [
          button(tr('BACK', 'BALIK', 'BALIK'), back, secondary: true)
        ])
      ]);
  Widget results() => Column(children: [
        card(Column(children: [
          const Icon(Icons.check_circle, color: Colors.blue, size: 75),
          heading(tr('Density Lab Results', 'Resulta ng Density Lab',
              'Resulta sa Density Lab')),
          Text(
              '$objectName • ${fmt(recordedMass!)} g • ${fmt(recordedVolume!)} cm³'),
          Text(
              'ρ = ${fmt(recordedMass!)} ÷ ${fmt(recordedVolume!)} = ${fmt(selected!.density)} g/cm³'),
          const Divider(),
          for (final f in labFluids)
            ListTile(
                leading: Icon(Icons.water_drop, color: f.color),
                title: Text(
                    '${local(f.names)} • ${f.density.toStringAsFixed(2)} g/cm³'),
                subtitle: Text(
                    '${tr('Prediction', 'Hula', 'Tagna')}: ${outcomeName(tests[f.id]!['prediction'] as String)} • ${tr('Observed', 'Nakita', 'Naobserbahan')}: ${outcomeName(tests[f.id]!['observed'] as String)}'),
                trailing: Icon(
                    tests[f.id]!['prediction_correct'] == true
                        ? Icons.check_circle
                        : Icons.info,
                    color: tests[f.id]!['prediction_correct'] == true
                        ? Colors.green
                        : Colors.orange)),
          Text(tr(
              'An object floats when its density is lower than the fluid density.',
              'Lulutang ang bagay kung mas mababa ang density nito kaysa sa fluid.',
              'Molutaw ang butang kon mas ubos ang density niini kaysa sa fluid.'))
        ])),
        const SizedBox(height: 14),
        Row(children: [
          button(tr('RETRY ACTIVITY', 'ULITIN', 'USBAHA'), reset,
              secondary: true),
          const SizedBox(width: 8),
          button(tr('CONTINUE', 'MAGPATULOY', 'PADAYON'),
              () => Navigator.pop(context))
        ])
      ]);
  @override
  Widget build(BuildContext context) => Scaffold(
          body: Stack(fit: StackFit.expand, children: [
        Image.asset(
            widget.state.lightMode
                ? 'assets/images/sessions_light_background.png'
                : 'assets/images/sessions_dark_background.png',
            fit: BoxFit.cover),
        SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 650),
                    child: Column(children: [
                      Row(children: [
                        IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back, size: 30)),
                        const Spacer(),
                        Session4LanguagePicker(
                            value: widget.state.languageCode,
                            dark:
                                Theme.of(context).brightness == Brightness.dark,
                            onChanged: (v) async {
                              await widget.state.setLanguage(v);
                              if (mounted) setState(() {});
                            })
                      ]),
                      Expanded(
                          child: ListView(
                              padding: const EdgeInsets.all(14),
                              children: [
                            Row(children: [
                              Image.asset(
                                  'assets/images/Golden star scientist mascot with goggles-8.png',
                                  width: 75,
                                  height: 85),
                              Expanded(
                                  child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                          color: const Color(0xFF006BB1),
                                          borderRadius:
                                              BorderRadius.circular(25)),
                                      child: const Text('SESSION 4 • ACTUALIZE',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold))))
                            ]),
                            Center(
                                child: Text(
                                    complete
                                        ? tr('ACTIVITY COMPLETE • 5/5',
                                            'KUMPLETO • 5/5', 'NAHUMAN • 5/5')
                                        : '${tr('Step', 'Hakbang', 'Lakang')} ${step + 1}/5',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 19))),
                            Center(
                                child: Text(
                                    tr(
                                        'Measure, Calculate & Test',
                                        'Sukatin, Kuwentahin at Subukan',
                                        'Sukda, Kuwentaha ug Sulayi'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF06145C)))),
                            const SizedBox(height: 8),
                            Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: const Color(0xFF0078B9),
                                    borderRadius: BorderRadius.circular(20)),
                                child: Text(
                                    tr(
                                        'VIRTUAL LAB • Measure, Calculate, and Test Across Fluids',
                                        "VIRTUAL LABORATORYO • Sukatin, Kuwentahin, at Subukan sa Iba't Ibang Fluid",
                                        'VIRTUAL LABORATORYO • Sukda, Kuwentaha, ug Sulayi sa Lain-laing Fluid'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold))),
                            const SizedBox(height: 14),
                            if (complete)
                              results()
                            else if (step == 0)
                              selection()
                            else if (step == 1)
                              mass()
                            else if (step == 2)
                              volume()
                            else if (step == 3)
                              calculator()
                            else
                              testing(),
                            if (message != null && step != 3 && step != 4)
                              Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Text(message!,
                                      style: const TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold))),
                            if (!complete && step < 4)
                              Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Row(children: [
                                    button(
                                        step == 0
                                            ? tr('RESET', 'I-RESET', 'I-RESET')
                                            : tr('BACK', 'BALIK', 'BALIK'),
                                        step == 0 ? reset : back,
                                        secondary: true),
                                    const SizedBox(width: 8),
                                    button(
                                        switch (step) {
                                          0 => tr('CONFIRM SELECTION',
                                              'KUMPIRMAHIN', 'KUMPIRMAHA'),
                                          1 => tr(
                                              'SAVE MASS & NEXT',
                                              'I-SAVE ANG MASS',
                                              'I-SAVE ANG MASS'),
                                          2 => tr(
                                              'SAVE VOLUME & NEXT',
                                              'I-SAVE ANG VOLUME',
                                              'I-SAVE ANG VOLUME'),
                                          _ => tr(
                                              'SAVE DENSITY & NEXT',
                                              'I-SAVE ANG DENSITY',
                                              'I-SAVE ANG DENSITY')
                                        },
                                        switch (step) {
                                          0 =>
                                            selected == null ? null : advance,
                                          1 => !placed ? null : saveMass,
                                          2 => !submerged ? null : saveVolume,
                                          _ => recordedDensity == null
                                              ? null
                                              : advance
                                        })
                                  ]))
                          ]))
                    ]))))
      ]));
}
