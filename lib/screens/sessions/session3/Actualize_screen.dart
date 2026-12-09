import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';

const navy = Color(0xFF071356),
    blue = Color(0xFF075BEE),
    cyan = Color(0xFF00CDE8);

class ActualizeScreen extends StatefulWidget {
  const ActualizeScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  State<ActualizeScreen> createState() => _ActualizeScreenState();
}

class _ActualizeScreenState extends State<ActualizeScreen> {
  final prefs = SharedPreferencesAsync();
  static const key = 'session3_actualize_activity_v1';
  static const masses = [40.0, 80.0, 100.0, 150.0];
  final measured = <int, double>{}, observed = <int, int>{};
  int step = 0, selected = 0, pellets = 0;
  double? capsuleBase;
  bool tared = false, onScale = false, inWater = false, completed = false;
  String language = 'en';
  String? feedback;
  double? get mass => selected == 4
      ? (capsuleBase == null ? null : capsuleBase! + 10 * pellets)
      : masses[selected];
  int? get outcome {
    final m = mass;
    if (m == null) return null;
    if (m < 70) return 0;
    if (m < 100) return 1;
    if (m == 100) return 2;
    return 3;
  }

  bool get allCore => List.generate(4, (i) => i).every(observed.containsKey);
  String t(String en, String tl, String ceb) => language == 'tl'
      ? tl
      : language == 'ceb'
          ? ceb
          : en;
  String name(int i) => [
        t('Light Hollow Cube', 'Magaan na Guwang na Kubo',
            'Gaan nga Haw-ang nga Kubo'),
        t('Composite Cube', 'Pinagsamang Kubo', 'Sinagol nga Kubo'),
        t('Neutral Cube', 'Neutral na Kubo', 'Neutral nga Kubo'),
        t('Loaded Cube', 'Mabigat na Kubo', 'Bug-at nga Kubo'),
        t('Adjustable Capsule', 'Naaayos na Kapsula', 'Ma-adjust nga Kapsula'),
      ][i];
  String result(int i) => [
        t('Floats High', 'Lumutang nang mataas', 'Milutaw sa taas'),
        t('Floats Low', 'Lumutang nang mababa', 'Milutaw sa ubos'),
        t('Remains Suspended', 'Nanatiling nakalutang', 'Nagpabiling naglutaw'),
        t('Sinks to the Bottom', 'Lumulubog sa ilalim', 'Milunod sa ilawom'),
      ][i];

  @override
  void initState() {
    super.initState();
    language = widget.state.languageCode;
    restore();
  }

  Future<void> restore() async {
    final raw = await prefs.getString(key);
    if (raw == null || !mounted) return;
    try {
      final d = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        step = (d['step'] as num? ?? 0).toInt().clamp(0, 4);
        selected = (d['selected'] as num? ?? 0).toInt().clamp(0, 4);
        pellets = (d['pellets'] as num? ?? 0).toInt().clamp(0, 100);
        capsuleBase = (d['capsuleBase'] as num?)?.toDouble();
        tared = d['tared'] == true;
        onScale = d['onScale'] == true;
        inWater = d['inWater'] == true;
        completed = d['completed'] == true;
        if (d['language'] == 'en' ||
            d['language'] == 'tl' ||
            d['language'] == 'ceb') {
          language = d['language'] as String;
        }
        for (final e in (d['measured'] as Map? ?? {}).entries) {
          final i = int.tryParse(e.key.toString());
          if (i != null && i >= 0 && i < 5 && e.value is num) {
            measured[i] = (e.value as num).toDouble();
          }
        }
        for (final e in (d['observed'] as Map? ?? {}).entries) {
          final i = int.tryParse(e.key.toString());
          if (i != null && i >= 0 && i < 5 && e.value is num) {
            observed[i] = (e.value as num).toInt();
          }
        }
      });
    } catch (_) {}
  }

  Future<void> save() => prefs.setString(
      key,
      jsonEncode({
        'step': step,
        'selected': selected,
        'pellets': pellets,
        'capsuleBase': capsuleBase,
        'tared': tared,
        'onScale': onScale,
        'inWater': inWater,
        'completed': completed,
        'language': language,
        'measured': measured.map((k, v) => MapEntry('$k', v)),
        'observed': observed.map((k, v) => MapEntry('$k', v)),
      }));
  void change(VoidCallback action) {
    setState(() {
      action();
      feedback = null;
    });
    save();
  }

  void message(String s) {
    setState(() => feedback = s);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }

  void select(int i) {
    change(() {
      selected = i;
      onScale = false;
      inWater = false;
    });
    widget.audio.effect('tap');
  }

  void weigh() {
    if (!tared) {
      message(t('Tap TARE / ZERO first.', 'Pindutin muna ang TARE / ZERO.',
          'Pislita una ang TARE / ZERO.'));
      return;
    }
    if (mass == null) {
      setCapsuleBase();
      return;
    }
    change(() {
      onScale = true;
      inWater = false;
      step = 2;
    });
  }

  void record() {
    if (!onScale || mass == null) return;
    change(() => measured[selected] = mass!);
    message(t('Mass and density recorded.', 'Naitala ang masa at densidad.',
        'Natala ang masa ug densidad.'));
  }

  void lower({bool gently = true}) {
    if (!measured.containsKey(selected)) {
      message(t(
          'Record mass first.', 'Itala muna ang masa.', 'Itala una ang masa.'));
      return;
    }
    if (!gently) {
      message(t(
          'Lower objects gently to avoid splashing.',
          'Dahan-dahang ibaba upang hindi tumalsik.',
          'Hinay-hinayi ang pagpaubos aron dili mosablig.'));
      return;
    }
    change(() {
      step = 3;
      onScale = false;
      inWater = true;
    });
  }

  void observe(int choice) {
    if (!inWater) {
      message(t(
          'Place the specimen in water first.',
          'Ilagay muna ang specimen sa tubig.',
          'Ibutang una ang specimen sa tubig.'));
      return;
    }
    if (choice != outcome) {
      message(t(
          'Compare its position and density with water.',
          'Ihambing ang posisyon at densidad nito sa tubig.',
          'Itandi ang posisyon ug densidad niini sa tubig.'));
      return;
    }
    change(() => observed[selected] = choice);
    message(t('Correct observation recorded.',
        'Naitala ang tamang obserbasyon.', 'Natala ang hustong obserbasyon.'));
  }

  Future<void> next() async {
    if (step == 0) {
      change(() => step = 1);
      return;
    }
    if (step == 1) {
      weigh();
      return;
    }
    if (step == 2) {
      if (!measured.containsKey(selected)) {
        message(t(
            'Record mass to continue.',
            'Itala ang masa upang magpatuloy.',
            'Itala ang masa aron makapadayon.'));
        return;
      }
      change(() => step = 3);
      return;
    }
    if (step == 3) {
      if (!observed.containsKey(selected)) {
        message(t(
            'Choose the observed result first.',
            'Piliin muna ang napansing resulta.',
            'Pilia una ang naobserbahang resulta.'));
        return;
      }
      change(() {
        step = allCore ? 4 : 1;
        if (!allCore) {
          selected = List.generate(4, (i) => i)
              .firstWhere((i) => !observed.containsKey(i));
        }
        onScale = false;
        inWater = false;
      });
      return;
    }
    if (!allCore) {
      message(t('Test specimens A–D first.', 'Subukan muna ang A–D.',
          'Sulayi una ang A–D.'));
      return;
    }
    change(() => completed = true);
    await SessionStageProgress.complete(3, 'actualize', state: widget.state);
    if (!mounted) return;
    Navigator.pop(context);
  }

  void back() {
    if (step == 0) {
      Navigator.maybePop(context);
    } else {
      change(() => step--);
    }
  }

  Future<void> setCapsuleBase() async {
    final c =
        TextEditingController(text: capsuleBase?.toStringAsFixed(0) ?? '');
    final value = await showDialog<double>(
        context: context,
        builder: (ctx) => AlertDialog(
              title: Text(t('Set capsule base mass',
                  'Itakda ang panimulang masa', 'Itakda ang sinugdanang masa')),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(t(
                    'The supplied lab does not specify E’s starting mass. Enter the measured sealed-capsule mass in grams.',
                    'Hindi tinukoy ang panimulang masa ng E. Ilagay ang nasukat na masa sa gramo.',
                    'Wala gitakda ang sinugdanang masa sa E. Isulod ang nasukod nga masa sa gramo.')),
                const SizedBox(height: 10),
                TextField(
                    controller: c,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'g', border: OutlineInputBorder())),
              ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(t('Cancel', 'Kanselahin', 'Kanselahon'))),
                FilledButton(
                    onPressed: () {
                      final n = double.tryParse(c.text.trim());
                      if (n != null && n > 0) Navigator.pop(ctx, n);
                    },
                    child: Text(t('Set', 'Itakda', 'Itakda'))),
              ],
            ));
    c.dispose();
    if (value == null || !mounted) return;
    change(() {
      capsuleBase = value;
      measured.remove(4);
      observed.remove(4);
      onScale = false;
      inWater = false;
    });
  }

  void addPellet() {
    if (capsuleBase == null) {
      setCapsuleBase();
      return;
    }
    change(() {
      pellets++;
      measured.remove(4);
      observed.remove(4);
      onScale = false;
      inWater = false;
    });
  }

  Future<void> reset() async {
    final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              title: Text(t('Reset activity?', 'I-reset ang gawain?',
                  'I-reset ang kalihokan?')),
              content: Text(t(
                  'All measurements and observations will be cleared.',
                  'Mabubura ang lahat ng sukat at obserbasyon.',
                  'Mapapas ang tanang sukod ug obserbasyon.')),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(t('Cancel', 'Kanselahin', 'Kanselahon'))),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(t('Reset', 'I-reset', 'I-reset'))),
              ],
            ));
    if (yes != true || !mounted) return;
    change(() {
      step = 0;
      selected = 0;
      pellets = 0;
      capsuleBase = null;
      tared = false;
      onScale = false;
      inWater = false;
      completed = false;
      measured.clear();
      observed.clear();
    });
  }

  Widget pill(String s) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
            color: const Color(0xD9E7FBFF),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: cyan, width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x4400AADD), blurRadius: 8)
            ]),
        child: Text(s,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: navy, fontWeight: FontWeight.w800, fontSize: 13)),
      );
  Widget actualizeTitle() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
            color: const Color(0xD9E7FBFF),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: cyan, width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x4400AADD), blurRadius: 8)
            ]),
        child: const Text('⚗  ACTUALIZE',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: navy, fontWeight: FontWeight.w900, fontSize: 20)),
      );
  Widget languagePill() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
            color: const Color(0xD9E7FBFF),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: cyan, width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x4400AADD), blurRadius: 8)
            ]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Image.asset('assets/images/Glossy globe with E, T, and B.png',
              width: 23, height: 23, fit: BoxFit.contain),
          const SizedBox(width: 5),
          Text(
              language == 'tl'
                  ? 'Tagalog'
                  : language == 'ceb'
                      ? 'Bisaya'
                      : 'English',
              style: const TextStyle(
                  color: navy, fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(width: 2),
          const Icon(Icons.keyboard_arrow_down_rounded, color: navy, size: 18),
        ]),
      );
  Widget panel(Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
          color: const Color(0xD7F3FCFF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x440077AA), blurRadius: 12, offset: Offset(0, 4))
          ]),
      child: child);
  Widget art(int i) {
    const assets = [
      'assets/images/Clear glass hollow cube specimen-2.png',
      'assets/images/Brushed silver and ivory cube-3.png',
      'assets/images/Brushed silver cube specimen-4.png',
      'assets/images/Dark charcoal metallic cube specimen-1.png',
      'assets/images/Empty Waterproof Capsule with Blue Cap-7.png',
    ];
    if (i == 4) {
      return Stack(fit: StackFit.expand, children: [
        Image.asset(assets[i], fit: BoxFit.contain),
        Positioned(
            right: 0,
            bottom: 0,
            width: 30,
            height: 30,
            child: DecoratedBox(
                decoration: BoxDecoration(
                    color: const Color(0xEFFFFFFF),
                    shape: BoxShape.circle,
                    border: Border.all(color: cyan)),
                child: Image.asset(
                    'assets/images/Shiny Stainless Steel Weight Pellet-8.png',
                    fit: BoxFit.contain))),
      ]);
    }
    return Image.asset(assets[i], fit: BoxFit.contain);
  }

  Widget scale() => Semantics(
      label:
          t('Digital balance', 'Digital na timbangan', 'Digital nga timbangan'),
      button: true,
      child: GestureDetector(
          onTap: step == 1 ? weigh : null,
          child: SizedBox(
              height: 155,
              child: Stack(alignment: Alignment.bottomCenter, children: [
                Positioned.fill(
                    child: Image.asset(
                        'assets/images/Aqua Glossy Digital Scale-2.png',
                        fit: BoxFit.contain)),
                if (onScale && mass != null)
                  Positioned(
                      top: 0,
                      child: SizedBox(
                          width: 53, height: 53, child: art(selected))),
                Positioned(
                    left: 10,
                    right: 42,
                    bottom: 25,
                    child: Center(
                        child: Container(
                            color: const Color(0xDD001C4A),
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Text(
                                onScale && mass != null
                                    ? '${mass!.toStringAsFixed(1)} g'
                                    : '0.0 g',
                                style: const TextStyle(
                                    color: Color(0xFFB9FFFF),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900))))),
                Positioned(
                    right: 0,
                    bottom: 10,
                    child: Semantics(
                        label: 'TARE / ZERO',
                        button: true,
                        child: InkWell(
                            onTap: () => change(() {
                                  tared = true;
                                  onScale = false;
                                }),
                            child: Container(
                                constraints: const BoxConstraints(
                                    minWidth: 50, minHeight: 48),
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                    color: const Color(0xE800D9EE),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: Colors.white, width: 2)),
                                child: const Center(
                                    child: Text('TARE /\nZERO',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: navy,
                                            fontWeight: FontWeight.w900))))))),
              ]))));
  Widget tank() => GestureDetector(
      onTap: step == 3 ? lower : null,
      onLongPress: step == 3 ? () => lower(gently: false) : null,
      child: Semantics(
          label: t(
              'Pure water tank; tap to lower gently',
              'Tangke ng purong tubig; pindutin upang dahan-dahang ibaba',
              'Tangke sa putli nga tubig; pislita aron hinay nga ipaubos'),
          button: step == 3,
          child: SizedBox(
              height: 155,
              child: LayoutBuilder(
                  builder: (context, box) => Stack(children: [
                        Positioned(
                            left: 12,
                            right: 12,
                            bottom: 15,
                            height: 85,
                            child: Container(
                                decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                  Color(0x7700EFFF),
                                  Color(0xBB00B7EE),
                                  Color(0x880077DD)
                                ])))),
                        if (inWater)
                          AnimatedPositioned(
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOutCubic,
                              left: box.maxWidth / 2 - 24,
                              top: [49.0, 68.0, 86.0, 109.0][outcome ?? 2],
                              child: SizedBox(
                                  width: 48, height: 48, child: art(selected))),
                        Positioned.fill(
                            child: Image.asset(
                                'assets/images/Empty transparent glass test tank-6.png',
                                fit: BoxFit.contain)),
                        if (inWater)
                          const Positioned(
                              right: 0,
                              top: 42,
                              child: Icon(Icons.arrow_upward,
                                  color: blue, size: 22)),
                        if (inWater)
                          const Positioned(
                              right: 0,
                              bottom: 20,
                              child: Icon(Icons.arrow_downward,
                                  color: navy, size: 22)),
                      ])))));
  Widget apparatus() => panel(Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: scale()),
          const SizedBox(width: 6),
          Expanded(child: tank())
        ]),
        const SizedBox(height: 9),
        Text(
            [
              t(
                  'Zero the scale before measuring. Pure water: 1.00 g/cm³',
                  'I-zero ang timbangan bago magsukat. Purong tubig: 1.00 g/cm³',
                  'I-zero ang timbangan sa dili pa magsukod. Putli nga tubig: 1.00 g/cm³'),
              t(
                  'Tap TARE / ZERO, select a specimen, then tap the balance.',
                  'Pindutin ang TARE / ZERO, pumili, saka pindutin ang timbangan.',
                  'Pislita ang TARE / ZERO, pagpili, dayon pislita ang timbangan.'),
              t(
                  'Read the mass in grams and record it.',
                  'Basahin ang masa sa gramo at itala ito.',
                  'Basaha ang masa sa gramo ug itala kini.'),
              t(
                  'Lower the specimen gently. Observe its position.',
                  'Dahan-dahang ibaba ang specimen. Obserbahan ang posisyon.',
                  'Hinay-hinaya ang pagpaubos. Obserbahi ang posisyon.'),
            ][step],
            textAlign: TextAlign.center,
            style: const TextStyle(color: navy, fontWeight: FontWeight.w700)),
        if (step == 2)
          TextButton.icon(
              onPressed: record,
              icon: const Icon(Icons.edit_note),
              label:
                  Text(t('Record mass', 'Itala ang masa', 'Itala ang masa'))),
        if (step == 3 && !inWater)
          TextButton.icon(
              onPressed: lower,
              icon: const Icon(Icons.water_drop),
              label: Text(
                  t('Lower into water', 'Ibaba sa tubig', 'Ipaubos sa tubig'))),
      ]));
  Widget specimens() => panel(Column(children: [
        pill(t(
            'Select a specimen • 100 cm³ each',
            'Pumili ng specimen • 100 cm³ bawat isa',
            'Pagpili og specimen • 100 cm³ matag usa')),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (context, box) {
          return Wrap(
            spacing: 5,
            runSpacing: 7,
            alignment: WrapAlignment.center,
            children: List.generate(5, (i) {
              return SizedBox(
                width: box.maxWidth < 480
                    ? (box.maxWidth - 12) / 3
                    : (box.maxWidth - 24) / 5,
                child: InkWell(
                  onTap: () => select(i),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 160),
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: selected == i
                          ? const Color(0xFFC2F9FA)
                          : const Color(0xEAFFFFFF),
                      border: Border.all(
                          color: selected == i ? blue : cyan,
                          width: selected == i ? 3 : 1.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: blue,
                          child: Text(String.fromCharCode(65 + i),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                      SizedBox(height: 70, child: art(i)),
                      Text(name(i),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: navy,
                              fontSize: 11,
                              fontWeight: FontWeight.w800)),
                      Text(
                          i == 4
                              ? '+10 g'
                              : '${masses[i].toStringAsFixed(0)} g',
                          style: const TextStyle(
                              color: navy,
                              fontSize: 13,
                              fontWeight: FontWeight.w900)),
                      if (observed.containsKey(i))
                        const Icon(Icons.check_circle,
                            color: Colors.green, size: 17),
                    ]),
                  ),
                ),
              );
            }),
          );
        }),
      ]));
  Widget capsule() => Padding(
      padding: const EdgeInsets.only(top: 9),
      child: panel(Column(children: [
        Text(
            t(
                'Sealed capsule • exterior volume stays 100 cm³',
                'Selyadong kapsula • nananatiling 100 cm³ ang panlabas na bolyum',
                'Siradong kapsula • magpabiling 100 cm³ ang gawas nga bolyum'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: navy, fontWeight: FontWeight.w700)),
        Wrap(spacing: 6, alignment: WrapAlignment.center, children: [
          TextButton(
              onPressed: setCapsuleBase,
              child: Text(capsuleBase == null
                  ? t('Set base mass', 'Itakda ang panimulang masa',
                      'Itakda ang sinugdanang masa')
                  : '${capsuleBase!.toStringAsFixed(1)} g')),
          FilledButton.icon(
              onPressed: addPellet,
              icon: const Icon(Icons.add),
              label: Text(t('Add 10 g pellet', 'Magdagdag ng 10 g pellet',
                  'Dugang og 10 g pellet'))),
        ]),
        Text('${pellets * 10} g ${t('added', 'idinagdag', 'gidugang')}',
            style: const TextStyle(color: navy)),
      ])));
  Widget choices() => panel(Column(children: [
        Text(
            t(
                'Buoyant force ↑     Weight ↓',
                'Puwersa ng paglutang ↑     Bigat ↓',
                'Puwersa sa paglutaw ↑     Gibug-aton ↓'),
            style: const TextStyle(color: navy, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Wrap(
            spacing: 5,
            runSpacing: 5,
            alignment: WrapAlignment.center,
            children: List.generate(
                4,
                (i) => ChoiceChip(
                    label:
                        Text(result(i), style: const TextStyle(fontSize: 12)),
                    selected: observed[selected] == i,
                    onSelected: (_) => observe(i)))),
        Text(
            t(
                'Lower objects gently to avoid splashing.',
                'Dahan-dahang ibaba upang hindi tumalsik.',
                'Hinay-hinayi ang pagpaubos aron dili mosablig.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: navy, fontSize: 12)),
      ]));
  Widget compare() => panel(Column(children: [
        Wrap(
            spacing: 5,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(
                4,
                (i) => SizedBox(
                    width: 130,
                    child: Column(children: [
                      pill(
                          '${String.fromCharCode(65 + i)}  ${masses[i].toStringAsFixed(0)} g'),
                      SizedBox(
                          height: 105,
                          child: Stack(children: [
                            Positioned(
                                left: 10,
                                right: 10,
                                bottom: 12,
                                height: 62,
                                child:
                                    Container(color: const Color(0x8800DDF4))),
                            Positioned(
                                left: 45,
                                top: [31.0, 42.0, 51.0, 68.0][i],
                                child: SizedBox(
                                    width: 40, height: 40, child: art(i))),
                            Positioned.fill(
                                child: Image.asset(
                                    'assets/images/Empty transparent glass test tank-6.png',
                                    fit: BoxFit.contain)),
                          ])),
                      pill(observed[i] == null ? '—' : result(observed[i]!)),
                    ])))),
        const SizedBox(height: 7),
        Text(
            t(
                'E: Add pellets, measure again, then test in water.',
                'E: Magdagdag ng pellet, sukatin muli, saka subukan sa tubig.',
                'E: Dugangi og pellet, sukda pag-usab, dayon sulayi sa tubig.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
        TextButton.icon(
            onPressed: () => change(() {
                  selected = 4;
                  step = 1;
                  onScale = false;
                  inWater = false;
                }),
            icon: const Icon(Icons.science_outlined),
            label: Text(t('Test capsule E', 'Subukan ang kapsula E',
                'Sulayi ang kapsula E'))),
        if (measured[4] != null)
          Text(
              '${t('Your reading', 'Iyong sukat', 'Imong sukod')}: ${measured[4]!.toStringAsFixed(1)} g • ${(measured[4]! / 100).toStringAsFixed(2)} g/cm³'),
        if (observed[4] != null)
          Text(
              '${t('Your observation', 'Iyong obserbasyon', 'Imong obserbasyon')}: ${result(observed[4]!)}'),
      ]));
  Widget cell(String s, {bool header = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      child: Text(s,
          textAlign: TextAlign.center,
          maxLines: 3,
          style: TextStyle(
              color: navy,
              fontSize: 10,
              fontWeight: header ? FontWeight.w900 : FontWeight.w600)));
  Widget log() =>
      panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            t('▤  Lab log', '▤  Tala ng laboratoryo', '▤  Tala sa laboratoryo'),
            style: const TextStyle(
                color: navy, fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Table(
            border: TableBorder.all(color: blue, width: .8),
            columnWidths: const {
              0: FlexColumnWidth(1.7),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1.2),
              3: FlexColumnWidth(1.5)
            },
            children: [
              TableRow(
                  decoration: const BoxDecoration(color: Color(0xFFAAEDFC)),
                  children: [
                    cell(t('Specimen', 'Specimen', 'Specimen'), header: true),
                    cell(t('Mass', 'Masa', 'Masa'), header: true),
                    cell(t('Density', 'Densidad', 'Densidad'), header: true),
                    cell(t('Result', 'Resulta', 'Resulta'), header: true)
                  ]),
              for (var i = 0; i < 5; i++)
                TableRow(children: [
                  cell('${String.fromCharCode(65 + i)}. ${name(i)}'),
                  cell(measured[i] == null
                      ? '—'
                      : '${measured[i]!.toStringAsFixed(1)} g'),
                  cell(measured[i] == null
                      ? '—'
                      : '${(measured[i]! / 100).toStringAsFixed(2)} g/cm³'),
                  cell(observed[i] == null ? '—' : result(observed[i]!)),
                ]),
            ]),
      ]));
  Widget imageAction(String asset, String label, VoidCallback onTap) =>
      Semantics(
          button: true,
          label: label,
          child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(36),
              child: AspectRatio(
                  aspectRatio: 3,
                  child: Image.asset(asset, fit: BoxFit.contain))));

  Widget actions() => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
              flex: 2,
              child: imageAction(
                  widget.state.lightMode
                      ? 'assets/images/Glossy ice-blue reset button-1.png'
                      : 'assets/images/Glowing dark mode reset button.png',
                  t('Reset', 'I-reset', 'I-reset'),
                  reset)),
          const SizedBox(width: 10),
          Expanded(
              flex: 3,
              child: imageAction(
                  step == 0
                      ? 'assets/images/Glossy blue Start Activity button.png'
                      : step == 4
                          ? 'assets/images/concept/Glossy blue Done button.png'
                          : 'assets/images/Next_button.png',
                  step == 0
                      ? t('Start Activity', 'Simulan ang Gawain',
                          'Sugdi ang Kalihokan')
                      : step == 4
                          ? t('Done', 'Tapos na', 'Nahuman')
                          : t('Next', 'Susunod', 'Sunod'),
                  next)),
        ],
      );

  Widget header() {
    final backButton = IconButton(
        tooltip: t('Back', 'Bumalik', 'Balik'),
        onPressed: back,
        icon: const Icon(Icons.arrow_back_rounded, color: navy, size: 30));
    final languageMenu = PopupMenuButton<String>(
        tooltip: t('Language', 'Wika', 'Pinulongan'),
        initialValue: language,
        onSelected: (v) {
          change(() => language = v);
          if (v != 'ceb') widget.state.setLanguage(v);
        },
        itemBuilder: (_) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'tl', child: Text('Tagalog')),
              PopupMenuItem(value: 'ceb', child: Text('Bisaya')),
            ],
        child: languagePill());
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < 430) {
        return Row(children: [
          backButton,
          Expanded(
              child: FittedBox(fit: BoxFit.scaleDown, child: actualizeTitle())),
          languageMenu,
        ]);
      }
      return SizedBox(
          height: 54,
          child: Stack(children: [
            Align(alignment: Alignment.centerLeft, child: backButton),
            Center(child: actualizeTitle()),
            Align(alignment: Alignment.centerRight, child: languageMenu),
          ]));
    });
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      t('Measure & Compare Mass', 'Sukatin at Ihambing ang Masa',
          'Sukda ug Itandi ang Masa'),
      t('Calibrate & Select', 'I-calibrate at Pumili',
          'I-calibrate ug Pagpili'),
      t('Measure & Log Mass', 'Sukatin at Itala ang Masa',
          'Sukda ug Itala ang Masa'),
      t('Test in Water', 'Subukan sa Tubig', 'Sulayi sa Tubig'),
      t('Compare Results', 'Ihambing ang mga Resulta',
          'Itandi ang mga Resulta'),
    ];
    return Scaffold(
        body: Stack(fit: StackFit.expand, children: [
      Image.asset(
          widget.state.lightMode
              ? 'assets/images/concept/Luminous aquatic learning background-1.png'
              : 'assets/images/concept/Electric blue aquatic study backdrop-2.png',
          fit: BoxFit.cover),
      SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                    child: Column(children: [
                      header(),
                      const SizedBox(height: 8),
                      pill(t('SESSION 3', 'SESYON 3', 'SESYON 3')),
                      const SizedBox(height: 5),
                      pill('${step + 1} / 5'),
                      const SizedBox(height: 9),
                      Text(titles[step],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: navy)),
                      if (step == 0)
                        Text(
                            t(
                                'Measure mass, then observe each object in water.',
                                'Sukatin ang masa, saka obserbahan ang bawat bagay sa tubig.',
                                'Sukda ang masa, dayon obserbahi ang matag butang sa tubig.'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: navy)),
                      const SizedBox(height: 11),
                      if (step == 4) compare() else apparatus(),
                      const SizedBox(height: 11),
                      specimens(),
                      if (selected == 4 && step != 0 && step != 4) capsule(),
                      if (step >= 2 &&
                          step <= 3 &&
                          measured.containsKey(selected)) ...[
                        const SizedBox(height: 8),
                        pill(
                            'ρ = m / V = ${measured[selected]!.toStringAsFixed(0)} / 100 = ${(measured[selected]! / 100).toStringAsFixed(2)} g/cm³'),
                      ],
                      if (step == 3) ...[const SizedBox(height: 9), choices()],
                      const SizedBox(height: 11),
                      log(),
                      if (step == 4) ...[
                        const SizedBox(height: 9),
                        pill(t(
                            'At the same volume, increasing mass increases density.',
                            'Sa parehong bolyum, tumataas ang densidad kapag tumataas ang masa.',
                            'Sa samang bolyum, motaas ang densidad kon motaas ang masa.'))
                      ],
                      if (feedback != null)
                        Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(feedback!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: navy, fontWeight: FontWeight.w700))),
                      const SizedBox(height: 15),
                      actions(),
                    ]),
                  )))),
    ]));
  }
}
