import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/fluid_ui.dart';
import '../../../widgets/session_access_gate.dart';
import '../../../widgets/session_stage_progress.dart';
import 'game_screen.dart';

/// Values are explicitly labeled simulated specimens, not dimensions copied
/// from the source's ambiguous "30 cm" and "15 cm" example labels.
enum VolumeObject {
  cube,
  rectangularBlock,
  cylinder,
  sphere,
  stone,
  key,
  floatingBlock,
}

enum VolumeMethod { ruler, cylinder, overflow }

extension VolumeObjectData on VolumeObject {
  String get label => switch (this) {
        VolumeObject.cube => 'Regular cube',
        VolumeObject.rectangularBlock => 'Rectangular block',
        VolumeObject.cylinder => 'Regular cylinder',
        VolumeObject.sphere => 'Sphere',
        VolumeObject.stone => 'Irregular stone',
        VolumeObject.key => 'Irregular key',
        VolumeObject.floatingBlock => 'Floating block',
      };

  bool get regular => switch (this) {
        VolumeObject.cube ||
        VolumeObject.rectangularBlock ||
        VolumeObject.cylinder ||
        VolumeObject.sphere =>
          true,
        _ => false,
      };

  bool get floating => this == VolumeObject.floatingBlock;

  String get dimensions => switch (this) {
        VolumeObject.cube => 'side = 3 cm',
        VolumeObject.rectangularBlock => '4 cm × 3 cm × 2 cm',
        VolumeObject.cylinder => 'radius = 1.5 cm, height = 4 cm',
        VolumeObject.sphere => 'radius = 1.5 cm',
        VolumeObject.stone => 'irregular simulated specimen',
        VolumeObject.key => 'irregular simulated specimen',
        VolumeObject.floatingBlock => 'total volume = 60 cm³; 60% submerged',
      };

  double get volumeCm3 => switch (this) {
        VolumeObject.cube => 27,
        VolumeObject.rectangularBlock => 24,
        VolumeObject.cylinder => math.pi * 1.5 * 1.5 * 4,
        VolumeObject.sphere => 4 / 3 * math.pi * 1.5 * 1.5 * 1.5,
        VolumeObject.stone => 45,
        VolumeObject.key => 12,
        VolumeObject.floatingBlock => 60,
      };

  double get displacedCm3 => floating ? volumeCm3 * .6 : volumeCm3;

  bool allows(VolumeMethod method) => method != VolumeMethod.ruler || regular;
}

extension VolumeMethodData on VolumeMethod {
  String get label => switch (this) {
        VolumeMethod.ruler => 'Ruler / geometric formula',
        VolumeMethod.cylinder => 'Graduated cylinder',
        VolumeMethod.overflow => 'Eureka / overflow can',
      };
}

class VolumeMeasurement {
  const VolumeMeasurement._();

  static double expectedReading(
      VolumeObject object, VolumeMethod method, double initialMl) {
    if (!object.allows(method) || !initialMl.isFinite || initialMl < 0) {
      throw ArgumentError('Invalid measurement setup');
    }
    if (method == VolumeMethod.ruler) return object.volumeCm3;
    if (method == VolumeMethod.overflow) return object.displacedCm3;
    final finalMl = initialMl + object.displacedCm3;
    if (finalMl > 250) throw ArgumentError('Cylinder capacity exceeded');
    return finalMl;
  }

  static double displacedFromReading(
      VolumeMethod method, double initialMl, double reading) {
    if (!reading.isFinite || reading < 0 || !initialMl.isFinite) {
      throw ArgumentError('Invalid reading');
    }
    return method == VolumeMethod.cylinder ? reading - initialMl : reading;
  }

  static bool readingMatches(double entered, double expected) =>
      entered.isFinite && (entered - expected).abs() <= .5;
}

/// Interactive simulated specimens. The source leaves the dimensions of its
/// illustrated cube and sphere ambiguous; the values here are labeled demos.
/// Tagalog and Bisaya lab instructions are developer-authored supplements.
class VolumeLabScreen extends StatefulWidget {
  const VolumeLabScreen({
    super.key,
    required this.state,
    required this.actualize,
    required this.nextStage,
  });
  final AppState state;
  final bool actualize;
  final Widget nextStage;

  @override
  State<VolumeLabScreen> createState() => _VolumeLabScreenState();
}

class _VolumeLabScreenState extends State<VolumeLabScreen> {
  final initial = TextEditingController(text: '50');
  final reading = TextEditingController();
  final calculated = TextEditingController();
  final notes = TextEditingController();
  VolumeObject object = VolumeObject.cube;
  VolumeMethod method = VolumeMethod.cylinder;
  List<Map<String, dynamic>> trials = [];
  int step = 0;
  bool placed = false;
  bool settling = false;
  bool checked = false;
  bool completed = false;
  bool zoom = false;
  bool busy = false;
  String? message;
  final Set<String> preparedMaterials = <String>{};
  bool? classifiedRegular;
  bool initialSaved = false;
  bool finalSaved = false;
  bool calculationSaved = false;
  bool reviewConfirmed = false;
  bool? predictedFloat;
  bool comparisonTested = false;
  bool comparisonSaved = false;
  bool showFeedback = false;
  bool feedbackCorrect = false;
  String get draftKey => 'session_2_actualize_workbench_draft';

  String get stage => widget.actualize ? 'actualize' : 'evoke';
  String get storageKey => 'session_2_${stage}_trials';
  String tr(String en, String tl, String ceb) =>
      switch (widget.state.languageCode) {
        'tl' => tl,
        'ceb' => ceb,
        _ => en,
      };
  String objectLabel(VolumeObject value) => switch (value) {
        VolumeObject.cube =>
          tr('Regular cube', 'Regular na kubo', 'Regular nga kubo'),
        VolumeObject.rectangularBlock =>
          tr('Rectangular block', 'Parihabang bloke', 'Parihabang bloke'),
        VolumeObject.cylinder =>
          tr('Regular cylinder', 'Regular na silindro', 'Regular nga silindro'),
        VolumeObject.sphere => tr('Sphere', 'Bola', 'Bola'),
        VolumeObject.stone =>
          tr('Irregular stone', 'Batong di-regular', 'Bato nga dili regular'),
        VolumeObject.key =>
          tr('Irregular key', 'Susing di-regular', 'Yawi nga dili regular'),
        VolumeObject.floatingBlock =>
          tr('Floating block', 'Lumulutang na bloke', 'Molutaw nga bloke'),
      };
  String methodLabel(VolumeMethod value) => switch (value) {
        VolumeMethod.ruler =>
          tr('Ruler and formula', 'Ruler at pormula', 'Ruler ug pormula'),
        VolumeMethod.cylinder => tr('Graduated cylinder',
            'Silindrong may sukat', 'Silindro nga adunay sukod'),
        VolumeMethod.overflow => tr('Eureka / overflow can',
            'Eureka / overflow can', 'Eureka / overflow can'),
      };

  static const stepTitles = [
    ['Prepare materials', 'Ihanda ang kagamitan', 'Andama ang kagamitan'],
    ['Select an object', 'Pumili ng bagay', 'Pilia ang butang'],
    ['Choose a method', 'Pumili ng paraan', 'Pilia ang pamaagi'],
    [
      'Measure initial level',
      'Sukatin ang unang antas',
      'Sukda ang unang lebel'
    ],
    ['Submerge object', 'Ilubog ang bagay', 'Ilubong ang butang'],
    [
      'Measure final level',
      'Sukatin ang huling antas',
      'Sukda ang kataposang lebel'
    ],
    ['Calculate volume', 'Kuwentahin ang volume', 'Kuwentaha ang volume'],
    ['Record observations', 'Itala ang obserbasyon', 'Irekord ang obserbasyon'],
    ['Repeat and compare', 'Ulitin at ihambing', 'Usba ug itandi'],
    ['Review and submit', 'Suriin at isumite', 'Susiha ug isumite'],
  ];

  @override
  void initState() {
    super.initState();
    if (widget.actualize) {
      object = VolumeObject.stone;
      initial.clear();
    }
    widget.state.addListener(_refresh);
    _load();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(storageKey) ?? [];
    final progress = await SessionStageProgress.load(2);
    if (!mounted) return;
    setState(() {
      trials = saved
          .map((s) => Map<String, dynamic>.from(jsonDecode(s) as Map))
          .toList();
      completed = progress[stage] == true;
      step = widget.actualize
          ? (prefs.getInt('session_2_actualize_step') ?? 0).clamp(0, 9)
          : 0;
      if (widget.actualize) {
        final raw = prefs.getString(draftKey);
        if (raw != null) {
          try {
            final draft = jsonDecode(raw) as Map<String, dynamic>;
            preparedMaterials.addAll(
                (draft['materials'] as List? ?? []).whereType<String>());
            object = VolumeObject.values.firstWhere(
                (value) => value.name == draft['object'],
                orElse: () => VolumeObject.stone);
            method = VolumeMethod.values.firstWhere(
                (value) => value.name == draft['method'],
                orElse: () => VolumeMethod.cylinder);
            classifiedRegular = draft['classifiedRegular'] as bool?;
            initial.text = draft['initial'] as String? ?? '';
            reading.text = draft['reading'] as String? ?? '';
            calculated.text = draft['calculated'] as String? ?? '';
            notes.text = draft['notes'] as String? ?? '';
            initialSaved = draft['initialSaved'] == true;
            finalSaved = draft['finalSaved'] == true;
            calculationSaved = draft['calculationSaved'] == true;
            placed = draft['placed'] == true;
            comparisonTested = draft['comparisonTested'] == true;
            comparisonSaved = draft['comparisonSaved'] == true;
            predictedFloat = draft['predictedFloat'] as bool?;
            reviewConfirmed = draft['reviewConfirmed'] == true;
          } catch (_) {/* A damaged draft starts with a clean workbench. */}
        }
      }
    });
  }

  Future<void> _saveDraft() async {
    if (!widget.actualize) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        draftKey,
        jsonEncode(<String, dynamic>{
          'materials': preparedMaterials.toList(),
          'object': object.name,
          'method': method.name,
          'classifiedRegular': classifiedRegular,
          'initial': initial.text,
          'reading': reading.text,
          'calculated': calculated.text,
          'notes': notes.text,
          'initialSaved': initialSaved,
          'finalSaved': finalSaved,
          'calculationSaved': calculationSaved,
          'placed': placed,
          'comparisonTested': comparisonTested,
          'comparisonSaved': comparisonSaved,
          'predictedFloat': predictedFloat,
          'reviewConfirmed': reviewConfirmed,
        }));
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    initial.dispose();
    reading.dispose();
    calculated.dispose();
    notes.dispose();
    super.dispose();
  }

  double? get initialValue => method == VolumeMethod.cylinder
      ? double.tryParse(initial.text.trim())
      : 0;
  double? get expected {
    final start = initialValue;
    if (start == null) return null;
    try {
      return VolumeMeasurement.expectedReading(object, method, start);
    } on ArgumentError {
      return null;
    }
  }

  void _reset({bool clearSelection = false}) {
    setState(() {
      placed = false;
      settling = false;
      checked = false;
      zoom = false;
      message = null;
      reading.clear();
      calculated.clear();
      notes.clear();
      if (clearSelection) {
        initial.text = '50';
        object = VolumeObject.cube;
        method = VolumeMethod.cylinder;
      }
    });
  }

  Future<void> _place() async {
    if (method == VolumeMethod.ruler) return;
    if (expected == null) {
      setState(() => message = tr(
          'Enter an initial level from 0 to 250 mL with room for displacement.',
          'Maglagay ng unang antas mula 0 hanggang 250 mL na may puwang para sa pagtaas.',
          'Isulod ang unang lebel gikan 0 hangtod 250 mL nga adunay luna alang sa pagtaas.'));
      return;
    }
    setState(() {
      placed = true;
      settling = true;
      checked = false;
      message = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => settling = false);
  }

  bool _check() {
    final target = expected;
    final measured = double.tryParse(reading.text.trim());
    final calculatedValue = double.tryParse(calculated.text.trim());
    if (target == null ||
        measured == null ||
        calculatedValue == null ||
        !measured.isFinite ||
        !calculatedValue.isFinite ||
        measured < 0 ||
        measured > 250 ||
        (method != VolumeMethod.ruler && (!placed || settling))) {
      setState(() => message = tr(
          'Finish the setup, place the object, and enter both readings.',
          'Tapusin ang paghahanda, ilagay ang bagay, at ilagay ang dalawang sukat.',
          'Humana ang pag-andam, ibutang ang butang, ug isulod ang duha ka sukod.'));
      return false;
    }
    final start = initialValue!;
    final derived =
        VolumeMeasurement.displacedFromReading(method, start, measured);
    final correct = VolumeMeasurement.readingMatches(measured, target) &&
        VolumeMeasurement.readingMatches(calculatedValue, derived);
    setState(() {
      checked = correct;
      message = correct
          ? tr(
              'Measurement checked. Save this observation.',
              'Nasuri ang sukat. Itala ang obserbasyong ito.',
              'Nasusi ang sukod. Irekord kini nga obserbasyon.')
          : tr(
              'Read the bottom of the meniscus and calculate final minus initial. For a floating object, use only the submerged portion.',
              'Basahin ang ilalim ng meniscus at ibawas ang unang antas sa huling antas. Sa lumulutang na bagay, ang nakalubog na bahagi lamang ang gamitin.',
              'Basaha ang ubos sa meniscus ug ibawas ang unang lebel sa kataposang lebel. Sa molutaw nga butang, ang nalubong nga bahin lamang gamita.');
    });
    return correct;
  }

  Future<void> _saveTrial() async {
    if (busy || (widget.actualize && step != 7) || !_check()) return;
    if (widget.actualize &&
        trials.any((row) =>
            row['object'] == object.name && row['method'] == method.name)) {
      await _setActualizeStep(8);
      return;
    }
    setState(() => busy = true);
    final row = <String, dynamic>{
      'trial_id': const Uuid().v4(),
      'time': DateTime.now().toUtc().toIso8601String(),
      'object': object.name,
      'method': method.name,
      'initial_ml': initialValue,
      'reading': double.parse(reading.text.trim()),
      'displaced_ml': double.parse(calculated.text.trim()),
      'floating': object.floating,
      'notes': notes.text.trim(),
    };
    try {
      final prefs = await SharedPreferences.getInstance();
      final updated = [...trials, row];
      await prefs.setStringList(storageKey, updated.map(jsonEncode).toList());
      await widget.state.recordSimulationTrial(2, stage, row);
      if (!widget.actualize) {
        await SessionStageProgress.complete(2, stage, state: widget.state);
      }
      if (!mounted) return;
      setState(() {
        trials = updated;
        completed = completed || !widget.actualize;
        message = tr(
            'Observation saved offline.',
            'Naitala ang obserbasyon offline.',
            'Na-save ang obserbasyon offline.');
        busy = false;
      });
      if (widget.actualize && step == 7) {
        await _advance();
        await _saveDraft();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          busy = false;
          message = tr(
              'Could not save the observation. Try again.',
              'Hindi naitala ang obserbasyon. Subukan muli.',
              'Wala ma-save ang obserbasyon. Sulayi pag-usab.');
        });
      }
    }
  }

  Future<void> _advance() async {
    if (step == 3 && (initialValue == null || expected == null)) {
      setState(() => message = tr(
          'Enter a valid initial level first.',
          'Maglagay muna ng tamang unang antas.',
          'Isulod una ang husto nga unang lebel.'));
      return;
    }
    if (step == 4 && method != VolumeMethod.ruler && (!placed || settling)) {
      setState(() => message = tr(
          'Drag the specimen into the water first.',
          'I-drag muna ang bagay sa tubig.',
          'I-drag una ang butang sa tubig.'));
      return;
    }
    if (step == 5 && double.tryParse(reading.text.trim()) == null) {
      setState(() => message = tr(
          'Enter the instrument reading.',
          'Ilagay ang sukat sa instrumento.',
          'Isulod ang sukod sa instrumento.'));
      return;
    }
    if (step == 6 && !_check()) return;
    if (step == 7 &&
        !trials.any(
            (r) => r['object'] == object.name && r['method'] == method.name)) {
      setState(() => message = tr(
          'Save this observation before continuing.',
          'Itala muna ang obserbasyong ito.',
          'Irekord una kini nga obserbasyon.'));
      return;
    }
    if (step == 8 && trials.map((r) => r['object']).toSet().length < 2) {
      setState(() => message = tr(
          'Record at least two different objects before reviewing.',
          'Itala ang hindi bababa sa dalawang magkaibang bagay bago suriin.',
          'Irekord ang labing menos duha ka lahi nga butang una mosusi.'));
      return;
    }
    if (step >= 9) return;
    final next = step + 1;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('session_2_actualize_step', next);
    if (mounted) {
      setState(() {
        step = next;
        message = null;
      });
    }
  }

  Future<void> _submit() async {
    if (completed ||
        !reviewConfirmed ||
        trials.map((r) => r['object']).toSet().length < 2) {
      return;
    }
    await SessionStageProgress.complete(2, stage, state: widget.state);
    if (mounted) setState(() => completed = true);
  }

  Future<void> _setActualizeStep(int value) async {
    final next = value.clamp(0, 9);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('session_2_actualize_step', next);
    if (!mounted) return;
    setState(() {
      step = next;
      message = null;
    });
    await _saveDraft();
  }

  void _invalidateMeasurement() {
    placed = false;
    settling = false;
    checked = false;
    initialSaved = false;
    finalSaved = false;
    calculationSaved = false;
    reading.clear();
    calculated.clear();
  }

  Future<void> _actualizeNext() async {
    switch (step) {
      case 0:
        if (preparedMaterials.length < 7) {
          setState(() => message = tr(
              'Place all seven materials on the workbench.',
              'Ilagay ang pitong kagamitan sa workbench.',
              'Ibutang ang pito ka kagamitan sa workbench.'));
          return;
        }
      case 1:
        if (classifiedRegular != object.regular) {
          setState(() => message = tr(
              'Select the correct shape classification.',
              'Piliin ang tamang uri ng hugis.',
              'Pilia ang husto nga porma.'));
          return;
        }
      case 2:
        if (!object.allows(method) ||
            (object.regular && method != VolumeMethod.ruler) ||
            (!object.regular && method == VolumeMethod.ruler)) {
          setState(() => message = tr(
              'Choose the method that fits the selected object.',
              'Piliin ang paraang angkop sa bagay.',
              'Pilia ang pamaagi nga angay sa butang.'));
          return;
        }
      case 3:
        if (method == VolumeMethod.ruler) {
          initial.text = '0';
          initialSaved = true;
        } else if (double.tryParse(initial.text.trim()) != 40) {
          _showActualizeFeedback(
              false,
              tr(
                  'Read the bottom of the meniscus at the 40 mL mark.',
                  'Basahin ang ilalim ng meniscus sa 40 mL.',
                  'Basaha ang ubos sa meniscus sa 40 mL.'));
          return;
        } else {
          initialSaved = true;
          _showActualizeFeedback(
              true,
              tr(
                  'Initial level saved: 40 mL.',
                  'Naitala ang unang antas: 40 mL.',
                  'Narekord ang unang lebel: 40 mL.'));
        }
      case 4:
        if (method != VolumeMethod.ruler && (!placed || settling)) {
          setState(() => message = tr(
              'Lower the object into the water first.',
              'Ilubog muna ang bagay sa tubig.',
              'Ilubong una ang butang sa tubig.'));
          return;
        }
      case 5:
        final target = expected;
        final entered = double.tryParse(reading.text.trim());
        if (target == null ||
            entered == null ||
            !VolumeMeasurement.readingMatches(entered, target)) {
          _showActualizeFeedback(
              false,
              tr(
                  'Read the settled level at eye level.',
                  'Basahin ang humupang antas sa tapat ng mata.',
                  'Basaha ang nahupay nga lebel sa lebel sa mata.'));
          return;
        }
        finalSaved = true;
        _showActualizeFeedback(
            true,
            tr('Final reading saved.', 'Naitala ang huling sukat.',
                'Narekord ang kataposang sukod.'));
      case 6:
        if (!_check()) {
          _showActualizeFeedback(
              false,
              message ??
                  tr(
                      'Subtract final minus initial.',
                      'Ibawas ang una sa huling sukat.',
                      'Ibawas ang una gikan sa kataposang sukod.'));
          return;
        }
        calculationSaved = true;
        _showActualizeFeedback(true,
            '${calculated.text.trim()} mL = ${calculated.text.trim()} cm³');
      case 7:
        await _saveTrial();
        return;
      case 8:
        if (!comparisonSaved) {
          setState(() => message = tr(
              'Test and save the second experiment first.',
              'Subukan at itala muna ang ikalawang eksperimento.',
              'Sulayi ug irekord una ang ikaduhang eksperimento.'));
          return;
        }
      case 9:
        await _submit();
        return;
    }
    await _setActualizeStep(step + 1);
  }

  void _showActualizeFeedback(bool correct, String detail) {
    setState(() {
      feedbackCorrect = correct;
      message = detail;
    });
    showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26)),
              backgroundColor: const Color(0xFFE8F9FF),
              title: Row(children: [
                Icon(correct ? Icons.check_circle : Icons.cancel,
                    color: correct ? Colors.green : Colors.red, size: 42),
                const SizedBox(width: 10),
                Text(correct
                    ? tr('Correct!', 'Tama!', 'Sakto!')
                    : tr('Wrong! Try again!', 'Mali! Subukan muli!',
                        'Sayop! Sulayi pag-usab!'))
              ]),
              content: Text(detail),
              actions: [
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(correct
                      ? tr('Continue', 'Magpatuloy', 'Padayon')
                      : tr('Try Again', 'Subukan Muli', 'Sulayi Pag-usab')),
                )
              ],
            ));
  }

  Future<void> _testComparison() async {
    if (object != VolumeObject.rectangularBlock &&
        object != VolumeObject.floatingBlock) {
      return;
    }
    if (classifiedRegular != object.regular ||
        predictedFloat == null ||
        !object.allows(method)) {
      setState(() => message = tr(
          'Select the object, shape, method, and prediction.',
          'Piliin ang bagay, hugis, paraan, at hula.',
          'Pilia ang butang, porma, pamaagi, ug tagna.'));
      return;
    }
    final observedFloat = object.floating;
    setState(() {
      comparisonTested = true;
      message = predictedFloat == observedFloat
          ? tr(
              'Prediction matched the observation.',
              'Tugma ang hula sa obserbasyon.',
              'Nagtakdo ang tagna sa obserbasyon.')
          : tr(
              'Observe the actual result and compare it with your prediction.',
              'Suriin ang tunay na resulta at ihambing sa hula.',
              'Tan-awa ang tinuod nga resulta ug itandi sa tagna.');
    });
    await _saveDraft();
  }

  Future<void> _saveComparison() async {
    if (!comparisonTested || busy) return;
    if (trials.any((row) => row['object'] == object.name)) {
      setState(() => comparisonSaved = true);
      await _setActualizeStep(9);
      return;
    }
    setState(() => busy = true);
    final volume = object.volumeCm3;
    final displaced = object.displacedCm3;
    final row = <String, dynamic>{
      'trial_id': const Uuid().v4(),
      'time': DateTime.now().toUtc().toIso8601String(),
      'object': object.name,
      'method': method.name,
      'initial_ml': 0.0,
      'reading': method == VolumeMethod.ruler ? volume : displaced,
      'displaced_ml': displaced,
      'total_volume_cm3': volume,
      'floating': object.floating,
      'notes': notes.text.trim(),
    };
    try {
      final prefs = await SharedPreferences.getInstance();
      final updated = [...trials, row];
      await prefs.setStringList(storageKey, updated.map(jsonEncode).toList());
      await widget.state.recordSimulationTrial(2, stage, row);
      if (!mounted) return;
      setState(() {
        trials = updated;
        comparisonSaved = true;
        busy = false;
      });
      await _setActualizeStep(9);
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          message = tr(
              'Could not save the comparison. Try again.',
              'Hindi naitala ang paghahambing. Subukan muli.',
              'Wala marekord ang pagtandi. Sulayi pag-usab.');
        });
      }
    }
  }

  Widget _instrument() {
    final start = initialValue ?? 0;
    final end = expected ?? start;
    final level = placed && !settling ? end : start;
    final fill = method == VolumeMethod.overflow
        ? (placed && !settling ? object.displacedCm3 / 70 : 0.0)
        : (level / 250).clamp(0.0, 1.0);
    return FluidCard(
        child: Column(children: [
      Text(methodLabel(method), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        TextButton.icon(
          onPressed: () => setState(() => zoom = !zoom),
          icon: Icon(zoom ? Icons.zoom_out : Icons.zoom_in),
          label: Text(tr(
              zoom ? 'Normal' : 'Zoom meniscus',
              zoom ? 'Normal' : 'Palakihin ang meniscus',
              zoom ? 'Normal' : 'Padak-a ang meniscus')),
        ),
      ]),
      SizedBox(
        height: zoom ? 230 : 165,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (method == VolumeMethod.overflow)
            const Icon(Icons.water_drop_outlined, size: 52, color: sea),
          Container(
            width: zoom ? 108 : 80,
            decoration: BoxDecoration(
              border: Border.all(color: sea, width: 3),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(22)),
            ),
            child: Stack(alignment: Alignment.bottomCenter, children: [
              FractionallySizedBox(
                heightFactor: fill,
                child: Container(
                    decoration: BoxDecoration(
                  color: cyan.withValues(alpha: .75),
                  borderRadius:
                      const BorderRadius.vertical(bottom: Radius.circular(18)),
                )),
              ),
              for (var i = 1; i < 5; i++)
                Positioned(
                  bottom: (zoom ? 230 : 165) * i / 5,
                  left: 3,
                  child: Container(width: 13, height: 1, color: navy),
                ),
              if (placed && !settling && method != VolumeMethod.overflow)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Icon(
                      object.floating ? Icons.crop_square : Icons.category,
                      color: navy,
                      size: 28),
                ),
            ]),
          ),
          const SizedBox(width: 12),
          Text('${level.toStringAsFixed(1)} mL',
              style: TextStyle(
                  fontSize: zoom ? 24 : 17, fontWeight: FontWeight.bold)),
        ]),
      ),
      const SizedBox(height: 10),
      if (method != VolumeMethod.ruler && !placed)
        DragTarget<VolumeObject>(
          onAcceptWithDetails: (details) {
            if (details.data == object) _place();
          },
          builder: (_, candidates, __) => Container(
            constraints: const BoxConstraints(minHeight: 52),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(
                  color: candidates.isNotEmpty ? sea : cyan, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(tr('Drop object here', 'Ilagay ang bagay rito',
                'Ibutang ang butang dinhi')),
          ),
        ),
      if (method != VolumeMethod.ruler && !placed)
        Draggable<VolumeObject>(
          data: object,
          feedback:
              const Material(child: Icon(Icons.category, color: sea, size: 50)),
          childWhenDragging: const SizedBox(height: 40),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Chip(
                avatar: const Icon(Icons.touch_app),
                label: Text(objectLabel(object))),
          ),
        ),
      if (method != VolumeMethod.ruler && !placed)
        TextButton.icon(
          onPressed: _place,
          icon: const Icon(Icons.arrow_downward),
          label: Text(
              tr('Place object', 'Ilagay ang bagay', 'Ibutang ang butang')),
        ),
      if (settling)
        Text(tr('Water settling…', 'Humuhupa ang tubig…',
            'Nagpahimutang ang tubig…')),
      if (method == VolumeMethod.ruler)
        Text(
            '${object.dimensions} • ${tr('simulated specimen', 'halimbawang bagay', 'pananglit nga butang')}'),
      if (object.floating)
        Text(tr(
            'Only 60% is submerged. Displacement is the submerged volume, not the full 60 cm³.',
            '60% lamang ang nakalubog. Ang nailipat na tubig ay ang volume ng nakalubog na bahagi, hindi ang buong 60 cm³.',
            '60% lamang ang nalubong. Ang napalhing tubig mao ang volume sa nalubong nga bahin, dili ang tibuok 60 cm³.')),
    ]));
  }

  Widget _controls() => FluidCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            tr('Simulated measurement', 'Simuladong pagsukat',
                'Simuladong pagsukod'),
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        DropdownButtonFormField<VolumeObject>(
          key: ValueKey('object-${object.name}'),
          initialValue: object,
          isExpanded: true,
          decoration:
              InputDecoration(labelText: tr('Object', 'Bagay', 'Butang')),
          items: VolumeObject.values
              .map((v) => DropdownMenuItem(
                    value: v,
                    child:
                        Text(objectLabel(v), overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            _reset();
            setState(() {
              object = v;
              if (!v.allows(method)) method = VolumeMethod.cylinder;
            });
          },
        ),
        DropdownButtonFormField<VolumeMethod>(
          key: ValueKey('method-${object.name}-${method.name}'),
          initialValue: method,
          isExpanded: true,
          decoration:
              InputDecoration(labelText: tr('Method', 'Paraan', 'Pamaagi')),
          items: VolumeMethod.values
              .where(object.allows)
              .map((v) => DropdownMenuItem(
                  value: v,
                  child: Text(methodLabel(v), overflow: TextOverflow.ellipsis)))
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            _reset();
            setState(() => method = v);
          },
        ),
        if (method == VolumeMethod.cylinder)
          TextField(
            controller: initial,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
                labelText: tr('Initial level (mL)', 'Unang antas (mL)',
                    'Unang lebel (mL)')),
            onChanged: (_) => setState(() {
              placed = false;
              checked = false;
            }),
          ),
        if (method != VolumeMethod.ruler && !placed)
          Text(tr(
              'Drag the object into the drop area. Read the bottom of the meniscus at eye level.',
              'I-drag ang bagay sa lagayan. Basahin ang ilalim ng meniscus sa antas ng mata.',
              'I-drag ang butang sa butangan. Basaha ang ubos sa meniscus sa lebel sa mata.')),
        TextField(
          controller: reading,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
              labelText: method == VolumeMethod.cylinder
                  ? tr('Final level (mL)', 'Huling antas (mL)',
                      'Kataposang lebel (mL)')
                  : method == VolumeMethod.overflow
                      ? tr('Collected overflow (mL)', 'Nakolektang tubig (mL)',
                          'Nakolektang tubig (mL)')
                      : tr('Formula volume (cm³)', 'Volume sa pormula (cm³)',
                          'Volume sa pormula (cm³)')),
          onChanged: (_) => setState(() => checked = false),
        ),
        TextField(
          controller: calculated,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
              labelText: tr(
                  'Displaced volume (mL or cm³)',
                  'Nailipat na volume (mL o cm³)',
                  'Napalhing volume (mL o cm³)')),
          onChanged: (_) => setState(() => checked = false),
        ),
        TextField(
          controller: notes,
          maxLines: 2,
          decoration: InputDecoration(
              labelText: tr('Observation notes', 'Tala ng obserbasyon',
                  'Tala sa obserbasyon')),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton(
              onPressed: _check,
              child: Text(
                  tr('Check answer', 'Suriin ang sagot', 'Susiha ang tubag'))),
          FilledButton(
              onPressed: checked && !busy && (!widget.actualize || step == 7)
                  ? _saveTrial
                  : null,
              child: Text(tr('Save observation', 'Itala ang obserbasyon',
                  'Irekord ang obserbasyon'))),
          OutlinedButton(
              onPressed: _reset,
              child: Text(tr(
                  'Reset trial', 'Ulitin ang pagsubok', 'Usba ang pagsulay'))),
        ]),
      ]));

  Widget _log() => FluidCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            tr('Observation log', 'Talaan ng obserbasyon',
                'Talaan sa obserbasyon'),
            style: Theme.of(context).textTheme.titleLarge),
        if (trials.isEmpty)
          Text(tr(
              'No observations saved yet.',
              'Wala pang naitalang obserbasyon.',
              'Wala pay na-save nga obserbasyon.')),
        for (final row in trials.reversed)
          ListTile(
            dense: true,
            title: Text('${row['object']} • ${row['method']}'),
            subtitle: Text(
                '${row['initial_ml']} mL → ${row['reading']} mL • ${row['displaced_ml']} mL / cm³'),
          ),
      ]));

  static const _ink = Color(0xFF06165B);
  static const _aqua = Color(0xFF00CBEA);
  static const _royal = Color(0xFF075DF1);

  String _objectAsset(VolumeObject value) => switch (value) {
        VolumeObject.stone => 'assets/images/simulation_object_rock.png',
        VolumeObject.cube ||
        VolumeObject.rectangularBlock =>
          'assets/images/simulation_object_cube.png',
        VolumeObject.floatingBlock =>
          'assets/images/concept/floating_block_beaker.png',
        VolumeObject.cylinder => 'assets/images/simulation_object_cylinder.png',
        VolumeObject.sphere => 'assets/images/simulation_object_sphere.png',
        VolumeObject.key => 'assets/images/Pale gray jagged rock.png',
      };

  Widget _labPanel(Widget child,
          {EdgeInsets padding = const EdgeInsets.all(14)}) =>
      Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: const LinearGradient(
              colors: [Color(0xF4F9FEFF), Color(0xE4C6F2FF)]),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x550069BB), blurRadius: 14, offset: Offset(0, 5))
          ],
        ),
        child: child,
      );

  Widget _instruction(String text, {IconData icon = Icons.menu_book_rounded}) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
              colors: [Color(0xFFFFF9D6), Color(0xFFFFE989)]),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Row(children: [
          Icon(icon, color: _royal, size: 29),
          const SizedBox(width: 12),
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: _ink, fontSize: 17, fontWeight: FontWeight.w800)))
        ]),
      );

  Widget _labButton(String label, VoidCallback? onTap,
          {bool primary = true, IconData? icon}) =>
      SizedBox(
        height: 56,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
                colors: primary
                    ? const [Color(0xFF00C9ED), Color(0xFF0755ED)]
                    : const [Colors.white, Color(0xFFCDEEFF)]),
            border: Border.all(color: primary ? Colors.white : _aqua, width: 2),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x55003E9D), blurRadius: 8, offset: Offset(0, 3))
            ],
          ),
          child: TextButton.icon(
            onPressed: onTap,
            icon: Icon(
                icon ??
                    (primary
                        ? Icons.arrow_forward_rounded
                        : Icons.arrow_back_rounded),
                color: primary ? Colors.white : _ink),
            label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    style: TextStyle(
                        color: primary ? Colors.white : _ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 17))),
          ),
        ),
      );

  Widget _choiceTile(
          String title, Widget visual, bool selected, VoidCallback onTap,
          {String? subtitle}) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Container(
          constraints: const BoxConstraints(minHeight: 150),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            gradient: LinearGradient(
                colors: selected
                    ? const [Color(0xFF00C9EC), Color(0xFF0759DF)]
                    : const [Colors.white, Color(0xFFD7F3FF)]),
            border:
                Border.all(color: selected ? _aqua : Colors.white, width: 3),
            boxShadow: selected
                ? const [BoxShadow(color: Color(0x9900C8FF), blurRadius: 15)]
                : null,
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Align(
                alignment: Alignment.topRight,
                child: Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    color: selected ? Colors.white : _royal)),
            SizedBox(height: 88, child: Center(child: visual)),
            Text(title,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: selected ? Colors.white : _ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w900)),
            if (subtitle != null)
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: selected ? Colors.white : _ink, fontSize: 12)),
          ]),
        ),
      );

  Widget _twoChoices(Widget first, Widget second) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 10),
          Expanded(child: second)
        ],
      );

  Widget _cylinderView(double level,
      {bool specimen = false, double height = 270}) {
    final fraction = (level / 100).clamp(0.0, 1.0);
    return SizedBox(
        width: 180,
        height: height,
        child: Stack(children: [
          Positioned(
            left: 35,
            right: 32,
            bottom: 22,
            height: (height - 63) * fraction,
            child: Container(
                decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xAA38DEFF), Color(0xDD008DE4)]))),
          ),
          if (specimen)
            Positioned(
                left: 64,
                bottom: 28,
                child: Image.asset(_objectAsset(object),
                    width: 55, height: 55, fit: BoxFit.contain)),
          Positioned.fill(
              child: Image.asset(
                  'assets/images/simulation_graduated_cylinder.png',
                  fit: BoxFit.contain)),
          Positioned(
              right: 0,
              top: 20,
              child: Column(children: [
                for (final value in [100, 80, 60, 40, 20])
                  SizedBox(
                      height: (height - 70) / 5,
                      child: Text('$value',
                          style: const TextStyle(
                              color: _ink,
                              fontSize: 12,
                              fontWeight: FontWeight.w900))),
              ])),
          Positioned(
              top: 0,
              left: 42,
              child: Text('${level.toStringAsFixed(0)} mL',
                  style: const TextStyle(
                      color: _ink, fontWeight: FontWeight.w900))),
        ]));
  }

  Widget _meniscus(double level) => _labPanel(Column(children: [
        const Icon(Icons.visibility_rounded, color: _royal),
        Text(
            tr('Meniscus at eye level', 'Meniscus sa antas ng mata',
                'Meniscus sa lebel sa mata'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _ink, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Container(
          width: 130,
          height: 130,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE3F8FF),
              border: Border.all(color: _royal, width: 3)),
          clipBehavior: Clip.antiAlias,
          child: Stack(children: [
            Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 60,
                child: Container(color: const Color(0xFF25BEEB))),
            Positioned(
                left: 4,
                right: 4,
                top: 62,
                child: CustomPaint(
                    size: const Size(120, 20), painter: _MeniscusPainter())),
            Center(
                child: Text('${level.toStringAsFixed(0)} mL',
                    style: const TextStyle(
                        color: _ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w900))),
          ]),
        ),
      ]));

  Widget _measurementScene(double level, {bool specimen = false}) =>
      _labPanel(Column(children: [
        Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              _cylinderView(level, specimen: specimen),
              SizedBox(width: 170, child: _meniscus(level)),
            ]),
        if (!specimen)
          Image.asset(_objectAsset(object),
              width: 72, height: 64, fit: BoxFit.contain),
      ]));

  Widget _numberField(TextEditingController controller, String label,
          {String suffix = 'mL', VoidCallback? onChange}) =>
      TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
            labelText: label,
            suffixText: suffix,
            filled: true,
            fillColor: Colors.white,
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
        onChanged: (_) {
          setState(() {});
          onChange?.call();
          _saveDraft();
        },
      );

  Widget _progressStrip() => SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 10,
        separatorBuilder: (_, __) => const Padding(
            padding: EdgeInsets.symmetric(horizontal: 3),
            child: Icon(Icons.chevron_right, color: _ink, size: 16)),
        itemBuilder: (context, index) {
          final done = index < step;
          final current = index == step;
          return Container(
            width: 39,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: current
                    ? const LinearGradient(
                        colors: [Color(0xFF00C8F6), Color(0xFF0755EA)])
                    : null,
                color: done ? const Color(0xFFB8FFD7) : const Color(0xFFE3F6FF),
                border:
                    Border.all(color: done ? Colors.green : _royal, width: 2)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${index + 1}',
                  style: TextStyle(
                      color: current ? Colors.white : _ink,
                      fontWeight: FontWeight.w900)),
              if (done) const Icon(Icons.check, color: Colors.green, size: 13),
            ]),
          );
        },
      ));

  Widget _actualizeHeader() => Column(children: [
        Row(children: [
          IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon:
                  const Icon(Icons.arrow_back_rounded, color: _ink, size: 32)),
          const Spacer(),
          PopupMenuButton<String>(
            initialValue: widget.state.languageCode,
            onSelected: widget.state.setLanguage,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'tl', child: Text('Tagalog')),
              PopupMenuItem(value: 'ceb', child: Text('Bisaya')),
            ],
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _aqua, width: 2)),
              child: Row(children: [
                const Icon(Icons.language, color: _royal),
                const SizedBox(width: 4),
                Text(
                    switch (widget.state.languageCode) {
                      'tl' => 'Tagalog',
                      'ceb' => 'Bisaya',
                      _ => 'English',
                    },
                    style: const TextStyle(
                        color: _ink, fontWeight: FontWeight.bold))
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Align(
            alignment: Alignment.centerLeft,
            child: Image.asset(
                'assets/images/Golden star scientist mascot with goggles-8.png',
                width: 72,
                height: 72,
                fit: BoxFit.contain)),
        Container(
            width: double.infinity,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                    colors: [Color(0xFF0077A5), Color(0xFF024399)]),
                border: Border.all(color: Colors.white, width: 2)),
            child: const Center(
                child: Text('SESSION 2 • ACTUALIZE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w900)))),
        Text(tr(stepTitles[step][0], stepTitles[step][1], stepTitles[step][2]),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: _ink, fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 7),
        Text('${step + 1} / 10',
            style: const TextStyle(
                color: _ink, fontSize: 14, fontWeight: FontWeight.w800)),
        const Text('Determine & Measure Volume',
            style: TextStyle(color: _ink, fontSize: 12)),
        _progressStrip(),
      ]);

  Widget _actualizeContent() => switch (step) {
        0 => _prepareStep(),
        1 => _selectStep(),
        2 => _methodStep(),
        3 => _initialStep(),
        4 => _submergeStep(),
        5 => _finalStep(),
        6 => _calculationStep(),
        7 => _observationsStep(),
        8 => _comparisonStep(),
        _ => _reviewStep(),
      };

  Widget _actualizeActions() {
    if (completed) return const SizedBox.shrink();
    final label = switch (step) {
      0 => tr('Next: Select an Object', 'Susunod: Pumili ng Bagay',
          'Sunod: Pagpili og Butang'),
      1 => tr('Next: Choose Method', 'Susunod: Pumili ng Paraan',
          'Sunod: Pagpili og Pamaagi'),
      2 =>
        tr('Next: Initial Level', 'Susunod: Unang Antas', 'Sunod: Unang Lebel'),
      3 => tr('Save Initial Level', 'Itala ang Unang Antas',
          'Irekord ang Unang Lebel'),
      4 => tr('Object Submerged', 'Nailubog ang Bagay', 'Nalubong ang Butang'),
      5 => tr('Save Final Level', 'Itala ang Huling Antas',
          'Irekord ang Kataposang Lebel'),
      6 => tr('Check Calculation', 'Suriin ang Kuwenta', 'Susiha ang Kuwenta'),
      7 => tr('Save Record', 'Itala ang Rekord', 'Irekord ang Resulta'),
      8 => comparisonTested
          ? tr('Save Comparison', 'Itala ang Paghahambing',
              'Irekord ang Pagtandi')
          : tr('Test Prediction', 'Subukan ang Hula', 'Sulayi ang Tagna'),
      _ => tr('Submit Activity', 'Isumite ang Gawain', 'Isumite ang Kalihokan'),
    };
    return Row(children: [
      Expanded(
          flex: 2,
          child: _labButton(
              step == 0
                  ? tr('Reset', 'I-reset', 'I-reset')
                  : tr('Back', 'Bumalik', 'Balik'), () {
            if (step == 0) {
              setState(() => preparedMaterials.clear());
              _saveDraft();
            } else {
              _setActualizeStep(step - 1);
            }
          },
              primary: false,
              icon: step == 0 ? Icons.refresh : Icons.arrow_back)),
      const SizedBox(width: 10),
      Expanded(
          flex: 3,
          child: _labButton(
              label,
              step == 8
                  ? (comparisonTested ? _saveComparison : _testComparison)
                  : step == 9 && !reviewConfirmed
                      ? null
                      : _actualizeNext,
              icon: step == 7
                  ? Icons.save_rounded
                  : Icons.arrow_forward_rounded)),
    ]);
  }

  Widget _actualizeScreen() => SessionAccessGate(
        state: widget.state,
        sessionNumber: 2,
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: Stack(fit: StackFit.expand, children: [
            Image.asset(
                widget.state.lightMode
                    ? 'assets/images/concept/Luminous aquatic learning background-1.png'
                    : 'assets/images/dark_mode_background.png',
                fit: BoxFit.cover),
            SafeArea(
                child: Center(
                    child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(children: [
                    _actualizeHeader(),
                    const SizedBox(height: 8),
                    Expanded(
                        child: completed
                            ? _completionStep()
                            : SingleChildScrollView(
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                child: Column(children: [
                                  _actualizeContent(),
                                  if (message != null)
                                    Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Text(message!,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                color: _ink,
                                                fontWeight: FontWeight.w800))),
                                  const SizedBox(height: 16),
                                ]))),
                    const SizedBox(height: 7),
                    _actualizeActions(),
                    const SizedBox(height: 8),
                  ])),
            ))),
          ]),
        ),
      );

  Widget _workbenchBanner() => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [
              Color(0xFF0076AF),
              Color(0xFF063D8A),
              Color(0xFF8FDFFF)
            ]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 2)),
        child: Row(children: [
          const Icon(Icons.science_rounded, color: Colors.white, size: 28),
          const SizedBox(width: 7),
          Text(tr('WORKBENCH', 'WORKBENCH', 'WORKBENCH'),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900)),
          const Spacer(),
          const Flexible(
              child: Text('Volume by Displacement',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      color: _ink, fontSize: 11, fontWeight: FontWeight.w700))),
        ]),
      );

  Widget _stepFrame(String instruction, Widget body,
          {IconData icon = Icons.menu_book_rounded}) =>
      Column(children: [
        _workbenchBanner(),
        const SizedBox(height: 9),
        _instruction(instruction, icon: icon),
        const SizedBox(height: 12),
        body,
      ]);

  Widget _prepareStep() {
    const materials = <(String, String)>[
      ('Cylinder', 'assets/images/simulation_graduated_cylinder.png'),
      ('Water', 'assets/images/simulation_beaker.png'),
      ('Ruler', 'assets/images/session2_begin_03_regular_shapes.png'),
      ('Balance', 'assets/images/Standalone digital laboratory balance-1.png'),
      ('Stone', 'assets/images/simulation_object_rock.png'),
      ('Cube', 'assets/images/simulation_object_cube.png'),
      ('Notebook', 'assets/images/Open spiral-bound lab notebook-9.png'),
    ];
    return _stepFrame(
        tr(
            'Tap each tool and place it on the workbench.',
            'I-tap ang bawat kagamitan at ilagay sa workbench.',
            'I-tap ang matag kagamitan ug ibutang sa workbench.'),
        Column(children: [
          _labPanel(
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                tr('Laboratory Tray', 'Tray ng Kagamitan', 'Tray sa Kagamitan'),
                style: const TextStyle(
                    color: _ink, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Wrap(spacing: 7, runSpacing: 7, children: [
              for (final item in materials)
                InkWell(
                    onTap: () {
                      setState(() => preparedMaterials.add(item.$1));
                      _saveDraft();
                    },
                    child: Container(
                        width: 85,
                        height: 112,
                        decoration: BoxDecoration(
                            color: preparedMaterials.contains(item.$1)
                                ? const Color(0xFFB8FFDD)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _aqua, width: 2)),
                        child: Column(children: [
                          Expanded(
                              child: Image.asset(item.$2, fit: BoxFit.contain)),
                          Text(item.$1,
                              style: const TextStyle(
                                  color: _ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12)),
                          if (preparedMaterials.contains(item.$1))
                            const Icon(Icons.check_circle,
                                color: Colors.green, size: 17),
                        ]))),
            ]),
          ])),
          const SizedBox(height: 12),
          _labPanel(Column(children: [
            Text(tr('Workbench', 'Workbench', 'Workbench'),
                style: const TextStyle(
                    color: _ink, fontSize: 20, fontWeight: FontWeight.w900)),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final slot in ['Cylinder', 'Water', 'Stone', 'Notebook'])
                Container(
                    width: 100,
                    height: 85,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: Colors.white70,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: _royal, width: 2)),
                    child: preparedMaterials.contains(slot)
                        ? const Icon(Icons.check_circle,
                            color: Colors.green, size: 33)
                        : Text('$slot\n(here)',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _ink))),
            ]),
          ])),
        ]),
        icon: Icons.touch_app_rounded);
  }

  Widget _selectStep() => _stepFrame(
      tr(
          'Choose an object. Is its shape regular or irregular?',
          'Pumili ng bagay. Regular o di-regular ba ang hugis?',
          'Pagpili og butang. Regular ba o dili regular ang porma?'),
      Column(children: [
        _twoChoices(
          _choiceTile(
              objectLabel(VolumeObject.cube),
              Image.asset(_objectAsset(VolumeObject.cube)),
              object == VolumeObject.cube, () {
            setState(() {
              object = VolumeObject.cube;
              classifiedRegular = null;
              method = VolumeMethod.ruler;
              _invalidateMeasurement();
            });
            _saveDraft();
          }),
          _choiceTile(
              objectLabel(VolumeObject.stone),
              Image.asset(_objectAsset(VolumeObject.stone)),
              object == VolumeObject.stone, () {
            setState(() {
              object = VolumeObject.stone;
              classifiedRegular = null;
              method = VolumeMethod.cylinder;
              _invalidateMeasurement();
            });
            _saveDraft();
          }),
        ),
        const SizedBox(height: 12),
        _labPanel(Column(children: [
          Text(tr('Shape classification', 'Uri ng hugis', 'Klase sa porma'),
              style: const TextStyle(
                  color: _ink, fontSize: 18, fontWeight: FontWeight.w900)),
          _twoChoices(
            ChoiceChip(
                label: Text(tr('Regular', 'Regular', 'Regular')),
                selected: classifiedRegular == true,
                onSelected: (_) {
                  setState(() => classifiedRegular = true);
                  _saveDraft();
                }),
            ChoiceChip(
                label: Text(tr('Irregular', 'Di-regular', 'Dili regular')),
                selected: classifiedRegular == false,
                onSelected: (_) {
                  setState(() => classifiedRegular = false);
                  _saveDraft();
                }),
          ),
        ])),
        const SizedBox(height: 12),
        Image.asset(_objectAsset(object),
            width: 150, height: 115, fit: BoxFit.contain),
        Text(
            '${objectLabel(object)} • ${object.regular ? tr('Regular', 'Regular', 'Regular') : tr('Irregular', 'Di-regular', 'Dili regular')}',
            style: const TextStyle(color: _ink, fontWeight: FontWeight.w900)),
      ]));

  Widget _methodStep() => _stepFrame(
      tr(
          "Which method measures the selected object's volume?",
          'Aling paraan ang sumusukat sa volume ng napiling bagay?',
          'Unsang pamaagi ang mosukod sa volume sa napiling butang?'),
      Column(children: [
        Image.asset(_objectAsset(object),
            width: 150, height: 110, fit: BoxFit.contain),
        Text(objectLabel(object),
            style: const TextStyle(
                color: _ink, fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        _twoChoices(
          _choiceTile(
              tr('Geometric formula', 'Heometrikong pormula',
                  'Geometrikong pormula'),
              Image.asset('assets/images/concept/volume_dimension_cube.png'),
              method == VolumeMethod.ruler, () {
            setState(() => method = VolumeMethod.ruler);
            _saveDraft();
          }, subtitle: 'V = L × W × H'),
          _choiceTile(
              tr('Fluid displacement', 'Pag-aalis ng tubig',
                  'Pagbalhin sa tubig'),
              Image.asset('assets/images/concept/cylinder_after.png'),
              method == VolumeMethod.cylinder, () {
            setState(() => method = VolumeMethod.cylinder);
            _saveDraft();
          }, subtitle: 'V = final − initial'),
        ),
      ]),
      icon: Icons.science_rounded);

  Widget _initialStep() => _stepFrame(
      tr(
          'Read the bottom of the meniscus at eye level.',
          'Basahin ang ilalim ng meniscus sa antas ng mata.',
          'Basaha ang ubos sa meniscus sa lebel sa mata.'),
      Column(children: [
        _measurementScene(method == VolumeMethod.ruler ? 0 : 40),
        const SizedBox(height: 12),
        _labPanel(Column(children: [
          Text(
              method == VolumeMethod.ruler
                  ? tr(
                      'Use the ruler for this regular object.',
                      'Gamitin ang ruler para sa regular na bagay.',
                      'Gamita ang ruler alang sa regular nga butang.')
                  : tr(
                      'Where does the curve meet the scale?',
                      'Saan tumatama ang kurba sa sukat?',
                      'Asa moabot ang kurba sa sukod?'),
              style: const TextStyle(
                  color: _ink, fontSize: 18, fontWeight: FontWeight.w800)),
          if (method != VolumeMethod.ruler)
            _numberField(
                initial, tr('Initial level', 'Unang antas', 'Unang lebel'),
                onChange: () {
              initialSaved = false;
              finalSaved = false;
              calculationSaved = false;
              placed = false;
            }),
        ])),
      ]));

  Widget _submergeStep() => _stepFrame(
      tr(
          'Lower the stone gently. Keep all water in the cylinder.',
          'Dahan-dahang ilubog ang bato. Huwag magtapon ng tubig.',
          'Hinay-hinay nga ilubong ang bato. Ayaw ilabay ang tubig.'),
      Column(children: [
        _measurementScene(placed && !settling ? expected ?? 40 : 40,
            specimen: placed && !settling),
        const SizedBox(height: 10),
        if (method != VolumeMethod.ruler)
          _labPanel(Column(children: [
            Text(
                tr('Safety Checklist', 'Listahan ng Kaligtasan',
                    'Listahan sa Kaluwasan'),
                style: const TextStyle(
                    color: _ink, fontSize: 18, fontWeight: FontWeight.w900)),
            for (final item in [
              tr('Lower slowly', 'Ibaba nang dahan-dahan',
                  'Ipaubos hinay-hinay'),
              tr('Avoid splashing', 'Iwasang tumalsik', 'Likayi ang pagsablig'),
              tr('Do not touch the bottom', 'Huwag idikit sa ilalim',
                  'Ayaw itandog sa ubos'),
            ])
              Row(children: [
                Icon(placed ? Icons.check_circle : Icons.circle_outlined,
                    color: placed ? Colors.green : _royal),
                const SizedBox(width: 8),
                Expanded(child: Text(item, style: const TextStyle(color: _ink)))
              ]),
            const SizedBox(height: 9),
            DragTarget<VolumeObject>(
              onAcceptWithDetails: (details) {
                if (details.data == object) _place();
              },
              builder: (_, candidates, __) => Container(
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: _aqua, width: 2)),
                child: Text(tr(
                    'Drop object into water here',
                    'Ihulog ang bagay sa tubig dito',
                    'Ihulog ang butang sa tubig dinhi')),
              ),
            ),
            Draggable<VolumeObject>(
                data: object,
                feedback:
                    Image.asset(_objectAsset(object), width: 65, height: 65),
                child:
                    Image.asset(_objectAsset(object), width: 75, height: 70)),
            TextButton.icon(
                onPressed: _place,
                icon: const Icon(Icons.arrow_downward),
                label: Text(tr(
                    'Lower object gently',
                    'Dahan-dahang ilubog ang bagay',
                    'Hinay-hinay nga ilubong ang butang'))),
            if (settling) const LinearProgressIndicator(),
          ])),
      ]),
      icon: Icons.arrow_downward_rounded);

  Widget _finalStep() => _stepFrame(
      tr(
          'Wait for the liquid to settle, then read at eye level.',
          'Hintaying humupa ang tubig, saka basahin sa antas ng mata.',
          'Hulata nga mahupay ang tubig, dayon basaha sa lebel sa mata.'),
      Column(children: [
        _measurementScene(expected ?? 40, specimen: placed),
        const SizedBox(height: 10),
        _labPanel(Column(children: [
          Text(
              '${tr('Initial', 'Una', 'Una')}: ${initialValue?.toStringAsFixed(0) ?? '—'} mL',
              style: const TextStyle(color: _ink, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          _numberField(
              reading,
              method == VolumeMethod.ruler
                  ? tr('Formula volume', 'Volume sa pormula',
                      'Volume sa pormula')
                  : tr('Final level', 'Huling antas', 'Kataposang lebel'),
              onChange: () {
            finalSaved = false;
            calculationSaved = false;
          }),
        ])),
      ]),
      icon: Icons.timer_rounded);

  Widget _calculationStep() => _stepFrame(
      tr(
          'Subtract the initial reading from the final reading.',
          'Ibawas ang unang sukat mula sa huling sukat.',
          'Ibawas ang unang sukod gikan sa kataposang sukod.'),
      Column(children: [
        _labPanel(Row(children: [
          Expanded(
              child: _valueCard(tr('Initial', 'Una', 'Una'),
                  '${initialValue?.toStringAsFixed(0) ?? '—'} mL')),
          const SizedBox(width: 8),
          Expanded(
              child: _valueCard(tr('Final', 'Huli', 'Kataposan'),
                  '${reading.text.trim()} mL')),
        ])),
        const SizedBox(height: 12),
        _measurementScene(expected ?? 40, specimen: placed),
        const SizedBox(height: 12),
        _labPanel(Column(children: [
          Text(
              method == VolumeMethod.ruler
                  ? 'V = L × W × H'
                  : 'V = ${reading.text.trim()} mL − ${initial.text.trim()} mL',
              style: const TextStyle(
                  color: _ink, fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          _numberField(
              calculated,
              tr('Calculated volume', 'Nakuwentang volume',
                  'Nakuwentahang volume'),
              onChange: () => calculationSaved = false),
          if (calculationSaved)
            Text('${calculated.text.trim()} mL = ${calculated.text.trim()} cm³',
                style:
                    const TextStyle(color: _ink, fontWeight: FontWeight.w800)),
        ])),
      ]),
      icon: Icons.calculate_rounded);

  Widget _valueCard(String label, String value) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: const Color(0xFFE5F9FF),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: _aqua, width: 2)),
        child: Column(children: [
          Text(label,
              style: const TextStyle(color: _ink, fontWeight: FontWeight.bold)),
          Text(value,
              style: const TextStyle(
                  color: _ink, fontSize: 21, fontWeight: FontWeight.w900))
        ]),
      );

  Widget _observationTable({bool review = false}) {
    final rows = trials.where((row) => row['object'] != null).toList();
    return _labPanel(Column(children: [
      Row(children: [
        const Icon(Icons.assignment_rounded, color: _royal, size: 28),
        const SizedBox(width: 8),
        Expanded(
            child: Text(
                tr('Data Observation Log', 'Talaan ng Obserbasyon',
                    'Talaan sa Obserbasyon'),
                style: const TextStyle(
                    color: _ink, fontSize: 20, fontWeight: FontWeight.w900)))
      ]),
      const SizedBox(height: 9),
      if (rows.isEmpty)
        Text(
            tr('No observations saved yet.', 'Wala pang naitalang obserbasyon.',
                'Wala pay nairekord nga obserbasyon.'),
            style: const TextStyle(color: _ink)),
      for (final row in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: _aqua)),
              child: Row(children: [
                Image.asset(
                    _objectAsset(VolumeObject.values.firstWhere(
                        (value) => value.name == row['object'],
                        orElse: () => VolumeObject.stone)),
                    width: 52,
                    height: 52,
                    fit: BoxFit.contain),
                const SizedBox(width: 9),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('${row['object']}',
                          style: const TextStyle(
                              color: _ink, fontWeight: FontWeight.w900)),
                      Text('${row['initial_ml']} mL → ${row['reading']} mL',
                          style: const TextStyle(color: _ink)),
                      Text(
                          '${row['displaced_ml']} cm³ • '
                          '${row['floating'] == true ? tr('Float', 'Lulutang', 'Molutaw') : tr('Sink', 'Lulubog', 'Malunod')}',
                          style: const TextStyle(
                              color: _ink, fontWeight: FontWeight.w800)),
                    ])),
              ])),
        ),
      if (!review && rows.length < 2)
        Container(
            width: double.infinity,
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: _royal)),
            child: Text(
                tr(
                    'Second experiment pending',
                    'Naghihintay ang ikalawang eksperimento',
                    'Naghulat ang ikaduhang eksperimento'),
                style: const TextStyle(color: _ink))),
    ]));
  }

  Widget _observationsStep() => _stepFrame(
      tr(
          'Enter your measurements in the Data Observation Log.',
          'Ilagay ang mga sukat sa Talaan ng Obserbasyon.',
          'Ibutang ang mga sukod sa Talaan sa Obserbasyon.'),
      Column(children: [
        _observationTable(),
        const SizedBox(height: 12),
        _labPanel(Column(children: [
          _valueCard(objectLabel(object), '${calculated.text.trim()} cm³'),
          const SizedBox(height: 8),
          _numberField(
              reading, tr('Final reading', 'Huling sukat', 'Kataposang sukod')),
          const SizedBox(height: 8),
          _numberField(calculated,
              tr('Displaced volume', 'Nailipat na volume', 'Napalhing volume'),
              suffix: 'cm³'),
          const SizedBox(height: 8),
          TextField(
              controller: notes,
              maxLines: 2,
              decoration: InputDecoration(
                  labelText: tr('Observation notes', 'Tala ng obserbasyon',
                      'Tala sa obserbasyon'),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15))),
              onChanged: (_) => _saveDraft()),
        ])),
        const SizedBox(height: 12),
        Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
          Image.asset('assets/images/simulation_graduated_cylinder.png',
              width: 65, height: 110, fit: BoxFit.contain),
          Image.asset('assets/images/session2_begin_08_overflow_can.png',
              width: 105, height: 110, fit: BoxFit.contain),
          Image.asset(_objectAsset(object),
              width: 70, height: 80, fit: BoxFit.contain),
        ]),
      ]),
      icon: Icons.assignment_rounded);

  Widget _comparisonStep() {
    final first = trials.isEmpty ? null : trials.first;
    return _stepFrame(
        tr(
            'Measure another object, then predict whether it floats.',
            'Sukatin ang isa pang bagay, saka hulaan kung lulutang ito.',
            'Sukda ang laing butang, dayon tagnaa kon molutaw kini.'),
        Column(children: [
          _twoChoices(
            _choiceTile(
                objectLabel(VolumeObject.rectangularBlock),
                Image.asset(_objectAsset(VolumeObject.rectangularBlock)),
                object == VolumeObject.rectangularBlock, () {
              setState(() {
                object = VolumeObject.rectangularBlock;
                method = VolumeMethod.ruler;
                classifiedRegular = null;
                predictedFloat = null;
                comparisonTested = false;
              });
              _saveDraft();
            }, subtitle: '4 cm × 3 cm × 2 cm'),
            _choiceTile(
                objectLabel(VolumeObject.floatingBlock),
                Image.asset(_objectAsset(VolumeObject.floatingBlock)),
                object == VolumeObject.floatingBlock, () {
              setState(() {
                object = VolumeObject.floatingBlock;
                method = VolumeMethod.overflow;
                classifiedRegular = null;
                predictedFloat = null;
                comparisonTested = false;
              });
              _saveDraft();
            },
                subtitle: tr('Partly floating', 'Bahagyang lumulutang',
                    'Bahagyang molutaw')),
          ),
          const SizedBox(height: 10),
          _labPanel(Column(children: [
            Text(tr('Shape classification', 'Uri ng hugis', 'Klase sa porma'),
                style:
                    const TextStyle(color: _ink, fontWeight: FontWeight.w900)),
            Wrap(spacing: 8, children: [
              ChoiceChip(
                  label: Text(tr('Regular', 'Regular', 'Regular')),
                  selected: classifiedRegular == true,
                  onSelected: (_) {
                    setState(() => classifiedRegular = true);
                    _saveDraft();
                  }),
              ChoiceChip(
                  label: Text(tr('Irregular', 'Di-regular', 'Dili regular')),
                  selected: classifiedRegular == false,
                  onSelected: (_) {
                    setState(() => classifiedRegular = false);
                    _saveDraft();
                  }),
            ]),
            Text(
                tr('Measuring method', 'Paraan ng pagsukat',
                    'Pamaagi sa pagsukod'),
                style:
                    const TextStyle(color: _ink, fontWeight: FontWeight.w900)),
            Wrap(spacing: 8, children: [
              ChoiceChip(
                  label: Text(methodLabel(VolumeMethod.ruler)),
                  selected: method == VolumeMethod.ruler,
                  onSelected: (_) {
                    setState(() => method = VolumeMethod.ruler);
                    _saveDraft();
                  }),
              ChoiceChip(
                  label: Text(methodLabel(VolumeMethod.overflow)),
                  selected: method == VolumeMethod.overflow,
                  onSelected: (_) {
                    setState(() => method = VolumeMethod.overflow);
                    _saveDraft();
                  }),
            ]),
            Text(
                tr('Prediction: Float or Sink?', 'Hula: Lulutang o Lulubog?',
                    'Tagna: Molutaw o Malunod?'),
                style:
                    const TextStyle(color: _ink, fontWeight: FontWeight.w900)),
            Wrap(spacing: 8, children: [
              ChoiceChip(
                  label: Text(tr('Float', 'Lulutang', 'Molutaw')),
                  selected: predictedFloat == true,
                  onSelected: (_) {
                    setState(() => predictedFloat = true);
                    _saveDraft();
                  }),
              ChoiceChip(
                  label: Text(tr('Sink', 'Lulubog', 'Malunod')),
                  selected: predictedFloat == false,
                  onSelected: (_) {
                    setState(() => predictedFloat = false);
                    _saveDraft();
                  }),
            ]),
          ])),
          const SizedBox(height: 12),
          _labPanel(Column(children: [
            Text(
                tr('Comparison Chart', 'Talahanayan ng Paghahambing',
                    'Tsart sa Pagtandi'),
                style: const TextStyle(
                    color: _ink, fontSize: 18, fontWeight: FontWeight.w900)),
            _valueCard('${first?['object'] ?? 'First experiment'}',
                '${first?['displaced_ml'] ?? '—'} cm³'),
            const SizedBox(height: 7),
            _valueCard(
                objectLabel(object),
                comparisonTested
                    ? '${object.volumeCm3.toStringAsFixed(0)} cm³ • '
                        '${object.floating ? tr('Float', 'Lulutang', 'Molutaw') : tr('Sink', 'Lulubog', 'Malunod')}'
                    : '—'),
            if (object.floating && comparisonTested)
              Text(
                  tr(
                      'Only ${object.displacedCm3.toStringAsFixed(0)} cm³ '
                          'of its total ${object.volumeCm3.toStringAsFixed(0)} cm³ '
                          'displaces water.',
                      '${object.displacedCm3.toStringAsFixed(0)} cm³ lamang ang '
                          'naililipat na tubig.',
                      '${object.displacedCm3.toStringAsFixed(0)} cm³ lamang ang '
                          'napalhing tubig.'),
                  style: const TextStyle(color: _ink)),
          ])),
        ]),
        icon: Icons.compare_arrows_rounded);
  }

  Widget _reviewStep() => _stepFrame(
      tr(
          'Check your results before submitting.',
          'Suriin ang mga resulta bago isumite.',
          'Susiha ang mga resulta una isumite.'),
      Column(children: [
        _observationTable(review: true),
        const SizedBox(height: 10),
        _labPanel(Column(children: [
          for (final line in [
            tr('2 objects measured', '2 bagay ang nasukat',
                '2 ka butang ang nasukod'),
            tr('Calculations checked', 'Nasuri ang kuwenta',
                'Nasusi ang kuwenta'),
            tr('Observations recorded', 'Naitala ang obserbasyon',
                'Narekord ang obserbasyon'),
          ])
            Row(children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(line,
                      style: const TextStyle(
                          color: _ink, fontWeight: FontWeight.w800)))
            ]),
        ])),
        const SizedBox(height: 10),
        _labPanel(CheckboxListTile(
          value: reviewConfirmed,
          onChanged: (value) {
            setState(() => reviewConfirmed = value ?? false);
            _saveDraft();
          },
          title: Text(
              tr('I reviewed my results.', 'Nasuri ko ang aking mga resulta.',
                  'Nasusi nako ang akong mga resulta.'),
              style: const TextStyle(color: _ink, fontWeight: FontWeight.w900)),
        )),
      ]),
      icon: Icons.fact_check_rounded);

  Widget _completionStep() => Center(
          child: SingleChildScrollView(
        child: _labPanel(Column(children: [
          Image.asset(
              'assets/images/Golden star scientist mascot with goggles-8.png',
              width: 130,
              height: 130,
              fit: BoxFit.contain),
          const Icon(Icons.check_circle, color: Colors.green, size: 70),
          Text(
              tr('Activity Completed!', 'Natapos ang Gawain!',
                  'Nahuman ang Kalihokan!'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: _ink, fontSize: 27, fontWeight: FontWeight.w900)),
          const Text('Session 2 • ACTUALIZE',
              style: TextStyle(color: _ink, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(
              '${tr('Completed steps', 'Natapos na hakbang', 'Nahuman nga mga lakang')}: 10/10',
              style: const TextStyle(color: _ink)),
          Text(
              '${tr('Experiments', 'Eksperimento', 'Eksperimento')}: '
              '${trials.length}',
              style: const TextStyle(color: _ink)),
          Text(
              widget.state.sync.phase.name == 'synced'
                  ? tr('Synced', 'Naka-sync', 'Na-sync')
                  : widget.state.sync.pendingCount > 0
                      ? tr('Pending Sync', 'Naghihintay ng Sync',
                          'Naghulat sa Sync')
                      : tr('Saved Locally', 'Naitala Lokal', 'Narekord Lokal'),
              style: const TextStyle(color: _ink, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          SizedBox(
              width: double.infinity,
              child: _labButton(
                  tr('Return to Home', 'Bumalik sa Home', 'Balik sa Home'),
                  () => Navigator.of(context).pop(),
                  icon: Icons.home_rounded)),
        ])),
      ));

  @override
  Widget build(BuildContext context) {
    if (widget.actualize) return _actualizeScreen();
    return SessionAccessGate(
      state: widget.state,
      sessionNumber: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
              widget.actualize ? 'ACTUALIZE • Session 2' : 'EVOKE • Session 2'),
          actions: [
            DropdownButton<String>(
              value: widget.state.languageCode,
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'tl', child: Text('Tagalog')),
                DropdownMenuItem(value: 'ceb', child: Text('Bisaya')),
              ],
              onChanged: (v) {
                if (v != null) widget.state.setLanguage(v);
              },
            ),
          ],
        ),
        body: FluidBackdrop(
            child: ListView(padding: const EdgeInsets.all(16), children: [
          if (widget.actualize)
            FluidCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      tr(
                          'Determine & Measure Volume',
                          'Tukuyin at Sukatin ang Volume',
                          'Tinoa ug Sukda ang Volume'),
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                      '${step + 1} / 10 • ${tr(stepTitles[step][0], stepTitles[step][1], stepTitles[step][2])}'),
                  LinearProgressIndicator(value: (step + 1) / 10),
                  if (step == 0)
                    Text(tr(
                        'Use the ruler, graduated cylinder, or Eureka can. Handle each instrument carefully.',
                        'Gamitin ang ruler, silindrong may sukat, o Eureka can. Ingatan ang bawat instrumento.',
                        'Gamita ang ruler, silindro nga adunay sukod, o Eureka can. Ampingi ang matag instrumento.')),
                ])),
          const SizedBox(height: 12),
          _instrument(),
          const SizedBox(height: 12),
          _controls(),
          if (message != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(message!,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          const SizedBox(height: 12),
          _log(),
          const SizedBox(height: 12),
          if (widget.actualize && !completed)
            FilledButton(
              onPressed: step == 9 ? _submit : _advance,
              child: Text(step == 9
                  ? tr('Review and submit', 'Suriin at isumite',
                      'Susiha ug isumite')
                  : tr('Next step', 'Susunod na hakbang', 'Sunod nga lakang')),
            ),
          if (widget.actualize &&
              step == 8 &&
              trials.map((r) => r['object']).toSet().length < 2)
            TextButton(
              onPressed: () async {
                _reset();
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('session_2_actualize_step', 1);
                if (mounted) setState(() => step = 1);
              },
              child: Text(tr('Measure another object',
                  'Sukatin ang ibang bagay', 'Sukda ang laing butang')),
            ),
          if (completed)
            FilledButton(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SessionAccessGate(
                        state: widget.state,
                        sessionNumber: 2,
                        child: widget.nextStage),
                  )),
              child: Text(tr(
                  'Next activity', 'Susunod na gawain', 'Sunod nga kalihokan')),
            ),
        ])),
      ),
    );
  }
}

class _MeniscusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 3)
      ..quadraticBezierTo(size.width / 2, size.height * .85, size.width, 3);
    canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF007DD4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ActualizeScreen extends StatelessWidget {
  const ActualizeScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  Widget build(BuildContext context) => VolumeLabScreen(
      actualize: true,
      state: state,
      nextStage: GameScreen(state: state, audio: audio));
}
