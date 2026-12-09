import 'package:flutter/material.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/source_question_screen.dart';
import '../../../widgets/source_question.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  Widget build(BuildContext context) => SourceQuestionScreen(
        sessionNumber: 5,
        game: false,
        questions: ownQuestions,
        state: state,
        audio: audio,
        showCompletion: false,
      );
}

const ownQuestions = <SourceQuestion>[
  SourceQuestion(
    id: 's5-quiz-1',
    prompt: {
      'en':
          'How does reshaping a solid lump of clay into a hollow bowl allow it to float in water?',
      'tl':
          'Paano nakalulutang sa tubig ang isang solidong piraso ng clay kapag hinubog itong hollow bowl?',
      'ceb':
          'Giunsa paglutaw sa tubig ang usa ka solidong piraso sa clay kon pormahon kini nga haw-ang nga panaksan?'
    },
    choices: [
      {
        'en': 'Reshaping reduces the clay\'s mass.',
        'tl': 'Pagbabago ng hugis ay nababawasan ang mass nito.',
        'ceb': 'Pag-usab sa porma nababawasan ang mass nito.'
      },
      {
        'en':
            'The hollow shape increases the volume of water displaced, generating a greater upward buoyant force.',
        'tl':
            'Pinatataas ng hugis hollow ang dami ng na displace na tubig, kaya lumalakas ang pataas na buoyant force.',
        'ceb':
            'Ang haw-ang nga porma makadugang sa kadaghanon sa tubig nga ma displace, nga maghatag og mas kusog nga pataas nga buoyant force.'
      },
      {
        'en': 'Water stops exerting downward gravity on bowls.',
        'tl': 'Nawawala ang gravity sa mangkok.',
        'ceb': 'Mawala ang gravity sa panaksan.'
      },
      {
        'en': 'The bowl shape increases the density of the water.',
        'tl': 'Ang hulmang mangkok ay tumataas ang density ng tubig.',
        'ceb': 'Ang pormang panaksan motaas ang density sa tubig.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's5-quiz-2',
    prompt: {
      'en':
          'A student wants to investigate how an object\'s shape influences fluid displacement and floating. Which variable must be changed while keeping mass and fluid type constant?',
      'tl':
          'Nais siyasatin ng mag-aaral kung paano naaapektuhan ng hugis ang fluid displacement at paglutang nito. Aling variable ang dapat baguhin habang pareho ang mass at uri ng fluid?',
      'ceb':
          'Gustong susihon sa estudyante kon giunsa pag-apekto sa porma sa fluid displacement ug paglutaw. Unsang variable ang usbon samtang pareho ang mass ug klase sa fluid?'
    },
    choices: [
      {
        'en':
            'The geometric shape of the object (e.g., solid sphere vs. hollow boat).',
        'tl':
            'Ang hugis (geometric shape) ng bagay (hal., solidong bola vs. hollow boat).',
        'ceb':
            'Ang porma (geometric shape) sa butang (pananglitan, solidong bola vs. haw-ang nga bangka).'
      },
      {
        'en': 'The mass of the object.',
        'tl': 'Ang mass ng bagay.',
        'ceb': 'Ang mass sa butang.'
      },
      {
        'en': 'The type of liquid in the container.',
        'tl': 'Ang uri ng liquid nasa lalagyan.',
        'ceb': 'Ang klase sa liquid nga naa sa sudlanan.'
      },
      {
        'en': 'The temperature of the liquid.',
        'tl': 'Ang temperatura ng liquid.',
        'ceb': 'Ang temperatura sa liquid.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's5-quiz-3',
    prompt: {
      'en':
          'When an object is placed in water, what determines the magnitude of the upward buoyant force acting on it?',
      'tl':
          'Kapag inilagay ang isang bagay sa tubig, ano ang nagtatakda ng lakas ng pataas na buoyant force?',
      'ceb':
          'Kon ibutang ang usa ka butang sa tubig, unsaon paghibalo sa kadak-on sa pataas nga buoyant force nga naglihok niini?'
    },
    choices: [
      {
        'en': 'The color and texture of the object.',
        'tl': 'Kulay at tekstura ng bagay.',
        'ceb': 'Kolor ug grano sa butang.'
      },
      {
        'en':
            'The volume of water displaced by the submerged portion of the object.',
        'tl':
            'Ang volume ng tubig na na displaced ng nakalubog na bahagi ng bagay.',
        'ceb':
            'Ang volume sa tubig nga na displaced sa nakalubog nga bahin sa butang.'
      },
      {
        'en': 'The height of the table holding the tank.',
        'tl': 'Taas ng mesa na nakasuporta sa tangke.',
        'ceb': 'Katas-on sa lamesa nga gasuporta sa tangke.'
      },
      {
        'en': 'The material of the graduated cylinder.',
        'tl': 'Materyal ng graduated cylinder.',
        'ceb': 'Materyal sa graduated cylinder.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's5-quiz-4',
    prompt: {
      'en':
          'If you increase the mass of a sealed container without changing its volume or shape, what happens to its weight and floating behavior?',
      'tl':
          'Kung daragdagan ang mass ng isang saradong lalagyan nang hindi binabago ang volume o hugis nito, ano ang mangyayari?',
      'ceb':
          'Kon dugangan ang mass sa usa ka sirado nga sudlanan nga walay pag-usab sa volume o porma niini, unsay mahitabo?'
    },
    choices: [
      {
        'en': 'Weight decreases, so it floats higher.',
        'tl': 'Bababa ang bigat kaya mas lulutang.',
        'ceb': 'Mobaba ang kabug-aton busa mas molutaw.'
      },
      {
        'en':
            'Weight increases while maximum displaced volume stays the same, making it more likely to sink.',
        'tl':
            'Lalaki ang bigat habang pareho ang pinakamaraming tubig na ma displaced, kaya mas malamang na lumubog.',
        'ceb':
            'Modako ang kabug-aton samtang pareho ang kinatas-ang tubig nga ma displaced, busa mas lagmit nga mounlod.'
      },
      {
        'en': 'Buoyant force increases automatically to match any added mass.',
        'tl':
            'Awtomatikong lalakas ang buoyant force upang tumugma sa anumang idinagdag na mass.',
        'ceb':
            'Awtomatikong motaas ang buoyant force aron motukma sa bisan unsang idugang nga mass.'
      },
      {
        'en': 'Displaced fluid disappears.',
        'tl': 'Mawawala ang displaced fluid.',
        'ceb': 'Mawala ang displaced fluid.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's5-quiz-5',
    prompt: {
      'en':
          'Two objects have identical mass (120 g) and identical shape, but Object X has twice the volume of Object Y. Which object displaces more water when fully submerged and experiences a greater buoyant force?',
      'tl':
          'Dalawang bagay ang may parehong mass (120 g)  at hugis, ngunit doble ang volume ng Bagay X kaysa sa Bagay Y. Alin ang magdi-displaced ng mas maraming tubig kapag nakalubog at makararanas ng mas malakas na buoyant force?',
      'ceb':
          'Duha ka butang ang adunay parehas nga mass (120 g) ug porma, apan doble ang volume sa Butang X kaysa sa Butang Y. Hain ang makaduso og mas daghang tubig kon nakalubog ug makasinati og mas kusog nga buoyant force?'
    },
    choices: [
      {
        'en': 'Object X, because its larger volume displaces more fluid.',
        'tl':
            'Bagay X, dahil mas maraming fluid ang na displace ng mas malaki nitong volume.',
        'ceb':
            'Butang X, tungod kay mas daghang fluid ang ma displace sa mas dako niining volume.'
      },
      {
        'en': 'Object Y, because it is more compact.',
        'tl': 'Bagay, dahil mas siksik.',
        'ceb': 'Butang Y, kay mas siksik.'
      },
      {
        'en': 'Both experience the exact same buoyant force.',
        'tl': 'Pareho silang may eksaktong buoyant force.',
        'ceb': 'Parehas sila naay eksaktong buoyant force.'
      },
      {
        'en': 'Neither experiences buoyant force.',
        'tl': 'Wala sa kanila ang may buoyant force.',
        'ceb': 'Wala sa ila ang adunay buoyant force.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's5-quiz-6',
    prompt: {
      'en':
          'Why is changing mass, volume, and shape all at the same time considered a poor experimental design?',
      'tl':
          'Bakit hindi magandang disenyo ng eksperimento ang sabay-sabay na pagbabago sa mass, volume, at hugis?',
      'ceb':
          'Nganong dili maayong disenyo sa eksperimento ang dungan nga pag-usab sa mass, volume, ug porma?'
    },
    choices: [
      {
        'en': 'Measuring tools cannot record three variables.',
        'tl': 'Hindi kayang sukatin ang tatlong variable.',
        'ceb': 'Dili masukod ang tulo ka variable.'
      },
      {
        'en':
            'It becomes impossible to tell which specific variable caused the change in fluid displacement and floating.',
        'tl':
            'Hindi matutukoy kung aling partikular na variable ang sanhi ng pagbabago sa fluid displacement at paglutang.',
        'ceb':
            'Dili mahibaloan kon unsang partikular nga variable ang hinungdan sa kausaban sa fluid displacement ug paglutaw.'
      },
      {
        'en': 'Objects always sink when three variables change.',
        'tl':
            'Laging lulubog ang mga bagay kung tatlong variables ang magbabago.',
        'ceb':
            'Kanunay mounlod ang mga butang kung tulo ka variables ang mautro.'
      },
      {
        'en': 'Fluid displacement only happens when one variable exists.',
        'tl': 'Fluid displacement isa lang dapat ang variable ang mayroon.',
        'ceb': 'Fluid displacement usa ra dapat ang variable ang naa.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's5-quiz-7',
    prompt: {
      'en':
          'During an individual investigation, a student\'s measured water displacement for a hollow boat shape does not match their initial guess. Which action demonstrates scientific honesty and responsibility?',
      'tl':
          'Sa indibidwal na pagsisiyasat, hindi tumugma ang sukat ng water displacement sa unang hula ng mag-aaral. Aling kilos ang nagpapakita ng katapatan at pananagutan?',
      'ceb':
          'Sa indibidwal nga imbestigasyon, wala motugma ang sukod sa water displacement sa unang tagna sa estudyante. Unsang lihok ang nagpakita og pagkamatinud-anon ug responsibilidad?'
    },
    choices: [
      {
        'en': 'Changing the recorded water level so it matches the guess.',
        'tl': 'Baguhin ang naitalang sukat para tumugma sa hula.',
        'ceb': 'Usbon ang narekord nga sukod aron motakdo sa tagna.'
      },
      {
        'en': 'Copying a classmate\'s data table without testing.',
        'tl': 'Kopyahin ang data ng kaklase.',
        'ceb': 'Kopyahon ang data sa klasmeyt.'
      },
      {
        'en':
            'Recording the actual measured observation honestly, checking for measurement errors, and repeating the trial independently.',
        'tl':
            'Itala nang tapat ang aktwal na sukat, suriin kung may error sa pagsukat, at ulitin ang trial nang mag-isa.',
        'ceb':
            'Irekord nga matinud-anon ang tinuod nga sukod, susihon kon may sayop sa pagsukod, ug balikon ang trial nga nag-inusara.'
      },
      {
        'en': 'Skipping the trial and leaving the table blank.',
        'tl': 'Laktawan ang trial.',
        'ceb': 'Laktawan ang trial.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's5-quiz-8',
    prompt: {
      'en':
          'An object floats steadily on the surface of water. How does the upward buoyant force (𝐹𝑏) compare to the object\'s downward weight (W)?',
      'tl':
          'Nakalutang nang matatag ang isang bagay sa ibabaw ng tubig. Paano maihahambing ang buoyant force (𝐹𝑏) sa bigat nito (W)?',
      'ceb':
          'Ang usa ka butang naglutaw nga malinawon sa ibabaw sa tubig. Giunsa pagtandi ang buoyant force (𝐹𝑏)  sa gibug-aton niini (W)?'
    },
    choices: [
      {'en': '𝐹𝑏 is zero.', 'tl': 'Zero ang 𝐹𝑏.', 'ceb': 'Zero ang 𝐹𝑏.'},
      {
        'en': '𝐹𝑏 is much smaller than W.',
        'tl': 'Mas maliit ang 𝐹𝑏 kaysa sa W.',
        'ceb': 'Mas gamay ang 𝐹𝑏 kaysa sa W.'
      },
      {
        'en': '𝐹𝑏 equals and balances W (𝐹𝑏 = W).',
        'tl': 'Pantay at binabalanse ng 𝐹𝑏 ang W (𝐹𝑏 = W).',
        'ceb': 'Parehas ug balanse sa 𝐹𝑏 ang W (𝐹𝑏 = W).'
      },
      {
        'en': 'W is greater than the maximum possible 𝐹𝑏.',
        'tl': 'Mas malaki ang W kaysa sa 𝐹𝑏.',
        'ceb': 'Mas dako ang W kaysa sa 𝐹𝑏.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's5-quiz-9',
    prompt: {
      'en':
          'Which sequence best describes why a steel ship floats while a solid steel block of the same mass sinks?',
      'tl':
          'Aling paliwanag ang nagsasaad kung bakit lumulutang ang barkong bakal habang lumulubog ang solidong blokeng bakal na pareho ang mass?',
      'ceb':
          'Hain nga pagpasabot ang nagsulti nganong molutaw ang barko nga bakal samtang mounlod ang solidong bloke nga bakal nga parehas og mass?'
    },
    choices: [
      {
        'en': 'Solid steel has more gravity acting on it than a steel ship.',
        'tl': 'Mas malakas ang gravity sa solidong bakal.',
        'ceb': 'Mas kusog ang gravity sa solidong bakal.'
      },
      {
        'en':
            'The ship\'s hollow shape encloses air and increases overall volume, displacing enough water so that buoyant force equals its weight.',
        'tl':
            'Pinatataas ng hollow na hugis ng barko ang kabuuang volume nito, kaya nakapagdisplace ito ng sapat na tubig upang mapantayan ng buoyant force ang bigat nito.',
        'ceb':
            'Ang haw-ang nga porma sa barko makadugang sa kinatibuk-ang volume niini, busa makadisplace kini og igo nga tubig aron matupngan sa buoyant force ang gibug-aton niini.'
      },
      {
        'en': 'Seawater removes mass from the ship\'s hull.',
        'tl': 'Inaalis ng tubig-dagat ang mass ng barko.',
        'ceb': 'Kuhaon sa tubig-dagat ang mass sa barko.'
      },
      {
        'en': 'Solid steel cannot displace any water.',
        'tl': 'Hindi nakapagdisplace ng tubig ang solidong bakal.',
        'ceb': 'Dili makadisplace og tubig ang solidong bakal.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's5-quiz-10',
    prompt: {
      'en':
          'Which behavior best demonstrates independence and responsibility while completing the individual buoyancy investigation?',
      'tl':
          'Aling gawi ang nagpapakita ng pagiging mapag-isa (independence) at pananagutan sa indibidwal na pagsisiyasat?',
      'ceb':
          'Unsang pamatasan ang nagpakita og pagbarog sa kaugalingon (independence) ug responsibilidad sa paghuman sa indibidwal nga imbestigasyon?'
    },
    choices: [
      {
        'en':
            'Waiting for a seatmate to set up the equipment and share answers.',
        'tl': 'Paghihintay sa katabi na mag-set up at magbigay ng sagot.',
        'ceb': 'Paghulat sa tapad nga mag-andam sa gamit ug mohatag og tubag.'
      },
      {
        'en': 'Guessing the displacement values to finish early.',
        'tl': 'Paghula ng sukat para matapos agad.',
        'ceb': 'Pagtagna sa sukod aron mahuman dayon.'
      },
      {
        'en':
            'Setting up the materials carefully, controlling variables systematically, and completing all measurements and explanations independently.',
        'tl':
            'Maingat na paghahanda ng kagamitan, sistematikong pagkontrol ng variables, at sariling pagkumpleto ng sukat at paliwanag',
        'ceb':
            'Mabinantayon nga pag-andam sa materyales, sistematikong pagkontrol sa variables, ug kaugalingong paghuman sa sukod ug pagpasabot.'
      },
      {
        'en': 'Changing the liquid mid-experiment without recording it.',
        'tl': 'Pagpapalit ng liquid nang hindi itinatala.',
        'ceb': 'Pag-ilis sa liquid nga walay rekord.'
      },
    ],
    answer: 2,
  ),
];
