import 'package:flutter/material.dart';
import '../../../widgets/session_access_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';
import 'simulation_screen.dart';

const navy = Color(0xFF071052),
    blue = Color(0xFF075CFF),
    cyan = Color(0xFF16D9EB);

class T {
  const T(this.en, this.tl, this.ceb);
  final String en, tl, ceb;
  String get(String lang) => lang == 'tl'
      ? tl
      : lang == 'ceb'
          ? ceb
          : en;
}

class Lesson {
  const Lesson(
      this.title, this.question, this.concept, this.takeaway, this.next);
  final T title, question, concept, takeaway, next;
}

const lessons = <Lesson>[
  Lesson(
    T('Mass', 'Mass', 'Mass'),
    T(
        'How does changing mass affect floating?',
        'Paano nakaaapekto sa paglutang ang pagbabago ng mass?',
        'Giunsa pag-apekto sa paglutaw ang pag-usab sa mass?'),
    T(
        'Mass is the amount of matter contained in an object. It is measured in grams (g) or kilograms (kg). An object’s mass changes when weights are added or removed.',
        'Ang mass ay ang dami ng matter na taglay ng isang bagay. Sinusukat ito sa grams (g) o kilograms (kg). Nagbabago ito kapag dinadagdagan o binabawasan ang bigat ng bagay.',
        'Ang mass mao ang gidaghanon sa matter nga anaa sa usa ka butang. Gisukod kini sa grams (g) o kilograms (kg). Mausab kini kung dugangan o kuhaan og gibug-aton ang butang.'),
    T(
        'Keep volume and water the same. Change only the mass.',
        'Panatilihing pareho ang volume at tubig. Mass lamang ang baguhin.',
        'Iparehas ang volume ug tubig. Mass lamang ang usba.'),
    T('Constant Volume', 'Constant Volume', 'Constant Volume'),
  ),
  Lesson(
    T('Constant Volume', 'Constant Volume', 'Constant Volume'),
    T(
        'What does constant volume mean?',
        'Ano ang ibig sabihin ng constant volume?',
        'Unsa ang pasabot sa constant volume?'),
    T(
        'Constant volume is the fixed amount of three-dimensional space an object occupies. It must stay the same to fairly test how changing mass alone affects floating.',
        'Ang constant volume ay ang hindi nagbabagong dami ng espasyong sinasakop ng isang bagay sa tatlong dimensyon (cm³ o m³). Dapat itong manatiling pareho upang patas na masubukan kung paano nakaaapekto ang mass lamang sa paglutang.',
        'Ang constant volume mao ang dili mausab nga gidaghanon sa espasyo nga giokupar sa usa ka butang sa tulo ka dimensyon (cm³ o m³). Kinahanglan magpabilin kining parehas aron patas nga masuta kung giunsa sa mass lamang pag-apekto sa paglutaw.'),
    T(
        'Only mass changes; volume stays the same.',
        'Mass lamang ang nagbabago; nananatiling pareho ang volume.',
        'Mass lamang ang mausab; magpabiling parehas ang volume.'),
    T('Density Formula', 'Pormula ng Density', 'Pormula sa Density'),
  ),
  Lesson(
    T('Density Formula', 'Pormula ng Density', 'Pormula sa Density'),
    T(
        'How do mass and volume determine density?',
        'Paano tinutukoy ng mass at volume ang density?',
        'Giunsa pagtino sa mass ug volume ang density?'),
    T(
        'Density is the ratio of an object’s mass to its volume: ρ = m/V. When volume stays constant, increasing mass increases the object’s average density.',
        'Ang density ay ang ratio ng mass ng isang bagay sa volume nito: ρ = m/V. Kapag nananatiling pareho ang volume, ang pagtaas ng mass ay nagpapataas din sa average density ng bagay.',
        'Ang density mao ang ratio sa mass sa usa ka butang ngadto sa volume niini: ρ = m/V. Kung nagpabiling parehas ang volume, ang pagdaghan sa mass makapadugang usab sa average density sa butang.'),
    T(
        'For the same volume, more mass gives a higher density.',
        'Sa parehong volume, mas mataas na mass ang nagbibigay ng mas mataas na density.',
        'Sa parehas nga volume, mas daghang mass nagpasabot og mas taas nga density.'),
    T('Gravitational Weight', 'Bigat Dulot ng Grabidad',
        'Gibug-aton Tungod sa Grabidad'),
  ),
  Lesson(
    T('Gravitational Weight', 'Bigat Dulot ng Grabidad',
        'Gibug-aton Tungod sa Grabidad'),
    T(
        'What is gravitational weight, and how is it related to mass?',
        'Ano ang bigat dulot ng grabidad, at paano ito nauugnay sa mass?',
        'Unsa ang gibug-aton tungod sa grabidad, ug unsa kini kalambigit sa mass?'),
    T(
        'Gravitational weight is the downward force exerted by gravity on an object. It equals mass multiplied by gravitational acceleration: W = mg, where g ≈ 9.8 m/s².',
        'Ang bigat dulot ng grabidad ay ang puwersang pababa na dulot ng gravity sa isang bagay. Kinakalkula ito sa pamamagitan ng pagpaparami ng mass sa acceleration due to gravity: W = mg, kung saan g ≈ 9.8 m/s².',
        'Ang gibug-aton tungod sa grabidad mao ang puwersang paubos nga gipahinabo sa gravity sa usa ka butang. Kalkulahon kini pinaagi sa pagpadaghan sa mass sa acceleration due to gravity: W = mg, diin g ≈ 9.8 m/s².'),
    T(
        'Weight is the gravitational force on a mass, and it grows with mass.',
        'Ang bigat ay puwersa ng grabidad sa isang bagay at tumataas kapag tumataas ang mass.',
        'Ang gibug-aton mao ang puwersa sa grabidad sa usa ka butang ug modaghan kung modaghan ang mass.'),
    T('Buoyant Force', 'Puwersang Pataas', 'Puwersang Pataas'),
  ),
  Lesson(
    T('Buoyant Force', 'Puwersang Pataas', 'Puwersang Pataas'),
    T(
        'How does a fluid push an immersed object upward?',
        'Paano itinutulak pataas ng fluid ang isang nakalubog na bagay?',
        'Giunsa pagtukmod pataas sa fluid ang usa ka nalubog nga butang?'),
    T(
        'Buoyant force is the upward force exerted by a fluid on an immersed object. For a fully submerged object with the same volume in the same fluid, this force remains unchanged.',
        'Ang puwersang pataas ay ang puwersang ibinibigay ng fluid sa isang bagay na nakalubog dito. Nananatili itong hindi nagbabago kung ang bagay ay lubusang nakalubog at may parehong volume sa parehong fluid.',
        'Ang puwersang pataas mao ang puwersang gihatag sa fluid ngadto sa usa ka butang nga nalubog niini. Magpabilin kining dili mausab kung ang butang hingpit nga nalubog ug parehas ang volume niini sulod sa parehas nga fluid.'),
    T(
        'The buoyant force equals the weight of the displaced fluid.',
        'Ang puwersang pataas ay katumbas ng bigat ng nailipat na fluid.',
        'Ang puwersang pataas katumbas sa gibug-aton sa nabalhin na fluid.'),
    T('Displaced Fluid', 'Nailipat na Fluid', 'Nabalhin na Fluid'),
  ),
  Lesson(
    T('Displaced Fluid', 'Nailipat na Fluid', 'Nabalhin na Fluid'),
    T('What is displaced fluid?', 'Ano ang nailipat na fluid?',
        'Unsa ang nabalhin na fluid?'),
    T(
        'Displaced fluid is the liquid pushed aside by an immersed object. The weight of that displaced fluid equals the upward buoyant force on the object.',
        'Ang nailipat na fluid ay ang dami ng liquid na naitutulak o napapalitan ng puwesto kapag inilulubog ang isang bagay. Ang bigat ng nailipat na fluid ay katumbas ng puwersang pataas na sumusuporta sa bagay.',
        'Ang nabalhin na fluid mao ang gidaghanon sa liquid nga natukmod o napalhin sa dihang ilubog ang usa ka butang. Ang gibug-aton sa nabalhin na fluid katumbas sa puwersang pataas nga mosuporta sa butang.'),
    T(
        'For a fully submerged object, displaced water volume equals the object’s volume.',
        'Kapag lubusang nakalubog ang bagay, ang volume ng nailipat na tubig ay katumbas ng volume ng bagay.',
        'Kung hingpit nga nalubog ang butang, ang volume sa nabalhin nga tubig katumbas sa volume sa butang.'),
    T('Buoyant and Weight', 'Ugnayan ng Puwersang Pataas at Bigat',
        'Relasyon sa Puwersang Pataas ug Gibug-aton'),
  ),
  Lesson(
    T('Buoyant and Weight', 'Ugnayan ng Puwersang Pataas at Bigat',
        'Relasyon sa Puwersang Pataas ug Gibug-aton'),
    T(
        'How do buoyant force and weight determine motion?',
        'Paano tinutukoy ng puwersang pataas at bigat ang galaw?',
        'Giunsa pagtino sa puwersang pataas ug gibug-aton ang lihok?'),
    T(
        'The buoyant-to-weight relationship compares the upward buoyant force with the downward gravitational weight (W = mg). Their balance determines whether an object rises, stays suspended, or sinks.',
        'Ito ang balanse sa pagitan ng pataas na buoyant force at pababang bigat (W = mg). Tinutukoy nito kung ang isang bagay ay aangat, mananatiling nakalutang sa loob ng fluid, o lulubog.',
        'Kini ang balanse tali sa pataas nga buoyant force ug paubos nga gibug-aton (W = mg). Kini ang nagtino kung ang usa ka butang mosaka, magpabiling naglutaw sulod sa fluid, o molubog.'),
    T(
        'An object rises if buoyant force is greater than weight, stays suspended if equal, and sinks if less.',
        'Aangat ang bagay kung mas malaki ang puwersang pataas kaysa sa bigat; mananatili sa loob ng fluid kung magkapantay; lulubog kung mas maliit.',
        'Mosaka ang butang kung mas dako ang puwersang pataas kaysa sa gibug-aton; magpabilin sa sulod kung parehas; molubog kung mas gamay.'),
    T('Floating Behavior', 'Gawi ng Paglutang', 'Kinaiya sa Paglutaw'),
  ),
  Lesson(
    T('Floating Behavior', 'Gawi ng Paglutang', 'Kinaiya sa Paglutaw'),
    T(
        'Why does an object float on water?',
        'Bakit lumulutang sa tubig ang isang bagay?',
        'Nganong molutaw sa tubig ang usa ka butang?'),
    T(
        'An object rises or rests at the fluid’s surface when its mass is small enough for its constant volume that its average density (ρ = m/V) is less than the fluid’s density.',
        'Ang isang bagay ay umaangat o nananatili sa ibabaw ng fluid kapag sapat na mababa ang mass nito kaugnay ng hindi nagbabagong volume nito. Sa ganitong kalagayan, ang average density nito (ρ = m/V) ay mas mababa kaysa sa density ng fluid.',
        'Ang usa ka butang mosaka o magpabilin sa ibabaw sa fluid kung igo nga ubos ang mass niini kalabot sa dili mausab nga volume niini. Niining kahimtanga, ang average density niini (ρ = m/V) mas ubos kaysa sa density sa fluid.'),
    T(
        'An object floats if its density is less than water’s density.',
        'Lulutang ang isang bagay kung mas mababa ang density nito kaysa sa density ng tubig.',
        'Molutaw ang usa ka butang kung mas ubos ang density niini kaysa sa density sa tubig.'),
    T('Sinking Behavior', 'Gawi ng Paglubog', 'Kinaiya sa Pagkalubog'),
  ),
  Lesson(
    T('Sinking Behavior', 'Gawi ng Paglubog', 'Kinaiya sa Pagkalubog'),
    T(
        'How does density affect whether an object sinks?',
        'Paano nakaaapekto ang density sa paglubog ng isang bagay?',
        'Giunsa pag-apekto sa density kung molubog ang usa ka butang?'),
    T(
        'An object sinks when increasing its mass makes its downward weight (W = mg) exceed the maximum buoyant force. Its average density then becomes greater than the fluid’s density.',
        'Lumulubog ang isang bagay kapag tumataas ang mass nito hanggang lumampas ang pababang bigat (W = mg) sa pinakamataas na buoyant force. Nagiging mas mataas din ang average density nito kaysa sa density ng fluid.',
        'Molubog ang usa ka butang kung modaghan ang mass niini hangtod molapas ang paubos nga gibug-aton (W = mg) sa kinatas-ang buoyant force. Mahimong mas taas usab ang average density niini kaysa sa density sa fluid.'),
    T(
        'An object denser than water sinks.',
        'Lumulubog ang isang bagay kung mas mataas ang density nito kaysa sa tubig.',
        'Molubog ang usa ka butang kung mas taas ang density niini kaysa sa tubig.'),
    T('Careful Measurement', 'Maingat na Pagsukat', 'Maampingong Pagsukod'),
  ),
  Lesson(
    T(
        'Careful Measurement & Data Logging',
        'Maingat na Pagsukat at Pagtatala ng Datos',
        'Maampingong Pagsukod ug Pagrekord sa Datos'),
    T(
        'How do careful records improve an investigation?',
        'Paano pinabubuti ng maingat na tala ang pagsisiyasat?',
        'Giunsa pagpaayo sa maampingong rekord ang pagsusi?'),
    T(
        'Careful measurement and data logging mean zeroing or checking the weighing scale, accurately recording mass with its units, and documenting whether each object floats or sinks in water.',
        'Ito ay ang responsableng pag-zero o pagsusuri sa weighing scale, wastong pagtatala ng mass kasama ang yunit nito, at pagdodokumento ng obserbasyon kung lumulutang o lumulubog sa tubig ang bawat bagay.',
        'Kini ang responsableng pag-zero o pagsusi sa weighing scale, tukmang pagrekord sa mass uban sa yunit niini, ug pagdokumento kung ang matag butang molutaw o molubog sa tubig.'),
    T(
        'Accurate measurement and clear records improve results.',
        'Ang maingat na pagsukat at malinaw na tala ay nagpapahusay sa mga resulta.',
        'Ang tukmang pagsukod ug klarong mga rekord makatabang sa mas maayong resulta.'),
    T('EVOKE', 'EVOKE', 'EVOKE'),
  ),
];

const illustrations = <String>[
  'assets/images/concept/floating_and_sinking_tank.png',
  'assets/images/concept/dimension_cube.png',
  'assets/images/concept/volume_dimension_cube.png',
  'assets/images/concept/weight_in_air.png',
  'assets/images/concept/suspended_cube_beaker.png',
  'assets/images/concept/displacement_after.png',
  'assets/images/concept/floating_objects_beaker.png',
  'assets/images/concept/floating_block_beaker.png',
  'assets/images/concept/sinking_block_beaker.png',
  'assets/images/simulation_scale_light.png',
];

class ConceptScreen extends StatefulWidget {
  const ConceptScreen({super.key, required this.state, this.sessionNumber = 3});
  final AppState state;
  final int sessionNumber;
  @override
  State<ConceptScreen> createState() => _ConceptScreenState();
}

class _ConceptScreenState extends State<ConceptScreen> {
  final prefs = SharedPreferencesAsync();
  late int page;
  late String language;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    page = widget.state.conceptStepForSession(widget.sessionNumber).clamp(0, 9);
    language = widget.state.languageCode;
    _restore();
  }

  Future<void> _restore() async {
    final p = await prefs.getInt('session3_begin_last_page');
    final l = await prefs.getString('session3_begin_language');
    if (!mounted) return;
    setState(() {
      if (p != null) page = p.clamp(0, 9);
      if (l == 'en' || l == 'tl' || l == 'ceb') language = l!;
    });
  }

  Future<void> selectLanguage(String value) async {
    setState(() => language = value);
    await prefs.setString('session3_begin_language', value);
    if (value != 'ceb') await widget.state.setLanguage(value);
  }

  Future<void> back() async {
    if (page == 0) {
      await Navigator.maybePop(context);
      return;
    }
    setState(() => page--);
    await prefs.setInt('session3_begin_last_page', page);
  }

  Future<void> next() async {
    if (saving) return;
    if (page == 9) {
      await SessionStageProgress.complete(3, 'begin', state: widget.state);
      final audio = AudioService(widget.state);
      if (!mounted) return;
      await Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => SessionAccessGate(
                  state: widget.state,
                  sessionNumber: 3,
                  child: SimulationScreen(state: widget.state, audio: audio))));
      await audio.dispose();
      return;
    }
    setState(() => saving = true);
    final n = page + 1;
    await Future.wait([
      widget.state.saveConceptStep(widget.sessionNumber, n),
      prefs.setInt('session3_begin_last_page', n)
    ]);
    if (mounted) {
      setState(() {
        page = n;
        saving = false;
      });
    }
  }

  String shared(String en, String tl, String ceb) =>
      T(en, tl, ceb).get(language);

  @override
  Widget build(BuildContext context) {
    final dark = !widget.state.lightMode, lesson = lessons[page];
    return Scaffold(
        body: Stack(fit: StackFit.expand, children: [
      Image.asset(
          dark
              ? 'assets/images/concept/Electric blue aquatic study backdrop-2.png'
              : 'assets/images/concept/Luminous aquatic learning background-1.png',
          fit: BoxFit.cover),
      SafeArea(
          child: Column(children: [
        _Header(
            dark: dark,
            language: language,
            page: page + 1,
            onBack: back,
            onLanguage: selectLanguage),
        Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                child: Center(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: Column(children: [
                          Text(lesson.title.get(language),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: dark ? Colors.white : navy,
                                  fontSize: 38,
                                  height: 1.03,
                                  fontWeight: FontWeight.w900)),
                          const SizedBox(height: 5),
                          Text(lesson.question.get(language),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: dark ? const Color(0xFFD8F8FF) : navy,
                                  fontSize: 20,
                                  height: 1.18,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          _Visual(page: page, language: language, dark: dark),
                          const SizedBox(height: 12),
                          _Info(
                              dark: dark,
                              label: shared(
                                  'KEY CONCEPT',
                                  'MAHALAGANG KONSEPTO',
                                  'IMPORTANTENG KONSEPTO'),
                              text: lesson.concept.get(language)),
                          const SizedBox(height: 12),
                          _Takeaway(
                              dark: dark, text: lesson.takeaway.get(language)),
                          const SizedBox(height: 16),
                          _Next(
                              label: shared('Next', 'Susunod', 'Sunod'),
                              saving: saving,
                              onTap: next),
                          const SizedBox(height: 6),
                          Text(
                              '${shared('Up next', 'Susunod na paksa', 'Sunod nga hisgutan')}: ${lesson.next.get(language)}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: dark ? const Color(0xFFD8F8FF) : navy,
                                  fontSize: 16,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w700)),
                        ]))))),
      ])),
    ]));
  }
}

class _Header extends StatelessWidget {
  const _Header(
      {required this.dark,
      required this.language,
      required this.page,
      required this.onBack,
      required this.onLanguage});
  final bool dark;
  final String language;
  final int page;
  final Future<void> Function() onBack;
  final ValueChanged<String> onLanguage;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(5, 5, 8, 3),
      child: Column(children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                    tooltip: 'Back',
                    onPressed: onBack,
                    icon: Icon(Icons.arrow_back_rounded,
                        color: dark ? Colors.white : navy, size: 34)),
              ),
              Text('BEGIN',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: dark ? Colors.white : navy,
                      fontSize: 28,
                      fontWeight: FontWeight.w900)),
              Align(
                alignment: Alignment.centerRight,
                child: PopupMenuButton<String>(
                    key: const ValueKey('session3-begin-language'),
                    initialValue: language,
                    onSelected: onLanguage,
                    itemBuilder: (_) => const [
                          PopupMenuItem(value: 'en', child: Text('English')),
                          PopupMenuItem(value: 'tl', child: Text('Tagalog')),
                          PopupMenuItem(value: 'ceb', child: Text('Bisaya'))
                        ],
                    child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                            color: dark
                                ? const Color(0xE6072855)
                                : Colors.white.withValues(alpha: .9),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: cyan, width: 2)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Image.asset(
                              'assets/images/Glossy globe with E, T, and B.png',
                              width: 25,
                              height: 25),
                          const SizedBox(width: 3),
                          Text(
                              language == 'tl'
                                  ? 'Tagalog'
                                  : language == 'ceb'
                                      ? 'Bisaya'
                                      : 'English',
                              style: TextStyle(
                                  color: dark ? Colors.white : navy,
                                  fontWeight: FontWeight.w800)),
                          const Icon(Icons.keyboard_arrow_down,
                              color: blue, size: 19),
                        ]))),
              ),
            ],
          ),
        ),
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 5),
            decoration: BoxDecoration(
                color: dark ? const Color(0xE6072855) : const Color(0xDDE4FBFF),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: cyan, width: 3),
                boxShadow: const [
                  BoxShadow(color: Color(0x5531E4FF), blurRadius: 12)
                ]),
            child: Text('SESSION 3',
                style: TextStyle(
                    color: dark ? Colors.white : navy,
                    fontSize: 22,
                    fontWeight: FontWeight.w900))),
        const SizedBox(height: 2),
        Text('$page / 10',
            style: TextStyle(
                color: dark ? Colors.white : navy,
                fontSize: 20,
                fontWeight: FontWeight.w900)),
      ]));
}

class _Visual extends StatelessWidget {
  const _Visual(
      {required this.page, required this.language, required this.dark});
  final int page;
  final String language;
  final bool dark;
  String tr(String en, String tl, String ceb) => T(en, tl, ceb).get(language);
  Widget chip(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cyan, width: 2)),
      child: Text(text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: navy, fontWeight: FontWeight.w900)));
  @override
  Widget build(BuildContext context) {
    final labels = <String>[
      tr(
          'Less mass   •   More mass',
          'Mas mababang mass   •   Mas mataas na mass',
          'Mas gamay nga mass   •   Mas daghang mass'),
      tr(
          'Light cube 40 g   •   Heavy cube 100 g\nV = 100 cm³',
          'Magaan 40 g   •   Mabigat 100 g\nV = 100 cm³',
          'Gaan 40 g   •   Bug-at 100 g\nV = 100 cm³'),
      'ρ = m/V   •   0.4 g/cm³ < 1.0 g/cm³',
      'W = mg   •   g ≈ 9.8 m/s²',
      tr('Buoyant force ↑', 'Puwersang pataas ↑', 'Puwersang pataas ↑'),
      tr(
          'BEFORE 100 mL   •   AFTER 150 mL\n50 mL displaced',
          'BAGO 100 mL   •   PAGKATAPOS 150 mL\n50 mL nailipat',
          'SA WALA PA 100 mL   •   HUMAN 150 mL\n50 mL nabalhin'),
      tr(
          'Rises   •   Stays suspended   •   Sinks',
          'Aangat   •   Mananatili   •   Lulubog',
          'Mosaka   •   Magpabilin   •   Molubog'),
      tr('Less dense than water', 'Mas mababa ang density sa tubig',
          'Mas ubos ang density sa tubig'),
      tr('More dense than water', 'Mas mataas ang density sa tubig',
          'Mas taas ang density sa tubig'),
      tr('Mass (g)   •   Observation   ✓', 'Mass (g)   •   Obserbasyon   ✓',
          'Mass (g)   •   Obserbasyon   ✓'),
    ];
    return Container(
        width: double.infinity,
        height: 290,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: dark
                ? const Color(0xD9072147)
                : Colors.white.withValues(alpha: .84),
            borderRadius: BorderRadius.circular(28),
            border:
                Border.all(color: Colors.white.withValues(alpha: .9), width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x3300A7D9), blurRadius: 15)
            ]),
        child: Column(children: [
          chip(labels[page]),
          const SizedBox(height: 5),
          Expanded(
              child: page == 5
                  ? Row(children: [
                      Expanded(
                          child: Image.asset(
                              'assets/images/concept/displacement_before.png',
                              fit: BoxFit.contain)),
                      const Icon(Icons.arrow_forward, color: blue, size: 34),
                      Expanded(
                          child: Image.asset(
                              'assets/images/concept/displacement_after.png',
                              fit: BoxFit.contain))
                    ])
                  : page == 6
                      ? Row(children: [
                          for (final asset in [
                            'assets/images/concept/floating_block_beaker.png',
                            'assets/images/concept/suspended_cube_beaker.png',
                            'assets/images/concept/sinking_block_beaker.png'
                          ])
                            Expanded(
                                child: Image.asset(asset, fit: BoxFit.contain))
                        ])
                      : Image.asset(illustrations[page],
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high)),
        ]));
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.dark, required this.label, required this.text});
  final bool dark;
  final String label, text;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: dark
              ? const Color(0xE309244D)
              : Colors.white.withValues(alpha: .9),
          borderRadius: BorderRadius.circular(27),
          border:
              Border.all(color: Colors.white.withValues(alpha: .9), width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x22007C9F), blurRadius: 12)
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
                color: const Color(0xFFC8F8FF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: cyan, width: 2)),
            child: Text(label,
                style: const TextStyle(
                    color: navy, fontSize: 18, fontWeight: FontWeight.w900))),
        const SizedBox(height: 9),
        Text(text,
            style: TextStyle(
                color: dark ? Colors.white : navy,
                fontSize: 18,
                height: 1.28,
                fontWeight: FontWeight.w600)),
      ]));
}

class _Takeaway extends StatelessWidget {
  const _Takeaway({required this.dark, required this.text});
  final bool dark;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
          color: dark
              ? const Color(0xD9082854)
              : Colors.white.withValues(alpha: .86),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: cyan, width: 3)),
      child: Text(text,
          textAlign: TextAlign.center,
          style: TextStyle(
              color: dark ? Colors.white : navy,
              fontSize: 17,
              height: 1.2,
              fontWeight: FontWeight.w900)));
}

class _Next extends StatefulWidget {
  const _Next({required this.label, required this.saving, required this.onTap});
  final String label;
  final bool saving;
  final VoidCallback onTap;

  @override
  State<_Next> createState() => _NextState();
}

class _NextState extends State<_Next> {
  bool pressed = false;

  void setPressed(bool value) {
    if (widget.saving || pressed == value) return;
    setState(() => pressed = value);
  }

  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      enabled: !widget.saving,
      label: widget.label,
      child: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: AnimatedScale(
                  scale: pressed ? 1.08 : 1,
                  duration: const Duration(milliseconds: 150),
                  curve: pressed ? Curves.easeOutBack : Curves.easeOutCubic,
                  child: AspectRatio(
                      aspectRatio: 2172 / 724,
                      child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                              onTap: widget.saving ? null : widget.onTap,
                              onHighlightChanged: setPressed,
                              borderRadius: BorderRadius.circular(80),
                              child:
                                  Stack(alignment: Alignment.center, children: [
                                Opacity(
                                    opacity: widget.saving ? .6 : 1,
                                    child: Image.asset(
                                        'assets/images/Next_button.png',
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.contain,
                                        filterQuality: FilterQuality.high,
                                        excludeFromSemantics: true)),
                                if (widget.saving)
                                  const SizedBox(
                                      width: 27,
                                      height: 27,
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 3)),
                              ]))))))));
}
