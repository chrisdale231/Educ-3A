import 'package:flutter/material.dart';
import '../../../services/app_state.dart';
import '../../../widgets/source_concept_screen.dart';
import '../../../widgets/fluid_ui.dart';
import '../../../widgets/session_physics.dart';
import 'simulation_screen.dart';
import '../../../services/audio_service.dart';

class ConceptScreen extends StatelessWidget {
  const ConceptScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  Widget build(BuildContext context) => SourceConceptScreen(
      sessionNumber: 5,
      state: state,
      pages: conceptPages,
      interactiveBuilder: (context, language) =>
          _ClayShapeComparison(language: language),
      nextStage: SimulationScreen(state: state, audio: audio));
}

/// The supplied 100 g clay example uses the same mass in both shapes. The
/// hollow hull has a larger effective envelope and can displace enough water
/// to balance its weight; the compact ball cannot.
class _ClayShapeComparison extends StatefulWidget {
  const _ClayShapeComparison({required this.language});
  final String language;

  @override
  State<_ClayShapeComparison> createState() => _ClayShapeComparisonState();
}

class _ClayShapeComparisonState extends State<_ClayShapeComparison> {
  bool hollow = false;

  String tr(String en, String tl, String ceb) => widget.language == 'tl'
      ? tl
      : widget.language == 'ceb'
          ? ceb
          : en;

  @override
  Widget build(BuildContext context) {
    const mass = 100.0;
    final envelopeVolume = hollow ? 175.0 : 70.0;
    final density = SessionPhysics.density(mass, envelopeVolume);
    final behavior = SessionPhysics.behavior(density, 1);
    final displaced =
        envelopeVolume * SessionPhysics.submergedFraction(density, 1);
    final force = SessionPhysics.buoyantForce(1, displaced);
    return FluidCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            tr(
                'Shape experiment: 100 g of clay',
                'Eksperimento sa hugis: 100 g na clay',
                'Eksperimento sa porma: 100 g nga clay'),
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Image.asset(
            hollow
                ? 'assets/images/concept/floating_boat.png'
                : 'assets/images/concept/floating_and_sinking_tank.png',
            height: 120,
            fit: BoxFit.contain),
        const SizedBox(height: 8),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(
                value: false,
                label:
                    Text(tr('Solid ball', 'Solidong bola', 'Solid nga bola'))),
            ButtonSegment(
                value: true,
                label: Text(
                    tr('Hollow boat', 'Hollow boat', 'Haw-ang nga bangka'))),
          ],
          selected: {hollow},
          onSelectionChanged: (selected) =>
              setState(() => hollow = selected.first),
        ),
        const SizedBox(height: 8),
        Text(
            '${tr('Mass', 'Mass', 'Mass')}: 100 g · ${tr('Effective volume', 'Epektibong volume', 'Epektibong volume')}: ${envelopeVolume.toStringAsFixed(0)} cm³'),
        Text('ρ = ${density.toStringAsFixed(2)} g/cm³'),
        Text(
            '${tr('Water displaced', 'Tubig na nailipat', 'Tubig nga nabalhin')}: ${displaced.toStringAsFixed(0)} cm³'),
        Text('Fᵦ = ${force.toStringAsFixed(3)} N · W = 0.981 N'),
        Text(behavior == 'Floats'
            ? tr(
                'Floats: buoyant force balances weight.',
                'Lumulutang: balanse ang buoyant force at bigat.',
                'Molutaw: balanse ang buoyant force ug gibug-aton.')
            : tr(
                'Sinks: available buoyant force is less than weight.',
                'Lumulubog: kulang ang buoyant force sa bigat.',
                'Molubog: kulang ang buoyant force sa gibug-aton.')),
      ]),
    );
  }
}

// Source text transcribed from Activity/Step 1; UI instructions excluded.
const conceptPages = <Map<String, String>>[
  {
    'en':
        'Introduces how buoyant force (𝐹𝑏) depends on fluid displacement, and systematically explains how volume, shape, and mass each alter fluid displacement, average density, and floating behavior.\n1. Buoyant Force, Fluid Displacement, and Weight\nBuoyant Force (𝐹𝑏)\nThe upward force exerted by a fluid on an object that is partly immersed in it. This upward force equals the weight of the fluid displaced by the object.\nWeight and Buoyant Force\n- An object floats when the upward buoyant force balances its weight\n(𝐹𝑏 = W).',
    'tl':
        'Buoyant Force — Ang pataas na force na ginagawa ng fluid sa bagay na bahagyang nakalubog. Ang pataas na force ay katumbas ng bigat ng fluid na napalitan ng bagay.\n- Lumulutang ang isang bagay kapag ang pataas na buoyant force ay katumbas ng bigat nito (𝐹𝑏 = W).\n- Lumulubog ang isang bagay kapag ang bigat nito ay mas malaki kaysa sa buoyant force na mayroon dito      (W > 𝐹𝑏).',
    'ceb':
        'Buoyant Force — Ang pataas na force nga gihatag sa fluid ngadto sa butang nga partially nga nakalubog. Ang pataas force katumbas sa kabug-aton sa fluid nga nailisan sa butang.\n- Molutaw ang usa ka butang kung ang pataas nga buoyant force ay mokatumbas sa kabug-aton niini (𝐹𝑏 = W).\n- Ang usa ka butang mounlod kung ang iyang kabug-aton mas dako kaysa sa buoyant force nga naa niini (W > 𝐹𝑏).',
  },
  {
    'en':
        '- An object sinks when its weight is greater than the buoyant force available (W > 𝐹𝑏).\n- An object remains suspended when the forces balance while it is fully submerged  (𝐹𝑏 = W).\nFluid Displacement\nWhen an object is placed in a fluid, it pushes fluid aside to make room for itself. The volume of fluid pushed aside equals the volume of the submerged part of the object.\n2. How Mass, Volume, and Shape Affect Fluid Displacement and Floating\nEffect of Mass',
    'tl':
        '- Ang isang bagay ay nananatiling nakapirmi sa loob ng fluid kapag balanse ang mga forces habang ito ay lubusang nakalubog          (𝐹𝑏 = W).\nKapag ang isang bagay ay inilagay sa fluid, itinutulak nito ang fluid upang magkaroon ng puwang para rito. Ang volume ng fluid na naililipat ay katumbas ng volume ng bahagi ng bagay na nakalubog sa likido.\nKapag nadagdagan ang mass habang pareho ang volume at hugis, bumibigat ang bagay (W) at mas malamang na lulubog.\nKapag lumaki ang volume (habang pareho ang mass), mas maraming fluid ang naitutulak nito kaya lumalakas ang buoyant force at mas malamang na lulutang.',
    'ceb':
        '- Ang usa ka butang magpabiling nakalutaw sa tunga  sa fluid kung balanse ang mga forces samtang kini nakalubog   (𝐹𝑏 = W).\nKung ibutang ang usa ka butang sulod sa fluid, kini mopahawa sa fluid aron makahimo og lugar para sa iyang kaugalingon. Ang kadaghanon sa fluid na nabalhin parehas sa kadaghanon sa bahin sa butang nga nalubog sa fluid.\nKon modaghan ang mass samtang pareho ang volume ug porma, mobug-at ang butang (W) ug mas lagmit nga mulubog.\nKon modako ang volume (samtang pareho ang mass), mas daghang fluid ang matuklod niini busa mokusog ang buoyant force ug mas lagmit nga molutaw.',
  },
  {
    'en':
        'Increasing an object’s mass while keeping its volume and shape constant, increases its downward weight (W). If weight exceeds the buoyant force from the displaced fluid, the object sinks.\nEffect of Volume\nIncreasing an object\'s overall volume (while keeping mass constant) allows it to displace a larger volume of fluid, increasing buoyant force and lowering average density so it is more likely to float.\nEffect of Shape\nChanging an object\'s shape without changing its mass changes how much fluid it can displace before submerging completely:\n- A compact solid ball of modeling clay displaces only a small volume of water, producing a small buoyant force (𝐹𝑏 < W), so it sinks.\n- Reshaping that exact same clay into a wide, hollow boat hull increases its effective displaced volume. It pushes aside a much larger volume of water, generating enough upward buoyant force (𝐹𝑏 = W) to float.',
    'tl':
        'Ang pagbabago sa hugis ng bagay na hindi binabago ang mass ay nakapagpapabago sa dami ng fluid na naitutulak nito bago tuluyang lumubog.\nAng matigas at siksik na bola na gawa sa modeling clay ay nakapagtulak lamang ng kaunting volume ng tubig. Dahil maliit ang buoyant force (𝐹𝑏) kumpara sa bigat ng bola (W), ito ay lulubog.\nKapag hinubog ang parehong clay upang maging isang malapad at hollow boat hull, mas lumalaki ang volume na kaya nitong palitan o itulak ang tubig. Dahil dito, mas maraming tubig ang naitutulak nito at nakakalikha ng sapat na buoyant force upang lumutang.',
    'ceb':
        'Ang pag-usab sa porma sa butang nga walay gi-usab sa mass ay makausab sa kadaghanon sa fluid nga mutuklod niini.\nAng gahi ug siksik nga bola nga hinimo sa modeling clay gamay ra nga kadaghanon sa tubig ang iyang matabog. Tungod kay gamay ra ang buoyant force (𝐹𝑏) kumpara sa kabug-aton sa bola (W), mulubog kini.\nKung ang parehas nga clay hulmaon aron mahimong lapad ug hollow boat hull, mas modako ang volume sa tubig nga mahimo niyang mapahawa o matulod. Tungod niini, mas daghang tubig ang iyang matulod ug makahimo og igo nga buoyant force aron mulutaw.',
  },
];
