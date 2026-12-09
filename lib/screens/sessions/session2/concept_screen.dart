import 'package:flutter/material.dart';
import '../../../widgets/session_access_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/app_state.dart';
import '../../../widgets/session_stage_progress.dart';
import '../../../services/audio_service.dart';
import 'simulation_screen.dart';

const navy = Color(0xFF07165F),
    blue = Color(0xFF075EFF),
    cyan = Color(0xFF18D9F2);
const concept = 'assets/images/concept/';
typedef Lang = Map<String, String>;
Lang tr(String en, String tl, String ceb) => {'en': en, 'tl': tl, 'ceb': ceb};
String tx(Lang value, String lang) => value[lang] ?? value['en']!;

class Lesson {
  const Lesson(this.title, this.subtitle, this.idea, this.example, this.next,
      this.labels,
      {this.formula, this.sum, this.process});
  final Lang title, subtitle, idea, example, next;
  final List<Lang> labels;
  final Lang? formula, sum, process;
}

final lessons = <Lesson>[
  Lesson(
    tr('Volume (V)', 'Volume (V)', 'Volume (V)'),
    tr(
        'How much space does an object occupy?',
        'Gaano kalaking espasyo ang sinasakop ng isang bagay?',
        'Unsa ka dako nga espasyo ang giokupar sa usa ka butang?'),
    tr(
        'Volume is the amount of three-dimensional space occupied by an object. It may be measured in cubic centimeters (cm³) or milliliters (mL)',
        'Ang volume ay ang dami ng espasyong may tatlong dimensiyon na sinasakop ng isang bagay. Maaari itong sukatin sa cubic centimeters (cm³) o milliliters (mL).',
        'Ang volume mao ang gidaghanon sa espasyong adunay tulo ka dimensiyon nga giokupar sa usa ka butang. Mahimo kini sukdon pinaagi sa cubic centimeters (cm³) o milliliters (mL).'),
    tr(
        'A box and a water bottle both have volume.',
        'Parehong may volume ang kahon at bote ng tubig.',
        'Ang kahon ug botelya sa tubig pareho nga adunay volume.'),
    tr('Fluid Displacement', 'Fluid Displacement', 'Fluid Displacement'),
    [
      tr('Length 3 cm', 'Haba 3 cm', 'Gitas-on 3 cm'),
      tr('Width 2 cm', 'Lapad 2 cm', 'Gilapdon 2 cm'),
      tr('Height 2 cm', 'Taas 2 cm', 'Kahabogon 2 cm')
    ],
    formula: tr('V = length × width × height', 'V = haba × lapad × taas',
        'V = gitas-on × gilapdon × kahabogon'),
    sum: tr('3 cm × 2 cm × 2 cm = 12 cm³', '3 cm × 2 cm × 2 cm = 12 cm³',
        '3 cm × 2 cm × 2 cm = 12 cm³'),
  ),
  Lesson(
    tr('Fluid Displacement', 'Fluid Displacement', 'Fluid Displacement'),
    tr(
        'What happens when an object enters water?',
        'Ano ang nangyayari sa tubig kapag may inilagay na bagay dito?',
        'Unsay mahitabo sa tubig kung adunay ibutang nga butang niini?'),
    tr(
        'Fluid displacement is the volume of fluid pushed aside when an object is placed in it. The displaced fluid volume is equal to the volume of the submerged portion of the object.',
        'Ang fluid displacement ay ang volume ng fluid na naitutulak o naililipat kapag inilagay ang isang bagay dito. Ang volume ng nailipat na fluid ay katumbas ng volume ng nakalubog na bahagi ng isang bagay.',
        'Ang fluid displacement mao ang volume sa fluid nga natulod o napalhin sa dihang ibutang ang usa ka butang niini. Ang volume sa napalhing fluid katumbas sa volume sa nalubong nga bahin sa usa ka butang.'),
    tr(
        'A stone raises the water level when placed in a graduated cylinder.',
        'Tumataas ang antas ng tubig kapag inilagay ang bato sa graduated cylinder.',
        'Mosaka ang lebel sa tubig kon ibutang ang bato sa graduated cylinder.'),
    tr('Regular-Shaped Objects', 'Mga Bagay na may Regular na Hugis',
        'Mga Butang nga Regular ang Porma'),
    [
      tr('Initial level: 40 mL', 'Unang antas: 40 mL', 'Unang lebel: 40 mL'),
      tr('Final level: 58 mL', 'Huling antas: 58 mL',
          'Katapusang lebel: 58 mL'),
      tr('Displaced fluid: 18 mL', 'Nailipat na fluid: 18 mL',
          'Napalhing fluid: 18 mL')
    ],
  ),
  Lesson(
    tr('Regular-Shaped Objects', 'Mga Bagay na may Regular na Hugis',
        'Mga Butang nga Regular ang Porma'),
    tr(
        "How can we calculate a block's volume?",
        'Paano makukuha ang volume ng isang bloke?',
        'Giunsa pagkalkula ang volume sa usa ka bloke?'),
    tr(
        'Regular-Shaped objects with familiar geometric shapes, such as cubes, rectangular prisms, and cylinders. Their volume can be calculated using an appropriate formula. For a rectangular prism: V = length × width × height.',
        'Ang mga regular-shaped objects ay mga bagay na may karaniwang hugis na geometriko, tulad ng cubes, rectangular prisms, at cylinders. Maaaring makuha ang kanilang volume gamit ang angkop na formula. Para sa rectangular prism:',
        'Ang mga regular-shaped objects mao ang mga butang nga adunay klaro ug naandan nga geometrikong porma, sama sa cubes, rectangular prisms, ug cylinders. Mahimong makalkula ang ilang volume gamit ang angay nga pormula. Alang sa rectangular prism:'),
    tr(
        "Measure a box's length, width, and height to calculate its volume.",
        'Sukatin ang haba, lapad, at taas ng kahon upang makuha ang volume nito.',
        'Sukda ang gitas-on, gilapdon, ug kahabogon sa kahon aron makuha ang volume niini.'),
    tr('Irregular-Shaped Objects', 'Mga Bagay na may Irregular na Hugis',
        'Mga Butang nga Irregular ang Porma'),
    [
      tr('Length 4 cm', 'Haba 4 cm', 'Gitas-on 4 cm'),
      tr('Width 3 cm', 'Lapad 3 cm', 'Gilapdon 3 cm'),
      tr('Height 2 cm', 'Taas 2 cm', 'Kahabogon 2 cm')
    ],
    formula: tr('V = length × width × height', 'V = haba × lapad × taas',
        'V = gitas-on × gilapdon × kahabogon'),
    sum: tr('4 cm × 3 cm × 2 cm = 24 cm³', '4 cm × 3 cm × 2 cm = 24 cm³',
        '4 cm × 3 cm × 2 cm = 24 cm³'),
  ),
  Lesson(
    tr('Irregular-Shaped Objects', 'Mga Bagay na may Irregular na Hugis',
        'Mga Butang nga Irregular ang Porma'),
    tr('How can we measure a rock or key?', 'Paano masusukat ang bato o susi?',
        'Giunsa pagsukod ang bato o yawi?'),
    tr(
        'Irregular Objects are objects without uniform geometric shapes, such as rocks and keys. Their volume can be determined using the water displacement method.',
        'Ang mga irregular objects ay mga bagay na walang pare-parehong hugis na geometriko, tulad ng mga bato at susi. Maaaring matukoy ang kanilang volume gamit ang water displacement method.',
        'Ang mga irregular objects mao ang mga butang nga walay parehas o regular nga geometrikong porma, sama sa mga bato ug yawi. Mahimong matino ang ilang volume pinaagi sa paggamit sa water displacement method.'),
    tr(
        'A natural rock is difficult to measure using length × width × height.',
        'Mahirap sukatin ang likas na bato gamit lamang ang haba × lapad × taas.',
        'Lisod sukdon ang natural nga bato gamit lamang ang gitas-on × gilapdon × kahabogon.'),
    tr('Water Displacement Method', 'Paraan ng Water Displacement',
        'Pamaagi sa Water Displacement'),
    [
      tr('Regular object', 'Regular na bagay', 'Regular nga butang'),
      tr('Irregular objects', 'Mga irregular na bagay',
          'Irregular nga mga butang'),
      tr('Before: 150 mL', 'Bago: 150 mL', 'Sa wala pa: 150 mL'),
      tr('After: 200 mL', 'Pagkatapos: 200 mL', 'Human: 200 mL')
    ],
  ),
  Lesson(
    tr('Water Displacement Method', 'Paraan ng Water Displacement',
        'Pamaagi sa Water Displacement'),
    tr("How do we find a rock's volume?", 'Paano makukuha ang volume ng bato?',
        'Giunsa pagkuha ang volume sa bato?'),
    tr(
        "Water displacement method is a method of determining an object's volume by recording the initial liquid level, submerging the object, and recording the final liquid level. Object volume = final level − initial level",
        'Ang water displacement method ay isang paraan ng pagtukoy sa volume ng isang bagay sa pamamagitan ng pagtatala ng unang antas ng likido, paglubog ng bagay dito, at pagtatala ng huling antas ng likido.\nVolume ng bagay = huling antas − unang antas.',
        'Ang water displacement method usa ka pamaagi sa pagtino sa volume sa usa ka butang pinaagi sa pagsulat sa unang lebel sa likido, pag-unlod sa butang niini, ug pagsulat sa katapusang lebel sa likido.\nVolume sa butang = katapusang lebel − unang lebel.'),
    tr(
        'The rock occupies 18 cm³ of space.',
        'Ang bato ay sumasakop ng 18 cm³ na espasyo.',
        'Ang bato nag-okupar og 18 cm³ nga espasyo.'),
    tr('Meniscus Alignment', 'Pagbasa sa Meniscus', 'Pagbasa sa Meniscus'),
    [
      tr('Before: 40 mL', 'Bago: 40 mL', 'Sa wala pa: 40 mL'),
      tr('After: 58 mL', 'Pagkatapos: 58 mL', 'Human: 58 mL')
    ],
    formula: tr(
        'Object volume = final level − initial level',
        'Volume ng bagay = huling antas − unang antas',
        'Volume sa butang = katapusang lebel − unang lebel'),
    sum: tr('58 mL − 40 mL = 18 mL', '58 mL − 40 mL = 18 mL',
        '58 mL − 40 mL = 18 mL'),
  ),
  Lesson(
    tr('Meniscus Alignment', 'Pagbasa sa Meniscus', 'Pagbasa sa Meniscus'),
    tr(
        'Where should you read the water level?',
        'Saan dapat basahin ang antas ng tubig?',
        'Asa ang hustong pagbasa sa lebel sa tubig?'),
    tr(
        'Meniscus Alignment is the curved surface of a liquid in a graduated cylinder. For water, read the measurement at the bottom of the meniscus while keeping your eyes level with it.',
        'Ang meniscus ay ang kurbadong ibabaw ng liquid sa loob ng graduated cylinder. Para sa tubig, basahin ang sukat sa ibabang bahagi ng meniscus habang kapantay ng mata ang antas nito.',
        'Ang meniscus mao ang kurbadong nawong sa liquid sulod sa graduated cylinder. Alang sa tubig, basaha ang sukod sa ubos nga bahin sa meniscus samtang parehas ang lebel niini sa imong mata.'),
    tr(
        'Read at eye level for an accurate measurement.',
        'Magbasa habang kapantay ng mata para sa tamang sukat.',
        'Basaha nga kapantay sa mata aron sakto ang sukod.'),
    tr('Displaced Fluid Volume Equalization', 'Volume ng Nailipat na Fluid',
        'Volume sa Napalhing Fluid'),
    [
      tr('Eye level', 'Kapantay ng mata', 'Kapantay sa mata'),
      tr('Bottom of meniscus', 'Ibaba ng meniscus', 'Ubos sa meniscus'),
      tr('Above eye level', 'Masyadong mataas ang tingin',
          'Taas ra ang pagtan-aw'),
      tr('Correct', 'Tama', 'Sakto'),
      tr('Incorrect', 'Mali', 'Sayop')
    ],
  ),
  Lesson(
    tr('Displaced Fluid Volume Equalization', 'Volume ng Nailipat na Fluid',
        'Volume sa Napalhing Fluid'),
    tr(
        'Does the whole object or only the submerged part count?',
        'Buong bagay ba o ang nakalubog na bahagi lamang ang bibilangin?',
        'Tibuok butang ba o ang nalubong nga bahin lang ang ihap?'),
    tr(
        "Displaced fluid volume equalization is when an object is fully submerged, the volume of fluid displaced is equal to the object's volume. When an object floats partly submerged, the displaced fluid volume is equal only to the volume of its submerged portion.",
        'Kapag ang isang bagay ay lubusang nakalubog, ang volume ng fluid na naililipat nito ay katumbas ng volume ng mismong bagay. Kapag ang isang bagay ay lumulutang at bahagyang nakalubog, ang volume ng nailipat na fluid ay katumbas lamang ng volume ng nakalubog na bahagi nito.',
        'Kung ang usa ka butang hingpit nga nalubog, ang volume sa fluid nga napalhin niini katumbas sa volume sa maong butang. Kung ang usa ka butang naglutaw ug bahin lamang niini ang nalubog, ang volume sa napalhing fluid katumbas lamang sa volume sa nalubong nga bahin niini.'),
    tr(
        "Fully submerged: displaced volume equals the object's total volume. Partly floating: displaced volume equals only the submerged portion.",
        'Lubusang nakalubog: katumbas ng buong volume ng bagay ang nailipat na fluid. Bahagyang lumulutang: katumbas lamang ng nakalubog na bahagi ang nailipat na fluid.',
        'Hingpit nga nalubog: ang napalhing fluid katumbas sa tibuok volume sa butang. Bahagyang naglutaw: katumbas lamang kini sa nalubong nga bahin.'),
    tr('Overflow Can / Eureka Can', 'Overflow Can / Eureka Can',
        'Overflow Can / Eureka Can'),
    [
      tr('Fully submerged', 'Lubusang nakalubog', 'Hingpit nga nalubog'),
      tr('Partly floating', 'Bahagyang lumulutang', 'Bahagyang naglutaw')
    ],
  ),
  Lesson(
    tr('Overflow Can / Eureka Can', 'Overflow Can / Eureka Can',
        'Overflow Can / Eureka Can'),
    tr(
        'How can overflowing water reveal volume?',
        'Paano malalaman ang volume mula sa umaapaw na tubig?',
        'Giunsa pagkahibalo sa volume pinaagi sa moawas nga tubig?'),
    tr(
        'Overflow Can or Eureka can is a container used to determine volume by collecting the fluid that overflows through its spout when an object is placed inside.',
        'Ang overflow can o Eureka can ay isang lalagyan na ginagamit upang matukoy ang volume ng isang bagay sa pamamagitan ng pagsalo sa fluid na umaapaw mula sa spout nito kapag may inilagay na bagay sa loob.',
        'Ang overflow can o Eureka can usa ka sudlanan nga gigamit sa pagtino sa volume sa usa ka butang pinaagi sa pagsalo sa fluid nga moawas gikan sa spout niini kon adunay butang nga ibutang sulod niini.'),
    tr(
        'The collected fluid shows the volume of the submerged part.',
        'Ipinapakita ng nakolektang fluid ang volume ng nakalubog na bahagi.',
        'Ang nakolektang fluid nagpakita sa volume sa nalubong nga bahin.'),
    tr('Careful Instrument Handling', 'Maingat na Paggamit ng Kagamitan',
        'Maampingong Paggamit sa Kagamitan'),
    [tr('Collected water', 'Nakolektang tubig', 'Nakolektang tubig')],
    process: tr(
        'Fill to the spout → Lower the object gently → Collect and measure the overflow',
        'Punuin hanggang spout → Dahan-dahang ilubog ang bagay → Saluhin at sukatin ang umapaw',
        'Pun-a hangtod sa spout → Hinay-hinay nga iunlod ang butang → Sal-a ug sukda ang niawas'),
  ),
  Lesson(
    tr('Careful Instrument Handling', 'Maingat na Paggamit ng Kagamitan',
        'Maampingong Paggamit sa Kagamitan'),
    tr(
        'How do we measure safely and accurately?',
        'Paano susukat nang ligtas at tama?',
        'Giunsa pagsukod nga luwas ug sakto?'),
    tr(
        'Careful Instrument Handling is placing  objects gently into the liquid and handle graduated cylinders carefully to prevent splashing, breakage, and measurement errors.',
        'Ang careful instrument handling ay tumutukoy sa maingat na paglalagay ng mga bagay sa liquid at wastong paghawak sa graduated cylinders upang maiwasan ang pagtalsik, pagkabasag, at mga pagkakamali sa pagsukat.',
        'Ang careful instrument handling nagpasabot sa maampingong pagbutang sa mga butang sulod sa liquid ug hustong pagdumala sa graduated cylinders aron malikayan ang pagsabwag, pagkabuak, ug mga sayop sa pagsukod.'),
    tr(
        'Wait until the liquid is still. Read the bottom of the meniscus at eye level.',
        'Hintaying tumigil ang paggalaw ng likido. Basahin ang ibaba ng meniscus habang kapantay ito ng mata.',
        'Huwata nga mohunong ang lihok sa likido. Basaha ang ubos sa meniscus samtang kapantay kini sa mata.'),
    tr('Continue to EVOKE simulation', 'Magpatuloy sa EVOKE simulation',
        'Padayon sa EVOKE simulation'),
    [
      tr('Lower gently', 'Dahan-dahang ilubog', 'Hinay-hinay nga iunlod'),
      tr('Read at eye level', 'Basahin nang kapantay ng mata',
          'Basaha nga kapantay sa mata')
    ],
  ),
];

const shared = <String, Map<String, String>>{
  'key': {
    'en': 'KEY IDEA',
    'tl': 'PANGUNAHING IDEYA',
    'ceb': 'PANGUNANG IDEYA'
  },
  'example': {'en': 'EXAMPLE', 'tl': 'HALIMBAWA', 'ceb': 'PANANGLIT'},
  'process': {'en': 'PROCESS', 'tl': 'PROSESO', 'ceb': 'PROSESO'},
  'formula': {
    'en': 'FORMULA AND EXAMPLE',
    'tl': 'PORMULA AT HALIMBAWA',
    'ceb': 'PORMULA UG PANANGLIT'
  },
  'next': {'en': 'Next', 'tl': 'Susunod', 'ceb': 'Sunod'},
  'up': {'en': 'Up next', 'tl': 'Kasunod', 'ceb': 'Sunod nga hilisgutan'},
  'session': {'en': 'SESSION 2', 'tl': 'SESYON 2', 'ceb': 'SESYON 2'},
};
String s(String key, String lang) => shared[key]?[lang] ?? shared[key]!['en']!;

class ConceptScreen extends StatefulWidget {
  const ConceptScreen({super.key, required this.state, this.sessionNumber = 2});
  final AppState state;
  final int sessionNumber;
  @override
  State<ConceptScreen> createState() => _ConceptScreenState();
}

class _ConceptScreenState extends State<ConceptScreen> {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  late int page;
  late String language;
  bool saving = false;
  bool _pageInteracted = false;
  @override
  void initState() {
    super.initState();
    page = widget.state.conceptStepForSession(widget.sessionNumber).clamp(0, 8);
    language = widget.state.languageCode;
    widget.state.addListener(_refresh);
    _restoreLastPage();
  }

  Future<void> _restoreLastPage() async {
    final saved = await _preferences.getInt('session2_begin_last_page');
    if (saved != null && mounted && !_pageInteracted) {
      setState(() => page = saved.clamp(0, 8));
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _language(String value) async {
    if (value == language) return;
    setState(() => language = value);
    await widget.state.setLanguage(value);
  }

  Future<void> _back() async {
    if (saving) return;
    _pageInteracted = true;
    if (page == 0) {
      await _preferences.setInt('session2_begin_last_page', 0);
      if (mounted) Navigator.maybePop(context);
      return;
    }
    setState(() => page--);
    await _preferences.setInt('session2_begin_last_page', page);
  }

  Future<void> _next() async {
    if (saving) return;
    _pageInteracted = true;
    if (page == 8) {
      setState(() => saving = true);
      try {
        await _preferences.setInt('session2_begin_last_page', 8);
        await SessionStageProgress.complete(2, 'begin', state: widget.state);
        if (!mounted) return;
        final audio = AudioService(widget.state);
        try {
          await Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (_) => SessionAccessGate(
                      state: widget.state,
                      sessionNumber: 2,
                      child: SimulationScreen(
                          state: widget.state, audio: audio))));
        } finally {
          await audio.dispose();
        }
      } finally {
        if (mounted) setState(() => saving = false);
      }
      return;
    }
    final next = page + 1;
    setState(() {
      page = next;
      saving = true;
    });
    try {
      await widget.state.saveConceptStep(widget.sessionNumber, next);
      await _preferences.setInt('session2_begin_last_page', next);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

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
            onBack: _back,
            onLanguage: _language),
        Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 26),
                child: Center(
                    child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(children: [
                    Text(tx(lesson.title, language),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: dark ? Colors.white : navy,
                            fontSize: 34,
                            height: 1.05,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text(tx(lesson.subtitle, language),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: dark ? const Color(0xFFD8F7FF) : navy,
                            fontSize: 20,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 14),
                    _Diagram(
                        page: page,
                        lesson: lesson,
                        language: language,
                        dark: dark),
                    if (lesson.formula != null) ...[
                      const SizedBox(height: 12),
                      _Formula(lesson: lesson, language: language, dark: dark)
                    ],
                    const SizedBox(height: 12),
                    _Info(
                        dark: dark,
                        label: s('key', language),
                        icon: Icons.lightbulb_outline,
                        text: tx(lesson.idea, language)),
                    if (lesson.process != null) ...[
                      const SizedBox(height: 12),
                      _Info(
                          dark: dark,
                          label: s('process', language),
                          icon: Icons.account_tree_outlined,
                          text: tx(lesson.process!, language))
                    ],
                    const SizedBox(height: 12),
                    _Info(
                        dark: dark,
                        label: s('example', language),
                        icon: Icons.science_outlined,
                        text: tx(lesson.example, language)),
                    const SizedBox(height: 16),
                    _Next(
                        label: s('next', language),
                        saving: saving,
                        onTap: _next),
                    const SizedBox(height: 5),
                    Text(
                        page == 8
                            ? tx(lesson.next, language)
                            : '${s('up', language)}: ${tx(lesson.next, language)}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: dark ? const Color(0xFFB8EFFF) : navy,
                            fontWeight: FontWeight.w700)),
                  ]),
                )))),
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
      padding: const EdgeInsets.fromLTRB(10, 7, 10, 3),
      child: Column(children: [
        Row(children: [
          IconButton(
              onPressed: () => onBack(),
              icon: Icon(Icons.arrow_back_rounded,
                  color: dark ? Colors.white : navy, size: 34)),
          Expanded(
              child: Text('BEGIN',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: dark ? Colors.white : navy,
                      fontSize: 25,
                      fontWeight: FontWeight.w900))),
          PopupMenuButton<String>(
              key: const ValueKey('session2-begin-language'),
              initialValue: language,
              onSelected: onLanguage,
              itemBuilder: (_) => const [
                    PopupMenuItem(value: 'en', child: Text('English')),
                    PopupMenuItem(value: 'tl', child: Text('Tagalog')),
                    PopupMenuItem(value: 'ceb', child: Text('Bisaya'))
                  ],
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                  decoration: BoxDecoration(
                      color: dark ? const Color(0xDD072454) : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: cyan)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.translate, color: blue, size: 19),
                    const SizedBox(width: 4),
                    Text(
                        language == 'tl'
                            ? 'Tagalog'
                            : language == 'ceb'
                                ? 'Bisaya'
                                : 'English',
                        style: TextStyle(
                            color: dark ? Colors.white : navy,
                            fontWeight: FontWeight.w700)),
                    const Icon(Icons.arrow_drop_down, color: blue)
                  ]))),
        ]),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
              decoration: BoxDecoration(
                  color:
                      dark ? const Color(0xDD072454) : const Color(0xFFD8F5FF),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(s('session', language),
                  style: TextStyle(
                      color: dark ? Colors.white : navy,
                      fontWeight: FontWeight.w900))),
          const SizedBox(height: 3),
          Text('$page / 9',
              style: TextStyle(
                  color: dark ? Colors.white : navy,
                  fontSize: 19,
                  fontWeight: FontWeight.w900)),
        ]),
      ]));
}

class _Diagram extends StatelessWidget {
  const _Diagram(
      {required this.page,
      required this.lesson,
      required this.language,
      required this.dark});
  final int page;
  final Lesson lesson;
  final String language;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      height: 270,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: dark
              ? const Color(0xDD061B43)
              : Colors.white.withValues(alpha: .88),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: dark ? cyan : Colors.white, width: 3)),
      child: Column(children: [
        Expanded(
            child: Image.asset(
          _session2Illustrations[page],
          width: double.infinity,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          semanticLabel: tx(lesson.title, language),
        )),
        if (lesson.labels.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(
              alignment: WrapAlignment.center,
              spacing: 7,
              runSpacing: 5,
              children: lesson.labels
                  .map((label) => _Chip(tx(label, language)))
                  .toList()),
        ],
      ]));
}

const _session2Illustrations = <String>[
  'assets/images/session2_begin_01_volume.png',
  'assets/images/session2_begin_02_fluid_displacement.png',
  'assets/images/session2_begin_03_regular_shapes.png',
  'assets/images/session2_begin_04_irregular_shapes.png',
  'assets/images/session2_begin_05_water_displacement.png',
  'assets/images/session2_begin_06_meniscus.png',
  'assets/images/session2_begin_07_displaced_volume.png',
  'assets/images/session2_begin_08_overflow_can.png',
  'assets/images/session2_begin_09_careful_handling.png',
];

class _Chip extends StatelessWidget {
  const _Chip(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .94),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: cyan)),
      child: Text(text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: navy, fontWeight: FontWeight.w800)));
}

class _Formula extends StatelessWidget {
  const _Formula(
      {required this.lesson, required this.language, required this.dark});
  final Lesson lesson;
  final String language;
  final bool dark;
  @override
  Widget build(BuildContext context) => _Shell(
      dark: dark,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Label(s('formula', language)),
        const SizedBox(height: 7),
        Center(
            child: Text(tx(lesson.formula!, language),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: dark ? Colors.white : navy,
                    fontSize: 21,
                    fontWeight: FontWeight.w900))),
        if (lesson.sum != null) ...[
          const SizedBox(height: 6),
          Center(
              child: Text(tx(lesson.sum!, language),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: dark ? cyan : blue,
                      fontSize: 20,
                      fontWeight: FontWeight.w900)))
        ]
      ]));
}

class _Info extends StatelessWidget {
  const _Info(
      {required this.dark,
      required this.label,
      required this.icon,
      required this.text});
  final bool dark;
  final String label, text;
  final IconData icon;
  @override
  Widget build(BuildContext context) => _Shell(
      dark: dark,
      child: Row(children: [
        Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
                color: Color(0x3327CFF2), shape: BoxShape.circle),
            child: Icon(icon, color: dark ? cyan : navy, size: 34)),
        const SizedBox(width: 11),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Label(label),
          const SizedBox(height: 5),
          Text(text,
              style: TextStyle(
                  color: dark ? Colors.white : navy,
                  fontSize: 17,
                  height: 1.25,
                  fontWeight: FontWeight.w600))
        ]))
      ]));
}

class _Shell extends StatelessWidget {
  const _Shell({required this.dark, required this.child});
  final bool dark;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: dark
              ? const Color(0xE608214B)
              : Colors.white.withValues(alpha: .9),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: dark ? cyan : Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x22005DFF), blurRadius: 10)
          ]),
      child: child);
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
          color: const Color(0xFFC8F1FF),
          borderRadius: BorderRadius.circular(15)),
      child: Text(text,
          style: const TextStyle(color: navy, fontWeight: FontWeight.w900)));
}

class _Next extends StatelessWidget {
  const _Next({required this.label, required this.saving, required this.onTap});
  final String label;
  final bool saving;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: !saving,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: saving ? null : onTap,
            borderRadius: BorderRadius.circular(34),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: AspectRatio(
                  aspectRatio: 1660 / 420,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(
                        opacity: saving ? .65 : 1,
                        child: Image.asset(
                          'assets/images/session2_next_button.png',
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          excludeFromSemantics: true,
                        ),
                      ),
                      ExcludeSemantics(
                        child: Opacity(opacity: 0, child: Text(label)),
                      ),
                      if (saving)
                        const SizedBox(
                          width: 25,
                          height: 25,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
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
