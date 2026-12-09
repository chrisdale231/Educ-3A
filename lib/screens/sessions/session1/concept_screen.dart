import 'dart:math' as math;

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
  'Fluid Properties': 'Mga katangian ng Fluid',
  'Mass (m)': 'Mass',
  'How much matter is in an object?':
      'Gaano karaming materya ang nasa isang bagay?',
  'Volume (V)': 'Volume',
  'How much space does an object occupy?':
      'Gaano kalaking espasyo ang sinasakop ng bagay?',
  'Density (p)': 'DENSITY',
  'How much mass fits in a given volume?':
      'Gaano karaming masa ang kasya sa isang volume?',
  'Buoyant Force (Fᵦ)': 'Puwersang Pataas  (BUOYANT FORCE)',
  'Why does water push objects upward?':
      'Bakit itinutulak ng tubig pataas ang mga bagay?',
  'Floating': 'Paglutang',
  'Why do some objects stay on the surface?':
      'Bakit nananatili sa ibabaw ang ilang bagay?',
  'Sinking': 'Paglubog',
  'Why does an object move to the bottom?':
      'Bakit gumagalaw ang bagay patungo sa ilalim?',
  'Suspension': 'Nakasuspindeng kalagayan',
  '(Neutral Buoyancy)': '(Neutral na Lutang)',
  'How can an object hover underwater?':
      'Paano nananatili ang bagay sa gitna ng tubig?',
  'Fluid Displacement': 'Paglilipat ng Fluid    (Fluid Displacement)',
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
  'DEFINITION': 'KAHULUGAN',
  'FORMULA AND EXAMPLE': 'PORMULA AT HALIMBAWA',
  'MEASURING MASS': 'PAGSUKAT NG MASA',
  'ARCHIMEDES’ PRINCIPLE': 'PRINSIPYO NI ARCHIMEDES',
  'DENSITY CONNECTION': 'UGNAY SA DENSITY',
  'DISPLACED WATER': 'NAALIS NA TUBIG',
  'BUOYANCY CONNECTION': 'UGNAY SA BUOYANCY',
  'OBSERVE IN REAL LIFE': 'PAGMASDAN SA TUNAY NA BUHAY',
  'EVERYDAY EXAMPLE': 'PANG-ARAW-ARAW NA HALIMBAWA',
  'REAL LIFE EXAMPLE': 'HALIMBAWA SA TUNAY NA BUHAY',
  'Characteristics of liquids and gases that allow them to continuously deform under applied shear stress.':
      'mga katangian ng mga liquid at gas na nagbibigay-daan sa mga ito na patuloy na pagbago ng hugis kapag nilagyan ng puwersang pahalang na tension.',
  'Mass is the amount of matter in an object. It is commonly measured in grams (g) or kilograms (kg).':
      'Ang mass ay dami ng materyang bumubuo sa isang bagay. Karaniwang sinusukat ito sa gramo (g) o kilogramo (kg).',
  'Volume is the amount of space occupied by an object or substance. It may be measured in cubic meters (m³), liters (L), or milliliters (mL). For liquid-volume measurements, 1 L = 1,000 mL. Also, 1 L = 0.001 m³.':
      'Ang volume ay dami ng espasyong sinasakop ng isang bagay o substance. Maaari itong sukatin sa metro kubiko (m³), litro (L), o mililitro (mL). Para sa pagsukat ng liquid, 1 L = 1,000 mL at 1 L = 0.001 m³. ',
  'Density is the mass of a substance per unit of volume. It describes how much mass is contained in a given space.':
      'Ang density ay mass ng isang substance sa bawat yunit ng volume. Ipinapakita nito kung gaano karaming mass ang nasa isang espasyo.',
  'Buoyant force is the upward force that a fluid exerts on an object that is partly or completely submerged in it.':
      'Ang puwersang pataas ay puwersang ginagawa ng liquid o gas sa isang bagay na bahagya o lubusang nakalubog dito.',
  'Floating is the condition in which an object stays at the surface of a fluid. An object generally floats when its average density is less than the density of the fluid.':
      'Isang kalagayan ng Ang paglulutang ay kalagayan kung saan nananatili ang isang bagay sa ibabaw ng fluid. Karaniwang lumulutang ang bagay kapag mas mababa ang average na density nito kaysa sa density ng fluid.',
  'Sinking is the downward movement of an object toward the bottom of a fluid. An object generally sinks when its density is greater than the density of the fluid.':
      'Ang pababang Ang paglulutang ay kalagayan kung saan nananatili ang isang bagay sa ibabaw ng fluid. Karaniwang lumulutang ang bagay kapag mas mababa ang average na density nito kaysa sa density ng fluid.',
  'Suspension is the condition in which an object remains within a fluid without rising or sinking. This occurs when the object’s average density is equal to the fluid’s density.':
      'Ang nakasuspindeng kalagayan ay nangyayari kapag nananatili ang isang bagay sa loob ng fluid nang hindi umaakyat o lumulubog. Nangyayari ito kapag magkapareho ang average na density ng bagay at density ng fluid.',
  'Fluid displacement is the volume of fluid pushed aside when an object is placed into it.':
      'Ang fluid displacement ay ang fluid na naitutulak o napapalitan ng espasyo kapag inilagay dito ang isang bagay.',
  'Apparent weight is the measured weight of an object while it is submerged in a fluid. It is less than the object’s weight in air because the fluid exerts an upward buoyant force. ':
      'Ang tila na bigat ay ang nasusukat na bigat ng isang bagay habang nakalubog ito sa fluid. Mas mababa ito kaysa sa bigat ng bagay sa hangin dahil may puwersang pataas na ginagawa ang fluid.',
  'A 2 kg schoolbag has the same mass on Earth and on the Moon.':
      'Ang 2 kg na bag ay may parehong masa sa Daigdig at sa Buwan.',
  'A box and a water bottle both have volume.':
      'Parehong may volume ang kahon at bote ng tubig.',
  'Wood often floats in water; a stone often sinks because their densities differ.':
      'Karaniwang lumulutang ang kahoy at lumulubog ang bato dahil magkaiba ang kanilang DENSITY.',
  'A boat floats when the upward buoyant force balances its weight.':
      'Lumulutang ang bangka kapag nababalanse ng puwersang paangat ang timbang nito.',
  'An object with a lower average density than the fluid can float at the surface.':
      'Ang bagay na mas mababa ang density kaysa fluid ay maaaring lumutang.',
  'A sealed plastic bottle floats because its average density is lower than water.':
      'Lumulutang ang saradong plastik na bote dahil mas mababa ang density nito kaysa tubig.',
  'A solid object with a greater average density than the fluid tends to sink.':
      'Ang solidong mas mataas ang density kaysa fluid ay karaniwang lumulubog.',
  'A stone sinks in water because its density is greater than water’s.':
      'Lumulubog ang bato dahil mas mataas ang density nito kaysa tubig.',
  'Its average density matches the fluid’s density.':
      'Kapareho ng DENSITY ng fluid ang karaniwang density nito.',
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
  'Mass (m)': 'Mass (m)',
  'How much matter is in an object?':
      'Pila ka materya ang anaa sa usa ka butang?',
  'Volume (V)': 'Volume (V)',
  'How much space does an object occupy?':
      'Unsa kadakong luna ang giokupar sa butang?',
  'Density (p)': 'Density (p)',
  'How much mass fits in a given volume?':
      'Pila ka masa ang masulod sa usa ka volume?',
  'Buoyant Force (Fᵦ)': 'PUWERSANG PATAAS (BUOYANT FORCE)',
  'Why does water push objects upward?':
      'Nganong itulod sa tubig ang mga butang paibabaw?',
  'Floating': 'Paglutaw',
  'Why do some objects stay on the surface?':
      'Nganong magpabilin sa ibabaw ang ubang butang?',
  'Sinking': 'Pagkalubog',
  'Why does an object move to the bottom?':
      'Nganong mopaingon sa ubos ang usa ka butang?',
  'Suspension': 'Nakasuspindeng kahimtang',
  '(Neutral Buoyancy)': '(Neutral Buoyancy)',
  'How can an object hover underwater?':
      'Unsaon pagpabilin sa butang ilalom sa tubig?',
  'Fluid Displacement': 'Pagbalhin sa Fluid  (Fluid Displacement)',
  'What happens when an object enters water?':
      'Unsa ang mahitabo kon ibutang ang butang sa tubig?',
  'Apparent Weight': 'Tila nga Gibug-aton (Apparent Weight)',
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
  'DEFINITION': 'PANGUNAHING IDEYA',
  'FORMULA AND EXAMPLE': 'PORMULA UG PANANGLIT',
  'MEASURING MASS': 'PAGSUKOD SA MASA',
  'ARCHIMEDES’ PRINCIPLE': 'PRINSIPYO NI ARCHIMEDES',
  'DENSITY CONNECTION': 'KONEKSIYON SA DENSITY',
  'DISPLACED WATER': 'NABALHIN NGA TUBIG',
  'BUOYANCY CONNECTION': 'KONEKSIYON SA BUOYANCY',
  'OBSERVE IN REAL LIFE': 'TAN-AWA SA TINUOD NGA KINABUHI',
  'EVERYDAY EXAMPLE': 'ADLAW-ADLAW NGA PANANGLIT',
  'REAL LIFE EXAMPLE': 'PANANGLIT SA TINUOD NGA KINABUHI',
  'Characteristics of liquids and gases that allow them to continuously deform under applied shear stress.':
      'Ang fluid properties mao ang mga kinaiya sa mga liquid ug gas nga nagtugot niini nga padayon nga mausab ang porma kon makasinati og shear stress o puwersang naglihok nga parallel sa ibabaw niini.',
  'Mass is the amount of matter in an object. It is commonly measured in grams (g) or kilograms (kg).':
      'Ang mass mao ang gidaghanon sa materyang anaa sa usa ka butang. Kasagarang sukdon kini sa gramo (g) o kilogramo (kg).',
  'Volume is the amount of space occupied by an object or substance. It may be measured in cubic meters (m³), liters (L), or milliliters (mL). For liquid-volume measurements, 1 L = 1,000 mL. Also, 1 L = 0.001 m³.':
      'Ang volume mao ang gidaghanon sa espasyong giokupar sa usa ka butang o substance. Mahimo kining sukdon sa cubic meter (m³), litro (L), o milliliter (mL). Sa pagsukod sa liquid, 1 L = 1,000 mL ug 1 L = 0.001 m³.',
  'Density is the mass of a substance per unit of volume. It describes how much mass is contained in a given space.':
      'Ang density mao ang mass sa usa ka substance matag unit sa volume. Nagpakita kini kon pila ka mass ang anaa sa usa ka espasyo.',
  'Buoyant force is the upward force that a fluid exerts on an object that is partly or completely submerged in it.':
      'Ang buoyant force mao ang puwersang pataas nga gihimo sa liquid o gas sa usa ka butang nga partially o hingpit nga nalubog niini.',
  'Floating is the condition in which an object stays at the surface of a fluid. An object generally floats when its average density is less than the density of the fluid.':
      'Ang paglutaw mao ang kahimtang diin ang usa ka butang nagpabilin sa ibabaw sa likido. Kasagaran molutaw ang butang kon mas ubos ang average nga density niini kaysa density sa fluid.',
  'Sinking is the downward movement of an object toward the bottom of a fluid. An object generally sinks when its density is greater than the density of the fluid.':
      'Ang pagkahulog o paglubog mao ang paubos nga paglihok sa usa ka butang padulong sa ilawom sa likido. Kasagaran molubog ang butang kon mas taas ang density niini kaysa density sa fluid.',
  'Suspension is the condition in which an object remains within a fluid without rising or sinking. This occurs when the object’s average density is equal to the fluid’s density.':
      'Kini nga kahimtang mahitabo kon ang usa ka butang nagpabilin sulod sa likido nga dili mosaka o molubog. Mahitabo kini kon parehas ang average nga densitiy sa butang ug ang density sa fluid.',
  'Fluid displacement is the volume of fluid pushed aside when an object is placed into it.':
      'Ang fluid displacement mao ang volume sa fluid nga napadaplin sa pagbutang og butang niini.',
  'Apparent weight is the measured weight of an object while it is submerged in a fluid. It is less than the object’s weight in air because the fluid exerts an upward buoyant force. ':
      'Ang apparent weight mao ang masukod nga gibug-aton sa usa ka butang samtang nalubog kini sa fluid. Mas ubos kini kaysa gibug-aton sa butang diha sa hangin tungod kay adunay puwersang pataas nga gihimo sa fluid.',
  'A 2 kg schoolbag has the same mass on Earth and on the Moon.':
      'Ang 2 kg nga bag pareho gihapon og masa sa Yuta ug sa Bulan.',
  'A box and a water bottle both have volume.':
      'Ang kahon ug botelya sa tubig adunay volume.',
  'Wood often floats in water; a stone often sinks because their densities differ.':
      'Kasagarang molutaw ang kahoy ug mounlod ang bato tungod sa kalainan sa density.',
  'A boat floats when the upward buoyant force balances its weight.':
      'Molutaw ang sakayan kon mabalanse sa puwersang paibabaw ang timbang niini.',
  'An object with a lower average density than the fluid can float at the surface.':
      'Ang butang nga mas ubos og density kaysa fluid mahimong molutaw.',
  'A sealed plastic bottle floats because its average density is lower than water.':
      'Molutaw ang siradong plastik nga botelya kay mas ubos ang density niini kaysa tubig.',
  'A solid object with a greater average density than the fluid tends to sink.':
      'Ang solidong mas taas og density kaysa fluid kasagarang mounlod.',
  'A stone sinks in water because its density is greater than water’s.':
      'Mounlod ang bato kay mas taas ang density niini kaysa tubig.',
  'Its average density matches the fluid’s density.':
      'Pareho ang kasagarang density niini ug sa fluid.',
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
  const ConceptScreen({super.key, required this.state, this.sessionNumber = 1});
  final AppState state;
  final int sessionNumber;

  @override
  State<ConceptScreen> createState() => _ConceptScreenState();
}

class _ConceptScreenState extends State<ConceptScreen> {
  static const pages = <PageData>[
    PageData(
      'Fluid Properties',
      '',
      ['pouring_water.png', 'water_flask.png', 'pressure_sphere.png'],
      heroLabels: ['LIQUID', '', 'GAS'],
      heroNotes: [
        'Takes the shape of its container and flows.',
        '',
        'Expands to fill its container and flows.'
      ],
      firstLabel: 'KEY CONCEPT',
      firstText:
          'Characteristics of liquids and gases that allow them to continuously deform under applied shear stress.',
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
          'Mass is the amount of matter in an object. It is commonly measured in grams (g) or kilograms (kg).',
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
          'Volume is the amount of space occupied by an object or substance. It may be measured in cubic meters (m³), liters (L), or milliliters (mL). For liquid-volume measurements, 1 L = 1,000 mL. Also, 1 L = 0.001 m³.',
      firstIcon: 'concept_cube_icon.png',
      secondLabel: 'EVERYDAY EXAMPLE',
      secondText: 'A box and a water bottle both have volume.',
      secondAssets: ['volume_box.png', 'volume_bottle.png'],
    ),
    PageData(
      'Density (p)',
      'How much mass fits in a given volume?',
      ['gas_particles.png', 'liquid_particles.png', 'solid_particles.png'],
      heroLabels: ['Gas', 'Liquid', 'Solid'],
      formulaLabel: 'FORMULA AND EXAMPLE',
      formula: 'ρ = mass ÷ volume\n6 g ÷ 3 cm³ = 2 g/cm³',
      firstLabel: 'DEFINITION',
      firstText:
          'Density is the mass of a substance per unit of volume. It describes how much mass is contained in a given space.',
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
          'Buoyant force is the upward force that a fluid exerts on an object that is partly or completely submerged in it.',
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
      firstLabel: 'DEFINITION',
      firstText:
          'Floating is the condition in which an object stays at the surface of a fluid. An object generally floats when its average density is less than the density of the fluid.',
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
      firstLabel: 'DEFINITION',
      firstText:
          'Sinking is the downward movement of an object toward the bottom of a fluid. An object generally sinks when its density is greater than the density of the fluid.',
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
      firstLabel: 'DEFINITION',
      firstText:
          'Suspension is the condition in which an object remains within a fluid without rising or sinking. This occurs when the object’s average density is equal to the fluid’s density.',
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
      firstLabel: 'DEFINITION',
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
      firstLabel: 'DEFINITION',
      firstText:
          'Apparent weight is the measured weight of an object while it is submerged in a fluid. It is less than the object’s weight in air because the fluid exerts an upward buoyant force. ',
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
      await SessionStageProgress.complete(1, 'begin', state: widget.state);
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
  final LayerLink _languageMenuLink = LayerLink();
  OverlayEntry? _languageMenuEntry;

  String get _languageName => switch (widget.language) {
        'tl' => 'tagalog',
        'ceb' => 'Bisaya',
        _ => 'English',
      };

  void _selectLanguage(String value) {
    _hideLanguageMenu();
    widget.onLanguageChanged(value);
  }

  void _toggleLanguageMenu() {
    if (_menuOpen) {
      _hideLanguageMenu();
    } else {
      _showLanguageMenu();
    }
  }

  void _showLanguageMenu() {
    setState(() => _menuOpen = true);
    _languageMenuEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: 196,
        child: CompositedTransformFollower(
          link: _languageMenuLink,
          showWhenUnlinked: false,
          targetAnchor: Alignment.bottomRight,
          followerAnchor: Alignment.topRight,
          offset: const Offset(0, 8),
          child: Material(
            color: Colors.transparent,
            child: _LanguageMenu(
              dark: widget.dark,
              selected: widget.language,
              onSelected: _selectLanguage,
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_languageMenuEntry!);
  }

  void _hideLanguageMenu() {
    _languageMenuEntry?.remove();
    _languageMenuEntry = null;
    if (mounted) setState(() => _menuOpen = false);
  }

  @override
  void dispose() {
    _languageMenuEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = widget.dark ? Colors.white : navy;
    return SizedBox(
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
            child: CompositedTransformTarget(
              link: _languageMenuLink,
              child: _LanguageButton(
                dark: widget.dark,
                languageName: _languageName,
                expanded: _menuOpen,
                onPressed: _toggleLanguageMenu,
              ),
            ),
          ),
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
            name: 'Tagalog',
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
                      Transform.translate(
                        offset: Offset(0, page.title == 'Density (p)' ? 18 : 0),
                        child: Text(
                          _translated(language, page.heroLabels[i]),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: ink,
                            fontSize: page.heroLabels[i].length > 16 ? 12 : 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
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
    final isMassPage = page.title == 'Mass (m)';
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
                    width: isMassPage ? 130 : 190,
                    height: isMassPage ? 126 : 92,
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

class ResultsView extends StatefulWidget {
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
  State<ResultsView> createState() => _ResultsViewState();
}

class _ResultsViewState extends State<ResultsView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _emblemController;

  @override
  void initState() {
    super.initState();
    _emblemController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _emblemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = widget.dark ? Colors.white : navy;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              ConceptHeader(
                dark: widget.dark,
                session: widget.session,
                current: 10,
                language: widget.language,
                onLanguageChanged: widget.onLanguageChanged,
                onBack: widget.onBack,
              ),
              const SizedBox(height: 12),
              _CompletionEmblem(
                dark: widget.dark,
                animation: _emblemController,
              ),
              const SizedBox(height: 18),
              Panel(
                dark: widget.dark,
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 32),
                child: Column(children: [
                  Text(
                    'Session ${widget.session} complete!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ink,
                      fontSize: 37,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '10 / 10 concepts viewed',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: blue,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      for (var i = 0; i < 10; i++) ...[
                        if (i > 0) const SizedBox(width: 5),
                        Expanded(
                          child: Container(
                            height: 13,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF12D8E9), blue],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x6620D6F2),
                                  blurRadius: 7,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ]),
              ),
              const SizedBox(height: 30),
              Semantics(
                button: true,
                label: 'Done',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onBack,
                    borderRadius: BorderRadius.circular(48),
                    child: AspectRatio(
                      aspectRatio: 2170 / 725,
                      child: asset(
                        'Glossy blue Done button.png',
                        fit: BoxFit.contain,
                        semanticLabel: 'Done',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: widget.onReview,
                icon: const Icon(Icons.replay_rounded, size: 29),
                label: const Text(
                  'Review concepts',
                  style: TextStyle(fontSize: 22),
                ),
                style: TextButton.styleFrom(foregroundColor: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletionEmblem extends StatelessWidget {
  const _CompletionEmblem({required this.dark, required this.animation});

  final bool dark;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 330,
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final cycle = animation.value;
            final floatAmount = (math.sin(cycle * math.pi * 2) + 1) / 2;
            return Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  bottom: 28,
                  child: SizedBox(
                    width: 220,
                    height: 70,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        for (var i = 0; i < 4; i++)
                          Builder(builder: (context) {
                            final phase = (cycle + (i * .23)) % 1.0;
                            return Opacity(
                              opacity: (1 - phase) * .62,
                              child: Container(
                                width: 70 + (phase * 145),
                                height: 18 + (phase * 40),
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.all(
                                    Radius.elliptical(230, 48),
                                  ),
                                  border: Border.all(
                                    color:
                                        dark ? cyan : const Color(0xFF7BE8F5),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: cyan.withValues(alpha: .28),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, -10 - (floatAmount * 7)),
                  child: Transform.scale(
                    scale: 1 + (floatAmount * .018),
                    child: asset(
                      'buoyancy_icon.png',
                      width: 245,
                      height: 245,
                      semanticLabel: 'Session complete',
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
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
