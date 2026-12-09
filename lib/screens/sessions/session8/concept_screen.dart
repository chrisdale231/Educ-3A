import 'package:flutter/material.dart';

import '../../../services/app_state.dart';
import '../../../widgets/session_stage_progress.dart';

const root = 'assets/images/concept';
const _lightAquaticBackground =
    '$root/Luminous aquatic learning background-1.png';
const _darkAquaticBackground =
    '$root/Electric blue aquatic study backdrop-2.png';
const navy = Color(0xFF071052);
const blue = Color(0xFF0878F9);
const cyan = Color(0xFF20D6F2);

const _tagalog = <String, String>{
  'Next': 'Susunod',
  'Up next': 'Susunod',
  'View session results': 'Tingnan ang resulta ng sesyon',
  'Water takes the shape of a glass.': 'Sumusunod ang tubig sa hugis ng baso.',
  'Air fills a balloon.': 'Pinupuno ng hangin ang lobo.',
  'Fluid Properties': 'Katangian ng Fluid',
  'What makes liquids and gases flow?': 'Bakit dumadaloy ang likido at gas?',
  'Mass (m)': 'Masa (m)',
  'How much matter is in an object?':
      'Gaano karaming materya ang nasa isang bagay?',
  'Volume (V)': 'Bolume (V)',
  'How much space does an object occupy?':
      'Gaano kalaking espasyo ang sinasakop ng bagay?',
  'Density (ρ)': 'Densidad (ρ)',
  'How much mass fits in a given volume?':
      'Gaano karaming masa ang kasya sa isang bolume?',
  'Buoyant Force (Fᵦ)': 'Puwersang Paangat (Fᵦ)',
  'Why does water push objects upward?':
      'Bakit itinutulak ng tubig pataas ang mga bagay?',
  'Floating': 'Paglutang',
  'Why do some objects stay on the surface?':
      'Bakit nananatili sa ibabaw ang ilang bagay?',
  'Sinking': 'Paglubog',
  'Why does an object move to the bottom?':
      'Bakit gumagalaw ang bagay patungo sa ilalim?',
  'Suspension': 'Suspensiyon',
  '(Neutral Buoyancy)': '(Neutral na Buoyancy)',
  'How can an object hover underwater?':
      'Paano nananatili ang bagay sa gitna ng tubig?',
  'Fluid Displacement': 'Pag-aalis ng Fluid',
  'What happens when an object enters water?':
      'Ano ang nangyayari kapag inilagay ang bagay sa tubig?',
  'Apparent Weight': 'Tila Timbang',
  'Why does an object seem lighter in water?':
      'Bakit tila mas magaan ang bagay sa tubig?',
  'LIQUID': 'LIKIDO',
  'GAS': 'GAS',
  'Takes the shape of its container and flows.':
      'Sumusunod sa hugis ng lalagyan at dumadaloy.',
  'Expands to fill its container and flows.':
      'Lumalawak upang punuin ang lalagyan at dumadaloy.',
  'Gas': 'Gas',
  'Liquid': 'Likido',
  'Solid': 'Solido',
  'Positive buoyancy': 'Positibong buoyancy',
  'Neutral buoyancy': 'Neutral na buoyancy',
  'Negative buoyancy': 'Negatibong buoyancy',
  'Before: 100 mL': 'Bago: 100 mL',
  'After: 150 mL': 'Pagkatapos: 150 mL',
  'In air: 10 N': 'Sa hangin: 10 N',
  'In water: 7 N': 'Sa tubig: 7 N',
  'KEY CONCEPT': 'MAHALAGANG KONSEPTO',
  'KEY IDEA': 'MAHALAGANG IDEYA',
  'DEFINITION': 'KAHULUGAN',
  'FORMULA AND EXAMPLE': 'PORMULA AT HALIMBAWA',
  'MEASURING MASS': 'PAGSUKAT NG MASA',
  'ARCHIMEDES’ PRINCIPLE': 'PRINSIPYO NI ARCHIMEDES',
  'DENSITY CONNECTION': 'UGNAY SA DENSIDAD',
  'DISPLACED WATER': 'NAALIS NA TUBIG',
  'BUOYANCY CONNECTION': 'UGNAY SA BUOYANCY',
  'OBSERVE IN REAL LIFE': 'PAGMASDAN SA TUNAY NA BUHAY',
  'EVERYDAY EXAMPLE': 'PANG-ARAW-ARAW NA HALIMBAWA',
  'REAL LIFE EXAMPLE': 'HALIMBAWA SA TUNAY NA BUHAY',
  'Characteristics of liquids and gases allow them to continuously deform under applied shear stress.':
      'Ang mga katangian ng likido at gas ay nagbibigay-daan sa tuloy-tuloy na pagbabago ng hugis kapag may shear stress.',
  'Mass is the total amount of matter in an object, measured in kilograms (kg) or grams (g). It stays constant regardless of location.':
      'Ang masa ay kabuuang dami ng materya sa isang bagay, sinusukat sa kilogramo (kg) o gramo (g). Hindi ito nagbabago saanman naroon.',
  'Volume is the total three-dimensional space occupied by a solid, liquid, or gas. It is measured in cubic metres, millilitres, or litres.':
      'Ang bolume ay kabuuang tatlong-dimensiyonal na espasyong sinasakop ng solido, likido, o gas.',
  'Density is the concentration of mass per unit volume. It describes how compact a substance is.':
      'Ang densidad ay dami ng masa sa bawat yunit ng bolume. Inilalarawan nito kung gaano kasiksik ang isang sangkap.',
  'Buoyant force is the net upward force on an object submerged or floating in a fluid.':
      'Ang puwersang paangat ay netong puwersang pataas sa bagay na nakalubog o lumulutang sa fluid.',
  'Floating is a state of equilibrium where an object stays at or above a fluid’s surface.':
      'Ang paglutang ay kalagayang balanse kung saan nananatili ang bagay sa ibabaw ng fluid.',
  'Sinking occurs when an object’s weight exceeds the maximum buoyant force acting upward.':
      'Nangyayari ang paglubog kapag mas malaki ang timbang kaysa sa pinakamataas na puwersang paangat.',
  'Neutral buoyancy is a balanced state where an object hovers at any depth without rising or sinking.':
      'Ang neutral buoyancy ay balanseng kalagayan kung saan hindi umaangat o lumulubog ang bagay.',
  'Fluid displacement is the volume of fluid pushed aside when an object is placed into it.':
      'Ang fluid displacement ay bolume ng fluid na naitulak palayo kapag inilagay rito ang isang bagay.',
  'Apparent weight is the net downward force measured when an object is submerged in a fluid.':
      'Ang tila timbang ay netong puwersang pababa na sinusukat kapag nakalubog ang bagay sa fluid.',
  'A 2 kg schoolbag has the same mass on Earth and on the Moon.':
      'Ang 2 kg na bag ay may parehong masa sa Daigdig at sa Buwan.',
  'A box and a water bottle both have volume.':
      'Parehong may bolume ang kahon at bote ng tubig.',
  'Wood often floats in water; a stone often sinks because their densities differ.':
      'Karaniwang lumulutang ang kahoy at lumulubog ang bato dahil magkaiba ang kanilang densidad.',
  'A boat floats when the upward buoyant force balances its weight.':
      'Lumulutang ang bangka kapag nababalanse ng puwersang paangat ang timbang nito.',
  'An object with a lower average density than the fluid can float at the surface.':
      'Ang bagay na mas mababa ang densidad kaysa fluid ay maaaring lumutang.',
  'A sealed plastic bottle floats because its average density is lower than water.':
      'Lumulutang ang saradong plastik na bote dahil mas mababa ang densidad nito kaysa tubig.',
  'A solid object with a greater average density than the fluid tends to sink.':
      'Ang solidong mas mataas ang densidad kaysa fluid ay karaniwang lumulubog.',
  'A stone sinks in water because its density is greater than water’s.':
      'Lumulubog ang bato dahil mas mataas ang densidad nito kaysa tubig.',
  'Its average density matches the fluid’s density.':
      'Kapareho ng densidad ng fluid ang karaniwang densidad nito.',
  'A submarine can adjust its buoyancy to hover at a chosen depth.':
      'Nababago ng submarino ang buoyancy upang manatili sa napiling lalim.',
  'The weight of displaced fluid determines buoyant force.':
      'Tinutukoy ng timbang ng naalis na fluid ang puwersang paangat.',
  'A stone raises the water level in a measuring cylinder.':
      'Pinapataas ng bato ang lebel ng tubig sa silindrong panukat.',
  'A rock feels easier to hold underwater.':
      'Mas madaling hawakan ang bato sa ilalim ng tubig.',
};

const _bisaya = <String, String>{
  'Next': 'Sunod',
  'Up next': 'Sunod',
  'View session results': 'Tan-awa ang resulta sa sesyon',
  'Water takes the shape of a glass.': 'Mosunod ang tubig sa porma sa baso.',
  'Air fills a balloon.': 'Pun-on sa hangin ang balloon.',
  'Fluid Properties': 'Mga Kinaiya sa Fluid',
  'What makes liquids and gases flow?': 'Nganong moagos ang likido ug gas?',
  'Mass (m)': 'Masa (m)',
  'How much matter is in an object?':
      'Pila ka materya ang anaa sa usa ka butang?',
  'Volume (V)': 'Bolum (V)',
  'How much space does an object occupy?':
      'Unsa kadakong luna ang giokupar sa butang?',
  'Density (ρ)': 'Densidad (ρ)',
  'How much mass fits in a given volume?':
      'Pila ka masa ang masulod sa usa ka bolum?',
  'Buoyant Force (Fᵦ)': 'Puwersang Paibabaw (Fᵦ)',
  'Why does water push objects upward?':
      'Nganong itulod sa tubig ang mga butang paibabaw?',
  'Floating': 'Paglutaw',
  'Why do some objects stay on the surface?':
      'Nganong magpabilin sa ibabaw ang ubang butang?',
  'Sinking': 'Pagkaunlod',
  'Why does an object move to the bottom?':
      'Nganong mopaingon sa ubos ang usa ka butang?',
  'Suspension': 'Suspensiyon',
  '(Neutral Buoyancy)': '(Neutral nga Buoyancy)',
  'How can an object hover underwater?':
      'Unsaon pagpabilin sa butang ilalom sa tubig?',
  'Fluid Displacement': 'Pagbalhin sa Fluid',
  'What happens when an object enters water?':
      'Unsa ang mahitabo kon ibutang ang butang sa tubig?',
  'Apparent Weight': 'Makita nga Timbang',
  'Why does an object seem lighter in water?':
      'Nganong murag mas gaan ang butang sa tubig?',
  'LIQUID': 'LIKIDO',
  'Takes the shape of its container and flows.':
      'Mosunod sa porma sa sudlanan ug moagos.',
  'Expands to fill its container and flows.':
      'Mopalapad aron pun-on ang sudlanan ug moagos.',
  'Liquid': 'Likido',
  'Solid': 'Solido',
  'Positive buoyancy': 'Positibong buoyancy',
  'Neutral buoyancy': 'Neutral nga buoyancy',
  'Negative buoyancy': 'Negatibong buoyancy',
  'Before: 100 mL': 'Sa wala pa: 100 mL',
  'After: 150 mL': 'Human: 150 mL',
  'In air: 10 N': 'Sa hangin: 10 N',
  'In water: 7 N': 'Sa tubig: 7 N',
  'KEY CONCEPT': 'PANGUNAHING KONSEPTO',
  'KEY IDEA': 'PANGUNAHING IDEYA',
  'DEFINITION': 'KAHULOGAN',
  'FORMULA AND EXAMPLE': 'PORMULA UG PANANGLIT',
  'MEASURING MASS': 'PAGSUKOD SA MASA',
  'ARCHIMEDES’ PRINCIPLE': 'PRINSIPYO NI ARCHIMEDES',
  'DENSITY CONNECTION': 'KONEKSIYON SA DENSIDAD',
  'DISPLACED WATER': 'NABALHIN NGA TUBIG',
  'BUOYANCY CONNECTION': 'KONEKSIYON SA BUOYANCY',
  'OBSERVE IN REAL LIFE': 'TAN-AWA SA TINUOD NGA KINABUHI',
  'EVERYDAY EXAMPLE': 'ADLAW-ADLAW NGA PANANGLIT',
  'REAL LIFE EXAMPLE': 'PANANGLIT SA TINUOD NGA KINABUHI',
  'Characteristics of liquids and gases allow them to continuously deform under applied shear stress.':
      'Ang mga kinaiya sa likido ug gas nagtugot kanila nga padayon nga mausab ang porma ubos sa shear stress.',
  'Mass is the total amount of matter in an object, measured in kilograms (kg) or grams (g). It stays constant regardless of location.':
      'Ang masa mao ang kinatibuk-ang materya sa usa ka butang, gisukod sa kilogramo (kg) o gramo (g). Dili kini mausab bisan asa.',
  'Volume is the total three-dimensional space occupied by a solid, liquid, or gas. It is measured in cubic metres, millilitres, or litres.':
      'Ang bolum mao ang kinatibuk-ang tulo-ka-dimensiyong luna nga giokupar sa solido, likido, o gas.',
  'Density is the concentration of mass per unit volume. It describes how compact a substance is.':
      'Ang densidad mao ang masa matag yunit sa bolum. Nagpasabot kini kon unsa kasiksik ang substansiya.',
  'Buoyant force is the net upward force on an object submerged or floating in a fluid.':
      'Ang puwersang paibabaw mao ang netong puwersa pataas sa butang nga nalumos o naglutaw sa fluid.',
  'Floating is a state of equilibrium where an object stays at or above a fluid’s surface.':
      'Ang paglutaw usa ka balanse nga kahimtang diin ang butang magpabilin sa ibabaw sa fluid.',
  'Sinking occurs when an object’s weight exceeds the maximum buoyant force acting upward.':
      'Mahitabo ang pagkaunlod kon ang timbang molabaw sa pinakataas nga puwersang paibabaw.',
  'Neutral buoyancy is a balanced state where an object hovers at any depth without rising or sinking.':
      'Ang neutral buoyancy usa ka balanse nga kahimtang diin ang butang dili mosaka o mounlod.',
  'Fluid displacement is the volume of fluid pushed aside when an object is placed into it.':
      'Ang fluid displacement mao ang bolum sa fluid nga napadaplin sa pagbutang og butang niini.',
  'Apparent weight is the net downward force measured when an object is submerged in a fluid.':
      'Ang makita nga timbang mao ang netong puwersa paubos kon ang butang nalumos sa fluid.',
  'A 2 kg schoolbag has the same mass on Earth and on the Moon.':
      'Ang 2 kg nga bag pareho gihapon og masa sa Yuta ug sa Bulan.',
  'A box and a water bottle both have volume.':
      'Ang kahon ug botelya sa tubig adunay bolum.',
  'Wood often floats in water; a stone often sinks because their densities differ.':
      'Kasagarang molutaw ang kahoy ug mounlod ang bato tungod sa kalainan sa densidad.',
  'A boat floats when the upward buoyant force balances its weight.':
      'Molutaw ang sakayan kon mabalanse sa puwersang paibabaw ang timbang niini.',
  'An object with a lower average density than the fluid can float at the surface.':
      'Ang butang nga mas ubos og densidad kaysa fluid mahimong molutaw.',
  'A sealed plastic bottle floats because its average density is lower than water.':
      'Molutaw ang siradong plastik nga botelya kay mas ubos ang densidad niini kaysa tubig.',
  'A solid object with a greater average density than the fluid tends to sink.':
      'Ang solidong mas taas og densidad kaysa fluid kasagarang mounlod.',
  'A stone sinks in water because its density is greater than water’s.':
      'Mounlod ang bato kay mas taas ang densidad niini kaysa tubig.',
  'Its average density matches the fluid’s density.':
      'Pareho ang kasagarang densidad niini ug sa fluid.',
  'A submarine can adjust its buoyancy to hover at a chosen depth.':
      'Mausab sa submarino ang buoyancy aron magpabilin sa gipiling giladmon.',
  'The weight of displaced fluid determines buoyant force.':
      'Ang timbang sa nabalhin nga fluid maoy motino sa puwersang paibabaw.',
  'A stone raises the water level in a measuring cylinder.':
      'Ang bato mopataas sa lebel sa tubig sa measuring cylinder.',
  'A rock feels easier to hold underwater.':
      'Mas sayon kupotan ang bato ilalom sa tubig.',
};

String _translated(String language, String english) {
  if (language == 'tl') return _tagalog[english] ?? english;
  if (language == 'ceb') return _bisaya[english] ?? english;
  return english;
}

class ConceptScreen extends StatefulWidget {
  const ConceptScreen({super.key, required this.state, this.sessionNumber = 8});
  final AppState state;
  final int sessionNumber;

  @override
  State<ConceptScreen> createState() => _ConceptScreenState();
}

class _ConceptScreenState extends State<ConceptScreen> {
  static const pages = <PageData>[
    PageData(
      'Fluid Properties',
      'What makes liquids and gases flow?',
      ['pouring_water.png', 'water_flask.png', 'pressure_sphere.png'],
      heroLabels: ['LIQUID', '', 'GAS'],
      heroNotes: [
        'Takes the shape of its container and flows.',
        '',
        'Expands to fill its container and flows.'
      ],
      firstLabel: 'KEY CONCEPT',
      firstText:
          'Characteristics of liquids and gases allow them to continuously deform under applied shear stress.',
      firstIcon: 'idea_icon.png',
      secondLabel: 'OBSERVE IN REAL LIFE',
      secondText: 'Water takes the shape of a glass. Air fills a balloon.',
      secondAssets: ['water_glass.png', 'purple_balloon.png'],
    ),
    PageData(
      'Mass (m)',
      'How much matter is in an object?',
      ['balance_scale.png'],
      formulaLabel: 'MEASURING MASS',
      formula: '1 kg = 1,000 g',
      formulaAssets: ['earth_moon_comparison.png'],
      firstLabel: 'DEFINITION',
      firstText:
          'Mass is the total amount of matter in an object, measured in kilograms (kg) or grams (g). It stays constant regardless of location.',
      firstIcon: 'concept_cube_icon.png',
      secondLabel: 'EVERYDAY EXAMPLE',
      secondText:
          'A 2 kg schoolbag has the same mass on Earth and on the Moon.',
      secondAssets: ['backpack.png'],
    ),
    PageData(
      'Volume (V)',
      'How much space does an object occupy?',
      ['volume_dimension_cube.png'],
      formulaLabel: 'FORMULA AND EXAMPLE',
      formula: 'V = length × width × height\n3 m × 3 m × 3 m = 27 m³',
      firstLabel: 'DEFINITION',
      firstText:
          'Volume is the total three-dimensional space occupied by a solid, liquid, or gas. It is measured in cubic metres, millilitres, or litres.',
      firstIcon: 'concept_cube_icon.png',
      secondLabel: 'EVERYDAY EXAMPLE',
      secondText: 'A box and a water bottle both have volume.',
      secondAssets: ['volume_box.png', 'volume_bottle.png'],
    ),
    PageData(
      'Density (ρ)',
      'How much mass fits in a given volume?',
      ['gas_particles.png', 'liquid_particles.png', 'solid_particles.png'],
      heroLabels: ['Gas', 'Liquid', 'Solid'],
      formulaLabel: 'FORMULA AND EXAMPLE',
      formula: 'ρ = mass ÷ volume\n6 g ÷ 3 cm³ = 2 g/cm³',
      firstLabel: 'DEFINITION',
      firstText:
          'Density is the concentration of mass per unit volume. It describes how compact a substance is.',
      firstIcon: 'concept_cube_icon.png',
      secondLabel: 'EVERYDAY EXAMPLE',
      secondText:
          'Wood often floats in water; a stone often sinks because their densities differ.',
      secondAssets: ['floating_and_sinking_tank.png'],
    ),
    PageData(
      'Buoyant Force (Fᵦ)',
      'Why does water push objects upward?',
      ['suspended_cube_beaker.png'],
      formulaLabel: 'ARCHIMEDES’ PRINCIPLE',
      formula: 'Buoyant force = weight of displaced fluid',
      firstLabel: 'DEFINITION',
      firstText:
          'Buoyant force is the net upward force on an object submerged or floating in a fluid.',
      firstIcon: 'concept_cube_icon.png',
      secondLabel: 'EVERYDAY EXAMPLE',
      secondText:
          'A boat floats when the upward buoyant force balances its weight.',
      secondAssets: ['floating_boat.png'],
    ),
    PageData(
      'Floating',
      'Why do some objects stay on the surface?',
      ['floating_objects_beaker.png'],
      firstLabel: 'KEY IDEA',
      firstText:
          'Floating is a state of equilibrium where an object stays at or above a fluid’s surface.',
      firstIcon: 'idea_icon.png',
      extraLabel: 'DENSITY CONNECTION',
      extraText:
          'An object with a lower average density than the fluid can float at the surface.',
      extraIcon: 'bubbles_icon.png',
      secondLabel: 'REAL LIFE EXAMPLE',
      secondText:
          'A sealed plastic bottle floats because its average density is lower than water.',
      secondAssets: ['floating_bottle.png'],
    ),
    PageData(
      'Sinking',
      'Why does an object move to the bottom?',
      ['sinking_rock_beaker.png'],
      firstLabel: 'KEY IDEA',
      firstText:
          'Sinking occurs when an object’s weight exceeds the maximum buoyant force acting upward.',
      firstIcon: 'idea_icon.png',
      extraLabel: 'DENSITY CONNECTION',
      extraText:
          'A solid object with a greater average density than the fluid tends to sink.',
      extraIcon: 'bubbles_icon.png',
      secondLabel: 'EVERYDAY EXAMPLE',
      secondText:
          'A stone sinks in water because its density is greater than water’s.',
      secondAssets: ['rock_on_seabed.png'],
    ),
    PageData(
      'Suspension',
      'How can an object hover underwater?',
      [
        'floating_block_beaker.png',
        'suspended_block_beaker.png',
        'sinking_block_beaker.png'
      ],
      subtitle: '(Neutral Buoyancy)',
      heroLabels: [
        'Positive buoyancy',
        'Neutral buoyancy',
        'Negative buoyancy'
      ],
      firstLabel: 'KEY IDEA',
      firstText:
          'Neutral buoyancy is a balanced state where an object hovers at any depth without rising or sinking.',
      firstIcon: 'idea_icon.png',
      extraLabel: 'DENSITY CONNECTION',
      extraText: 'Its average density matches the fluid’s density.',
      extraIcon: 'concept_cube_icon.png',
      secondLabel: 'REAL LIFE EXAMPLE',
      secondText:
          'A submarine can adjust its buoyancy to hover at a chosen depth.',
      secondAssets: ['submarine_scene.png'],
    ),
    PageData(
      'Fluid Displacement',
      'What happens when an object enters water?',
      ['displacement_before.png', 'displacement_after.png'],
      heroLabels: ['Before: 100 mL', 'After: 150 mL'],
      formulaLabel: 'DISPLACED WATER',
      formula: '150 mL − 100 mL = 50 mL',
      firstLabel: 'KEY IDEA',
      firstText:
          'Fluid displacement is the volume of fluid pushed aside when an object is placed into it.',
      firstIcon: 'concept_cube_icon.png',
      extraLabel: 'BUOYANCY CONNECTION',
      extraText: 'The weight of displaced fluid determines buoyant force.',
      extraIcon: 'buoyancy_icon.png',
      secondLabel: 'EVERYDAY EXAMPLE',
      secondText: 'A stone raises the water level in a measuring cylinder.',
      secondAssets: ['splashing_rock.png'],
    ),
    PageData(
      'Apparent Weight',
      'Why does an object seem lighter in water?',
      ['weight_in_air.png', 'weight_in_water.png'],
      heroLabels: ['In air: 10 N', 'In water: 7 N'],
      formulaLabel: 'FORMULA AND EXAMPLE',
      formula:
          'Apparent weight = actual weight − buoyant force\n10 N − 3 N = 7 N',
      firstLabel: 'KEY IDEA',
      firstText:
          'Apparent weight is the net downward force measured when an object is submerged in a fluid.',
      firstIcon: 'idea_icon.png',
      secondLabel: 'EVERYDAY EXAMPLE',
      secondText: 'A rock feels easier to hold underwater.',
      secondAssets: ['rock_bubbles.png'],
    ),
  ];

  late int index;
  late bool results;
  late String language;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final saved = widget.state.conceptStepForSession(widget.sessionNumber);
    results = saved >= pages.length;
    index = saved.clamp(0, pages.length - 1);
    language = widget.state.languageCode;
  }

  void previous() {
    if (saving) return;
    if (results) {
      setState(() {
        results = false;
        index = pages.length - 1;
      });
    } else if (index > 0) {
      setState(() => index--);
    } else {
      Navigator.maybePop(context);
    }
  }

  Future<void> changeLanguage(String value) async {
    if (value == language) return;
    setState(() => language = value);
    if (value == 'en' || value == 'tl') {
      await widget.state.setLanguage(value);
    }
  }

  Future<void> next() async {
    if (saving) return;
    setState(() => saving = true);
    final nextIndex = index + 1;
    await widget.state.saveConceptStep(widget.sessionNumber, nextIndex);
    if (nextIndex == pages.length) {
      await SessionStageProgress.complete(8, 'begin', state: widget.state);
    }
    if (!mounted) return;
    setState(() {
      saving = false;
      if (nextIndex == pages.length) {
        results = true;
      } else {
        index = nextIndex;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              dark ? _darkAquaticBackground : _lightAquaticBackground,
              key: ValueKey(
                dark
                    ? 'session-1-aquatic-background-dark'
                    : 'session-1-aquatic-background-light',
              ),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          SafeArea(
            child: results
                ? ResultsView(
                    dark: dark,
                    session: widget.sessionNumber,
                    language: language,
                    onBack: () => Navigator.maybePop(context),
                    onLanguageChanged: changeLanguage,
                    onReview: () => setState(() {
                      index = 0;
                      results = false;
                    }),
                  )
                : LessonView(
                    key: ValueKey(
                        'session-${widget.sessionNumber}-concept-$index'),
                    dark: dark,
                    session: widget.sessionNumber,
                    index: index,
                    page: pages[index],
                    language: language,
                    saving: saving,
                    onBack: previous,
                    onNext: next,
                    onLanguageChanged: changeLanguage,
                  ),
          ),
        ],
      ),
    );
  }
}

class LessonView extends StatelessWidget {
  const LessonView({
    super.key,
    required this.dark,
    required this.session,
    required this.index,
    required this.page,
    required this.language,
    required this.saving,
    required this.onBack,
    required this.onNext,
    required this.onLanguageChanged,
  });
  final bool dark;
  final int session;
  final int index;
  final PageData page;
  final String language;
  final bool saving;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final ValueChanged<String> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : navy;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConceptHeader(
                  dark: dark,
                  session: session,
                  current: index + 1,
                  language: language,
                  onLanguageChanged: onLanguageChanged,
                  onBack: onBack),
              const SizedBox(height: 5),
              Text(
                '${index + 1} / 10',
                textAlign: TextAlign.center,
                semanticsLabel: 'Concept ${index + 1} of 10',
                style: TextStyle(
                  color: ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _translated(language, page.title),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ink,
                  fontSize: page.title.length > 18 ? 34 : 42,
                  height: 1.04,
                  fontWeight: FontWeight.w900,
                  shadows: dark
                      ? const [Shadow(color: Color(0xAA30DFFF), blurRadius: 12)]
                      : null,
                ),
              ),
              if (page.subtitle != null)
                Text(_translated(language, page.subtitle!),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: ink, fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 7),
              Text(_translated(language, page.question),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ink, fontSize: 21, height: 1.15)),
              const SizedBox(height: 15),
              HeroPanel(
                dark: dark,
                page: page,
                language: language,
                tall: index == 0 || index >= 7,
              ),
              if (page.formula != null) ...[
                const SizedBox(height: 11),
                FormulaPanel(dark: dark, page: page, language: language),
              ],
              const SizedBox(height: 11),
              InfoPanel(
                  dark: dark,
                  label: page.firstLabel,
                  text: page.firstText,
                  language: language,
                  icon: page.firstIcon),
              if (page.extraText != null) ...[
                const SizedBox(height: 11),
                InfoPanel(
                    dark: dark,
                    label: page.extraLabel!,
                    text: page.extraText!,
                    language: language,
                    icon: page.extraIcon),
              ],
              const SizedBox(height: 11),
              InfoPanel(
                  dark: dark,
                  label: page.secondLabel,
                  text: page.secondText,
                  language: language,
                  assets: page.secondAssets),
              const SizedBox(height: 13),
              NextButton(
                dark: dark,
                saving: saving,
                subtitle: index == 9
                    ? _translated(language, 'View session results')
                    : '${_translated(language, 'Up next')}: ${_translated(language, _ConceptScreenState.pages[index + 1].title)}',
                language: language,
                onPressed: onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ConceptHeader extends StatefulWidget {
  const ConceptHeader(
      {super.key,
      required this.dark,
      required this.session,
      required this.current,
      required this.language,
      required this.onLanguageChanged,
      required this.onBack});
  final bool dark;
  final int session;
  final int current;
  final String language;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onBack;

  @override
  State<ConceptHeader> createState() => _ConceptHeaderState();
}

class _ConceptHeaderState extends State<ConceptHeader> {
  bool _menuOpen = false;

  String get _languageName => switch (widget.language) {
        'tl' => 'Filipino',
        'ceb' => 'Bisaya',
        _ => 'English',
      };

  void _selectLanguage(String value) {
    setState(() => _menuOpen = false);
    widget.onLanguageChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final ink = widget.dark ? Colors.white : navy;
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 62,
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    onPressed: widget.onBack,
                    tooltip: 'Back',
                    icon: const Icon(Icons.arrow_back_rounded, size: 38),
                    color: ink,
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: widget.dark
                          ? const Color(0xD0032C5E)
                          : const Color(0xE5DDF7FF),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: cyan),
                    ),
                    child: Text(
                      'SESSION ${widget.session}',
                      style: TextStyle(
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: _LanguageButton(
                    dark: widget.dark,
                    languageName: _languageName,
                    expanded: _menuOpen,
                    onPressed: () => setState(() => _menuOpen = !_menuOpen),
                  ),
                ),
              ],
            ),
          ),
          if (_menuOpen) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: _LanguageMenu(
                dark: widget.dark,
                selected: widget.language,
                onSelected: _selectLanguage,
              ),
            ),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.dark,
    required this.languageName,
    required this.expanded,
    required this.onPressed,
  });

  final bool dark;
  final String languageName;
  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : navy;
    return Semantics(
      button: true,
      expanded: expanded,
      label: 'Change language. Current language $languageName',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey('lesson-language-button'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(24),
          child: Ink(
            width: 108,
            height: 50,
            padding: const EdgeInsets.fromLTRB(5, 5, 7, 5),
            decoration: BoxDecoration(
              color: dark ? const Color(0xED052D63) : const Color(0xF2E8FAFF),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cyan, width: 1.5),
              boxShadow: const [
                BoxShadow(color: Color(0x3320D6F2), blurRadius: 8),
              ],
            ),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/Glossy globe with E, T, and B.png',
                  width: 37,
                  height: 37,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      languageName,
                      maxLines: 1,
                      style: TextStyle(
                        color: ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: dark ? cyan : blue,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({
    required this.dark,
    required this.selected,
    required this.onSelected,
  });

  final bool dark;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('lesson-language-menu'),
      width: 196,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF061B3D) : const Color(0xFFF4FCFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: dark ? cyan : const Color(0xFF4ABFE8), width: 1.5),
        boxShadow: const [
          BoxShadow(
              color: Color(0x4400133D), blurRadius: 14, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageMenuRow(
            dark: dark,
            code: 'en',
            name: 'English',
            selected: selected == 'en',
            onTap: onSelected,
          ),
          _LanguageMenuRow(
            dark: dark,
            code: 'tl',
            name: 'Filipino',
            selected: selected == 'tl',
            onTap: onSelected,
          ),
          _LanguageMenuRow(
            dark: dark,
            code: 'ceb',
            name: 'Bisaya',
            selected: selected == 'ceb',
            onTap: onSelected,
          ),
        ],
      ),
    );
  }
}

class _LanguageMenuRow extends StatelessWidget {
  const _LanguageMenuRow({
    required this.dark,
    required this.code,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final bool dark;
  final String code;
  final String name;
  final bool selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : navy;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: ValueKey('lesson-language-$code'),
        onTap: () => onTap(code),
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected
                ? dark
                    ? const Color(0xFF075688)
                    : const Color(0xFFD1F3FF)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_rounded, color: dark ? cyan : blue, size: 23),
            ],
          ),
        ),
      ),
    );
  }
}

class HeroPanel extends StatelessWidget {
  const HeroPanel(
      {super.key,
      required this.dark,
      required this.page,
      required this.language,
      required this.tall});
  final bool dark;
  final PageData page;
  final String language;
  final bool tall;

  @override
  Widget build(BuildContext context) {
    if (page.title == 'Fluid Properties') {
      return FluidPropertiesHero(dark: dark, language: language);
    }
    final ink = dark ? Colors.white : navy;
    return Panel(
      dark: dark,
      padding: const EdgeInsets.all(10),
      child: SizedBox(
        height: tall ? 315 : 275,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < page.heroAssets.length; i++) ...[
              if (i > 0)
                Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    color: cyan.withValues(alpha: .55)),
              Expanded(
                child: Column(
                  children: [
                    if (i < page.heroLabels.length &&
                        page.heroLabels[i].isNotEmpty)
                      Text(_translated(language, page.heroLabels[i]),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: ink,
                              fontSize:
                                  page.heroLabels[i].length > 16 ? 12 : 17,
                              fontWeight: FontWeight.w900)),
                    Expanded(
                        child: asset(page.heroAssets[i],
                            fit: BoxFit.contain,
                            semanticLabel: '${page.title} illustration')),
                    if (i < page.heroNotes.length &&
                        page.heroNotes[i].isNotEmpty)
                      Text(_translated(language, page.heroNotes[i]),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: ink, fontSize: 12, height: 1.15)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class FluidPropertiesHero extends StatelessWidget {
  const FluidPropertiesHero(
      {super.key, required this.dark, required this.language});

  final bool dark;
  final String language;

  @override
  Widget build(BuildContext context) {
    return Panel(
      dark: dark,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
      child: SizedBox(
        height: 304,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _FluidTypeColumn(
                dark: dark,
                title: _translated(language, 'LIQUID'),
                icon: 'drop_icon.png',
                note: _translated(
                    language, 'Takes the shape of its container and flows.'),
                child: Transform.translate(
                  offset: const Offset(0, -28),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: asset(
                          'pouring_water.png',
                          fit: BoxFit.contain,
                          semanticLabel: 'Water pouring into a glass',
                        ),
                      ),
                      Expanded(
                        child: asset(
                          'water_flask.png',
                          fit: BoxFit.contain,
                          semanticLabel: 'Water taking the shape of a flask',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              width: 1.4,
              margin: const EdgeInsets.symmetric(vertical: 7),
              color: cyan.withValues(alpha: dark ? .82 : .58),
            ),
            Expanded(
              child: _FluidTypeColumn(
                dark: dark,
                title: _translated(language, 'GAS'),
                icon: 'flow_icon.png',
                note: _translated(
                    language, 'Expands to fill its container and flows.'),
                child: asset(
                  'pressure_sphere.png',
                  fit: BoxFit.contain,
                  semanticLabel: 'Gas expanding inside a balloon',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FluidTypeColumn extends StatelessWidget {
  const _FluidTypeColumn({
    required this.dark,
    required this.title,
    required this.icon,
    required this.note,
    required this.child,
  });

  final bool dark;
  final String title;
  final String icon;
  final String note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : navy;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        children: [
          Container(
            height: 45,
            decoration: BoxDecoration(
              color: dark ? const Color(0xB504477B) : const Color(0xFFD1F2FF),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cyan, width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox.square(
                  dimension: 43,
                  child: Center(
                    child: icon == 'drop_icon.png'
                        ? asset(
                            icon,
                            width: 43,
                            height: 43,
                            fit: BoxFit.contain,
                          )
                        : Container(
                            width: 43,
                            height: 43,
                            padding: const EdgeInsets.all(7),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFF06DDF1),
                                  Color(0xFF075EF6),
                                ],
                              ),
                            ),
                            child: asset(icon, fit: BoxFit.contain),
                          ),
                  ),
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    style: TextStyle(
                      color: ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            note,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ink,
              fontSize: 13,
              height: 1.15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class FormulaPanel extends StatelessWidget {
  const FormulaPanel(
      {super.key,
      required this.dark,
      required this.page,
      required this.language});
  final bool dark;
  final PageData page;
  final String language;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : navy;
    return Panel(
      dark: dark,
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabelPill(
              text: _translated(language, page.formulaLabel!), dark: dark),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(page.formula!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: ink,
                      fontSize: page.formula!.length > 55 ? 19 : 24,
                      height: 1.35,
                      fontWeight: FontWeight.w800)),
              for (final name in page.formulaAssets)
                SizedBox(
                    width: 190,
                    height: 92,
                    child: asset(name, fit: BoxFit.contain)),
            ],
          ),
        ],
      ),
    );
  }
}

class InfoPanel extends StatelessWidget {
  const InfoPanel(
      {super.key,
      required this.dark,
      required this.label,
      required this.text,
      required this.language,
      this.icon,
      this.assets = const []});
  final bool dark;
  final String label;
  final String text;
  final String language;
  final String? icon;
  final List<String> assets;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : navy;
    if (label == 'OBSERVE IN REAL LIFE' && assets.length == 2) {
      return _FluidExamplesPanel(dark: dark, language: language);
    }
    return Panel(
      dark: dark,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabelPill(text: _translated(language, label), dark: dark),
          const SizedBox(height: 7),
          LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                if (icon != null) ...[
                  SizedBox(
                      width: 64,
                      height: 64,
                      child: asset(icon!, fit: BoxFit.contain)),
                  const SizedBox(width: 11),
                ],
                Expanded(
                    child: Text(_translated(language, text),
                        style:
                            TextStyle(color: ink, fontSize: 17, height: 1.28))),
                if (assets.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  SizedBox(
                    width: (box.maxWidth * .34).clamp(92.0, 190.0),
                    height: 92,
                    child: Row(children: [
                      for (final name in assets)
                        Expanded(child: asset(name, fit: BoxFit.contain))
                    ]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FluidExamplesPanel extends StatelessWidget {
  const _FluidExamplesPanel({required this.dark, required this.language});

  final bool dark;
  final String language;

  @override
  Widget build(BuildContext context) {
    return Panel(
      dark: dark,
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabelPill(
              text: _translated(language, 'OBSERVE IN REAL LIFE'), dark: dark),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _FluidExample(
                  dark: dark,
                  assetName: 'water_glass.png',
                  text: _translated(
                      language, 'Water takes the shape of a glass.'),
                ),
              ),
              Container(
                width: 1.2,
                height: 102,
                color: cyan.withValues(alpha: .48),
              ),
              Expanded(
                child: _FluidExample(
                  dark: dark,
                  assetName: 'purple_balloon.png',
                  text: _translated(language, 'Air fills a balloon.'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FluidExample extends StatelessWidget {
  const _FluidExample({
    required this.dark,
    required this.assetName,
    required this.text,
  });

  final bool dark;
  final String assetName;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : navy;
    return SizedBox(
      height: 102,
      child: Row(
        children: [
          Expanded(
            child: asset(
              assetName,
              fit: BoxFit.contain,
              semanticLabel: text.replaceAll('\n', ' '),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: ink,
                fontSize: 15,
                height: 1.18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel(
      {super.key,
      required this.dark,
      required this.child,
      required this.padding});
  final bool dark;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage(
                  dark ? '$root/wide_panel.png' : '$root/wide_info_card.png'),
              fit: BoxFit.fill),
          color: dark ? const Color(0xE0042148) : const Color(0xEFFFFFFF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: dark ? cyan : Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
                color: dark ? const Color(0x6620D6F2) : const Color(0x243382B5),
                blurRadius: 10)
          ],
        ),
        child: child,
      );
}

class LabelPill extends StatelessWidget {
  const LabelPill({super.key, required this.text, required this.dark});
  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: dark ? const Color(0xD004477B) : const Color(0xFFD3F3FF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cyan),
          ),
          child: Text(text,
              style: TextStyle(
                  color: dark ? Colors.white : navy,
                  fontSize: 14,
                  fontWeight: FontWeight.w900)),
        ),
      );
}

class NextButton extends StatefulWidget {
  const NextButton(
      {super.key,
      required this.dark,
      required this.saving,
      required this.subtitle,
      required this.language,
      required this.onPressed});
  final bool dark;
  final bool saving;
  final String subtitle;
  final String language;
  final VoidCallback onPressed;

  @override
  State<NextButton> createState() => _NextButtonState();
}

class _NextButtonState extends State<NextButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          FractionallySizedBox(
            widthFactor: .88,
            child: AnimatedScale(
              scale: _pressed ? .92 : 1,
              duration: const Duration(milliseconds: 130),
              curve: Curves.easeOutCubic,
              child: AspectRatio(
                aspectRatio: 2106 / 747,
                child: Material(
                  color: Colors.transparent,
                  child: Semantics(
                    button: true,
                    enabled: !widget.saving,
                    label: _translated(widget.language, 'Next'),
                    child: InkWell(
                      key: const ValueKey('session-1-next-button'),
                      onTap: widget.saving ? null : widget.onPressed,
                      onHighlightChanged: (highlighted) {
                        if (_pressed != highlighted) {
                          setState(() => _pressed = highlighted);
                        }
                      },
                      borderRadius: BorderRadius.circular(48),
                      child: Stack(
                        fit: StackFit.expand,
                        alignment: Alignment.center,
                        children: [
                          Image.asset(
                            '$root/button_next.png',
                            fit: BoxFit.contain,
                            semanticLabel: '',
                          ),
                          if (widget.saving)
                            const Center(
                              child: SizedBox.square(
                                dimension: 25,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 3,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(widget.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: widget.dark
                      ? const Color(0xFFC4EDFF)
                      : const Color(0xFF376BA5),
                  fontWeight: FontWeight.w600)),
        ],
      );
}

class ResultsView extends StatelessWidget {
  const ResultsView(
      {super.key,
      required this.dark,
      required this.session,
      required this.language,
      required this.onBack,
      required this.onLanguageChanged,
      required this.onReview});
  final bool dark;
  final int session;
  final String language;
  final VoidCallback onBack;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : navy;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            children: [
              ConceptHeader(
                  dark: dark,
                  session: session,
                  current: 10,
                  language: language,
                  onLanguageChanged: onLanguageChanged,
                  onBack: onBack),
              const SizedBox(height: 28),
              Panel(
                dark: dark,
                padding: const EdgeInsets.all(28),
                child: Column(children: [
                  asset('buoyancy_icon.png', width: 112, height: 112),
                  const SizedBox(height: 14),
                  Text('Session $session complete!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: ink,
                          fontSize: 31,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  const Text('10 / 10 concepts viewed',
                      style: TextStyle(
                          color: blue,
                          fontSize: 21,
                          fontWeight: FontWeight.w800)),
                ]),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                  onPressed: onBack,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Done'),
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(58),
                      backgroundColor: blue)),
              TextButton.icon(
                  onPressed: onReview,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Review concepts'),
                  style: TextButton.styleFrom(foregroundColor: ink)),
            ],
          ),
        ),
      ),
    );
  }
}

Widget asset(String name,
        {BoxFit? fit, double? width, double? height, String? semanticLabel}) =>
    Image.asset('$root/$name',
        fit: fit, width: width, height: height, semanticLabel: semanticLabel);

class PageData {
  const PageData(
    this.title,
    this.question,
    this.heroAssets, {
    this.subtitle,
    this.heroLabels = const [],
    this.heroNotes = const [],
    this.formulaLabel,
    this.formula,
    this.formulaAssets = const [],
    required this.firstLabel,
    required this.firstText,
    this.firstIcon,
    this.extraLabel,
    this.extraText,
    this.extraIcon,
    required this.secondLabel,
    required this.secondText,
    this.secondAssets = const [],
  });
  final String title;
  final String question;
  final List<String> heroAssets;
  final String? subtitle;
  final List<String> heroLabels;
  final List<String> heroNotes;
  final String? formulaLabel;
  final String? formula;
  final List<String> formulaAssets;
  final String firstLabel;
  final String firstText;
  final String? firstIcon;
  final String? extraLabel;
  final String? extraText;
  final String? extraIcon;
  final String secondLabel;
  final String secondText;
  final List<String> secondAssets;
}
