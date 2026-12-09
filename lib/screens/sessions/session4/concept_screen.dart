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
      sessionNumber: 4,
      state: state,
      pages: conceptPages,
      interactiveBuilder: (context, language) =>
          _DensityExplorer(language: language),
      nextStage: SimulationScreen(state: state, audio: audio));
}

class _DensityExplorer extends StatefulWidget {
  const _DensityExplorer({required this.language});
  final String language;

  @override
  State<_DensityExplorer> createState() => _DensityExplorerState();
}

class _DensityExplorerState extends State<_DensityExplorer> {
  double mass = 85;
  double volume = 100;
  String fluid = 'Pure water';
  static const fluids = <String, double>{
    'Gasoline': .70,
    'Rubbing alcohol': .79,
    'Cooking oil': .92,
    'Pure water': 1.00,
    'Seawater': 1.03,
  };

  String tr(String en, String tl, String ceb) => widget.language == 'tl'
      ? tl
      : widget.language == 'ceb'
          ? ceb
          : en;

  @override
  Widget build(BuildContext context) {
    final density = SessionPhysics.density(mass, volume);
    final behavior = SessionPhysics.behavior(density, fluids[fluid]!);
    return FluidCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            tr('Try the density relationship', 'Subukan ang ugnayan ng density',
                'Sulayi ang relasyon sa density'),
            style: Theme.of(context).textTheme.titleLarge),
        Text(tr(
            'Keep one slider fixed while moving the other.',
            'Panatilihing pareho ang isang sukat habang binabago ang isa.',
            'Ipabiling parehas ang usa ka sukod samtang usbon ang usa.')),
        Text('${tr('Mass', 'Mass', 'Mass')}: ${mass.round()} g'),
        Slider(
            value: mass,
            min: 20,
            max: 200,
            divisions: 180,
            onChanged: (value) => setState(() => mass = value)),
        Text('${tr('Volume', 'Volume', 'Volume')}: ${volume.round()} cm³'),
        Slider(
            value: volume,
            min: 20,
            max: 200,
            divisions: 180,
            onChanged: (value) => setState(() => volume = value)),
        DropdownButtonFormField<String>(
          initialValue: fluid,
          decoration: InputDecoration(
              labelText:
                  tr('Test fluid', 'Likidong susubukan', 'Likido nga sulayan')),
          items: [
            for (final name in fluids.keys)
              DropdownMenuItem(value: name, child: Text(name)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => fluid = value);
          },
        ),
        const SizedBox(height: 12),
        Text(
            'ρ = ${mass.round()} g ÷ ${volume.round()} cm³ = ${density.toStringAsFixed(2)} g/cm³'),
        Text(
            'ρ ${tr('fluid', 'likido', 'likido')} = ${fluids[fluid]!.toStringAsFixed(2)} g/cm³'),
        Text(
          behavior == 'Floats'
              ? tr('Floats', 'Lulutang', 'Molutaw')
              : behavior == 'Sinks'
                  ? tr('Sinks', 'Lulubog', 'Molubog')
                  : tr('Neutral buoyancy', 'Nakasuspinde',
                      'Nagpabiling nakasuspinde'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        TextButton(
          onPressed: () => setState(() {
            mass = 85;
            volume = 100;
            fluid = 'Pure water';
          }),
          child: Text(tr('Reset example', 'I-reset ang halimbawa',
              'I-reset ang pananglitan')),
        ),
      ]),
    );
  }
}

// Source text transcribed from Activity/Step 1; UI instructions excluded.
const conceptPages = <Map<String, String>>[
  {
    'en':
        'Students will analyze how varying mass or volume alters average density (ρ=(m)/(V)) and how comparing an object’s calculated density against different fluids determines whether it floats, sinks, or remains suspended.\n1. How Mass and Volume Determine Average Density (ρ=(m)/(V)).\nCase A — Constant Volume (Changing Mass)\nDensity is directly proportional to mass. Increasing the mass of an object without changing its volume packs more matter into the same space, causing density to increase. Decreasing the mass causes density to decrease.',
    'tl':
        'PAANO TINUTUKOY NG MASS AT VOLUME ANG AVERAGE DENSITY (ρ=(m)/(V)).\nCASE A — Kapag pareho ang Volume (Nagbabago ang Mass)\nKapag tumaas ang mass habang nananatiling pareho ang volume, tumataas ang density. Kapag bumaba ang mass, bumababa ang density.\nCASE B — Kapag pareho ang Mass (Nagbabago ang Volume)',
    'ceb':
        'UNSAON PAGDETERMINAR SA MASS UG VOLUME ANG AVERAGE DENSITY (ρ=(m)/(V)).\nCASE A — Parehas ang Volume (Mag-usab ang Mass)\nKung modako ang mass samtang nagpabiling parehas ang volume, modako ang density. Kon mogamay ang mass, mogamay ang density.\nCASE B — Parehas ang Mass (Mag-usab ang Volume)',
  },
  {
    'en':
        'Case B — Constant Mass (Changing Volume)\nDensity is inversely proportional to volume. Expanding an object\'s volume without changing its mass spreads the same matter over a larger space, causing density to decrease. Compressing it into a smaller volume causes density to increase.\n2. Calculating Average Density & Comparing with Fluid Density.',
    'tl':
        'Kapag lumaki ang volume habang nananatiling pareho ang mass, bumababa ang density. Kapag lumiit ang volume, tumataas ang density.\nPAGKUKUWENTA AT PAGHAHAMBING SA DENSITY NG FLUID\n1. Kuwentahin ang density ng bagay gamit ang (ρ=(m)/(V)).\nPAGHAHAMBING SA PARTIKULAR NA DENSITY NG FLUID\n- Kung ang density ng isang bagay ay mas mababa kaysa sa fluid, lulutang ito.',
    'ceb':
        'Kung modako ang volume samtang nagpabiling parehas ang mass, mokunhod ang density. Kon mogamay ang volume, modako ang density.\nPAGKUWENTA UG PAGKUMPARA SA DENSITY SA FLUID\n1. Kuwentaha ang density sa butang gamit ang (ρ=(m)/(V)).\nPAGKUMPARA SA PARTIKULAR NA DENSITY SA FLUID\n- Kung ang density sa usa ka butang ay mas ubos kaysa sa fluid, molutaw kini.',
  },
  {
    'en':
        '1. Calculate Object Density: Divide the object\'s measured mass (m) by its measured volume (V):\n(ρ=(m)/(V))\n2. Compare with the Specific Fluid\'s Density (ρ_fluid):\n3. Why the Specific Fluid Matters: Pure water at 4⁰C has a reference density of 1,000 kg/ m³, 1.00 g/ m³, or 1.00 g/mL. An object with ρ = 0.85 g/ cm³ floats in pure water (0.85<1.00) and cooking oil (0.85<0.92), but sinks in rubbing alcohol (0.85>0.79).',
    'tl':
        '- Kung ang density ng isang bagay ay mas mataas kaysa sa fluid, lulubog ito.\n- Kung ang density ng isang bagay ay kapareho ng density ng fluid, mananatili itong nakasuspinde sa loob ng fluid nang hindi umaakyat o lumulubog.\nBAKIT MAHALAGA ANG PARTIKULAR NA FLUID\nAng paglutang o paglubog ay nakadepende sa density ng fluid na pinaglubugan nito. Halimbawa: Ang bagay na may 0.85 g/cm³ ay lulutang sa tubig ngunit lulubog sa rubbing alcohol na may 0.79 g/cm³.',
    'ceb':
        '- Kung ang density sa usa ka butang ay mas taas kaysa sa fluid, molubog kini.\n- Kung ang density sa usa ka butang parehas sa density sa fluid, magpabilin kini nga naglutaw sulod sa fluid nga dili mosaka o molubog.\nNGANONG IMPORTANTE MAN ANG PARTIKULAR NA FLUID\nAng paglutaw o paglubog nagdepende sa density sa fluid diin kini gibutang. Pananglitan, ang butang nga adunay 0.85 g/cm³ molutaw sa tubig pero molubog sa rubbing alcohol nga adunay 0.79 g/cm³.',
  },
];
