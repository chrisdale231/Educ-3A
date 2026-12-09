import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../services/app_state.dart';
import 'fluid_ui.dart';
import 'session_access_gate.dart';
import 'session_physics.dart';
import 'session_stage_progress.dart';

/// Local interactive models. The learner chooses measurements; saved rows record
/// their actual control values and predictions, never sample results.
class SessionLabScreen extends StatefulWidget {
  const SessionLabScreen(
      {super.key,
      required this.sessionNumber,
      required this.actualize,
      required this.state,
      this.nextStage});
  final int sessionNumber;
  final bool actualize;
  final AppState state;
  final Widget? nextStage;
  @override
  State<SessionLabScreen> createState() => _SessionLabScreenState();
}

class _SessionLabScreenState extends State<SessionLabScreen> {
  static const fluids = <String, double>{
    'Gasoline': .70,
    'Rubbing alcohol': .79,
    'Cooking oil': .92,
    'Pure water': 1.00,
    'Seawater': 1.03,
  };
  final mass = TextEditingController(text: '80');
  final volume = TextEditingController(text: '100');
  final initial = TextEditingController(text: '100');
  final finalLevel = TextEditingController(text: '120');
  final cubeSide = TextEditingController(text: '4');
  final calculatedDensity = TextEditingController();
  final dependent = TextEditingController();
  final hypothesis = TextEditingController();
  final controls = TextEditingController();
  final procedure = TextEditingController();
  final evaluation = TextEditingController();
  String fluid = 'Pure water';
  String object = 'Cube';
  String measurementMethod = 'Graduated cylinder';
  String shape = 'Solid';
  String changedVariable = 'Mass';
  String prediction = 'Floats';
  bool balanceTared = false;
  bool meniscusChecked = false;
  bool sameFluidChecked = false;
  bool sameContainerChecked = false;
  bool sameMethodChecked = false;
  String? result;
  String? error;
  List<Map<String, dynamic>> trials = [];
  bool busy = false;
  bool completed = false;
  int investigationTask = 0;

  static const sixTasks = <List<String>>[
    [
      'Choose whether to investigate the effect of mass or volume.',
      'Piliin kung mass o volume ang iimbestigahan.',
      'Pilion kung mass ba o volume ang imbestigaran.'
    ],
    [
      'Identify the independent variable and answer the question. What happens to the floating condition of an object when we change its [mass / volume]?',
      'Tukuyin ang independent variable at sagutin: Ano ang mangyayari sa floating condition ng isang object kapag binago ang [mass / volume] nito?',
      'Ilhon ang independent variable ug tubagon: Unsa ang mahitabo sa floating condition sa usa ka object kon usbon nato ang [mass / volume] niini?'
    ],
    [
      'Identify the dependent variable and at least two controlled variables.',
      'Tukuyin ang dependent variable at hindi bababa sa dalawang controlled variables.',
      'Ilhon ang dependent variable ug labing menos duha ka controlled variables.'
    ],
    [
      'Describe the steps needed to conduct a fair test.',
      'Ilarawan ang mga hakbang para maisagawa ang fair test.',
      'Ihulagway ang mga lakang aron mahimo ang fair test.'
    ],
    [
      'Observe and record the floating condition.',
      'Obserbahan at itala ang floating condition.',
      'Obserbahan ug irekord ang floating condition.'
    ]
  ];

  String get language => widget.state.languageCode;
  String localized(List<String> text) => language == 'tl'
      ? text[1]
      : language == 'ceb'
          ? text[2]
          : text[0];
  String tr(String en, String tl, String ceb) => language == 'tl'
      ? tl
      : language == 'ceb'
          ? ceb
          : en;
  String _display(String value) => switch (value) {
        'Floats' => tr('Floats', 'Lumulutang', 'Molutaw'),
        'Sinks' => tr('Sinks', 'Lumulubog', 'Molubog'),
        'Suspended' =>
          tr('Suspended', 'Nakasuspinde', 'Nagpabiling nakasuspinde'),
        'Pure water' => tr('Pure water', 'Purong tubig', 'Puro nga tubig'),
        'Seawater' => tr('Seawater', 'Tubig-dagat', 'Tubig-dagat'),
        'Cooking oil' => tr('Cooking oil', 'Mantika', 'Mantika'),
        'Gasoline' => tr('Gasoline', 'Gasolina', 'Gasolina'),
        'Rubbing alcohol' =>
          tr('Rubbing alcohol', 'Rubbing alcohol', 'Rubbing alcohol'),
        'Mass' => tr('Mass', 'Mass', 'Mass'),
        'Volume' => tr('Volume', 'Volume', 'Volume'),
        'Shape' => tr('Shape', 'Hugis', 'Porma'),
        'Solid' => tr('Solid', 'Solid', 'Solid'),
        'Hollow boat' =>
          tr('Hollow boat', 'Hungkag na bangka', 'Haw-ang nga sakayan'),
        'Wooden block' => tr('Wooden block', 'Blokeng kahoy', 'Bloke sa kahoy'),
        'Rubber duck' => tr('Rubber duck', 'Gomang pato', 'Gomang itik'),
        'Marble' => tr('Marble', 'Marmol', 'Marmol'),
        'Plastic bottle' =>
          tr('Plastic bottle', 'Boteng plastik', 'Boteng plastik'),
        'Metal ball' => tr('Metal ball', 'Bolang metal', 'Bolang metal'),
        'Modeling clay' => tr('Modeling clay', 'Luwad', 'Lapok panghulma'),
        'Cube' => tr('Cube', 'Kubo', 'Kubo'),
        'Cylinder' => tr('Cylinder', 'Silindro', 'Silindro'),
        'Irregular rock' =>
          tr('Irregular rock', 'Batong di-pantay', 'Bato nga dili regular'),
        'Floating object' =>
          tr('Floating object', 'Lumulutang na bagay', 'Butang nga molutaw'),
        'Graduated cylinder' => tr('Graduated cylinder', 'Silindrong may sukat',
            'Silindro nga adunay sukod'),
        'Overflow vessel' => tr('Overflow vessel', 'Eureka can', 'Eureka can'),
        'Ruler (cube)' => tr('Ruler (cube)', 'Ruler (kubo)', 'Ruler (kubo)'),
        _ => value,
      };
  String get key =>
      'session_${widget.sessionNumber}_${widget.actualize ? 'actualize' : 'evoke'}_trials';

  @override
  void initState() {
    super.initState();
    object = widget.sessionNumber == 2 ? 'Cube' : 'Wooden block';
    _load();
    widget.state.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(key) ?? [];
    final stages = await SessionStageProgress.load(widget.sessionNumber);
    if (mounted) {
      setState(() {
        trials = saved
            .map((e) => Map<String, dynamic>.from(jsonDecode(e) as Map))
            .toList();
        completed = stages[widget.actualize ? 'actualize' : 'evoke'] == true;
        if (widget.sessionNumber == 6 && widget.actualize) {
          investigationTask =
              (prefs.getInt('session_6_actualize_task') ?? 0).clamp(0, 4);
          hypothesis.text =
              prefs.getString('session_6_actualize_hypothesis') ?? '';
          dependent.text =
              prefs.getString('session_6_actualize_dependent') ?? '';
          controls.text = prefs.getString('session_6_actualize_controls') ?? '';
          procedure.text =
              prefs.getString('session_6_actualize_procedure') ?? '';
          evaluation.text =
              prefs.getString('session_6_actualize_evaluation') ?? '';
        } else if (widget.sessionNumber == 6) {
          changedVariable = prefs.getString('session_6_evoke_focus') ?? 'Mass';
          dependent.text = prefs.getString('session_6_evoke_dependent') ?? '';
          controls.text = prefs.getString('session_6_evoke_controls') ?? '';
          hypothesis.text = prefs.getString('session_6_evoke_prediction') ?? '';
          evaluation.text =
              prefs.getString('session_6_evoke_improvement') ?? '';
          sameFluidChecked =
              prefs.getBool('session_6_evoke_same_fluid') ?? false;
          sameContainerChecked =
              prefs.getBool('session_6_evoke_same_container') ?? false;
          sameMethodChecked =
              prefs.getBool('session_6_evoke_same_method') ?? false;
        }
      });
    }
  }

  Future<void> _nextInvestigationTask() async {
    final invalid = switch (investigationTask) {
      1 => hypothesis.text.trim().isEmpty,
      2 => dependent.text.trim().isEmpty ||
          controls.text.split(',').where((x) => x.trim().isNotEmpty).length < 2,
      3 => procedure.text.trim().isEmpty || evaluation.text.trim().isEmpty,
      _ => false,
    };
    if (invalid) {
      setState(() => error = tr(
          'Complete this task before continuing.',
          'Kumpletuhin muna ang gawaing ito bago magpatuloy.',
          'Humanon una kini nga buluhaton sa dili pa mopadayon.'));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString('session_6_actualize_hypothesis', hypothesis.text.trim()),
      prefs.setString('session_6_actualize_dependent', dependent.text.trim()),
      prefs.setString('session_6_actualize_controls', controls.text.trim()),
      prefs.setString('session_6_actualize_procedure', procedure.text.trim()),
      prefs.setString('session_6_actualize_evaluation', evaluation.text.trim()),
      prefs.setInt('session_6_actualize_task', investigationTask + 1),
    ]);
    if (mounted) {
      setState(() {
        investigationTask++;
        error = null;
      });
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    mass.dispose();
    volume.dispose();
    initial.dispose();
    finalLevel.dispose();
    cubeSide.dispose();
    calculatedDensity.dispose();
    dependent.dispose();
    hypothesis.dispose();
    controls.dispose();
    procedure.dispose();
    evaluation.dispose();
    super.dispose();
  }

  void _reset() {
    mass.text = '80';
    volume.text = '100';
    initial.text = '100';
    finalLevel.text = '120';
    cubeSide.text = '4';
    calculatedDensity.clear();
    if (widget.sessionNumber == 6 && !widget.actualize) {
      dependent.clear();
      controls.clear();
      hypothesis.clear();
      evaluation.clear();
    }
    setState(() {
      fluid = 'Pure water';
      object = widget.sessionNumber == 2 ? 'Cube' : 'Wooden block';
      measurementMethod = 'Graduated cylinder';
      shape = 'Solid';
      changedVariable = 'Mass';
      prediction = 'Floats';
      balanceTared = false;
      meniscusChecked = false;
      sameFluidChecked = false;
      sameContainerChecked = false;
      sameMethodChecked = false;
      result = null;
      error = null;
    });
  }

  Future<void> _test() async {
    if (busy) return;
    if (widget.sessionNumber == 6 &&
        !widget.actualize &&
        (dependent.text.trim().isEmpty ||
            controls.text.split(',').where((x) => x.trim().isNotEmpty).length <
                2 ||
            hypothesis.text.trim().isEmpty ||
            evaluation.text.trim().isEmpty ||
            !sameFluidChecked ||
            !sameContainerChecked ||
            !sameMethodChecked)) {
      setState(() => error = tr(
          'Identify the dependent variable and two controls, complete the fair-test checklist, then record a prediction and improvement.',
          'Tukuyin ang dependent variable at dalawang control, kumpletuhin ang fair-test checklist, saka itala ang hula at pagpapabuti.',
          'Ilhon ang dependent variable ug duha ka control, humanon ang fair-test checklist, dayon irekord ang panagna ug pagpaayo.'));
      return;
    }
    if (widget.sessionNumber == 6 &&
        widget.actualize &&
        investigationTask < 4) {
      setState(() => error = tr(
          'Complete the investigation planning tasks before testing.',
          'Kumpletuhin muna ang mga gawain sa pagpaplano bago sumubok.',
          'Humanon una ang mga buluhaton sa pagplano sa dili pa mosulay.'));
      return;
    }
    final m = double.tryParse(mass.text.trim());
    double? v = double.tryParse(volume.text.trim());
    final side = double.tryParse(cubeSide.text.trim());
    if (widget.sessionNumber == 2 && measurementMethod == 'Ruler (cube)') {
      if (object != 'Cube' || side == null || !side.isFinite || side <= 0) {
        setState(() => error = tr(
            'Choose the cube and enter a positive side length.',
            'Piliin ang kubo at maglagay ng positibong haba ng gilid.',
            'Pilia ang kubo ug isulod ang positibong gitas-on sa kilid.'));
        return;
      }
      v = side * side * side;
      volume.text = v.toStringAsFixed(2);
    }
    final vi = double.tryParse(initial.text.trim());
    final vf = double.tryParse(finalLevel.text.trim());
    if (widget.sessionNumber == 4 && widget.actualize) {
      if (vi == null ||
          vf == null ||
          !vi.isFinite ||
          !vf.isFinite ||
          vi < 0 ||
          vf <= vi ||
          vf > 250 ||
          !meniscusChecked) {
        setState(() => error = tr(
            'Read the bottom of the meniscus at eye level. Enter valid initial and final levels within 250 mL, then confirm the reading.',
            'Basahin ang ibaba ng meniscus sa lebel ng mata. Ilagay ang wastong una at huling antas hanggang 250 mL at kumpirmahin ang basa.',
            'Basaha ang ubos sa meniscus sa lebel sa mata. Isulod ang hustong una ug kataposang lebel hangtod 250 mL ug kumpirmahi ang pagbasa.'));
        return;
      }
      v = vf - vi;
      volume.text = v.toStringAsFixed(2);
    }
    if (m == null ||
        v == null ||
        vi == null ||
        vf == null ||
        !m.isFinite ||
        !v.isFinite ||
        !vi.isFinite ||
        !vf.isFinite ||
        m <= 0 ||
        v <= 0 ||
        vi < 0 ||
        vf < vi ||
        (widget.sessionNumber == 2 &&
            measurementMethod == 'Overflow vessel' &&
            vf <= 0) ||
        m > 100000 ||
        v > 100000 ||
        vf > 100000) {
      setState(() => error = tr(
          'Enter valid positive measurements; final level must be at least the initial level.',
          'Maglagay ng wastong positibong sukat; hindi dapat mas mababa ang huling antas.',
          'Isulod ang hustong positibong sukod; dili mahimong mas ubos ang kataposang lebel.'));
      return;
    }
    // The volume field is the material volume. A hollow boat spreads that
    // material around a larger air-filled envelope; its average density uses
    // the envelope volume, while its mass remains unchanged.
    final envelopeVolume = shape == 'Hollow boat' ? v * 2.5 : v;
    final rho = SessionPhysics.density(m, envelopeVolume);
    if (widget.sessionNumber == 4 && widget.actualize) {
      final entered = double.tryParse(calculatedDensity.text.trim());
      if (entered == null ||
          !entered.isFinite ||
          (entered - rho).abs() > .015) {
        setState(() => error = tr(
            'Use the calculator: density = mass ÷ displaced volume. Check your answer in g/cm³.',
            'Gamitin ang calculator: density = mass ÷ nailipat na volume. Suriin ang sagot sa g/cm³.',
            'Gamita ang calculator: density = mass ÷ nabalhin nga volume. Susiha ang tubag sa g/cm³.'));
        return;
      }
    }
    final fluidRho = fluids[fluid]!;
    final behavior = SessionPhysics.behavior(rho, fluidRho);
    final fraction = SessionPhysics.submergedFraction(rho, fluidRho);
    final modeledDisplaced = envelopeVolume * fraction;
    final displaced = widget.sessionNumber == 2
        ? measurementMethod == 'Ruler (cube)'
            ? modeledDisplaced
            : measurementMethod == 'Overflow vessel'
                ? vf
                : widget.actualize
                    ? SessionPhysics.displacedVolume(vi, vf)
                    : modeledDisplaced
        : widget.sessionNumber == 4 && widget.actualize
            ? SessionPhysics.displacedVolume(vi, vf)
            : modeledDisplaced;
    if (widget.sessionNumber == 2 &&
        (widget.actualize || measurementMethod == 'Overflow vessel') &&
        measurementMethod != 'Ruler (cube)' &&
        displaced > v) {
      setState(() => error = tr(
          'The measured displaced volume cannot exceed the object volume. Check both meniscus readings.',
          'Hindi maaaring lumampas sa volume ng bagay ang nailipat na likido. Suriin ang mga basa sa meniscus.',
          'Dili mahimong molapas sa volume sa butang ang napalhing likido. Susiha ang mga basa sa meniscus.'));
      return;
    }
    if (widget.sessionNumber == 2 &&
        measurementMethod != 'Ruler (cube)' &&
        (measurementMethod == 'Overflow vessel'
            ? displaced > 250
            : vi + displaced > 250 || widget.actualize && vf > 250)) {
      setState(() => error = tr(
          'This graduated cylinder holds 250 mL. Use a smaller object or a lower initial level.',
          '250 mL lamang ang kapasidad ng silindro. Gumamit ng mas maliit na bagay o mas mababang unang antas.',
          '250 mL ra ang kapasidad sa silindro. Gamit og mas gamay nga butang o mas ubos nga unang lebel.'));
      return;
    }
    if (widget.sessionNumber == 4 && widget.actualize && !balanceTared) {
      setState(() => error = tr(
          'Tare the balance before recording a measurement.',
          'I-tare muna ang timbangan bago magtala ng sukat.',
          'I-tare una ang timbangan sa dili pa magrekord og sukod.'));
      return;
    }
    if (widget.sessionNumber == 4 && !widget.actualize && trials.isNotEmpty) {
      final previous = trials.last;
      final changes = <String>[
        if ((previous['mass_g'] as num).toDouble() != m) 'Mass',
        if ((previous['volume_cm3'] as num).toDouble() != v) 'Volume',
        if (previous['fluid'] != fluid) 'Fluid',
      ];
      if (previous['object'] != object ||
          changes.length != 1 ||
          changes.single != changedVariable) {
        setState(() => error = tr(
            'Change only the selected variable. Keep the object and other values fixed.',
            'Ang napiling variable lamang ang baguhin. Panatilihin ang bagay at ibang sukat.',
            'Ang napiling variable ra ang usba. Ipabilin ang butang ug uban pang sukod.'));
        return;
      }
    }
    if ((widget.sessionNumber == 5 || widget.sessionNumber == 6) &&
        trials.isNotEmpty) {
      // Session 5 asks for three independent comparisons against one baseline.
      // Session 6 instead asks learners to vary one factor between trials.
      final previous = widget.sessionNumber == 5 ? trials.first : trials.last;
      final changed = <String>[
        if ((previous['mass_g'] as num).toDouble() != m) 'Mass',
        if ((previous['volume_cm3'] as num).toDouble() != v) 'Volume',
        if (previous['shape'] != shape) 'Shape',
      ];
      if (previous['fluid'] != fluid ||
          previous['object'] != object ||
          changed.length != 1 ||
          changed.singleOrNull != changedVariable) {
        setState(() => error = tr(
            'For a fair test, change only the selected variable and keep the fluid the same.',
            'Para sa fair test, ang napiling variable lamang ang baguhin at panatilihing pareho ang likido.',
            'Para sa fair test, ang napiling variable ra ang usba ug ipabiling pareho ang likido.'));
        return;
      }
    }
    if (widget.sessionNumber == 5 &&
        widget.actualize &&
        trials
            .skip(1)
            .any((trial) => trial['changed_variable'] == changedVariable)) {
      setState(() => error = tr(
          'That comparison is already recorded. Choose a remaining variable.',
          'Naitala na ang paghahambing na iyon. Pumili ng ibang variable.',
          'Narekord na kana nga pagtandi. Pilia ang nahibiling variable.'));
      return;
    }
    if (widget.sessionNumber == 6 &&
        widget.actualize &&
        (dependent.text.trim().isEmpty ||
            controls.text.split(',').where((x) => x.trim().isNotEmpty).length <
                2 ||
            procedure.text.trim().isEmpty ||
            evaluation.text.trim().isEmpty)) {
      setState(() => error = tr(
          'Describe the dependent variable, at least two controlled variables (comma-separated), procedure, and evaluation.',
          'Ilarawan ang dependent variable, dalawang controlled variables (paghiwalayin ng kuwit), procedure, at evaluation.',
          'Ihulagway ang dependent variable, duha ka controlled variables (bulaga og kuwit), procedure, ug evaluation.'));
      return;
    }
    if (widget.sessionNumber == 2 &&
        !widget.actualize &&
        measurementMethod == 'Graduated cylinder') {
      finalLevel.text = (vi + displaced).toStringAsFixed(2);
    }
    final force = SessionPhysics.buoyantForce(fluidRho, displaced);
    final observation = <String, dynamic>{
      'trial_id': const Uuid().v4(),
      'time': DateTime.now().toUtc().toIso8601String(),
      'object': object,
      if (widget.sessionNumber == 2 || widget.sessionNumber == 4)
        'measurement_method': measurementMethod,
      if (widget.sessionNumber == 2 && measurementMethod == 'Ruler (cube)')
        'cube_side_cm': side,
      'shape': shape,
      'changed_variable': changedVariable,
      'mass_g': m,
      'volume_cm3': v,
      'envelope_volume_cm3': envelopeVolume,
      'initial_ml': vi,
      'final_ml': widget.sessionNumber == 2 &&
              !widget.actualize &&
              measurementMethod == 'Graduated cylinder'
          ? vi + displaced
          : vf,
      'fluid': fluid,
      'fluid_density_g_cm3': fluidRho,
      'prediction': prediction,
      'observed': behavior,
      'displaced_cm3': displaced,
      if (widget.sessionNumber == 4 && widget.actualize)
        'calculated_density_g_cm3': rho,
      'buoyant_force_n': force,
      if (widget.sessionNumber == 6) ...{
        'independent_variable': changedVariable,
        'hypothesis': hypothesis.text.trim(),
        'dependent_variable': dependent.text.trim(),
        'controlled_variables': controls.text.trim(),
        'procedure': procedure.text.trim(),
        'evaluation': evaluation.text.trim(),
        if (!widget.actualize)
          'fair_test_checklist': {
            'same_fluid': sameFluidChecked,
            'same_container': sameContainerChecked,
            'same_method': sameMethodChecked,
          },
      },
    };
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      if (widget.sessionNumber == 6 && !widget.actualize) {
        await Future.wait([
          prefs.setString('session_6_evoke_focus', changedVariable),
          prefs.setString('session_6_evoke_dependent', dependent.text.trim()),
          prefs.setString('session_6_evoke_controls', controls.text.trim()),
          prefs.setString('session_6_evoke_prediction', hypothesis.text.trim()),
          prefs.setString(
              'session_6_evoke_improvement', evaluation.text.trim()),
          prefs.setBool('session_6_evoke_same_fluid', sameFluidChecked),
          prefs.setBool('session_6_evoke_same_container', sameContainerChecked),
          prefs.setBool('session_6_evoke_same_method', sameMethodChecked),
        ]);
      }
      final next = [...trials, observation];
      await prefs.setStringList(key, next.map(jsonEncode).toList());
      await widget.state.recordSimulationTrial(widget.sessionNumber,
          widget.actualize ? 'ACTUALIZE' : 'EVOKE', observation);
      final completed = widget.sessionNumber == 4 && !widget.actualize
          ? next.length >= 2
          : widget.sessionNumber == 5 && !widget.actualize
              ? next.length >= 2
              : !widget.actualize ||
                  switch (widget.sessionNumber) {
                    2 => next.map((x) => x['object']).toSet().length >= 2,
                    5 => next.length >= 4 &&
                        {'Mass', 'Volume', 'Shape'}.every((kind) => next
                            .skip(1)
                            .any((trial) => trial['changed_variable'] == kind)),
                    _ => next.length >= 2,
                  };
      if (completed) {
        await SessionStageProgress.complete(
            widget.sessionNumber, widget.actualize ? 'actualize' : 'evoke',
            state: widget.state);
      }
      if (mounted) {
        setState(() {
          trials = next;
          result = behavior;
          this.completed = completed;
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(widget.sessionNumber)) {
      return lockedSessionScreen(context, widget.sessionNumber,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    final stage = widget.actualize ? 'ACTUALIZE' : 'EVOKE';
    final m = double.tryParse(mass.text) ?? 0;
    final enteredVolume = double.tryParse(volume.text) ?? 0;
    final initialReading = double.tryParse(initial.text);
    final finalReading = double.tryParse(finalLevel.text);
    final measuredVolume = widget.sessionNumber == 4 &&
            widget.actualize &&
            initialReading != null &&
            finalReading != null &&
            finalReading > initialReading
        ? finalReading - initialReading
        : enteredVolume;
    final v = measuredVolume;
    final rho =
        m > 0 && v > 0 ? m / (shape == 'Hollow boat' ? v * 2.5 : v) : null;
    return Scaffold(
      appBar: AppBar(
          title: Text('SESSION ${widget.sessionNumber} - $stage'),
          actions: [
            DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                    value: language,
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'tl', child: Text('Tagalog')),
                      DropdownMenuItem(value: 'ceb', child: Text('Bisaya'))
                    ],
                    onChanged: (value) {
                      if (value != null) widget.state.setLanguage(value);
                    })),
            const SizedBox(width: 8),
          ]),
      body: FluidBackdrop(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          if (widget.sessionNumber == 4 && widget.actualize) ...[
            FluidCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        tr(
                            'Virtual Lab — 5 investigation steps',
                            'Virtual Lab — 5 hakbang sa pagsisiyasat',
                            'Virtual Lab — 5 ka lakang sa pagsusi'),
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                        value: [
                              true,
                              balanceTared,
                              meniscusChecked,
                              calculatedDensity.text.trim().isNotEmpty,
                              result != null,
                            ].where((done) => done).length /
                            5),
                    const SizedBox(height: 8),
                    Text(tr(
                        '1. Choose object   2. Tare balance   3. Read meniscus   4. Calculate density   5. Predict and test',
                        '1. Pumili ng bagay   2. I-tare ang timbangan   3. Basahin ang meniscus   4. Kuwentahin ang density   5. Hulaan at subukan',
                        '1. Pilia ang butang   2. I-tare ang timbangan   3. Basaha ang meniscus   4. Kuwentaha ang density   5. Panagna ug sulayi')),
                  ]),
            ),
            const SizedBox(height: 12),
          ],
          if (widget.sessionNumber == 5 && widget.actualize) ...[
            FluidCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      tr(
                          'Individual Guided Comparison Lab',
                          'Indibidwal na Gabay na Paghahambing',
                          'Indibidwal nga Giyahang Pagtandi'),
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(
                      '${tr('Recorded comparisons', 'Naitalang paghahambing', 'Narekord nga pagtandi')}: ${trials.isEmpty ? 0 : trials.length - 1} / 3'),
                  LinearProgressIndicator(
                      value: trials.isEmpty
                          ? 0
                          : ((trials.length - 1) / 3).clamp(0.0, 1.0)),
                  const SizedBox(height: 8),
                  Text(tr(
                      'Record a baseline, then test mass, volume, and shape independently.',
                      'Itala ang panimulang sukat, saka subukan nang magkahiwalay ang mass, volume, at hugis.',
                      'Irekord ang sinugdanang sukod, dayon sulayi nga bulag ang mass, volume, ug porma.')),
                  for (final kind in const ['Mass', 'Volume', 'Shape'])
                    Text(
                        '${trials.skip(1).any((trial) => trial['changed_variable'] == kind) ? '✓' : '○'} ${_display(kind)}'),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (widget.sessionNumber == 6 && widget.actualize) ...[
            FluidCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      '${tr('Investigation task', 'Gawain sa imbestigasyon', 'Buluhaton sa imbestigasyon')} ${investigationTask + 1} / 5',
                      style: Theme.of(context).textTheme.titleLarge),
                  LinearProgressIndicator(value: (investigationTask + 1) / 5),
                  const SizedBox(height: 8),
                  Text(localized(sixTasks[investigationTask])),
                  if (investigationTask == 1)
                    _textField(hypothesis,
                        tr('Your prediction', 'Iyong hula', 'Imong panagna')),
                  if (investigationTask == 2) ...[
                    _textField(
                        dependent,
                        tr('Dependent variable', 'Dependent variable',
                            'Dependent variable')),
                    _textField(
                        controls,
                        tr(
                            'Two controlled variables, separated by a comma',
                            'Dalawang controlled variables, paghiwalayin ng kuwit',
                            'Duha ka controlled variables, bulaga og kuwit')),
                  ],
                  if (investigationTask == 3) ...[
                    _textField(
                        procedure,
                        tr('Fair-test procedure', 'Pamamaraan ng fair test',
                            'Pamaagi sa fair test')),
                    _textField(
                        evaluation,
                        tr(
                            'Evaluate or improve the procedure',
                            'Suriin o pagbutihin ang pamamaraan',
                            'Susiha o pauswaga ang pamaagi')),
                  ],
                  if (investigationTask < 4)
                    FilledButton(
                        onPressed: _nextInvestigationTask,
                        child: Text(tr('Next task', 'Susunod na gawain',
                            'Sunod nga buluhaton'))),
                ])),
            const SizedBox(height: 12),
          ],
          if (widget.sessionNumber == 6 && !widget.actualize) ...[
            FluidCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                        'Interactive Floating Investigation Planner',
                        'Interactive na Plano ng Pagsisiyasat sa Paglutang',
                        'Interactive nga Plano sa Imbestigasyon sa Paglutaw'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  _choice(
                    tr('Investigation question', 'Tanong sa pagsisiyasat',
                        'Pangutana sa imbestigasyon'),
                    changedVariable,
                    const ['Mass', 'Volume'],
                    (value) => setState(() => changedVariable = value),
                  ),
                  Text(changedVariable == 'Mass'
                      ? tr(
                          'How does changing mass affect floating while volume stays the same?',
                          'Paano naaapektuhan ng pagbabago ng mass ang paglutang habang pareho ang volume?',
                          'Giunsa pag-apekto sa pag-usab sa mass ang paglutaw samtang pareho ang volume?')
                      : tr(
                          'How does changing volume affect floating while mass stays the same?',
                          'Paano naaapektuhan ng pagbabago ng volume ang paglutang habang pareho ang mass?',
                          'Giunsa pag-apekto sa pag-usab sa volume ang paglutaw samtang pareho ang mass?')),
                  const SizedBox(height: 8),
                  Text(
                      '${tr('Independent variable', 'Independent variable', 'Independent variable')}: ${_display(changedVariable)}'),
                  _textField(
                      dependent,
                      tr(
                          'Dependent variable to observe',
                          'Dependent variable na obserbahan',
                          'Dependent variable nga obserbahan')),
                  _textField(
                      controls,
                      tr(
                          'At least two controlled variables, separated by commas',
                          'Dalawang controlled variable, paghiwalayin ng kuwit',
                          'Duha ka controlled variable, bulaga og kuwit')),
                  Text(tr(
                      'Proposed procedure: place the object in water, change one measurement, then observe whether it floats or sinks. Which details must stay the same?',
                      'Iminungkahing pamamaraan: ilagay ang bagay sa tubig, baguhin ang isang sukat, at obserbahan kung lulutang o lulubog. Ano ang dapat manatiling pareho?',
                      'Gisugyot nga pamaagi: ibutang ang butang sa tubig, usba ang usa ka sukod, ug obserbahan kung molutaw o molubog. Unsa ang kinahanglan magpabiling pareho?')),
                  CheckboxListTile(
                    title: Text(tr(
                        'Keep the fluid the same',
                        'Panatilihing pareho ang likido',
                        'Ipabiling pareho ang likido')),
                    value: sameFluidChecked,
                    onChanged: (value) =>
                        setState(() => sameFluidChecked = value ?? false),
                  ),
                  CheckboxListTile(
                    title: Text(tr(
                        'Keep the container the same',
                        'Panatilihing pareho ang lalagyan',
                        'Ipabiling pareho ang sudlanan')),
                    value: sameContainerChecked,
                    onChanged: (value) =>
                        setState(() => sameContainerChecked = value ?? false),
                  ),
                  CheckboxListTile(
                    title: Text(tr(
                        'Measure and observe in the same way',
                        'Sukatin at obserbahan sa parehong paraan',
                        'Sukda ug obserbahi sa parehas nga paagi')),
                    value: sameMethodChecked,
                    onChanged: (value) =>
                        setState(() => sameMethodChecked = value ?? false),
                  ),
                  _textField(
                      hypothesis,
                      tr('Prediction and reason', 'Hula at dahilan',
                          'Panagna ug rason')),
                  _textField(
                      evaluation,
                      tr(
                          'Weakness and improvement to the procedure',
                          'Kahinaan at pagpapabuti ng pamamaraan',
                          'Kahuyang ug pagpaayo sa pamaagi')),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          FluidCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(_title(),
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(_instruction()),
                const SizedBox(height: 12),
                SizedBox(
                    height: 190,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _LabTankPainter(
                          density: rho ?? 0,
                          fluidDensity: fluids[fluid]!,
                          volume: v,
                          initial: double.tryParse(initial.text) ?? 0,
                          finalLevel: double.tryParse(finalLevel.text) ?? 0,
                          cylinder: widget.sessionNumber == 2,
                          showForces: widget.sessionNumber == 5),
                    )),
                const SizedBox(height: 12),
                if (widget.sessionNumber == 5 && rho != null) ...[
                  Text(
                      '${tr('Displaced fluid', 'Nailipat na likido', 'Nabalhin nga likido')}: ${(v * SessionPhysics.submergedFraction(rho, fluids[fluid]!)).toStringAsFixed(1)} cm³'),
                  Text(
                      'Fᵦ = ${SessionPhysics.buoyantForce(fluids[fluid]!, v * SessionPhysics.submergedFraction(rho, fluids[fluid]!)).toStringAsFixed(3)} N ↑'),
                  Text('W = ${(m * 9.81 / 1000).toStringAsFixed(3)} N ↓'),
                ],
                if (widget.sessionNumber == 2) ...[
                  _choice(
                      tr('Measurement method', 'Paraan ng pagsukat',
                          'Pamaagi sa pagsukod'),
                      measurementMethod,
                      const [
                        'Graduated cylinder',
                        'Overflow vessel',
                        'Ruler (cube)'
                      ], (x) {
                    setState(() {
                      measurementMethod = x;
                      initial.text = x == 'Graduated cylinder' ? '100' : '0';
                      finalLevel.text = x == 'Graduated cylinder' ? '120' : '0';
                    });
                  }),
                  _choice(
                      tr('Object', 'Bagay', 'Butang'),
                      object,
                      const [
                        'Cube',
                        'Cylinder',
                        'Irregular rock',
                        'Floating object'
                      ],
                      (x) => setState(() => object = x)),
                  Text(measurementMethod == 'Ruler (cube)'
                      ? tr(
                          'Measure one side of the cube. Its geometric volume is side × side × side in cm³.',
                          'Sukatin ang isang gilid ng kubo. Ang volume nito ay gilid × gilid × gilid sa cm³.',
                          'Sukda ang usa ka kilid sa kubo. Ang volume niini kay kilid × kilid × kilid sa cm³.')
                      : measurementMethod == 'Overflow vessel'
                          ? tr(
                              'Collect the overflow in a graduated cylinder; the collected mL equals the displaced cm³.',
                              'Ipunin ang umapaw na tubig sa silindro; ang nakolektang mL ay katumbas ng nailipat na cm³.',
                              'Tigoma ang miapaw nga tubig sa silindro; ang natigom nga mL katumbas sa napalhing cm³.')
                          : tr(
                              'Read the bottom of the meniscus at eye level. 1 cm³ = 1 mL.',
                              'Basahin ang ibaba ng meniscus sa lebel ng mata. 1 cm³ = 1 mL.',
                              'Basaha ang ubos sa meniscus sa lebel sa mata. 1 cm³ = 1 mL.')),
                  if (measurementMethod == 'Ruler (cube)')
                    _field(
                        cubeSide,
                        tr('Cube side (cm)', 'Gilid ng kubo (cm)',
                            'Kilid sa kubo (cm)')),
                  if (measurementMethod == 'Graduated cylinder')
                    _field(
                        initial,
                        tr('Initial level (mL)', 'Unang antas (mL)',
                            'Unang lebel (mL)')),
                  if (measurementMethod != 'Ruler (cube)')
                    _field(
                        finalLevel,
                        measurementMethod == 'Overflow vessel'
                            ? tr(
                                'Collected overflow (mL)',
                                'Nakolektang umapaw (mL)',
                                'Natikom nga miapaw (mL)')
                            : tr('Final level (mL)', 'Huling antas (mL)',
                                'Kataposang lebel (mL)')),
                ] else ...[
                  if (widget.sessionNumber == 4)
                    _choice(
                        tr('Object', 'Bagay', 'Butang'),
                        object,
                        const [
                          'Wooden block',
                          'Rubber duck',
                          'Marble',
                          'Cube',
                          'Plastic bottle'
                        ],
                        (x) => setState(() => object = x)),
                  if (widget.sessionNumber == 4 && !widget.actualize)
                    _choice(
                        tr('Change one variable', 'Baguhin ang isang variable',
                            'Usba ang usa ka variable'),
                        changedVariable,
                        const ['Mass', 'Volume', 'Fluid'],
                        (x) => setState(() => changedVariable = x)),
                  if (widget.sessionNumber == 5 || widget.sessionNumber == 6)
                    _choice(
                        tr('Object', 'Bagay', 'Butang'),
                        object,
                        widget.sessionNumber == 5
                            ? const [
                                'Wooden block',
                                'Plastic bottle',
                                'Transparent container',
                                'Weights/Coins',
                                'Metal ball',
                                'Modeling clay'
                              ]
                            : const [
                                'Wooden block',
                                'Plastic bottle',
                                'Container',
                                'Weights/Coins'
                              ],
                        (x) => setState(() => object = x)),
                  if (widget.sessionNumber == 5 || widget.sessionNumber == 6)
                    _choice(
                        tr('Change one variable', 'Baguhin ang isang variable',
                            'Usba ang usa ka variable'),
                        changedVariable,
                        widget.sessionNumber == 6
                            ? const ['Mass', 'Volume']
                            : const ['Mass', 'Volume', 'Shape'],
                        (x) => setState(() => changedVariable = x)),
                  if (widget.sessionNumber == 5 || widget.sessionNumber == 6)
                    _choice(
                        tr('Shape', 'Hugis', 'Porma'),
                        shape,
                        const ['Solid', 'Hollow boat'],
                        (x) => setState(() => shape = x)),
                  if (widget.sessionNumber == 5 || widget.sessionNumber == 6)
                    Text(tr(
                        'For a hollow boat, entered volume is material volume; the air-filled envelope is modeled as 2.5 times larger.',
                        'Para sa hungkag na bangka, ang inilagay na volume ay volume ng materyal; ang sobre na may hangin ay minomodelong 2.5 ulit na mas malaki.',
                        'Sa haw-ang nga sakayan, ang gisulod nga volume kay volume sa materyal; ang sobre nga adunay hangin gimodelo nga 2.5 ka pilo nga mas dako.')),
                ],
                _field(mass, tr('Mass (g)', 'Mass (g)', 'Mass (g)')),
                if (widget.sessionNumber == 4 && widget.actualize)
                  OutlinedButton.icon(
                    onPressed: () => setState(() => balanceTared = true),
                    icon: Icon(balanceTared ? Icons.check : Icons.scale),
                    label: Text(balanceTared
                        ? tr('Balance tared', 'Naka-tare ang timbangan',
                            'Na-tare ang timbangan')
                        : tr('Tare balance', 'I-tare ang timbangan',
                            'I-tare ang timbangan')),
                  ),
                if (!(widget.sessionNumber == 2 &&
                        measurementMethod == 'Ruler (cube)') &&
                    !(widget.sessionNumber == 4 && widget.actualize))
                  _field(volume,
                      tr('Volume (cm³)', 'Volume (cm³)', 'Volume (cm³)')),
                if (widget.sessionNumber == 4 && widget.actualize) ...[
                  Text(
                      '${tr('Measured volume', 'Nasusukat na volume', 'Nasukod nga volume')}: ${measuredVolume.toStringAsFixed(2)} cm³'),
                  Text(tr(
                      'Graduated cylinder: read the bottom of the meniscus at eye level. 1 mL = 1 cm³.',
                      'Silindrong may sukat: basahin ang ibaba ng meniscus sa lebel ng mata. 1 mL = 1 cm³.',
                      'Silindro nga adunay sukod: basaha ang ubos sa meniscus sa lebel sa mata. 1 mL = 1 cm³.')),
                  _field(
                      initial,
                      tr('Initial level (mL)', 'Unang antas (mL)',
                          'Unang lebel (mL)')),
                  _field(
                      finalLevel,
                      tr('Final level (mL)', 'Huling antas (mL)',
                          'Kataposang lebel (mL)')),
                  CheckboxListTile(
                    value: meniscusChecked,
                    onChanged: (value) =>
                        setState(() => meniscusChecked = value ?? false),
                    title: Text(tr(
                        'I checked the bottom of the meniscus',
                        'Sinuri ko ang ibaba ng meniscus',
                        'Gisusi nako ang ubos sa meniscus')),
                  ),
                  Text(tr(
                      'Digital calculator: mass ÷ (final − initial) = density',
                      'Digital calculator: mass ÷ (huli − una) = density',
                      'Digital calculator: mass ÷ (kataposan − una) = density')),
                  _field(
                      calculatedDensity,
                      tr(
                          'Calculated density (g/cm³)',
                          'Nakuwentang density (g/cm³)',
                          'Nakuwentang density (g/cm³)')),
                ],
                if (widget.sessionNumber == 4)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'ρ fluid (g/cm³): Gasoline 0.70 · Rubbing alcohol 0.79 · Cooking oil 0.92 · Pure water 1.00 · Seawater 1.03',
                    ),
                  ),
                _choice(tr('Fluid', 'Likido', 'Likido'), fluid,
                    fluids.keys.toList(), (x) => setState(() => fluid = x)),
                _choice(
                    tr('Prediction', 'Hula', 'Panagna'),
                    prediction,
                    const ['Floats', 'Sinks', 'Suspended'],
                    (x) => setState(() => prediction = x)),
                if (rho != null &&
                    !(widget.sessionNumber == 4 && widget.actualize))
                  Text(
                      'ρ = ${rho.toStringAsFixed(3)} g/cm³; ρ fluid = ${fluids[fluid]!.toStringAsFixed(2)} g/cm³'),
                if (error != null)
                  Text(error!, style: const TextStyle(color: Colors.red)),
                Row(children: [
                  Expanded(
                      child: OutlinedButton(
                          onPressed: _reset,
                          child: Text(tr('Reset', 'I-reset', 'I-reset')))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: FilledButton(
                          onPressed: busy ? null : _test,
                          child: Text(tr('Test and record', 'Subukan at itala',
                              'Sulayi ug irekord')))),
                ]),
              ])),
          if (completed && widget.nextStage != null) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                      builder: (_) => SessionAccessGate(
                          state: widget.state,
                          sessionNumber: widget.sessionNumber,
                          child: widget.nextStage!))),
              icon: const Icon(Icons.arrow_forward),
              label: Text(widget.actualize
                  ? tr('Continue to CONQUER', 'Magpatuloy sa CONQUER',
                      'Padayon sa CONQUER')
                  : tr('Continue to ACTUALIZE', 'Magpatuloy sa ACTUALIZE',
                      'Padayon sa ACTUALIZE')),
            ),
          ],
          if (result != null) ...[
            const SizedBox(height: 12),
            FluidCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      tr('Observed result', 'Naobserbahang resulta',
                          'Naobserbahang resulta'),
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(_display(result!)),
                  if (trials.last['measurement_method'] == 'Ruler (cube)')
                    Text(
                        'V = ${trials.last['cube_side_cm']} × ${trials.last['cube_side_cm']} × ${trials.last['cube_side_cm']} = ${trials.last['volume_cm3']} cm³'),
                  Text(
                      'V displaced = ${(trials.last['displaced_cm3'] as num).toStringAsFixed(2)} cm³'),
                  Text(
                      'Fᵦ = ${(trials.last['buoyant_force_n'] as num).toStringAsFixed(3)} N'),
                  Text(
                      'W = ${((trials.last['mass_g'] as num) * 9.81 / 1000).toStringAsFixed(3)} N'),
                  Text(trials.last['prediction'] == result
                      ? tr('Prediction matched.', 'Tama ang hula.',
                          'Sakto ang panagna.')
                      : tr(
                          'Prediction differed. Compare the densities.',
                          'Iba ang resulta. Ihambing ang density.',
                          'Lahi ang resulta. Itandi ang density.')),
                ]))
          ],
          const SizedBox(height: 12),
          FluidCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                    '${tr('Saved trials', 'Naitalang pagsubok', 'Natipig nga pagsulay')}: ${trials.length}',
                    style: Theme.of(context).textTheme.titleLarge),
                for (var i = 0; i < trials.length; i++)
                  Text(
                      '${i + 1}. ${_display(trials[i]['object'].toString())} · ${trials[i]['mass_g']} g / ${trials[i]['volume_cm3']} cm³ · ${_display(trials[i]['fluid'].toString())} · ${_display(trials[i]['observed'].toString())}'),
              ])),
        ]),
      ))),
    );
  }

  String _title() => switch (widget.sessionNumber) {
        2 => widget.actualize
            ? 'Determine & Measure Volume'
            : 'Fluid Displacement',
        4 => widget.actualize
            ? 'Measure, Calculate, and Test Across Fluids'
            : 'Density Experiment Station',
        5 => widget.actualize
            ? 'Individual Guided Comparison Lab'
            : 'Guided Investigation — Volume, Shape & Mass',
        _ => widget.actualize
            ? 'Plan, Test, Observe, and Improve'
            : 'Interactive Floating Investigation Planner',
      };
  String _instruction() => switch (widget.sessionNumber) {
        2 => tr(
            'Choose an object, enter the initial and final meniscus readings, then test. Repeat with at least two objects.',
            'Pumili ng bagay, ilagay ang unang at huling basa sa meniscus, at subukan. Ulitin sa dalawang bagay.',
            'Pili og butang, isulod ang una ug kataposang basa sa meniscus, ug sulayi. Usba sa duha ka butang.'),
        4 => tr(
            'Measure mass and volume, choose a fluid, predict, and compare densities.',
            'Sukatin ang mass at volume, pumili ng likido, hulaan, at ihambing ang density.',
            'Sukda ang mass ug volume, pili og likido, panagna, ug itandi ang density.'),
        5 => widget.actualize
            ? tr(
                'Record a baseline, then run three comparisons. Change mass, volume, and shape once each, keeping the other factors and fluid fixed.',
                'Itala ang baseline, saka gumawa ng tatlong paghahambing. Baguhin ang mass, volume, at hugis nang paisa-isa.',
                'Irekord ang baseline, dayon paghimo og tulo ka pagtandi. Usba ang mass, volume, ug porma sa tagsa-tagsa.')
            : tr(
                'Change mass, volume, or shape and compare weight with buoyant force.',
                'Baguhin ang mass, volume, o hugis at ihambing ang bigat sa buoyant force.',
                'Usba ang mass, volume, o porma ug itandi ang kabug-aton sa buoyant force.'),
        _ => tr(
            'Change one variable at a time. Keep the fluid and test method constant.',
            'Baguhin ang isang variable kada pagsubok. Panatilihing pareho ang likido at paraan.',
            'Usba ang usa ka variable matag pagsulay. Ipabiling pareho ang likido ug pamaagi.'),
      };
  Widget _field(TextEditingController controller, String label) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
        onChanged: (_) => setState(() {}),
      ));
  Widget _textField(TextEditingController controller, String label) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        maxLines: 2,
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
      ));
  Widget _choice(String label, String value, List<String> values,
          ValueChanged<String> update) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: DropdownButtonFormField<String>(
            key: ValueKey('$label-$value'),
            initialValue: value,
            isExpanded: true,
            decoration: InputDecoration(
                labelText: label, border: const OutlineInputBorder()),
            items: [
              for (final item in values)
                DropdownMenuItem(value: item, child: Text(_display(item)))
            ],
            onChanged: (item) {
              if (item != null) update(item);
            },
          ));
}

class _LabTankPainter extends CustomPainter {
  const _LabTankPainter(
      {required this.density,
      required this.fluidDensity,
      required this.volume,
      required this.initial,
      required this.finalLevel,
      required this.cylinder,
      this.showForces = false});
  final double density, fluidDensity, volume, initial, finalLevel;
  final bool cylinder;
  final bool showForces;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = const Color(0xFF075BA7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final water = Paint()..color = const Color(0x8848CFF0);
    final object = Paint()..color = const Color(0xFF0877D8);
    if (cylinder) {
      final left = size.width * .3;
      final right = size.width * .7;
      final tank = RRect.fromRectAndRadius(
          Rect.fromLTRB(left, 10, right, size.height - 10),
          const Radius.circular(12));
      canvas.drawRRect(tank, outline);
      final level = (finalLevel / 250).clamp(0.05, 1.0);
      final fluidTop = (size.height - 13) - (size.height - 26) * level;
      canvas.drawRect(
          Rect.fromLTRB(left + 3, fluidTop, right - 3, size.height - 13),
          water);
      final objectTop =
          density < fluidDensity ? fluidTop - 15 : size.height - 60;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(size.width * .45, objectTop, size.width * .1, 42),
              const Radius.circular(5)),
          object);
      final initialY = (size.height - 13) -
          (size.height - 26) * (initial / 250).clamp(0.0, 1.0);
      final mark = Paint()
        ..color = const Color(0xFFED6535)
        ..strokeWidth = 3;
      canvas.drawLine(
          Offset(right + 4, initialY), Offset(right + 23, initialY), mark);
      canvas.drawLine(
          Offset(right + 4, fluidTop), Offset(right + 23, fluidTop), mark);
    } else {
      final tank = RRect.fromRectAndRadius(
          Rect.fromLTRB(14, 10, size.width - 14, size.height - 10),
          const Radius.circular(18));
      canvas.drawRRect(tank, outline);
      final fluidTop = size.height * .45;
      canvas.drawRect(
          Rect.fromLTRB(17, fluidTop, size.width - 17, size.height - 13),
          water);
      final fraction = density <= 0 || fluidDensity <= 0
          ? .5
          : (density / fluidDensity).clamp(0.0, 1.0);
      final y = density < fluidDensity
          ? fluidTop - 33 * (1 - fraction)
          : size.height - 60;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(size.width * .4, y, size.width * .2, 50),
              const Radius.circular(7)),
          object);
      if (showForces) {
        final arrow = Paint()
          ..color = const Color(0xFFDA3D2A)
          ..strokeWidth = 3;
        final upArrow = Paint()
          ..color = const Color(0xFF18A84D)
          ..strokeWidth = 3;
        final center = size.width * .5;
        canvas.drawLine(
            Offset(center - 45, y + 40), Offset(center - 45, y - 12), upArrow);
        canvas.drawLine(
            Offset(center - 45, y - 12), Offset(center - 51, y - 2), upArrow);
        canvas.drawLine(
            Offset(center - 45, y - 12), Offset(center - 39, y - 2), upArrow);
        canvas.drawLine(
            Offset(center + 45, y - 12), Offset(center + 45, y + 40), arrow);
        canvas.drawLine(
            Offset(center + 45, y + 40), Offset(center + 39, y + 30), arrow);
        canvas.drawLine(
            Offset(center + 45, y + 40), Offset(center + 51, y + 30), arrow);
        final labels = TextPainter(
          text: const TextSpan(
              text: 'Fᵦ ↑       W ↓',
              style: TextStyle(color: Color(0xFF07357A), fontSize: 13)),
          textDirection: TextDirection.ltr,
        )..layout();
        labels.paint(canvas, Offset(center - labels.width / 2, 12));
        final ruler = Paint()
          ..color = const Color(0xFF075BA7)
          ..strokeWidth = 1;
        for (var tick = 0; tick <= 10; tick++) {
          final tickY = fluidTop + (size.height - fluidTop - 13) * tick / 10;
          canvas.drawLine(
              Offset(22, tickY), Offset(tick.isEven ? 38 : 31, tickY), ruler);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LabTankPainter oldDelegate) =>
      oldDelegate.density != density ||
      oldDelegate.fluidDensity != fluidDensity ||
      oldDelegate.volume != volume ||
      oldDelegate.initial != initial ||
      oldDelegate.finalLevel != finalLevel ||
      oldDelegate.cylinder != cylinder ||
      oldDelegate.showForces != showForces;
}
