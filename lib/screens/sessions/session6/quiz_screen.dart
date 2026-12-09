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
        sessionNumber: 6,
        game: false,
        questions: ownQuestions,
        state: state,
        audio: audio,
        showCompletion: false,
      );
}

const ownQuestions = <SourceQuestion>[
  SourceQuestion(
    id: 's6-quiz-1',
    prompt: {
      'en':
          'A student wants to investigate how mass affects the floating behavior of objects. Which variable should the student change?',
      'tl':
          'Nais siyasatin ng isang estudyante kung paano naaapektuhan ng mass ang floating behavior ng mga object. Aling variable ang dapat niyang baguhin?',
      'ceb':
          'Gusto sa estudyante nga imbestigaran kung giunsa pag-apekto sa mass ang floating behavior sa mga object. Unsang variable ang angay niyang usbon?'
    },
    choices: [
      {'en': 'Type of liquid', 'tl': 'Uri ng liquid', 'ceb': 'Klase sa liquid'},
      {
        'en': 'Mass of the objects',
        'tl': 'Mass ng mga object',
        'ceb': 'Mass sa mga object'
      },
      {
        'en': 'Water temperature',
        'tl': 'Temperature ng tubig',
        'ceb': 'Temperature sa tubig'
      },
      {
        'en': 'Container size',
        'tl': 'Laki ng container',
        'ceb': 'Gidak-on sa container'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-2',
    prompt: {
      'en':
          'When investigating how mass affects floating behavior, which variables should be kept constant to ensure a fair test?',
      'tl':
          'Sa pagsisiyasat kung paano naaapektuhan ng mass ang floating behavior, aling variables ang dapat panatilihing constant upang maging fair test?',
      'ceb':
          'Sa pagsusi kung giunsa pag-apekto sa mass ang floating behavior, unsang variables ang kinahanglan ipabiling constant aron mahimong fair test?'
    },
    choices: [
      {
        'en': 'Mass and density',
        'tl': 'Mass at density',
        'ceb': 'Mass ug density'
      },
      {
        'en': 'Mass and volume',
        'tl': 'Mass at volume',
        'ceb': 'Mass ug volume'
      },
      {
        'en': 'Volume, type of liquid, and water temperature',
        'tl': 'Volume, uri ng liquid, at temperature ng tubig',
        'ceb': 'Volume, klase sa liquid, ug temperature sa tubig'
      },
      {
        'en': 'Mass and type of object only',
        'tl': 'Mass at uri lamang ng object',
        'ceb': 'Mass ug klase lamang sa object'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-3',
    prompt: {
      'en':
          'Which procedure is most appropriate for investigating how volume affects floating behavior?',
      'tl':
          'Aling procedure ang pinakaangkop upang siyasatin kung paano naaapektuhan ng volume ang floating behavior?',
      'ceb':
          'Unsang procedure ang labing angay sa pagsusi kung giunsa pag-apekto sa volume ang floating behavior?'
    },
    choices: [
      {
        'en':
            'Use objects with different volumes while keeping mass and other relevant conditions constant.',
        'tl':
            'Gumamit ng mga object na magkakaiba ang volume habang constant ang mass at iba pang relevant conditions.',
        'ceb':
            'Gamit og mga object nga lain-lain ang volume samtang pareho ang mass ug ubang relevant conditions.'
      },
      {
        'en': 'Change the volume, mass, and liquid at the same time.',
        'tl': 'Baguhin nang sabay ang volume, mass, at liquid.',
        'ceb': 'Usbon ang volume, mass, ug liquid sa samang higayon.'
      },
      {
        'en': 'Use different liquids for every object.',
        'tl': 'Gumamit ng magkakaibang liquid para sa bawat object.',
        'ceb': 'Gamit og lain-laing liquids sa matag object.'
      },
      {
        'en': 'Observe objects without measuring their volumes.',
        'tl': 'Obserbahan ang mga object nang hindi sinusukat ang volume.',
        'ceb': 'Obserbahan ang mga object nga walay pagsukod sa ilang volumes.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-4',
    prompt: {
      'en':
          'A student changes both the mass and volume of an object in one experiment. Why is this procedure problematic?',
      'tl':
          'Binabago ng estudyante ang mass at volume ng isang object sa iisang experiment. Bakit problematiko ang procedure na ito?',
      'ceb':
          'Giusab sa estudyante ang mass ug volume sa usa ka object sa usa ka experiment. Ngano nga problema kini?'
    },
    choices: [
      {
        'en': 'Objects cannot have mass and volume simultaneously.',
        'tl':
            'Hindi maaaring magkaroon ng mass at volume ang mga object nang sabay.',
        'ceb':
            'Dili mahimong adunay mass ug volume ang object sa samang higayon.'
      },
      {
        'en': 'Mass and volume cannot be measured.',
        'tl': 'Hindi masusukat ang mass at volume.',
        'ceb': 'Dili masukod ang mass ug volume.'
      },
      {
        'en': 'Objects will always float when both variables change.',
        'tl':
            'Laging lulutang ang mga object kapag binago ang dalawang variables.',
        'ceb': 'Kanunay molutaw ang object kon usbon ang duha ka variables.'
      },
      {
        'en':
            'It becomes difficult to determine which variable caused the observed effect.',
        'tl':
            'Mahirap matukoy kung aling variable ang naging sanhi ng naobserbahang epekto.',
        'ceb':
            'Lisod mahibal-an kung hain nga variable ang hinungdan sa naobserbahang epekto.'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-5',
    prompt: {
      'en':
          'Which tool is most appropriate for measuring the mass of an object?',
      'tl': 'Aling tool ang pinakaangkop sa pagsukat ng mass ng isang object?',
      'ceb':
          'Unsang tool ang labing angay sa pagsukod sa mass sa usa ka object?'
    },
    choices: [
      {'en': 'Thermometer', 'tl': 'Thermometer', 'ceb': 'Thermometer'},
      {'en': 'Balance', 'tl': 'Balance', 'ceb': 'Balance'},
      {
        'en': 'Graduated cylinder',
        'tl': 'Graduated cylinder',
        'ceb': 'Graduated cylinder'
      },
      {'en': 'Stopwatch', 'tl': 'Stopwatch', 'ceb': 'Stopwatch'},
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-6',
    prompt: {
      'en':
          'A student uses the same container and liquid for all trials but changes the mass of the objects while keeping their volumes equal. What is the independent variable?',
      'tl':
          'Iisang container at liquid ang ginagamit sa lahat ng trials, ngunit binabago ang mass habang pantay ang volume ng mga object. Ano ang independent variable?',
      'ceb':
          'Gigamit ang samang container ug liquid sa tanang trials, apan giusab ang mass samtang pareho ang volumes sa mga object. Unsa ang independent variable?'
    },
    choices: [
      {'en': 'Mass', 'tl': 'Mass', 'ceb': 'Mass'},
      {'en': 'Volume', 'tl': 'Volume', 'ceb': 'Volume'},
      {'en': 'Type of liquid', 'tl': 'Uri ng liquid', 'ceb': 'Klase sa liquid'},
      {
        'en': 'Container size',
        'tl': 'Laki ng container',
        'ceb': 'Gidak-on sa container'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-7',
    prompt: {
      'en':
          'Why should a student repeat each trial during an investigation of floating objects?',
      'tl':
          'Bakit dapat ulitin ng estudyante ang bawat trial sa investigation ng floating objects?',
      'ceb':
          'Ngano nga kinahanglan balikon sa estudyante ang matag trial sa investigation sa floating objects?'
    },
    choices: [
      {
        'en': 'To make the objects heavier',
        'tl': 'Para bumigat ang mga object.',
        'ceb': 'Aron mas bug-at ang mga object.'
      },
      {
        'en': 'To change the independent variable randomly',
        'tl': 'Para random na baguhin ang independent variable.',
        'ceb': 'Aron random nga usbon ang independent variable.'
      },
      {
        'en': 'To avoid recording measurements',
        'tl': 'Para maiwasan ang pagtatala ng measurements.',
        'ceb': 'Aron malikayan ang pagrekord sa measurements.'
      },
      {
        'en': 'To check the consistency and reliability of the results',
        'tl': 'Para masuri ang consistency at reliability ng results.',
        'ceb': 'Aron masusi ang consistency ug reliability sa results.'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-8',
    prompt: {
      'en': 'Which experimental procedure should be improved?',
      'tl': 'Aling experimental procedure ang kailangang pagbutihin?',
      'ceb': 'Hain nga experimental procedure ang kinahanglan paayohon?'
    },
    choices: [
      {
        'en': 'Measuring each object\'s mass before testing',
        'tl': 'Pagsukat sa mass ng bawat object bago i-test.',
        'ceb': 'Pagsukod sa mass sa matag object sa dili pa testing.'
      },
      {
        'en': 'Using the same liquid for every trial',
        'tl': 'Paggamit ng parehong liquid sa bawat trial.',
        'ceb': 'Paggamit sa samang liquid sa matag trial.'
      },
      {
        'en':
            'Changing several variables simultaneously without recording them',
        'tl':
            'Sabay-sabay na pagbabago ng maraming variables nang hindi itinatala ang mga ito.',
        'ceb':
            'Pag-usab sa daghang variables sa samang higayon nga walay pagrekord niini.'
      },
      {
        'en': 'Recording whether each object floats or sinks',
        'tl': 'Pagtatala kung lumulutang o lumulubog ang bawat object.',
        'ceb': 'Pagrekord kung molutaw o malunod ang matag object.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-9',
    prompt: {
      'en':
          'A student discovers that the results are inconsistent. What should the student do first?',
      'tl':
          'Hindi consistent ang results na natuklasan ng estudyante. Ano ang dapat niyang unang gawin?',
      'ceb':
          'Nakita sa estudyante nga inconsistent ang results. Unsa ang una niyang angay buhaton?'
    },
    choices: [
      {
        'en': 'Review the procedure and check for measurement errors.',
        'tl':
            'Suriin muli ang procedure at tingnan kung may measurement errors.',
        'ceb':
            'Repasohon ang procedure ug susihon kung adunay measurement errors.'
      },
      {
        'en': 'Delete the results that do not match the prediction.',
        'tl': 'Burahin ang results na hindi tugma sa prediction.',
        'ceb': 'Papason ang results nga dili uyon sa prediction.'
      },
      {
        'en': 'Change the conclusion without examining the data.',
        'tl': 'Baguhin ang conclusion nang hindi sinusuri ang data.',
        'ceb': 'Usbon ang conclusion nga wala susiha ang data.'
      },
      {
        'en': 'Stop the investigation immediately.',
        'tl': 'Ihinto agad ang investigation.',
        'ceb': 'Hunongon dayon ang investigation.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-10',
    prompt: {
      'en':
          'Which action best demonstrates critical thinking during an experiment?',
      'tl':
          'Aling kilos ang pinakamahusay na nagpapakita ng critical thinking habang nag-e-experiment?',
      'ceb':
          'Hain nga buhat ang labing nagpakita sa critical thinking panahon sa experiment?'
    },
    choices: [
      {
        'en': 'Accepting every result without question',
        'tl': 'Tanggapin ang lahat ng results nang walang tanong.',
        'ceb': 'Dawaton ang tanang results nga walay pangutana.'
      },
      {
        'en':
            'Evaluating the procedure and suggesting improvements based on evidence',
        'tl':
            'Suriin ang procedure at magmungkahi ng improvements batay sa evidence.',
        'ceb':
            'Susihon ang procedure ug mosugyot og improvements base sa evidence.'
      },
      {
        'en': 'Changing results to support an expected answer',
        'tl': 'Baguhin ang results upang suportahan ang inaasahang sagot.',
        'ceb': 'Usbon ang results aron mosuporta sa gipaabot nga tubag.'
      },
      {
        'en': 'Ignoring errors in measurements',
        'tl': 'Balewalain ang errors sa measurements.',
        'ceb': 'Pasagdan ang errors sa measurements.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-11',
    prompt: {
      'en':
          'A student wants to determine whether mass affects floating behavior. Which experimental design is best?',
      'tl':
          'Nais malaman ng estudyante kung may epekto ang mass sa floating behavior. Aling experimental design ang pinakamainam?',
      'ceb':
          'Gusto mahibal-an sa estudyante kung adunay epekto ang mass sa floating behavior. Hain nga experimental design ang labing maayo?'
    },
    choices: [
      {
        'en':
            'Use objects with different masses and volumes in different liquids.',
        'tl':
            'Gumamit ng object na magkakaiba ang mass at volume sa iba\'t ibang liquid.',
        'ceb':
            'Gamit og objects nga lain-lain ang masses ug volumes sa lain-laing liquids.'
      },
      {
        'en':
            'Use objects with different shapes and change the water temperature.',
        'tl':
            'Gumamit ng object na magkakaiba ang shape at baguhin ang temperature ng tubig.',
        'ceb':
            'Gamit og objects nga lain-lain ang shapes ug usbon ang temperature sa tubig.'
      },
      {
        'en': 'Use objects of equal mass but different volumes only.',
        'tl':
            'Gumamit lamang ng object na pareho ang mass ngunit magkakaiba ang volume.',
        'ceb':
            'Gamit lamang og objects nga pareho ang mass apan lain-lain ang volumes.'
      },
      {
        'en':
            'Use objects with different masses but equal volumes in the same liquid.',
        'tl':
            'Gumamit ng object na magkakaiba ang mass ngunit pareho ang volume at nasa parehong liquid.',
        'ceb':
            'Gamit og objects nga lain-lain ang masses apan pareho ang volumes ug pareho ang liquid.'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-12',
    prompt: {
      'en':
          'In an experiment, the student changes the volume of objects while keeping their mass constant. What is the independent variable?',
      'tl':
          'Binabago ng estudyante ang volume ng mga object habang constant ang mass. Ano ang independent variable?',
      'ceb':
          'Giusab sa estudyante ang volume sa mga object samtang gipabiling constant ang mass. Unsa ang independent variable?'
    },
    choices: [
      {'en': 'Mass', 'tl': 'Mass', 'ceb': 'Mass'},
      {'en': 'Volume', 'tl': 'Volume', 'ceb': 'Volume'},
      {
        'en': 'Water temperature',
        'tl': 'Temperature ng tubig',
        'ceb': 'Temperature sa tubig'
      },
      {'en': 'Type of liquid', 'tl': 'Uri ng liquid', 'ceb': 'Klase sa liquid'},
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-13',
    prompt: {
      'en':
          'Which variable is the dependent variable when investigating how mass affects floating behavior?',
      'tl':
          'Alin ang dependent variable kapag sinisiyasat kung paano naaapektuhan ng mass ang floating behavior?',
      'ceb':
          'Hain ang dependent variable kon susihon kung giunsa pag-apekto sa mass ang floating behavior?'
    },
    choices: [
      {
        'en': 'The measured floating or sinking behavior',
        'tl': 'Nasukat na floating o sinking behavior',
        'ceb': 'Ang nasukod nga floating o sinking behavior'
      },
      {
        'en': 'The mass selected by the student',
        'tl': 'Mass na pinili ng estudyante',
        'ceb': 'Ang mass nga gipili sa estudyante'
      },
      {
        'en': 'The type of liquid kept constant',
        'tl': 'Uri ng liquid na pinanatiling constant',
        'ceb': 'Ang klase sa liquid nga gipabiling constant'
      },
      {
        'en': 'The container used for all trials',
        'tl': 'Container na ginamit sa lahat ng trials',
        'ceb': 'Ang container nga gigamit sa tanang trials'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-14',
    prompt: {
      'en': 'Why should the type of liquid remain constant during a fair test?',
      'tl':
          'Bakit dapat manatiling pareho ang uri ng liquid sa isang fair test?',
      'ceb':
          'Ngano nga kinahanglan pareho ang klase sa liquid panahon sa fair test?'
    },
    choices: [
      {
        'en': 'To increase the mass of the objects',
        'tl': 'Upang mapataas ang mass ng mga object.',
        'ceb': 'Aron modaghan ang mass sa mga object.'
      },
      {
        'en': 'To make all objects have equal volumes',
        'tl': 'Upang maging pantay ang volume ng lahat ng object.',
        'ceb': 'Aron pareho ang volumes sa tanang object.'
      },
      {
        'en':
            'To ensure that differences in results are not caused by changing liquids',
        'tl':
            'Upang matiyak na hindi ang pagbabago ng liquid ang sanhi ng pagkakaiba sa results.',
        'ceb':
            'Aron masiguro nga dili ang pag-usab sa liquid ang hinungdan sa kalainan sa results.'
      },
      {
        'en': 'To prevent objects from having density',
        'tl': 'Upang hindi magkaroon ng density ang mga object.',
        'ceb': 'Aron dili makabaton og density ang mga object.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-15',
    prompt: {
      'en':
          'A student tests three objects but uses cold water for one trial and warm water for the others. What is the main problem?',
      'tl':
          'Sinubukan ng estudyante ang tatlong object ngunit cold water ang ginamit sa isang trial at warm water sa iba. Ano ang pangunahing problema?',
      'ceb':
          'Gisulayan sa estudyante ang tulo ka objects apan cold water ang gigamit sa usa ka trial ug warm water sa uban. Unsa ang pangunang problema?'
    },
    choices: [
      {
        'en': 'The objects have no volume.',
        'tl': 'Walang volume ang mga object.',
        'ceb': 'Walay volume ang mga object.'
      },
      {
        'en': 'The water temperature is an uncontrolled variable.',
        'tl': 'Hindi na-control ang water temperature.',
        'ceb': 'Wala makontrol ang water temperature.'
      },
      {
        'en': 'The mass cannot be measured.',
        'tl': 'Hindi masusukat ang mass.',
        'ceb': 'Dili masukod ang mass.'
      },
      {
        'en': 'The experiment has no dependent variable.',
        'tl': 'Walang dependent variable ang experiment.',
        'ceb': 'Walay dependent variable ang experiment.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-16',
    prompt: {
      'en':
          'Which instrument is most suitable for measuring the volume of an irregular solid using water displacement?',
      'tl':
          'Aling instrument ang angkop sa pagsukat ng volume ng irregular solid gamit ang water displacement?',
      'ceb':
          'Unsang instrument ang angay sa pagsukod sa volume sa irregular solid gamit ang water displacement?'
    },
    choices: [
      {'en': 'Balance', 'tl': 'Balance', 'ceb': 'Balance'},
      {'en': 'Thermometer', 'tl': 'Thermometer', 'ceb': 'Thermometer'},
      {'en': 'Stopwatch', 'tl': 'Stopwatch', 'ceb': 'Stopwatch'},
      {
        'en': 'Graduated cylinder',
        'tl': 'Graduated cylinder',
        'ceb': 'Graduated cylinder'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-17',
    prompt: {
      'en':
          'A student notices that an object floats during one trial but sinks during another trial under apparently identical conditions. What is the best next step?',
      'tl':
          'Napansin ng estudyante na lumutang ang isang object sa isang trial ngunit lumubog sa isa pa kahit mukhang pareho ang conditions. Ano ang pinakamainam na susunod na hakbang?',
      'ceb':
          'Nakita sa estudyante nga molutaw ang object sa usa ka trial apan molunod sa sunod bisan og murag pareho ang conditions. Unsa ang labing maayong sunod nga lakang?'
    },
    choices: [
      {
        'en': 'Repeat the trials and check the measurements and procedure.',
        'tl': 'Ulitin ang trials at suriin ang measurements at procedure.',
        'ceb': 'Balikon ang trials ug susihon ang measurements ug procedure.'
      },
      {
        'en': 'Choose whichever result supports the prediction.',
        'tl': 'Piliin ang result na sumusuporta sa prediction.',
        'ceb': 'Pilion ang result nga mosuporta sa prediction.'
      },
      {
        'en': 'Change the data to make the results identical.',
        'tl': 'Baguhin ang data upang magkapareho ang results.',
        'ceb': 'Usbon ang data aron magkapareho ang results.'
      },
      {
        'en': 'Ignore the inconsistent results.',
        'tl': 'Balewalain ang inconsistent results.',
        'ceb': 'Pasagdan ang inconsistent results.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-18',
    prompt: {
      'en':
          'Which procedure provides the strongest evidence when comparing the floating behavior of objects?',
      'tl':
          'Aling procedure ang nagbibigay ng pinakamalakas na evidence sa paghahambing ng floating behavior ng mga object?',
      'ceb':
          'Unsang procedure ang naghatag sa pinakalig-on nga evidence sa pagtandi sa floating behavior sa mga object?'
    },
    choices: [
      {
        'en': 'Guessing their behavior based on appearance',
        'tl': 'Hulaan ang behavior batay sa itsura.',
        'ceb': 'Tag-anon ang behavior base sa hitsura.'
      },
      {
        'en': 'Testing each object in a different liquid',
        'tl': 'I-test ang bawat object sa magkakaibang liquid.',
        'ceb': 'Sulayan ang matag object sa lain-laing liquid.'
      },
      {
        'en':
            'Measuring relevant variables, controlling conditions, and recording observations',
        'tl':
            'Sukatin ang relevant variables, i-control ang conditions, at itala ang observations.',
        'ceb':
            'Sukdon ang relevant variables, kontrolon ang conditions, ug irekord ang observations.'
      },
      {
        'en': 'Changing all variables at the same time',
        'tl': 'Baguhin ang lahat ng variables nang sabay-sabay.',
        'ceb': 'Usbon ang tanang variables sa samang higayon.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-19',
    prompt: {
      'en':
          'A student wants to improve an experiment that uses objects with different masses and volumes simultaneously. What is the best improvement if the goal is to isolate the effect of mass?',
      'tl':
          'Nais pagbutihin ng estudyante ang experiment na gumagamit ng object na sabay na magkakaiba ang mass at volume. Ano ang pinakamainam na improvement kung nais niyang matukoy ang epekto ng mass lamang?',
      'ceb':
          'Gusto paayohon sa estudyante ang experiment nga naggamit og objects nga lain-lain ang mass ug volume sa samang higayon. Unsa ang labing maayong improvement aron mahibal-an ang epekto sa mass lamang?'
    },
    choices: [
      {
        'en': 'Change the liquid for every trial.',
        'tl': 'Palitan ang liquid sa bawat trial.',
        'ceb': 'Usbon ang liquid sa matag trial.'
      },
      {
        'en':
            'Keep volume and other relevant conditions constant while changing mass.',
        'tl':
            'Panatilihing constant ang volume at iba pang relevant conditions habang binabago ang mass.',
        'ceb':
            'Ipagpabiling constant ang volume ug ubang relevant conditions samtang usbon ang mass.'
      },
      {
        'en': 'Stop measuring the objects.',
        'tl': 'Itigil ang pagsukat sa mga object.',
        'ceb': 'Hunongon ang pagsukod sa mga object.'
      },
      {
        'en': 'Change mass and volume more drastically at the same time.',
        'tl': 'Mas malaking pagbabago sa mass at volume nang sabay.',
        'ceb': 'Usbon pag-ayo ang mass ug volume sa samang higayon.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-20',
    prompt: {
      'en': 'Which statement best describes a controlled variable?',
      'tl': 'Alin ang pinakamahusay na paglalarawan sa controlled variable?',
      'ceb':
          'Hain nga pahayag ang labing tukma nga naghulagway sa controlled variable?'
    },
    choices: [
      {
        'en': 'The result observed at the end of an experiment',
        'tl': 'Resultang naoobserbahan sa dulo ng experiment.',
        'ceb': 'Resulta nga naobserbahan sa katapusan sa experiment.'
      },
      {
        'en': 'The variable deliberately changed by the researcher',
        'tl': 'Variable na sadyang binabago ng researcher.',
        'ceb': 'Variable nga tinuyo nga giusab sa researcher.'
      },
      {
        'en': 'The variable that must always increase',
        'tl': 'Variable na kailangang laging tumaas.',
        'ceb': 'Variable nga kinahanglan kanunay mosaka.'
      },
      {
        'en': 'A variable kept constant to make a fair comparison',
        'tl':
            'Variable na pinananatiling constant upang maging fair ang comparison.',
        'ceb':
            'Variable nga gipabiling constant aron mahimong fair ang comparison.'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-21',
    prompt: {
      'en':
          'A student investigates how the volume of an object affects its floating behavior. Which variable should be deliberately changed?',
      'tl':
          'Sinasiyasat ng estudyante kung paano naaapektuhan ng volume ng object ang floating behavior nito. Aling variable ang dapat niyang sadyang baguhin?',
      'ceb':
          'Gisusi sa estudyante kung giunsa pag-apekto sa volume sa object ang floating behavior niini. Unsang variable ang tinuyo niyang usbon?'
    },
    choices: [
      {'en': 'Volume', 'tl': 'Volume', 'ceb': 'Volume'},
      {'en': 'Type of liquid', 'tl': 'Uri ng liquid', 'ceb': 'Klase sa liquid'},
      {
        'en': 'Water temperature',
        'tl': 'Temperature ng tubig',
        'ceb': 'Temperature sa tubig'
      },
      {
        'en': 'Container size',
        'tl': 'Laki ng container',
        'ceb': 'Gidak-on sa container'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-22',
    prompt: {
      'en':
          'Which set of variables is most appropriate to control when investigating the effect of volume on floating behavior?',
      'tl':
          'Aling set ng variables ang pinakaangkop na i-control sa pagsisiyasat ng epekto ng volume sa floating behavior?',
      'ceb':
          'Hain nga set sa variables ang labing angay kontrolon sa pagsusi sa epekto sa volume sa floating behavior?'
    },
    choices: [
      {
        'en': 'Volume and floating behavior',
        'tl': 'Volume at floating behavior',
        'ceb': 'Volume ug floating behavior'
      },
      {
        'en': 'Volume and mass',
        'tl': 'Volume at mass',
        'ceb': 'Volume ug mass'
      },
      {
        'en': 'Mass, type of liquid, and water temperature',
        'tl': 'Mass, uri ng liquid, at temperature ng tubig',
        'ceb': 'Mass, klase sa liquid, ug temperature sa tubig'
      },
      {
        'en': 'Floating behavior and density only',
        'tl': 'Floating behavior at density lamang',
        'ceb': 'Floating behavior ug density lamang'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-23',
    prompt: {
      'en':
          'Why should students use the same type of liquid throughout an experiment?',
      'tl':
          'Bakit dapat parehong uri ng liquid ang gamitin ng mga estudyante sa buong experiment?',
      'ceb':
          'Ngano nga kinahanglan pareho nga klase sa liquid ang gamiton sa mga estudyante sa tibuok experiment?'
    },
    choices: [
      {
        'en': 'To ensure that all objects have equal mass',
        'tl': 'Upang maging pareho ang mass ng lahat ng object.',
        'ceb': 'Aron pareho ang mass sa tanang object.'
      },
      {
        'en': 'To make the liquid disappear',
        'tl': 'Upang mawala ang liquid.',
        'ceb': 'Aron mawala ang liquid.'
      },
      {
        'en': 'To eliminate the need to measure volume',
        'tl': 'Upang hindi na kailangang sukatin ang volume.',
        'ceb': 'Aron dili na kinahanglan sukdon ang volume.'
      },
      {
        'en': 'To reduce the influence of other factors on the results',
        'tl': 'Upang mabawasan ang impluwensya ng ibang factors sa results.',
        'ceb': 'Aron maminusan ang impluwensya sa ubang factors sa results.'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-24',
    prompt: {
      'en':
          'A student measures the mass of objects using a balance and their volumes using a graduated cylinder. What is the main advantage of using these tools?',
      'tl':
          'Sinusukat ng estudyante ang mass gamit ang balance at volume gamit ang graduated cylinder. Ano ang pangunahing pakinabang ng mga tool na ito?',
      'ceb':
          'Gisukod sa estudyante ang mass gamit ang balance ug ang volume gamit ang graduated cylinder. Unsa ang pangunang kaayohan niini nga mga tool?'
    },
    choices: [
      {
        'en': 'They guarantee that every object floats.',
        'tl': 'Tinitiyak nilang lulutang ang bawat object.',
        'ceb': 'Garantisado nga molutaw ang matag object.'
      },
      {
        'en':
            'They provide more accurate measurements for evaluating the results.',
        'tl':
            'Nagbibigay ang mga ito ng mas accurate na measurements para masuri ang results.',
        'ceb':
            'Makahatag kini og mas accurate nga measurements sa pagsusi sa results.'
      },
      {
        'en': 'They change the objects\' densities.',
        'tl': 'Binabago nila ang density ng mga object.',
        'ceb': 'Mausab niini ang density sa mga object.'
      },
      {
        'en': 'They remove all experimental variables.',
        'tl': 'Inaalis nila ang lahat ng experimental variables.',
        'ceb': 'Mawagtang niini ang tanang experimental variables.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-25',
    prompt: {
      'en': 'Which action is an example of an uncontrolled variable?',
      'tl': 'Aling kilos ang halimbawa ng uncontrolled variable?',
      'ceb': 'Hain nga buhat ang pananglitan sa uncontrolled variable?'
    },
    choices: [
      {
        'en': 'Using the same liquid in every trial',
        'tl': 'Paggamit ng parehong liquid sa bawat trial.',
        'ceb': 'Paggamit sa samang liquid sa matag trial.'
      },
      {
        'en': 'Measuring mass with the same balance',
        'tl': 'Pagsukat ng mass gamit ang parehong balance.',
        'ceb': 'Pagsukod sa mass gamit ang samang balance.'
      },
      {
        'en':
            'Changing the water temperature without considering its possible effect',
        'tl':
            'Pagbabago ng water temperature nang hindi isinasaalang-alang ang posibleng epekto nito.',
        'ceb':
            'Pag-usab sa water temperature nga wala gikonsiderar ang posibleng epekto niini.'
      },
      {
        'en': 'Recording the floating behavior of each object',
        'tl': 'Pagtatala ng floating behavior ng bawat object.',
        'ceb': 'Pagrekord sa floating behavior sa matag object.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-26',
    prompt: {
      'en':
          'A student wants to compare two procedures for testing floating objects. Which procedure is more reliable?',
      'tl':
          'Nais paghambingin ng estudyante ang dalawang procedure sa pag-test ng floating objects. Alin ang mas reliable?',
      'ceb':
          'Gusto itandi sa estudyante ang duha ka procedures sa pag-test sa floating objects. Hain ang mas reliable?'
    },
    choices: [
      {
        'en':
            'A procedure with clear steps, accurate measurements, and repeated trials',
        'tl':
            'Procedure na may malinaw na steps, accurate measurements, at repeated trials.',
        'ceb':
            'Procedure nga klaro ang steps, accurate ang measurements, ug adunay repeated trials.'
      },
      {
        'en': 'A procedure based on guesses and visual estimates',
        'tl': 'Procedure na nakabatay sa hula at visual estimates.',
        'ceb': 'Procedure nga gibase sa tagna ug visual estimates.'
      },
      {
        'en':
            'A procedure that changes several variables without recording them',
        'tl':
            'Procedure na nagbabago ng maraming variables nang hindi itinatala ang mga ito.',
        'ceb': 'Procedure nga nag-usab sa daghang variables nga wala irekord.'
      },
      {
        'en': 'A procedure that records only expected results',
        'tl': 'Procedure na inaasahang results lamang ang itinatala.',
        'ceb': 'Procedure nga expected results lamang ang irekord.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-27',
    prompt: {
      'en':
          'After reviewing an experiment, a student finds that the mass measurements were recorded incorrectly. What should the student do?',
      'tl':
          'Matapos suriin ang experiment, natuklasan ng estudyante na mali ang pagkakatala sa mass measurements. Ano ang dapat niyang gawin?',
      'ceb':
          'Human repasohon ang experiment, nadiskobrehan sa estudyante nga sayop ang pagrekord sa mass measurements. Unsa ang angay niyang buhaton?'
    },
    choices: [
      {
        'en': 'Keep the incorrect measurements to save time.',
        'tl': 'Panatilihin ang maling measurements upang makatipid sa oras.',
        'ceb': 'Ibilin ang sayop nga measurements aron makadaginot og oras.'
      },
      {
        'en': 'Ignore the effect of the errors.',
        'tl': 'Balewalain ang epekto ng errors.',
        'ceb': 'Pasagdan ang epekto sa errors.'
      },
      {
        'en': 'Change the conclusion without checking the data.',
        'tl': 'Baguhin ang conclusion nang hindi sinusuri ang data.',
        'ceb': 'Usbon ang conclusion nga wala susiha ang data.'
      },
      {
        'en':
            'Correct the records using verified measurements and repeat affected trials if necessary.',
        'tl':
            'Itama ang records gamit ang verified measurements at ulitin ang mga apektadong trials kung kinakailangan.',
        'ceb':
            'Itul-id ang records gamit ang verified measurements ug balikon ang naapektuhang trials kon gikinahanglan.'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-28',
    prompt: {
      'en':
          'Which experimental design best investigates the relationship between mass and floating behavior?',
      'tl':
          'Aling experimental design ang pinakamahusay upang siyasatin ang ugnayan ng mass at floating behavior?',
      'ceb':
          'Hain nga experimental design ang labing maayo sa pagsusi sa relasyon sa mass ug floating behavior?'
    },
    choices: [
      {
        'en':
            'Change mass, volume, liquid type, and temperature simultaneously.',
        'tl':
            'Sabay na baguhin ang mass, volume, uri ng liquid, at temperature.',
        'ceb': 'Usbon dungan ang mass, volume, klase sa liquid, ug temperature.'
      },
      {
        'en':
            'Change mass while controlling volume and other relevant conditions.',
        'tl':
            'Baguhin ang mass habang kino-control ang volume at iba pang relevant conditions.',
        'ceb':
            'Usbon ang mass samtang kontrolado ang volume ug ubang relevant conditions.'
      },
      {
        'en': 'Observe objects without measuring their mass.',
        'tl': 'Obserbahan ang mga object nang hindi sinusukat ang mass.',
        'ceb': 'Obserbahan ang mga object nga wala sukda ang mass.'
      },
      {
        'en': 'Use only one object and make no comparisons.',
        'tl': 'Gumamit lamang ng isang object at huwag maghambing.',
        'ceb': 'Usa lamang ka object ang gamiton ug walay comparison.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-29',
    prompt: {
      'en':
          'Why is recording observations immediately after each trial a good practice?',
      'tl':
          'Bakit magandang gawain ang pagtatala agad ng observations pagkatapos ng bawat trial?',
      'ceb':
          'Ngano nga maayong batasan ang pagrekord dayon sa observations human sa matag trial?'
    },
    choices: [
      {
        'en': 'It helps prevent forgotten details and inaccurate records.',
        'tl':
            'Nakakatulong ito upang hindi makalimutan ang detalye at maiwasan ang inaccurate records.',
        'ceb':
            'Makatabang kini aron dili malimtan ang mga detalye ug malikayan ang inaccurate records.'
      },
      {
        'en': 'It guarantees that the hypothesis is correct.',
        'tl': 'Tinitiyak nitong tama ang hypothesis.',
        'ceb': 'Garantisado niini nga sakto ang hypothesis.'
      },
      {
        'en': 'It eliminates the need to repeat trials.',
        'tl': 'Inaalis nito ang pangangailangang ulitin ang trials.',
        'ceb': 'Mawagtang niini ang panginahanglan sa pagbalik sa trials.'
      },
      {
        'en': 'It makes the objects float longer.',
        'tl': 'Pinatatagal nito ang paglutang ng mga object.',
        'ceb': 'Mas molungtad ang paglutaw sa mga object.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-30',
    prompt: {
      'en':
          'A student receives feedback that the experiment does not fairly test the effect of mass because volume also changes. Which response demonstrates willingness to improve?',
      'tl':
          'Sinabihan ang estudyante na hindi fair ang experiment sa pag-test ng epekto ng mass dahil nagbabago rin ang volume. Aling tugon ang nagpapakita ng kahandaang mag-improve?',
      'ceb':
          'Gihatagan ang estudyante og feedback nga dili fair ang experiment sa pagsulay sa epekto sa mass kay mausab usab ang volume. Hain nga tubag ang nagpakita og pagkaandam sa pagpaayo?'
    },
    choices: [
      {
        'en': 'Reject the feedback without examining the procedure.',
        'tl': 'Tanggihan ang feedback nang hindi sinusuri ang procedure.',
        'ceb': 'Isalikway ang feedback nga wala susiha ang procedure.'
      },
      {
        'en': 'Ignore the problem because the experiment is already finished.',
        'tl': 'Balewalain ang problema dahil tapos na ang experiment.',
        'ceb': 'Pasagdan ang problema kay nahuman na ang experiment.'
      },
      {
        'en':
            'Revise the procedure to keep volume constant while changing mass.',
        'tl':
            'Baguhin ang procedure upang manatiling constant ang volume habang binabago ang mass.',
        'ceb':
            'Usbon ang procedure aron constant ang volume samtang giusab ang mass.'
      },
      {
        'en': 'Change the recorded results instead of the procedure.',
        'tl': 'Baguhin ang recorded results sa halip na ang procedure.',
        'ceb': 'Usbon ang recorded results imbis nga ang procedure.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-31',
    prompt: {
      'en':
          'A student wants to investigate how mass and volume influence floating behavior. Which approach is most appropriate?',
      'tl':
          'Nais siyasatin ng estudyante kung paano nakaaapekto ang mass at volume sa floating behavior. Aling approach ang pinakaangkop?',
      'ceb':
          'Gusto sa estudyante imbestigaran kung giunsa pag-impluwensya sa mass ug volume ang floating behavior. Hain nga pamaagi ang labing angay?'
    },
    choices: [
      {
        'en': 'Change every variable at once and compare the results.',
        'tl':
            'Baguhin ang lahat ng variables nang sabay-sabay at ihambing ang results.',
        'ceb':
            'Usbon ang tanang variables sa samang higayon ug itandi ang results.'
      },
      {
        'en': 'Use one object and assume the results apply to all objects.',
        'tl':
            'Gumamit ng isang object at ipagpalagay na pareho ang results para sa lahat ng object.',
        'ceb':
            'Usa ka object ra ang gamiton ug hunahunaon nga pareho ang results sa tanang object.'
      },
      {
        'en': 'Avoid measuring mass and volume.',
        'tl': 'Iwasang sukatin ang mass at volume.',
        'ceb': 'Likayan ang pagsukod sa mass ug volume.'
      },
      {
        'en':
            'Conduct controlled trials that vary one independent variable at a time while controlling relevant factors.',
        'tl':
            'Magsagawa ng controlled trials na isang independent variable lamang ang binabago sa bawat pagkakataon habang kino-control ang relevant factors.',
        'ceb':
            'Maghimo og controlled trials nga usa lamang ka independent variable ang usbon matag higayon samtang kontrolado ang relevant factors.'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-32',
    prompt: {
      'en':
          'Which variable is most appropriate to measure as the outcome of a floating investigation?',
      'tl':
          'Aling variable ang pinakaangkop sukatin bilang outcome ng floating investigation?',
      'ceb':
          'Unsang variable ang labing angay sukdon isip outcome sa floating investigation?'
    },
    choices: [
      {
        'en': 'The color of the object',
        'tl': 'Kulay ng object.',
        'ceb': 'Kolor sa object.'
      },
      {
        'en': 'Whether the object floats, sinks, or remains suspended',
        'tl':
            'Kung lumulutang, lumulubog, o nananatiling suspended ang object.',
        'ceb': 'Kon molutaw, molunod, o magpabiling suspended ang object.'
      },
      {
        'en': 'The student\'s preferred result',
        'tl': 'Resultang gusto ng estudyante.',
        'ceb': 'Resulta nga gusto sa estudyante.'
      },
      {
        'en': 'The name of the object',
        'tl': 'Pangalan ng object.',
        'ceb': 'Ngalan sa object.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-33',
    prompt: {
      'en':
          'A student uses different containers for each trial, and the containers have different shapes and sizes. Why might this affect the investigation?',
      'tl':
          'Iba\'t ibang container ang ginagamit ng estudyante sa bawat trial at magkakaiba ang shape at size ng mga ito. Bakit maaaring makaapekto ito sa investigation?',
      'ceb':
          'Lain-laing containers ang gigamit sa estudyante sa matag trial, ug lain-lain ang ilang shapes ug sizes. Ngano nga makaapekto kini sa investigation?'
    },
    choices: [
      {
        'en': 'It makes all objects have the same density.',
        'tl': 'Nagiging pareho ang density ng lahat ng object.',
        'ceb': 'Mahimong pareho ang density sa tanang object.'
      },
      {
        'en': 'It removes the need to measure mass.',
        'tl': 'Hindi na kailangang sukatin ang mass.',
        'ceb': 'Mawagtang ang panginahanglan sa pagsukod sa mass.'
      },
      {
        'en':
            'Differences in the setup may introduce additional factors that complicate comparisons.',
        'tl':
            'Maaaring magdagdag ng ibang factors ang pagkakaiba sa setup at magpahirap sa comparison.',
        'ceb':
            'Ang kalainan sa setup mahimong makadugang og laing factors nga makapalibog sa comparison.'
      },
      {
        'en': 'It ensures that all objects sink.',
        'tl': 'Tinitiyak nitong lulubog ang lahat ng object.',
        'ceb': 'Masiguro nga molunod ang tanang object.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-34',
    prompt: {
      'en':
          'Which procedure is best for comparing the effects of mass on floating behavior?',
      'tl':
          'Aling procedure ang pinakamainam upang ihambing ang epekto ng mass sa floating behavior?',
      'ceb':
          'Hain nga procedure ang labing maayo sa pagtandi sa epekto sa mass sa floating behavior?'
    },
    choices: [
      {
        'en':
            'Test objects with equal volumes but different masses under the same conditions.',
        'tl':
            'I-test ang mga object na pareho ang volume ngunit magkakaiba ang mass sa parehong conditions.',
        'ceb':
            'Sulayan ang objects nga pareho ang volumes apan lain-lain ang masses ubos sa parehas nga conditions.'
      },
      {
        'en':
            'Test objects with different volumes and masses in different liquids.',
        'tl':
            'I-test ang mga object na magkakaiba ang volume at mass sa iba\'t ibang liquid.',
        'ceb':
            'Sulayan ang objects nga lain-lain ang volumes ug masses sa lain-laing liquids.'
      },
      {
        'en': 'Change the water temperature in every trial.',
        'tl': 'Baguhin ang water temperature sa bawat trial.',
        'ceb': 'Usbon ang water temperature sa matag trial.'
      },
      {
        'en': 'Estimate the mass of each object without measuring it.',
        'tl': 'Tantiyahin ang mass ng bawat object nang hindi sinusukat.',
        'ceb': 'Tag-anon ang mass sa matag object nga walay pagsukod.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-35',
    prompt: {
      'en':
          'What should a student do if a measuring instrument appears to give inconsistent readings?',
      'tl':
          'Ano ang dapat gawin kung tila inconsistent ang readings ng isang measuring instrument?',
      'ceb':
          'Unsa ang angay buhaton kon murag inconsistent ang readings sa measuring instrument?'
    },
    choices: [
      {
        'en': 'Accept the first reading without checking.',
        'tl': 'Tanggapin ang unang reading nang hindi sinusuri.',
        'ceb': 'Dawaton ang unang reading nga wala susiha.'
      },
      {
        'en': 'Change the measurements to match expectations.',
        'tl': 'Baguhin ang measurements upang tumugma sa inaasahan.',
        'ceb': 'Usbon ang measurements aron motakdo sa gipaabot.'
      },
      {
        'en': 'Ignore all readings from the instrument.',
        'tl': 'Balewalain ang lahat ng readings mula sa instrument.',
        'ceb': 'Pasagdan ang tanang readings gikan sa instrument.'
      },
      {
        'en':
            'Check the instrument, repeat the measurements, and follow proper measuring procedures.',
        'tl':
            'Suriin ang instrument, ulitin ang measurements, at sundin ang tamang measuring procedures.',
        'ceb':
            'Susiha ang instrument, balikon ang measurements, ug sundon ang hustong measuring procedures.'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-36',
    prompt: {
      'en':
          'Why is it important to identify independent, dependent, and controlled variables before an experiment?',
      'tl':
          'Bakit mahalagang tukuyin ang independent, dependent, at controlled variables bago ang experiment?',
      'ceb':
          'Ngano nga importante nga ilhon ang independent, dependent, ug controlled variables sa dili pa ang experiment?'
    },
    choices: [
      {
        'en': 'To ensure that the hypothesis is always correct',
        'tl': 'Upang matiyak na laging tama ang hypothesis.',
        'ceb': 'Aron masiguro nga kanunay sakto ang hypothesis.'
      },
      {
        'en': 'To plan a fair test and interpret the results correctly',
        'tl':
            'Upang makapagplano ng fair test at maipaliwanag nang tama ang results.',
        'ceb':
            'Aron makaplano og fair test ug masabtan sa hustong paagi ang results.'
      },
      {
        'en': 'To eliminate the need for observations',
        'tl': 'Upang hindi na kailanganin ang observations.',
        'ceb': 'Aron dili na kinahanglan ang observations.'
      },
      {
        'en': 'To make all objects have equal masses',
        'tl': 'Upang maging pareho ang mass ng lahat ng object.',
        'ceb': 'Aron pareho ang masses sa tanang object.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-37',
    prompt: {
      'en':
          'A student changes the mass of an object but also changes the type of liquid used. What is the best evaluation of this procedure?',
      'tl':
          'Binabago ng estudyante ang mass ng object ngunit binabago rin ang uri ng liquid. Ano ang pinakamahusay na pagsusuri sa procedure?',
      'ceb':
          'Giusab sa estudyante ang mass sa object apan giusab usab ang klase sa liquid. Unsa ang labing maayong pagsusi niini nga procedure?'
    },
    choices: [
      {
        'en':
            'It is ideal because more variables always improve an experiment.',
        'tl':
            'Mainam ito dahil laging nagpapaganda ng experiment ang mas maraming variables.',
        'ceb':
            'Maayo kini kay mas daghang variables mas maayo kanunay ang experiment.'
      },
      {
        'en': 'It is reliable because the liquid does not matter.',
        'tl': 'Reliable ito dahil walang epekto ang liquid.',
        'ceb': 'Reliable kini kay walay epekto ang liquid.'
      },
      {
        'en':
            'It makes it difficult to determine whether mass or the liquid caused the difference.',
        'tl': 'Mahirap matukoy kung mass o liquid ang sanhi ng pagkakaiba.',
        'ceb':
            'Lisod mahibal-an kung mass ba o liquid ang hinungdan sa kalainan.'
      },
      {
        'en': 'It proves that mass has no effect on floating.',
        'tl': 'Pinatutunayan nitong walang epekto ang mass sa floating.',
        'ceb': 'Nagpamatuod kini nga walay epekto ang mass sa floating.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-38',
    prompt: {
      'en':
          'Which action best demonstrates critical thinking when results contradict a student\'s hypothesis?',
      'tl':
          'Aling kilos ang nagpapakita ng critical thinking kapag salungat sa hypothesis ng estudyante ang results?',
      'ceb':
          'Hain nga buhat ang labing nagpakita sa critical thinking kon supak sa hypothesis sa estudyante ang results?'
    },
    choices: [
      {
        'en':
            'Examine the evidence, check possible errors, and reconsider the explanation.',
        'tl':
            'Suriin ang evidence, tingnan ang posibleng errors, at muling pag-isipan ang paliwanag.',
        'ceb':
            'Susihon ang evidence, tan-awon ang posibleng errors, ug hunahunaon pag-usab ang explanation.'
      },
      {
        'en': 'Discard all results that contradict the hypothesis.',
        'tl': 'Itapon ang lahat ng results na salungat sa hypothesis.',
        'ceb': 'Isalikway ang tanang results nga supak sa hypothesis.'
      },
      {
        'en': 'Change the observations to support the hypothesis.',
        'tl': 'Baguhin ang observations upang suportahan ang hypothesis.',
        'ceb': 'Usbon ang observations aron mosuporta sa hypothesis.'
      },
      {
        'en': 'Stop analyzing the data.',
        'tl': 'Itigil ang pagsusuri sa data.',
        'ceb': 'Hunongon ang pag-analyze sa data.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-39',
    prompt: {
      'en':
          'A student repeats an experiment five times and records the results of every trial. What is the main benefit?',
      'tl':
          'Inulit ng estudyante ang experiment nang limang beses at itinala ang results ng bawat trial. Ano ang pangunahing pakinabang nito?',
      'ceb':
          'Gibalik sa estudyante ang experiment lima ka beses ug gi-record ang results sa matag trial. Unsa ang pangunang kaayohan niini?'
    },
    choices: [
      {
        'en': 'It guarantees that the results will support the hypothesis.',
        'tl': 'Tinitiyak nitong susuporta sa hypothesis ang results.',
        'ceb': 'Garantisado nga mosuporta sa hypothesis ang results.'
      },
      {
        'en': 'It makes controlled variables unnecessary.',
        'tl': 'Hindi na kailangang i-control ang variables.',
        'ceb': 'Dili na kinahanglan ang controlled variables.'
      },
      {
        'en': 'It removes the need for measuring instruments.',
        'tl': 'Hindi na kailangan ang measuring instruments.',
        'ceb': 'Dili na kinahanglan ang measuring instruments.'
      },
      {
        'en':
            'It helps identify patterns and assess the consistency of the results.',
        'tl':
            'Nakakatulong itong makita ang patterns at masuri ang consistency ng results.',
        'ceb':
            'Makatabang kini sa pag-ila sa patterns ug pagsusi sa consistency sa results.'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-40',
    prompt: {
      'en':
          'Which revision would most improve an investigation that relies only on visual estimates of object size?',
      'tl':
          'Aling revision ang pinakamabisang magpapabuti sa investigation na visual estimates lamang ng laki ng object ang ginagamit?',
      'ceb':
          'Unsang revision ang labing makapaayo sa investigation nga visual estimates lamang sa gidak-on sa object ang gigamit?'
    },
    choices: [
      {
        'en': 'Remove all measurements from the procedure.',
        'tl': 'Alisin ang lahat ng measurements sa procedure.',
        'ceb': 'Tangtangon ang tanang measurements sa procedure.'
      },
      {
        'en':
            'Use appropriate instruments to measure mass and volume accurately.',
        'tl':
            'Gumamit ng angkop na instruments upang masukat nang accurate ang mass at volume.',
        'ceb':
            'Gamit og angay nga instruments aron accurate nga masukod ang mass ug volume.'
      },
      {
        'en': 'Change the liquid after each observation.',
        'tl': 'Palitan ang liquid pagkatapos ng bawat observation.',
        'ceb': 'Usbon ang liquid human sa matag observation.'
      },
      {
        'en': 'Record only the results that seem reasonable.',
        'tl': 'Itala lamang ang results na mukhang makatwiran.',
        'ceb': 'Irekord lamang ang results nga murag makatarunganon.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-41',
    prompt: {
      'en':
          'A student wants to determine how mass affects the floating behavior of objects. Which variable should be changed while the relevant conditions remain constant?',
      'tl':
          'Nais malaman ng estudyante kung paano naaapektuhan ng mass ang floating behavior ng mga object. Aling variable ang dapat baguhin habang pinananatiling constant ang relevant conditions?',
      'ceb':
          'Gusto mahibal-an sa estudyante kung giunsa pag-apekto sa mass ang floating behavior sa mga object. Unsang variable ang angay usbon samtang ipabiling constant ang relevant conditions?'
    },
    choices: [
      {
        'en': 'Water temperature',
        'tl': 'Temperature ng tubig',
        'ceb': 'Temperature sa tubig'
      },
      {'en': 'Type of liquid', 'tl': 'Uri ng liquid', 'ceb': 'Klase sa liquid'},
      {
        'en': 'Mass of the objects',
        'tl': 'Mass ng mga object',
        'ceb': 'Mass sa mga object'
      },
      {
        'en': 'Container size',
        'tl': 'Laki ng container',
        'ceb': 'Gidak-on sa container'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-42',
    prompt: {
      'en':
          'In an investigation of how volume affects floating behavior, what should be kept constant if the goal is to isolate the effect of volume?',
      'tl':
          'Sa investigation tungkol sa epekto ng volume sa floating behavior, ano ang dapat panatilihing constant upang matukoy ang epekto ng volume lamang?',
      'ceb':
          'Sa investigation kung giunsa pag-apekto sa volume ang floating behavior, unsay kinahanglan ipabiling constant aron mahibal-an ang epekto sa volume lamang?'
    },
    choices: [
      {
        'en': 'Mass and other relevant experimental conditions',
        'tl': 'Mass at iba pang relevant experimental conditions',
        'ceb': 'Mass ug ubang relevant experimental conditions'
      },
      {
        'en': 'Volume and floating behavior',
        'tl': 'Volume at floating behavior',
        'ceb': 'Volume ug floating behavior'
      },
      {
        'en': 'Volume and density',
        'tl': 'Volume at density',
        'ceb': 'Volume ug density'
      },
      {
        'en': 'Only the final conclusion',
        'tl': 'Final conclusion lamang',
        'ceb': 'Final conclusion lamang'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-43',
    prompt: {
      'en':
          'Which of the following is the dependent variable in an investigation of how volume affects floating behavior?',
      'tl':
          'Alin ang dependent variable sa investigation tungkol sa epekto ng volume sa floating behavior?',
      'ceb':
          'Hain ang dependent variable sa investigation bahin sa epekto sa volume sa floating behavior?'
    },
    choices: [
      {
        'en': 'The volume deliberately selected',
        'tl': 'Volume na sadyang pinili',
        'ceb': 'Volume nga tinuyo nga gipili'
      },
      {
        'en': 'The type of liquid kept constant',
        'tl': 'Uri ng liquid na pinanatiling constant',
        'ceb': 'Klase sa liquid nga gipabiling constant'
      },
      {
        'en': 'The measuring instrument used',
        'tl': 'Measuring instrument na ginamit',
        'ceb': 'Measuring instrument nga gigamit'
      },
      {
        'en': 'The observed floating or sinking behavior',
        'tl': 'Naobserbahang floating o sinking behavior',
        'ceb': 'Naobserbahang floating o sinking behavior'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-44',
    prompt: {
      'en':
          'A student changes the mass and volume of several objects and then compares their floating behavior. What limitation does this procedure have?',
      'tl':
          'Binago ng estudyante ang mass at volume ng ilang object at pagkatapos ay inihambing ang kanilang floating behavior. Ano ang limitasyon ng procedure na ito?',
      'ceb':
          'Giusab sa estudyante ang mass ug volume sa daghang objects ug dayon gitandi ang ilang floating behavior. Unsa ang limitasyon niini nga procedure?'
    },
    choices: [
      {
        'en': 'It cannot measure mass.',
        'tl': 'Hindi nito kayang sukatin ang mass.',
        'ceb': 'Dili niini masukod ang mass.'
      },
      {
        'en':
            'It cannot easily isolate the effect of mass or volume individually.',
        'tl':
            'Hindi madaling matukoy nang magkahiwalay ang epekto ng mass o volume.',
        'ceb':
            'Lisod niini mahibal-an nga tagsa-tagsa ang epekto sa mass o volume.'
      },
      {
        'en': 'It guarantees identical results.',
        'tl': 'Tinitiyak nito ang magkaparehong results.',
        'ceb': 'Ginarantisado niini ang parehas nga results.'
      },
      {
        'en': 'It removes the need to control variables.',
        'tl': 'Inaalis nito ang pangangailangang mag-control ng variables.',
        'ceb': 'Mawagtang niini ang panginahanglan sa pagkontrol sa variables.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-45',
    prompt: {
      'en': 'Which procedure best demonstrates accurate measurement?',
      'tl':
          'Aling procedure ang pinakamahusay na nagpapakita ng accurate measurement?',
      'ceb': 'Hain nga procedure ang labing nagpakita sa accurate measurement?'
    },
    choices: [
      {
        'en': 'Estimating the mass by holding an object',
        'tl': 'Tantiyahin ang mass sa pamamagitan ng paghawak sa object.',
        'ceb': 'Tag-anon ang mass pinaagi sa pagkupot sa object.'
      },
      {
        'en': 'Guessing the volume based on the object\'s color',
        'tl': 'Hulaan ang volume batay sa kulay ng object.',
        'ceb': 'Tag-anon ang volume base sa kolor sa object.'
      },
      {
        'en': 'Using a balance for mass and an appropriate method for volume',
        'tl':
            'Gumamit ng balance para sa mass at angkop na method para sa volume.',
        'ceb':
            'Gamit og balance para sa mass ug angay nga method para sa volume.'
      },
      {
        'en': 'Recording measurements without checking the units',
        'tl': 'Itala ang measurements nang hindi sinusuri ang units.',
        'ceb': 'Irekord ang measurements nga wala susiha ang units.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-46',
    prompt: {
      'en':
          'A student discovers that the graduated cylinder was read incorrectly during the first trial. What is the most appropriate action?',
      'tl':
          'Natuklasan ng estudyante na mali ang pagbasa sa graduated cylinder sa unang trial. Ano ang pinakaangkop na gawin?',
      'ceb':
          'Nadiskobrehan sa estudyante nga sayop ang pagbasa sa graduated cylinder sa unang trial. Unsa ang labing angay nga buhaton?'
    },
    choices: [
      {
        'en':
            'Correct the measurement, repeat the affected trial, and document the correction.',
        'tl':
            'Itama ang measurement, ulitin ang apektadong trial, at idokumento ang correction.',
        'ceb':
            'Itul-id ang measurement, balikon ang naapektuhang trial, ug idokumento ang correction.'
      },
      {
        'en': 'Keep the incorrect value to avoid repeating the experiment.',
        'tl':
            'Panatilihin ang maling value upang hindi na ulitin ang experiment.',
        'ceb': 'Ibilin ang sayop nga value aron dili na usbon ang experiment.'
      },
      {
        'en': 'Change all other measurements to match the first trial.',
        'tl':
            'Baguhin ang lahat ng iba pang measurements upang tumugma sa unang trial.',
        'ceb':
            'Usbon ang tanang ubang measurements aron motakdo sa unang trial.'
      },
      {
        'en': 'Ignore volume because mass is more important.',
        'tl': 'Balewalain ang volume dahil mas mahalaga ang mass.',
        'ceb': 'Pasagdan ang volume kay mas importante ang mass.'
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's6-quiz-47',
    prompt: {
      'en': 'Which situation best demonstrates a fair test?',
      'tl': 'Aling sitwasyon ang pinakamahusay na nagpapakita ng fair test?',
      'ceb': 'Hain nga sitwasyon ang labing nagpakita sa fair test?'
    },
    choices: [
      {
        'en':
            'Each object is tested in a different liquid at a different temperature.',
        'tl':
            'Iba\'t ibang liquid at temperature ang ginagamit sa bawat object.',
        'ceb': 'Lain-laing liquid ug temperature ang gigamit sa matag object.'
      },
      {
        'en':
            'The student changes mass, volume, and temperature simultaneously.',
        'tl': 'Sabay-sabay na binabago ang mass, volume, at temperature.',
        'ceb': 'Dungan nga usbon ang mass, volume, ug temperature.'
      },
      {
        'en': 'The student measures only objects that float.',
        'tl': 'Mga object na lumulutang lamang ang sinusukat.',
        'ceb': 'Ang mga object nga molutaw lamang ang sukdon.'
      },
      {
        'en':
            'The student changes the intended independent variable while keeping relevant conditions constant.',
        'tl':
            'Binabago ng estudyante ang nilalayong independent variable habang pinananatiling constant ang relevant conditions.',
        'ceb':
            'Usbon sa estudyante ang gituyo nga independent variable samtang ipabiling constant ang relevant conditions.'
      },
    ],
    answer: 3,
  ),
  SourceQuestion(
    id: 's6-quiz-48',
    prompt: {
      'en':
          'A student\'s results vary considerably across repeated trials. Which improvement is most appropriate?',
      'tl':
          'Malaki ang pagkakaiba-iba ng results ng estudyante sa repeated trials. Aling improvement ang pinakaangkop?',
      'ceb':
          'Dako ang kalainan sa results sa estudyante sa repeated trials. Hain nga improvement ang labing angay?'
    },
    choices: [
      {
        'en': 'Record only the trial with the expected outcome.',
        'tl': 'Itala lamang ang trial na may inaasahang outcome.',
        'ceb': 'Irekord lamang ang trial nga adunay gipaabot nga outcome.'
      },
      {
        'en':
            'Check the procedure and instruments, control variables carefully, and repeat the trials.',
        'tl':
            'Suriin ang procedure at instruments, maingat na i-control ang variables, at ulitin ang trials.',
        'ceb':
            'Susiha ang procedure ug instruments, kontrolon pag-ayo ang variables, ug balikon ang trials.'
      },
      {
        'en': 'Stop collecting data immediately.',
        'tl': 'Ihinto agad ang pangangalap ng data.',
        'ceb': 'Hunongon dayon ang pagkolekta sa data.'
      },
      {
        'en': 'Change the results to make them consistent.',
        'tl': 'Baguhin ang results upang maging consistent ang mga ito.',
        'ceb': 'Usbon ang results aron mahimong consistent.'
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's6-quiz-49',
    prompt: {
      'en': 'Why should students evaluate and improve experimental procedures?',
      'tl':
          'Bakit dapat suriin at pagbutihin ng mga estudyante ang experimental procedures?',
      'ceb':
          'Ngano nga kinahanglan susihon ug paayohon sa mga estudyante ang experimental procedures?'
    },
    choices: [
      {
        'en': 'To ensure that every result matches their expectations',
        'tl': 'Upang matiyak na tugma sa kanilang inaasahan ang bawat result.',
        'ceb': 'Aron masiguro nga ang matag result motakdo sa ilang gipaabot.'
      },
      {
        'en': 'To avoid collecting evidence',
        'tl': 'Upang maiwasan ang pangangalap ng evidence.',
        'ceb': 'Aron malikayan ang pagkolekta og evidence.'
      },
      {
        'en':
            'To improve the fairness, accuracy, and reliability of their conclusions',
        'tl':
            'Upang mapabuti ang fairness, accuracy, at reliability ng kanilang conclusions.',
        'ceb':
            'Aron mapauswag ang fairness, accuracy, ug reliability sa ilang conclusions.'
      },
      {
        'en': 'To eliminate the need for controlled variables',
        'tl': 'Upang hindi na kailanganin ang controlled variables.',
        'ceb': 'Aron mawagtang ang panginahanglan sa controlled variables.'
      },
    ],
    answer: 2,
  ),
  SourceQuestion(
    id: 's6-quiz-50',
    prompt: {
      'en':
          'A student receives a suggestion to measure mass and volume more precisely. Which response best demonstrates a willingness to improve?',
      'tl':
          'May nagmungkahi sa estudyante na mas precise niyang sukatin ang mass at volume. Aling tugon ang pinakamahusay na nagpapakita ng kahandaang mag-improve?',
      'ceb':
          'Gisugyot sa usa ka tawo nga mas tukma nga sukdon sa estudyante ang mass ug volume. Hain nga tubag ang labing nagpakita og pagkaandam sa pagpaayo?'
    },
    choices: [
      {
        'en':
            'Apply the suggestion and check whether the improved measurements produce more reliable results.',
        'tl':
            'Isagawa ang mungkahi at tingnan kung mas reliable ang results gamit ang improved measurements.',
        'ceb':
            'Sundon ang sugyot ug susihon kung mas reliable ang results pinaagi sa improved measurements.'
      },
      {
        'en': 'Reject the suggestion without considering its value.',
        'tl':
            'Tanggihan ang mungkahi nang hindi isinasaalang-alang ang halaga nito.',
        'ceb': 'Isalikway ang sugyot nga wala gikonsiderar ang bili niini.'
      },
      {
        'en': 'Ignore the suggestion and retain all possible errors.',
        'tl':
            'Balewalain ang mungkahi at panatilihin ang lahat ng posibleng errors.',
        'ceb': 'Pasagdan ang sugyot ug ipadayon ang posibleng errors.'
      },
      {
        'en':
            'Change the final answer without repeating any necessary measurements.',
        'tl':
            'Baguhin ang final answer nang hindi inuulit ang mga kinakailangang measurements.',
        'ceb':
            'Usbon ang final answer nga wala balika ang gikinahanglang measurements.'
      },
    ],
    answer: 0,
  ),
];
