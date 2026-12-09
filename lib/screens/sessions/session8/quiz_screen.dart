import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';

// Independent Session 8 OWN quiz implementation.

class QuizItem {
  const QuizItem(
      {required this.id,
      required this.prompts,
      required this.options,
      required this.answer});
  final String id;
  final Map<String, String> prompts;
  final Map<String, List<String>> options;
  final int answer;
  String prompt(String language) => prompts[language] ?? prompts['en']!;
  List<String> choices(String language) => options[language] ?? options['en']!;
}

const quizSets = <List<QuizItem>>[
  <QuizItem>[
    QuizItem(
      id: "s8-own-set-1-q-1",
      prompts: <String, String>{
        "en":
            "What is the primary purpose of evaluating trial test results on a physical boat model?",
        "tl":
            "Ano ang pangunahing layunin ng pagsusuri sa mga resulta ng trial test sa physical boat model?",
        "ceb":
            "Unsa ang pangunang katuyoan sa pagtimbang-timbang sa mga resulta sa trial test sa physical boat model?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "To guarantee that the model never needs any design changes.",
          "To identify performance weaknesses and understand why a design succeeded or failed based on data.",
          "To prove that heavier objects always float better than lighter ones.",
          "To measure the exact temperature of the fluid during testing.",
        ],
        "tl": <String>[
          "Tiyaking hindi na kailangang baguhin ang disenyo.",
          "Matukoy ang kahinaan at maunawaan, batay sa datos, kung bakit nagtagumpay o pumalya ang disenyo.",
          "Patunayang laging mas mahusay lumutang ang mabibigat na bagay.",
          "Sukatin ang eksaktong temperatura ng fluid.",
        ],
        "ceb": <String>[
          "Sigurohon nga dili na kinahanglan usbon ang disenyo.",
          "Mailhan ang mga kahuyang ug masabtan base sa datos nganong milampos o napakyas ang disenyo.",
          "Pamatuod nga kanunay mas maayo molutaw ang bug-at nga butang.",
          "Sukdon ang eksaktong temperatura sa fluid.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-1-q-2",
      prompts: <String, String>{
        "en":
            "Which design feature attached to the sides of traditional Filipino bangka vessels provides extra balance against tipping?",
        "tl":
            "Anong bahagi na nakakabit sa gilid ng tradisyonal na bangkang Pilipino ang nagbibigay ng dagdag na balanse laban sa pagtumba?",
        "ceb":
            "Unsang bahin nga ikabit sa kilid sa tradisyonal nga bangkang Pilipino ang mohatag og dugang balanse batok sa pagtumba?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Vertical rudders",
          "Bamboo outriggers (katyig)",
          "Heavy iron keels",
          "Submerged ballast tanks",
        ],
        "tl": <String>[
          "Vertical rudders.",
          "Bamboo outriggers (katyig).",
          "Mabibigat na iron keel.",
          "Submerged ballast tanks.",
        ],
        "ceb": <String>[
          "Vertical rudders.",
          "Bamboo outriggers (katyig).",
          "Bug-at nga iron keels.",
          "Submerged ballast tanks.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-1-q-3",
      prompts: <String, String>{
        "en":
            "In an evidence-based design loop, what step follows testing a model and observing its failure point?",
        "tl":
            "Sa evidence-based design loop, ano ang kasunod ng pagsubok at pagmamasid sa failure point ng modelo?",
        "ceb":
            "Sa evidence-based design loop, unsay sunod human sulayan ang modelo ug makita ang failure point?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Final grading without changes.",
          "Analyzing failure evidence and modifying design parameters.",
          "Increasing payload without inspecting the hull.",
          "Changing the liquid to oil without recording data.",
        ],
        "tl": <String>[
          "Final grading nang walang pagbabago.",
          "Pagsusuri sa ebidensiya ng pagkabigo at pagbabago sa design parameters.",
          "Dagdagan ang karga nang hindi sinusuri ang hull.",
          "Palitan ng oil ang liquid nang walang pagtatala.",
        ],
        "ceb": <String>[
          "Final grading nga walay kausaban.",
          "Pagsusi sa ebidensiya sa kapakyasan ug pag-usab sa design parameters.",
          "Dugangan ang karga nga dili susihon ang hull.",
          "Ilisan ang liquid og oil nga walay pagrekord sa datos.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-1-q-4",
      prompts: <String, String>{
        "en":
            "If a student increases the rim height of a clay boat while keeping its mass constant, what happens to its total volume capacity?",
        "tl":
            "Kung itataas ang rim ng clay boat ngunit hindi babaguhin ang mass, ano ang mangyayari sa total volume capacity?",
        "ceb":
            "Kon ipataas ang rim sa clay boat apan pareho ra ang mass, unsay mahitabo sa total volume capacity?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Total enclosed volume decreases, lowering buoyancy.",
          "Total enclosed volume increases, allowing it to displace more water before overflowing.",
          "Total enclosed volume stays unchanged because clay is heavy.",
          "The boat immediately sinks due to added vertical height.",
        ],
        "tl": <String>[
          "Bababa ang enclosed volume at buoyancy.",
          "Tataas ang enclosed volume kaya mas maraming tubig ang madidisplace bago umapaw.",
          "Hindi magbabago ang volume dahil mabigat ang clay.",
          "Agad lulubog ang bangka dahil mas mataas ito.",
        ],
        "ceb": <String>[
          "Mokunhod ang enclosed volume ug buoyancy.",
          "Modako ang enclosed volume busa mas daghang tubig ang ma-displace sa dili pa moawas.",
          "Dili mausab ang volume kay bug-at ang clay.",
          "Dayon mounlod ang sakayan tungod sa dugang kataas.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-1-q-5",
      prompts: <String, String>{
        "en":
            "When receiving feedback from peers and teachers after a model presentation, a responsible student engineer should:",
        "tl":
            "Paano dapat tumugon ang responsableng student engineer sa feedback ng kaklase at guro?",
        "ceb":
            "Unsaon pagtubag sa responsableng student engineer sa feedback sa mga klasmeyt ug magtutudlo?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Ignore all suggestions and insist their initial design was perfect.",
          "Listen with an open mind and use constructive feedback to plan future design improvements.",
          "Discard the physical model immediately without recording trial data.",
          "Argue against any critique that points out a failure mode.",
        ],
        "tl": <String>[
          "Balewalain ang mungkahi at igiit na perpekto ang unang disenyo.",
          "Makinig nang bukas ang isip at gamitin ang makabuluhang puna sa pagpaplano ng pagpapahusay.",
          "Itapon agad ang modelo nang hindi itinatala ang trial data.",
          "Makipagtalo sa bawat puna.",
        ],
        "ceb": <String>[
          "Balewalaon ang sugyot ug ipugos nga perpekto ang unang disenyo.",
          "Maminaw nga bukas ang hunahuna ug gamiton ang makatabang nga feedback sa pagplano sa mga pagpaayo.",
          "Ilabay dayon ang modelo nga walay trial data.",
          "Makiglalis sa tanang kritisismo.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-1-q-6",
      prompts: <String, String>{
        "en":
            "A team tests a rectangular foil hull that holds 10 coins. To modify the design so it holds 20 coins without sinking, which evidence-based adjustment should they make?",
        "tl":
            "Ang rectangular foil hull ay nakapagdala ng 10 barya. Anong pagbabagong nakabatay sa ebidensiya ang makatutulong upang makapagdala ito ng 20 nang hindi lumulubog?",
        "ceb":
            "Ang rectangular foil hull nakadala og 10 ka sensilyo. Unsang kausaban nga gibase sa ebidensiya ang makatabang aron makadala kini og 20 nga dili mounlod?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Fold the foil tighter to make the hull as small as possible.",
          "Expand the hull floor area and raise wall heights to increase enclosed volume displacement.",
          "Add weight to the top rim to keep the boat pressed down.",
          "Use thicker metal coins so they take up less space inside the boat.",
        ],
        "tl": <String>[
          "Tupiin nang mas masikip upang lumiit.",
          "Palawakin ang floor area at itaas ang walls upang dumami ang enclosed volume at displacement.",
          "Magdagdag ng bigat sa itaas na rim.",
          "Gumamit ng mas makakapal na barya.",
        ],
        "ceb": <String>[
          "Pil-on pag-ayo aron mogamay.",
          "Palapdon ang hull floor ug ipataas ang walls aron modako ang enclosed volume ug displacement.",
          "Butangan og bug-at sa ibabaw nga rim.",
          "Mogamit og mas baga nga sensilyo.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-1-q-7",
      prompts: <String, String>{
        "en":
            "During a testing trial, Boat Model X tilts sideways and capsizes when a single coin is placed off-center. What is the root cause of this failure?",
        "tl":
            "Tumagilid at tumaob ang Boat Model X nang maglagay ng isang barya sa isang gilid. Ano ang ugat ng problema?",
        "ceb":
            "Mitagilid ug natumba ang Boat Model X dihang gibutang ang usa ka sensilyo sa usa ka kilid. Unsa ang hinungdan?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Insufficient gravitational force acting on the hull.",
          "Lack of lateral stability and uneven center of mass distribution.",
          "The fluid density was too high for the model.",
          "The rim height was too tall for the weight of the coin.",
        ],
        "tl": <String>[
          "Kulang ang gravitational force sa hull.",
          "Kulang ang lateral stability at hindi pantay ang center-of-mass distribution.",
          "Masyadong mataas ang fluid density.",
          "Masyadong mataas ang rim para sa bigat ng barya.",
        ],
        "ceb": <String>[
          "Kulang ang gravitational force sa hull.",
          "Kulang ang lateral stability ug dili patas ang pag-apod-apod sa center of mass.",
          "Taas ra kaayo ang fluid density.",
          "Taas ra kaayo ang rim para sa gibug-aton sa sensilyo.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-1-q-8",
      prompts: <String, String>{
        "en":
            "Review the data table below from a student's trial log:\nTrial 1: Mass = 15 g, Enclosed Volume = 100 mL → Sank at 4 coins\nTrial 2 (Modified): Mass = 18 g, Enclosed Volume = 250 mL → Floated with 14 coins\nWhat explains why Trial 2 held 10 more coins despite having a heavier empty boat mass?",
        "tl":
            "Trial 1: mass 15 g, volume 100 mL, lumubog sa 4 na barya. Trial 2: mass 18 g, volume 250 mL, lumutang na may 14 na barya. Bakit mas maraming barya ang kinaya ng Trial 2 kahit mas mabigat ang walang-kargang bangka?",
        "ceb":
            "Trial 1: mass 15 g, volume 100 mL, nalunod sa 4 ka sensilyo. Trial 2: mass 18 g, volume 250 mL, milutaw nga adunay 14 ka sensilyo. Nganong mas daghang sensilyo ang nadala sa Trial 2 bisan mas bug-at ang walay-kargang sakayan?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The larger volume displaced significantly more water, generating a much larger buoyant force (F_b).",
          "The added mass of the boat reduced gravity's pull.",
          "The coins became lighter during Trial 2.",
          "Water pressure disappeared when the volume expanded.",
        ],
        "tl": <String>[
          "Mas malaking volume ang nag-displace ng mas maraming tubig at lumikha ng mas malaking buoyant force.",
          "Binawasan ng dagdag na mass ang gravity.",
          "Gumaan ang mga barya.",
          "Nawala ang water pressure.",
        ],
        "ceb": <String>[
          "Mas dako nga volume ang nag-displace og mas daghang tubig ug naghimo og mas dako nga buoyant force.",
          "Gipakunhod sa dugang mass ang gravity.",
          "Ngaan ang mga sensilyo.",
          "Nawala ang water pressure.",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s8-own-set-1-q-9",
      prompts: <String, String>{
        "en":
            "Two student teams present their modified models:\nTeam Alpha: Added 50 g of decorative clay inside the hull to make it sturdy. Held 3 coins before sinking.\nTeam Beta: Widened the base, attached bamboo outriggers, and kept hull weight low. Held 22 coins before sinking.\nWhich evaluation correctly compares these two designs based on fluid physics?",
        "tl":
            "Team Alpha: nagdagdag ng 50 g decorative clay at 3 barya lang ang kinaya. Team Beta: pinalapad ang base, naglagay ng bamboo outriggers, at pinanatiling magaan ang hull; 22 barya ang kinaya. Aling pagtataya ang tama?",
        "ceb":
            "Team Alpha midugang og 50 g decorative clay ug nakadala og 3 ka sensilyo. Team Beta mipalapad sa base, nagbutang og bamboo outriggers, ug nagpabiling gaan ang hull; nakadala og 22 ka sensilyo. Unsang pagtimbang-timbang ang sakto?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Team Alpha was more successful because heavy boats always displace more fluid.",
          "Team Beta optimized net force by maximizing displaced volume while minimizing unnecessary dead mass.",
          "Team Alpha failed because bamboo outriggers increase total weight too much.",
          "Both teams performed equally because both models sank eventually.",
        ],
        "tl": <String>[
          "Mas mahusay ang Alpha dahil laging mas maraming fluid ang dini-displace ng mabigat na bangka.",
          "Mas mahusay ang Beta dahil pinalaki ang displaced volume at binawasan ang hindi kailangang dead mass.",
          "Pumalya ang Alpha dahil masyadong mabigat ang bamboo outriggers.",
          "Pareho silang mahusay dahil pareho namang lumubog sa huli.",
        ],
        "ceb": <String>[
          "Mas maayo ang Alpha kay ang bug-at nga sakayan kanunay mas daghang fluid ang ma-displace.",
          "Mas maayo ang Beta kay gipadako ang displaced volume ug gipakunhod ang dili kinahanglan nga dead mass.",
          "Napakyas ang Alpha kay bug-at ra kaayo ang bamboo outriggers.",
          "Pareho silang maayo kay pareho man silang nalunod sa kataposan.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-1-q-10",
      prompts: <String, String>{
        "en":
            "Your team is tasked with re-engineering a rescue vessel model that must transport heavy emergency supplies across choppy water. Based on Session 8 principles, which combined modification strategy provides both maximum load capacity and high wave stability?",
        "tl":
            "Anong pinagsamang pagbabago ang pinakamainam para sa rescue vessel na magdadala ng mabibigat na supplies sa maalon na tubig?",
        "ceb":
            "Unsang kombinasyon sa kausaban ang labing angay sa rescue vessel nga magdala og bug-at nga supplies sa balod-balod nga tubig?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Narrow the hull floor, lower the rims, and remove outriggers.",
          "Expand total hull volume, raise freeboard rim height, and attach wide outriggers (katyig).",
          "Fill the hull base with solid rocks and reduce rim height to zero.",
          "Increase total cargo mass while shrinking overall hull dimensions.",
        ],
        "tl": <String>[
          "Paliitin ang hull floor, ibaba ang rims, at alisin ang outriggers.",
          "Palakihin ang hull volume, itaas ang freeboard rim, at magkabit ng malalapad na outriggers (katyig).",
          "Lagyan ng solid rocks ang base at alisin ang rim.",
          "Dagdagan ang cargo mass habang pinaliliit ang hull.",
        ],
        "ceb": <String>[
          "Pahiktinon ang hull floor, ipaubos ang rims, ug tangtangon ang outriggers.",
          "Palapdon ang hull volume, ipataas ang freeboard rim, ug taoran og lapad nga outriggers (katyig).",
          "Butangan og solid rocks ang base ug tangtangon ang rim.",
          "Dugangan ang cargo mass samtang pakunhoran ang hull.",
        ],
      },
      answer: 1,
    ),
  ],
  <QuizItem>[
    QuizItem(
      id: "s8-own-set-2-q-1",
      prompts: <String, String>{
        "en":
            "What physical quantity increases when you widen and deepen the hollow interior of a floating boat model?",
        "tl":
            "Anong physical quantity ang tumataas kapag pinalapad at pinalalim ang hollow interior ng bangka?",
        "ceb":
            "Unsang physical quantity ang modako kon palapdon ug palalmon ang hollow interior sa sakayan?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Fluid viscosity",
          "Displaced water volume (V_displaced)",
          "Gravitational constant (g)",
          "Atmospheric pressure alone",
        ],
        "tl": <String>[
          "Fluid viscosity.",
          "Displaced water volume.",
          "Gravitational constant.",
          "Atmospheric pressure lamang.",
        ],
        "ceb": <String>[
          "Fluid viscosity.",
          "Displaced water volume.",
          "Gravitational constant.",
          "Atmospheric pressure lamang.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-2-q-2",
      prompts: <String, String>{
        "en":
            "Which metric in a lab trial log measures the maximum payload a model can carry before sinking?",
        "tl":
            "Anong sukatan sa lab trial log ang nagpapakita ng pinakamabigat na kargang kaya bago lumubog?",
        "ceb":
            "Unsang sukod sa lab trial log ang nagpakita sa pinakadakong payload nga madala sa dili pa mounlod?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Hull rim height",
          "Mass at failure point (coin load)",
          "Water temperature",
          "Air pressure inside the room",
        ],
        "tl": <String>[
          "Hull rim height.",
          "Mass at failure point (coin load).",
          "Water temperature.",
          "Air pressure.",
        ],
        "ceb": <String>[
          "Hull rim height.",
          "Mass at failure point (coin load).",
          "Water temperature.",
          "Air pressure.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-2-q-3",
      prompts: <String, String>{
        "en":
            "What is the primary role of a scientific justification in a lab notebook?",
        "tl":
            "Ano ang pangunahing gamit ng scientific justification sa lab notebook?",
        "ceb":
            "Unsa ang pangunang gamit sa scientific justification sa lab notebook?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "To draw artistic sketches of sea animals.",
          "To explain the physics principles behind why a specific design modification was chosen.",
          "To list the names of all student groups in the school.",
          "To record the cost of buying aluminum foil.",
        ],
        "tl": <String>[
          "Gumuhit ng sea animals.",
          "Ipaliwanag ang physics sa likod ng piniling pagbabago sa disenyo.",
          "Ilista ang pangalan ng mga grupo.",
          "Itala ang halaga ng aluminum foil.",
        ],
        "ceb": <String>[
          "Pagdrowing og sea animals.",
          "Pagpasabot sa physics nga hinungdan sa gipiling kausaban sa disenyo.",
          "Paglista sa mga ngalan sa grupo.",
          "Pagtala sa presyo sa aluminum foil.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-2-q-4",
      prompts: <String, String>{
        "en":
            "Why is teamwork essential when testing, modifying, and presenting a fluid physics model?",
        "tl":
            "Bakit mahalaga ang teamwork sa testing, pagbabago, at presentasyon ng fluid physics model?",
        "ceb":
            "Nganong importante ang teamwork sa testing, pag-usab, ug pagpresentar sa fluid physics model?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "It allows one member to do all the building while others rest.",
          "It enables shared responsibility during testing, collaborative data analysis, and diverse ideas for modifications.",
          "It eliminates the need to measure mass or volume during trials.",
          "It automatically guarantees a 100% score on presentation day.",
        ],
        "tl": <String>[
          "Isang miyembro lang ang gagawa.",
          "Nagbibigay ito ng pinagsasaluhang responsibilidad, sama-samang pagsusuri ng datos, at iba't ibang ideya.",
          "Hindi na kailangang sukatin ang mass o volume.",
          "Awtomatikong garantisado ang 100% score.",
        ],
        "ceb": <String>[
          "Usa ra ka miyembro ang motrabaho.",
          "Nagpaambit kini sa responsibilidad, hiniusang pagsusi sa datos, ug nagkalain-laing ideya.",
          "Dili na kinahanglan sukdon ang mass o volume.",
          "Sigurado dayon ang 100% nga score.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-2-q-5",
      prompts: <String, String>{
        "en":
            "How does raising the vertical rim height of a hull prevent premature sinking under heavy cargo loads?",
        "tl":
            "Paano nakatutulong ang mas mataas na vertical rim upang hindi agad lumubog sa mabigat na karga?",
        "ceb":
            "Sa unsang paagi makatabang ang pagpataas sa vertical rim aron dili sayong mounlod ubos sa bug-at nga karga?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "It increases freeboard margin, preventing surrounding water from breaching the boat's interior.",
          "It makes the cargo coins weigh significantly less.",
          "It decreases the overall buoyant force acting on the base.",
          "It changes the chemical composition of the water.",
        ],
        "tl": <String>[
          "Dinadagdagan nito ang freeboard at pinipigilan ang tubig na pumasok sa hull.",
          "Pinapagaan nito ang mga barya.",
          "Binabawasan nito ang buoyant force.",
          "Binabago nito ang chemical composition ng tubig.",
        ],
        "ceb": <String>[
          "Modugang kini sa freeboard ug mopugong sa tubig nga mosulod sa hull.",
          "Mogaan ang mga sensilyo.",
          "Mokunhod ang buoyant force.",
          "Mausab ang chemical composition sa tubig.",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s8-own-set-2-q-6",
      prompts: <String, String>{
        "en":
            "A student team notices their clay vessel sinks as soon as 20 grams of cargo is added. To double its payload capacity to 40 grams, what modification should they apply?",
        "tl":
            "Lumulubog ang clay vessel kapag dinagdagan ng 20 g. Anong pagbabago ang makatutulong upang maging 40 g ang kapasidad?",
        "ceb":
            "Mounlod ang clay vessel kon dugangan og 20 g. Unsang kausaban ang makatabang aron mahimong 40 g ang payload capacity?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Roll the clay into a solid dense sphere.",
          "Hollow out the clay into a wider, deeper bowl shape to increase volume displacement.",
          "Add 20 grams of extra clay inside the bowl bottom without changing shape.",
          "Submerge the boat completely underwater before adding cargo.",
        ],
        "tl": <String>[
          "Gawing solidong bola ang clay.",
          "Gawing mas malapad at malalim na hollow bowl upang madagdagan ang volume displacement.",
          "Dagdagan ng 20 g clay ang ilalim.",
          "Lubusang ilubog bago lagyan ng karga.",
        ],
        "ceb": <String>[
          "Himoong solid sphere ang clay.",
          "Huwangan ang clay ug himoong mas lapad ug mas lawom nga bowl aron modako ang volume displacement.",
          "Dugangan og 20 g nga clay ang ilawom.",
          "Ilubog pag-ayo sa dili pa butangan og karga.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-2-q-7",
      prompts: <String, String>{
        "en":
            "An engineer tests two hull modifications:\nModification X: Increases hull length by 2 cm.\nModification Y: Increases hull length by 2 cm AND adds flexible side outriggers.\nWhen tested in rough turbulent water, Modification Y stays upright while Modification X rolls over. What does this trial evidence prove?",
        "tl":
            "Modification X: dinagdagan ng 2 cm ang haba ng hull. Modification Y: dinagdagan din ng 2 cm ang haba at nilagyan ng flexible side outriggers. Sa magulong tubig, nanatiling tuwid ang Y ngunit tumaob ang X. Ano ang ipinapakita nito?",
        "ceb":
            "Modification X: gidugangan og 2 cm ang gitas-on sa hull. Modification Y: gidugangan usab og 2 cm ang gitas-on ug gibutangan og flexible side outriggers. Sa gubot nga tubig, nagpabiling tul-id ang Y apan natumba ang X. Unsay gipakita niini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Length alone is sufficient for stability in choppy water.",
          "Outriggers provide crucial lateral torque resistance against wave action, preventing roll capsizing.",
          "Modification X was lighter than Modification Y.",
          "Outriggers decrease total buoyant force.",
        ],
        "tl": <String>[
          "Sapat na ang haba lamang.",
          "Mahalaga ang outriggers sa pagpigil sa pag-roll dahil nagbibigay ang mga ito ng lateral torque resistance.",
          "Mas magaan ang X.",
          "Binabawasan ng outriggers ang buoyant force.",
        ],
        "ceb": <String>[
          "Igo na ang gitas-on lamang.",
          "Importante ang outriggers sa pagsukol sa lateral torque ug pagpugong sa pag-roll tungod sa balod.",
          "Mas gaan ang X.",
          "Gikunhuran sa outriggers ang buoyant force.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-2-q-8",
      prompts: <String, String>{
        "en":
            "A lab group records the following observation: \"When cargo was placed exclusively on the left side of the boat, the left rim dipped below the waterline and took on water, causing the vessel to sink.\" Which root cause analysis best explains this outcome?",
        "tl":
            "Nang ilagay ang karga sa kaliwang bahagi, lumubog ang kaliwang rim at pumasok ang tubig. Ano ang pinakamainam na paliwanag?",
        "ceb":
            "Gibutang ang karga sa wala nga kilid ug milubog ang left rim, misulod ang tubig. Unsa ang labing maayong rason?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Total buoyant force dropped to zero instantly.",
          "Uneven mass distribution created an unbalanced torque, lowering the local freeboard on one side.",
          "The mass of the left coins increased due to fluid friction.",
          "The boat's volume expanded too quickly on the right side.",
        ],
        "tl": <String>[
          "Biglang naging zero ang buoyant force.",
          "Hindi pantay na mass distribution ang lumikha ng unbalanced torque at nagpababa sa freeboard ng isang panig.",
          "Bumigat ang mga barya dahil sa friction.",
          "Masyadong mabilis lumaki ang volume sa kanan.",
        ],
        "ceb": <String>[
          "Nahimong zero dayon ang buoyant force.",
          "Dili patas nga mass distribution ang naghimo og unbalanced torque ug nagpakanaug sa freeboard sa usa ka kilid.",
          "Misamot kabug-at ang sensilyo tungod sa friction.",
          "Paspas kaayong midako ang volume sa tuo.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-2-q-9",
      prompts: <String, String>{
        "en":
            "Evaluate the following student claim: \"Our model floating boat held 500 grams because we painted it red, which increased its buoyancy.\"",
        "tl":
            "“Nakapagdala ng 500 g ang bangka dahil pininturahan namin ito ng pula at tumaas ang buoyancy.” Tama ba ang pahayag?",
        "ceb":
            "“Nakadala og 500 g ang among sakayan kay gipintalan namo kini og pula ug misaka ang buoyancy.” Sakto ba kini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Valid; surface color directly determines fluid displacement forces.",
          "Invalid; color does not affect mass or displaced volume; buoyancy depends solely on fluid density and displaced volume (F_b = ρVg).",
          "Valid; dark red paint attracts upward water molecules.",
          "Invalid; only blue paint improves floating capacity.",
        ],
        "tl": <String>[
          "Tama; kulay ang nagtatakda ng displacement.",
          "Mali; hindi naaapektuhan ng kulay ang mass o displaced volume; nakadepende ang buoyancy sa fluid density at displaced volume.",
          "Tama; hinihila pataas ng pulang pintura ang water molecules.",
          "Mali; asul na pintura lamang ang nagpapalutang.",
        ],
        "ceb": <String>[
          "Sakto; ang kolor maoy nagbuot sa displacement.",
          "Sayop; walay epekto ang kolor sa mass o displaced volume; ang buoyancy nagdepende sa fluid density ug displaced volume.",
          "Sakto; ang pulang pintura mobira pataas sa water molecules.",
          "Sayop; asul nga pintura lamang ang makapalutaw.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-2-q-10",
      prompts: <String, String>{
        "en":
            "You are revising a model presentation poster after receiving teacher feedback stating: \"Your results section lacks physical evidence.\" What content should you add to effectively address this feedback?",
        "tl":
            "Sinabi ng guro na kulang sa physical evidence ang results section ng poster. Ano ang dapat idagdag?",
        "ceb":
            "Miingon ang magtutudlo nga kulang og physical evidence ang results section sa poster. Unsa ang idugang?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Decorative cartoon drawings of ocean fish.",
          "Measured baseline vs. retest payload numbers, modification descriptions, and photos of the modified model.",
          "A copy of the textbook definition of gravity with no trial data.",
          "A request to skip the presentation phase entirely.",
        ],
        "tl": <String>[
          "Dekorasyong larawan ng isda.",
          "Sukat ng baseline at retest payload, paglalarawan ng pagbabago, at mga larawan ng binagong modelo.",
          "Depinisyon ng gravity na walang trial data.",
          "Kahilingang laktawan ang presentasyon.",
        ],
        "ceb": <String>[
          "Dekorasyon nga hulagway sa isda.",
          "Gisukod nga baseline ug retest payload, paghulagway sa kausaban, ug mga litrato sa giusab nga modelo.",
          "Depinisyon sa gravity nga walay trial data.",
          "Hangyo nga laktawan ang presentasyon.",
        ],
      },
      answer: 1,
    ),
  ],
  <QuizItem>[
    QuizItem(
      id: "s8-own-set-3-q-1",
      prompts: <String, String>{
        "en": "What does the term freeboard refer to in floating boat design?",
        "tl": "Ano ang ibig sabihin ng freeboard sa disenyo ng bangka?",
        "ceb": "Unsa ang kahulugan sa freeboard sa disenyo sa sakayan?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The weight of the cargo placed on the floor.",
          "The vertical distance between the waterline and the upper rim of the hull.",
          "The speed at which the boat moves forward.",
          "The thickness of the bamboo outriggers.",
        ],
        "tl": <String>[
          "Bigat ng karga sa sahig.",
          "Patayong distansiya mula waterline hanggang itaas na rim ng hull.",
          "Bilis ng bangka.",
          "Kapal ng bamboo outriggers.",
        ],
        "ceb": <String>[
          "Gibug-aton sa karga sa salog.",
          "Patindog nga gilay-on gikan sa waterline hangtod sa ibabaw nga rim sa hull.",
          "Kapaspason sa sakayan.",
          "Kabaga sa bamboo outriggers.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-3-q-2",
      prompts: <String, String>{
        "en":
            "Which parameter in a simulation directly controls how much fluid a digital boat model pushes aside?",
        "tl":
            "Aling parameter sa simulation ang direktang kumokontrol sa dami ng fluid na itinutulak palayo ng digital boat?",
        "ceb":
            "Unsang parameter sa simulation ang direktang mokontrol sa gidaghanon sa fluid nga itulod sa digital boat?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Hull Color parameter",
          "Hull Enclosed Volume parameter",
          "Background Sound FX level",
          "Screen Brightness setting",
        ],
        "tl": <String>[
          "Hull Color.",
          "Hull Enclosed Volume.",
          "Background Sound FX.",
          "Screen Brightness.",
        ],
        "ceb": <String>[
          "Hull Color.",
          "Hull Enclosed Volume.",
          "Background Sound FX.",
          "Screen Brightness.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-3-q-3",
      prompts: <String, String>{
        "en":
            "During a group presentation, what is the best way to demonstrate confidence?",
        "tl": "Paano maipakikita ang kumpiyansa sa group presentation?",
        "ceb": "Unsaon pagpakita og kumpiyansa sa group presentation?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Reading word-for-word from a paper without making eye contact.",
          "Speaking clearly, explaining test data with evidence, and demonstrating how modifications improved the model.",
          "Letting one teammate speak while everyone else walks away.",
          "Claims that no test trials were needed because the model was perfect.",
        ],
        "tl": <String>[
          "Basahin ang papel nang walang eye contact.",
          "Magsalita nang malinaw, magpaliwanag gamit ang test data at ebidensiya, at ipakita kung paano napahusay ng pagbabago ang modelo.",
          "Isang miyembro lang ang magsalita.",
          "Sabihing hindi kailangan ang trials dahil perpekto ang modelo.",
        ],
        "ceb": <String>[
          "Basahon ang papel nga walay eye contact.",
          "Mosulti og klaro, mopasabot gamit ang test data ug ebidensiya, ug ipakita giunsa pagpaayo sa kausaban ang modelo.",
          "Usa ra ka kauban ang mosulti.",
          "Moingon nga dili kinahanglan ang trials kay perpekto ang modelo.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-3-q-4",
      prompts: <String, String>{
        "en":
            "Why does adding excessive solid weight to the floor of an empty boat decrease its remaining cargo capacity?",
        "tl":
            "Bakit nababawasan ang natitirang cargo capacity kapag nagdagdag ng sobrang solid weight sa ilalim ng walang-kargang bangka?",
        "ceb":
            "Nganong mokunhod ang nahibiling cargo capacity kon dugangan og sobra nga solid weight ang ilawom sa walay-kargang sakayan?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Dead weight consumes part of the total available buoyant force (F_b) before any cargo is added.",
          "Solid weight increases the volume of the water in the ocean.",
          "Dead weight causes the air pressure above the boat to double.",
          "Dead weight transforms water into a solid surface.",
        ],
        "tl": <String>[
          "Nauubos ng dead weight ang bahagi ng kabuuang buoyant force bago pa maglagay ng karga.",
          "Dinadagdagan nito ang volume ng karagatan.",
          "Dinodoble nito ang air pressure.",
          "Ginagawang solid ang tubig.",
        ],
        "ceb": <String>[
          "Ang dead weight mogamit sa bahin sa total buoyant force sa wala pa ibutang ang karga.",
          "Modugang kini sa volume sa dagat.",
          "Modoble ang air pressure.",
          "Himoon nga solid ang tubig.",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s8-own-set-3-q-5",
      prompts: <String, String>{
        "en":
            "How does uploading photo evidence of a modified model enhance scientific record-keeping?",
        "tl":
            "Paano nakatutulong ang pag-upload ng larawan ng binagong modelo sa scientific record-keeping?",
        "ceb":
            "Sa unsang paagi makatabang ang pag-upload og litrato sa giusab nga modelo sa scientific record-keeping?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "It proves that the student owns a digital camera.",
          "It provides visual verification of structural modifications made between baseline and retest trials.",
          "It automatically increases the physical boat's buoyancy.",
          "It replaces the need to measure coin mass entirely.",
        ],
        "tl": <String>[
          "Pinatutunayan lang na may camera ang mag-aaral.",
          "Nagbibigay ito ng visual proof ng structural changes sa pagitan ng baseline at retest.",
          "Awtomatiko nitong pinapataas ang buoyancy.",
          "Pinapalitan nito ang pagsukat ng mass ng barya.",
        ],
        "ceb": <String>[
          "Nagpamatuod lang nga naay camera ang estudyante.",
          "Naghatag kini og visual proof sa structural changes tali sa baseline ug retest.",
          "Awtomatikong modako ang buoyancy.",
          "Mopuli kini sa pagsukod sa mass sa sensilyo.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-3-q-6",
      prompts: <String, String>{
        "en":
            "A foil boat with a shallow base holding 5 coins collapses in the center because the base material is too thin. Which modification fixes both structural bending and payload capacity?",
        "tl":
            "Bumagsak sa gitna ang manipis na base ng foil boat na may 5 barya. Anong pagbabago ang makapagpapatibay sa base at makapagpapataas ng kapasidad?",
        "ceb":
            "Natumpag sa tunga ang nipis nga base sa foil boat nga adunay 5 ka sensilyo. Unsang kausaban ang makapalig-on sa base ug makadugang sa payload capacity?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Double-folding the foil base for strength while widening base dimensions and raising side walls.",
          "Punching small holes in the bottom to relieve water pressure.",
          "Adding 10 more coins directly onto the weak center.",
          "Reducing the boat length to 1 centimeter.",
        ],
        "tl": <String>[
          "Tupiin nang doble ang foil base, palaparin ang base, at itaas ang side walls.",
          "Butasan ang ilalim.",
          "Maglagay agad ng 10 barya sa mahinang gitna.",
          "Paikliin sa 1 cm ang bangka.",
        ],
        "ceb": <String>[
          "Pil-on og doble ang foil base, palapdon ang base, ug ipataas ang side walls.",
          "Buhatan og lungag ang ilawom.",
          "Dugangan dayon og 10 ka sensilyo ang huyang nga tunga.",
          "Pahubsanon ang sakayan ngadto sa 1 cm.",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s8-own-set-3-q-7",
      prompts: <String, String>{
        "en":
            "An experimenter compares two floating models made of equal foil mass (10 grams each):\nModel 1: Shaped into a tight solid foil ball.\nModel 2: Folded into a wide, open rectangular boat hull.\nModel 1 sinks immediately, while Model 2 carries 15 coins. Why do these two identical masses behave differently?",
        "tl":
            "Parehong 10 g ang foil. Model 1 ay ginawang masikip na solid ball; Model 2 ay ginawang malapad at bukas na rectangular boat. Lumubog ang Model 1 ngunit nakapagdala ng 15 barya ang Model 2. Bakit?",
        "ceb":
            "Parehong 10 g ang foil. Ang Model 1 gihimong hugot nga solid ball; ang Model 2 gihimong lapad ug bukas nga rectangular boat hull. Mounlod ang Model 1 apan nakadala og 15 ka sensilyo ang Model 2. Nganong lahi ang ilang lihok?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Model 1 has a higher gravitational acceleration constant than Model 2.",
          "Model 2 encloses a large air volume, displacing more water and generating F_b > F_g.",
          "Model 1 experiences zero gravity underwater.",
          "Foil loses mass when unfolded into a boat shape.",
        ],
        "tl": <String>[
          "Mas mataas ang gravitational acceleration ng Model 1.",
          "Mas malaking air volume ang napapaloob sa Model 2 kaya mas maraming tubig ang nadidisplace at mas malaki ang buoyancy.",
          "Walang gravity ang Model 1.",
          "Nawalan ng mass ang foil nang tiklupin.",
        ],
        "ceb": <String>[
          "Mas taas ang gravitational acceleration sa Model 1.",
          "Mas dako ang air volume nga nasulod sa Model 2, busa mas daghang tubig ang na-displace ug mas dako ang buoyancy.",
          "Walay gravity ang Model 1.",
          "Nawad-an og mass ang foil sa dihang gibuklad.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-3-q-8",
      prompts: <String, String>{
        "en":
            "Review the following student trial notes:\n\"Baseline hull held 8 coins before water overflowed over the low front rim. After increasing front rim height by 2 cm, retest hull held 18 coins.\"\nWhat percentage improvement in payload capacity did this modification achieve?",
        "tl":
            "Ang baseline hull ay nakapagdala ng 8 barya bago umapaw ang tubig sa mababang unahang rim. Matapos itaas ng 2 cm ang front rim, nakapagdala ito ng 18 barya. Ano ang porsiyento ng pagtaas ng payload capacity?",
        "ceb":
            "Nakadala og 8 ka sensilyo ang baseline hull sa dili pa moawas ang tubig sa ubos nga atubangang rim. Human ipataas og 2 cm ang front rim, nakadala kini og 18 ka sensilyo. Pila ka porsiyento ang pag-uswag sa payload capacity?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "25%",
          "125%",
          "50%",
          "200%",
        ],
        "tl": <String>[
          "100%.",
          "125%.",
          "150%.",
          "225%.",
        ],
        "ceb": <String>[
          "100%.",
          "125%.",
          "150%.",
          "225%.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-3-q-9",
      prompts: <String, String>{
        "en":
            "A student team presents a boat model that holds 30 coins, but during testing, water leaked into the hull through unsealed corner folds. They claim: \"Our design needs no modifications because 30 coins is a high score.\" Evaluate this statement from an engineering perspective.",
        "tl":
            "Nakapagdala ng 30 barya ang modelo ngunit tumatagas ang tubig sa hindi selyadong sulok. Tama bang sabihing hindi na ito kailangang baguhin?",
        "ceb":
            "Nakadala og 30 ka sensilyo ang modelo apan nagtulo ang tubig sa wala ma-seal nga mga eskina. Sakto ba nga moingon nga dili na kini kinahanglan usbon?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Correct; high cargo count overrides water leakage issues.",
          "Incorrect; unsealed leaks represent a critical failure mode that will cause catastrophic sinking over longer time periods.",
          "Correct; water inside a hull increases buoyant force over time.",
          "Incorrect; any boat holding over 10 coins must be disqualified.",
        ],
        "tl": <String>[
          "Tama; mas mahalaga ang dami ng karga kaysa tagas.",
          "Mali; kritikal na failure ang tagas at maaari itong magdulot ng tuluyang paglubog.",
          "Tama; pinapataas ng tubig sa loob ang buoyancy.",
          "Mali; bawal ang bangkang may higit 10 barya.",
        ],
        "ceb": <String>[
          "Sakto; mas importante ang karga kaysa tagas.",
          "Sayop; kritikal nga kapakyasan ang tagas ug mahimong hinungdan sa hingpit nga paglunod.",
          "Sakto; ang tubig sa sulod modugang sa buoyancy.",
          "Sayop; dili pwede ang sakayan nga sobra sa 10 ka sensilyo.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-3-q-10",
      prompts: <String, String>{
        "en":
            "You are designing a vessel to navigate high river currents carrying heavy food crates. Which set of evidence-based parameters should you input into your design?",
        "tl":
            "Anong parameters ang dapat gamitin sa bangkang tatawid sa malakas na agos ng ilog habang may mabibigat na food crates?",
        "ceb":
            "Unsang parameters ang gamiton sa sakayan nga moagi sa kusog nga suba nga nagdala og bug-at nga food crates?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "High mass empty hull, zero freeboard rim, no outriggers.",
          "Lightweight high-volume hull, elevated freeboard rims, and wide bamboo outriggers (katyig).",
          "Narrow deep keel, no enclosed volume, heavy iron top.",
          "Flat sheet of foil with no raised walls or outriggers.",
        ],
        "tl": <String>[
          "Mabigat na empty hull, walang freeboard, walang outriggers.",
          "Magaan ngunit mataas ang volume na hull, mataas na freeboard rims, at malalapad na bamboo outriggers (katyig).",
          "Makitid na keel, walang enclosed volume, at mabigat na iron top.",
          "Patag na foil na walang walls o outriggers.",
        ],
        "ceb": <String>[
          "Bug-at nga empty hull, walay freeboard, walay outriggers.",
          "Gaan apan dako og volume nga hull, taas nga freeboard rims, ug lapad nga bamboo outriggers (katyig).",
          "Hiktin nga keel, walay enclosed volume, ug bug-at nga iron top.",
          "Patag nga foil nga walay walls o outriggers.",
        ],
      },
      answer: 1,
    ),
  ],
  <QuizItem>[
    QuizItem(
      id: "s8-own-set-4-q-1",
      prompts: <String, String>{
        "en":
            "In the formula for net vertical force F_net = F_b − F_g, what happens when F_g becomes greater than F_b?",
        "tl":
            "Sa formula ng net vertical force, ano ang mangyayari kapag mas malaki ang isang puwersa kaysa sa katapat nitong puwersa?",
        "ceb":
            "Sa formula sa net vertical force, unsay mahitabo kon mas dako ang usa ka puwersa kaysa sa katugbang niini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The vessel rises higher above the water.",
          "The vessel sinks downward.",
          "The vessel accelerates sideways.",
          "The fluid turns into water vapor.",
        ],
        "tl": <String>[
          "Aangat ang bangka.",
          "Lulubog ang bangka.",
          "Bibilis ito patagilid.",
          "Magiging singaw ang fluid.",
        ],
        "ceb": <String>[
          "Mosaka ang sakayan.",
          "Mounlod ang sakayan.",
          "Mopaspas kini paingon sa kilid.",
          "Mahimong alisngaw ang fluid.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-4-q-2",
      prompts: <String, String>{
        "en":
            "What specific hazard is reduced when outriggers (katyig) are attached to a narrow hull?",
        "tl":
            "Anong panganib ang nababawasan kapag nilagyan ng outriggers (katyig) ang makitid na hull?",
        "ceb":
            "Unsang peligro ang maminusan kon butangan og outriggers (katyig) ang hiktin nga hull?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Water evaporation",
          "Sideways roll tipping and capsizing",
          "Direct sunlight exposure",
          "Rusting of plastic materials",
        ],
        "tl": <String>[
          "Pagsingaw ng tubig.",
          "Pagtagilid patagilid at capsizing.",
          "Sikat ng araw.",
          "Pagkakalawang ng plastic.",
        ],
        "ceb": <String>[
          "Pagsingaw sa tubig.",
          "Pagtagilid ug capsizing.",
          "Sidlak sa adlaw.",
          "Pagkaguba sa plastic tungod sa taya.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-4-q-3",
      prompts: <String, String>{
        "en":
            "Which tab in the BEACON app provides the core physics theory about mass, volume, and modifications before taking the quiz?",
        "tl":
            "Aling tab sa BEACON app ang naglalaman ng pangunahing teorya tungkol sa mass, volume, at modifications bago mag-quiz?",
        "ceb":
            "Unsang tab sa BEACON app ang adunay importanteng theory sa mass, volume, ug modifications sa dili pa mo-quiz?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Quiz Tab",
          "Concept Tab",
          "Profile Screen",
          "App Settings",
        ],
        "tl": <String>[
          "Quiz Tab.",
          "Concept Tab.",
          "Profile Screen.",
          "App Settings.",
        ],
        "ceb": <String>[
          "Quiz Tab.",
          "Concept Tab.",
          "Profile Screen.",
          "App Settings.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-4-q-4",
      prompts: <String, String>{
        "en":
            "Why does placing cargo evenly across the floor of a boat prevent early capsizing?",
        "tl":
            "Bakit nakaiiwas sa maagang pagtumba ang pantay na paglalagay ng karga sa sahig ng bangka?",
        "ceb":
            "Nganong makapugong sa sayong pagtumba ang patas nga pagbutang sa karga sa salog sa sakayan?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Even distribution keeps the center of mass centered, maintaining an upright balance position.",
          "Even distribution decreases the total weight of the cargo.",
          "Uneven distribution increases the density of the ocean water.",
          "Centered cargo causes buoyant force to double automatically.",
        ],
        "tl": <String>[
          "Nananatiling nasa gitna ang center of mass kaya balanse at tuwid ang bangka.",
          "Nababawasan ang kabuuang bigat ng karga.",
          "Tumataas ang density ng tubig-dagat.",
          "Kusang dumodoble ang buoyant force.",
        ],
        "ceb": <String>[
          "Magpabiling naa sa tunga ang center of mass, busa balanse ug tul-id ang sakayan.",
          "Mokunhod ang total weight sa karga.",
          "Modako ang density sa tubig-dagat.",
          "Awtomatikong modoble ang buoyant force.",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s8-own-set-4-q-5",
      prompts: <String, String>{
        "en":
            "What does an open-minded response to constructive peer feedback demonstrate?",
        "tl":
            "Ano ang ipinakikita ng bukas na pagtanggap sa constructive peer feedback?",
        "ceb":
            "Unsay gipakita sa bukas nga pagdawat sa constructive peer feedback?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Lack of confidence in scientific ideas.",
          "Professionalism, responsibility, and commitment to iterative engineering improvement.",
          "Willingness to let peers write your lab report.",
          "Failure to understand basic physics concepts.",
        ],
        "tl": <String>[
          "Kawalan ng kumpiyansa.",
          "Professionalism, responsibilidad, at hangaring patuloy na pahusayin ang engineering design.",
          "Pagpapagawa ng lab report sa kaklase.",
          "Hindi pag-unawa sa physics.",
        ],
        "ceb": <String>[
          "Kakulang sa kumpiyansa.",
          "Professionalism, responsibilidad, ug tinguha sa padayon nga pagpaayo sa engineering design.",
          "Pagpabuhat sa lab report sa uban.",
          "Dili pagsabot sa physics.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-4-q-6",
      prompts: <String, String>{
        "en":
            "A student tests a boat model in freshwater and it floats with a 5 mm freeboard margin. When placed into saltwater (which is denser than freshwater), what will happen to the freeboard margin under the same cargo load?",
        "tl":
            "May 5 mm freeboard ang bangka sa freshwater. Kapag inilipat sa mas dense na saltwater na pareho ang karga, ano ang mangyayari sa freeboard?",
        "ceb":
            "Adunay 5 mm freeboard ang sakayan sa freshwater. Kon ibalhin sa mas dense nga saltwater nga pareho ang karga, unsay mahitabo sa freeboard?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Freeboard will decrease because salt adds weight to the boat.",
          "Freeboard will increase because denser saltwater provides a greater buoyant force per unit volume displaced.",
          "Freeboard will stay exactly the same.",
          "The boat will instantly dissolve in salt water.",
        ],
        "tl": <String>[
          "Bababa dahil dinadagdagan ng asin ang bigat ng bangka.",
          "Tataas dahil mas malaking buoyant force ang naibibigay ng mas dense na saltwater sa bawat volume na nadidisplace.",
          "Mananatiling eksaktong pareho.",
          "Matutunaw ang bangka.",
        ],
        "ceb": <String>[
          "Mokunhod kay gidugangan og gibug-aton sa asin ang sakayan.",
          "Modako kay ang mas dense nga saltwater mohatag og mas dakong buoyant force sa matag volume nga na-displace.",
          "Pareho gayod.",
          "Matunaw dayon ang sakayan.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-4-q-7",
      prompts: <String, String>{
        "en":
            "An engineer analyzes two test logs for a flood rescue boat:\nLog A: Base area = 100 cm², Wall height = 2 cm → Holds 200 g\nLog B: Base area = 100 cm², Wall height = 5 cm → Holds 500 g\nWhat is the exact mathematical relationship demonstrated between wall height (enclosed volume) and payload capacity?",
        "tl":
            "Ipinaghahambing ang dalawang trial log ng bangkang pang-rescue. Ano ang ipinakikitang ugnayan ng wall height/enclosed volume at payload capacity?",
        "ceb":
            "Kon itandi ang duha ka trial log sa rescue boat, unsang relasyon ang gipakita tali sa wall height/enclosed volume ug payload capacity?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Payload capacity is inversely proportional to wall height.",
          "Payload capacity increases linearly with enclosed volume created by taller wall height.",
          "Wall height has zero influence on total floating payload.",
          "Taller walls decrease the displacement volume of the boat.",
        ],
        "tl": <String>[
          "Kabaligtaran ang ugnayan.",
          "Tumataas ang payload capacity kasabay ng pagtaas ng enclosed volume na dulot ng mas mataas na walls.",
          "Walang epekto ang wall height.",
          "Binabawasan ng mas mataas na walls ang displacement volume.",
        ],
        "ceb": <String>[
          "Baliskad ang relasyon.",
          "Modako ang payload capacity samtang modako ang enclosed volume tungod sa mas taas nga walls.",
          "Walay epekto ang wall height.",
          "Mokunhod ang displacement volume kon taas ang walls.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-4-q-8",
      prompts: <String, String>{
        "en":
            "During a game challenge, a student notices their boat capsizes whenever a 3-meter wave hits from the side. Which combination of game adjustments fixes this issue without reducing cargo load?",
        "tl":
            "Laging tumataob ang bangka kapag tinatamaan ng alon sa tagiliran. Anong kombinasyon ng adjustment ang makatutulong nang hindi binabawasan ang karga?",
        "ceb":
            "Kanunay matumba ang sakayan kon maigo sa balod gikan sa kilid. Unsang kombinasyon sa adjustment ang makatabang nga dili pakunhoran ang karga?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Lowering rim height and narrowing outriggers.",
          "Widening outrigger span (katyig) and expanding hull volume base.",
          "Removing outriggers completely and adding cargo to one side.",
          "Turning off the hull volume slider entirely.",
        ],
        "tl": <String>[
          "Ibaba ang rim at paliitin ang outriggers.",
          "Palawakin ang pagitan ng outriggers (katyig) at palakihin ang hull base volume.",
          "Alisin ang outriggers at ilagay ang karga sa isang panig.",
          "Patayin ang hull volume slider.",
        ],
        "ceb": <String>[
          "Ipaubos ang rim ug pahiktinon ang outriggers.",
          "Palapdon ang gilay-on sa outriggers (katyig) ug dugangan ang hull base volume.",
          "Tangtangon ang outriggers ug ibutang ang karga sa usa ka kilid.",
          "I-off ang hull volume slider.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-4-q-9",
      prompts: <String, String>{
        "en":
            "During a class critique, a group argues that their model sank because \"the coins were too heavy for physics to work.\" How should this argument be evaluated?",
        "tl":
            "Sinabi ng grupo na lumubog ang bangka dahil “masyadong mabigat ang mga barya para gumana ang physics.” Paano susuriin ang paliwanag?",
        "ceb":
            "Miingon ang grupo nga nalunod ang sakayan kay “bug-at ra kaayo ang sensilyo para molihok ang physics.” Unsaon pagsusi niini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Valid; gravity stops working when objects exceed 50 grams.",
          "Invalid; physics principles always apply; the model sank because its enclosed volume was insufficient to generate a buoyant force equal to the total weight.",
          "Valid; coins possess anti-buoyancy properties in water.",
          "Invalid; the team should have used paper clips instead of coins.",
        ],
        "tl": <String>[
          "Tama; humihinto ang gravity lampas 50 g.",
          "Mali; laging umiiral ang physics; kulang ang enclosed volume upang makalikha ng buoyant force na katumbas ng kabuuang bigat.",
          "Tama; may anti-buoyancy ang mga barya.",
          "Mali; paper clips dapat ang ginamit.",
        ],
        "ceb": <String>[
          "Sakto; mohunong ang gravity kon molapas sa 50 g.",
          "Sayop; kanunayng magamit ang physics; kulang ang enclosed volume aron makahimo og buoyant force nga katumbas sa total weight.",
          "Sakto; adunay anti-buoyancy ang sensilyo.",
          "Sayop; paper clips unta ang gamiton.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-4-q-10",
      prompts: <String, String>{
        "en":
            "Your lab team is preparing for the final presentation. You have raw data showing baseline capacity (4 coins) and modified capacity (16 coins). How should you present this in your report to demonstrate clear scientific evidence?",
        "tl":
            "May datos na 4 na barya ang baseline capacity at 16 ang modified capacity. Paano ito ilalahad bilang malinaw na scientific evidence?",
        "ceb":
            "Adunay datos nga 4 ka sensilyo ang baseline capacity ug 16 ang modified capacity. Unsaon pagpresentar niini isip klarong scientific evidence?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Show only the photo of 16 coins and claim the boat never failed.",
          "Display a comparison table showing Baseline vs. Modified parameters, calculate the 300% capacity increase, and explain how expanding hull volume achieved this result.",
          "Omit all numbers and describe the boat as \"very good.\"",
          "Present data from another group's successful boat instead of your own.",
        ],
        "tl": <String>[
          "Ipakita lang ang larawan ng 16 barya at sabihing hindi pumalya.",
          "Magpakita ng comparison table ng baseline at modified parameters, kalkulahin ang pagtaas ng capacity, at ipaliwanag ang epekto ng pagpapalawak ng hull volume.",
          "Alisin ang lahat ng numero.",
          "Gamitin ang datos ng ibang grupo.",
        ],
        "ceb": <String>[
          "Ipakita lang ang litrato sa 16 ka sensilyo ug moingon nga wala mapakyas.",
          "Magpakita og comparison table sa baseline ug modified parameters, kuwentahon ang pag-uswag sa capacity, ug ipasabot ang epekto sa pagpalapad sa hull volume.",
          "Tangtangon ang tanang numero.",
          "Gamita ang datos sa laing grupo.",
        ],
      },
      answer: 1,
    ),
  ],
  <QuizItem>[
    QuizItem(
      id: "s8-own-set-5-q-1",
      prompts: <String, String>{
        "en": "What force acts downward on a floating vessel model?",
        "tl": "Anong puwersa ang kumikilos pababa sa floating vessel model?",
        "ceb": "Unsang puwersa ang molihok paubos sa floating vessel model?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Buoyant force (F_b)",
          "Gravitational force (F_g)",
          "Magnetic force (F_m)",
          "Electrostatic force (F_e)",
        ],
        "tl": <String>[
          "Buoyant force.",
          "Gravitational force.",
          "Magnetic force.",
          "Electrostatic force.",
        ],
        "ceb": <String>[
          "Buoyant force.",
          "Gravitational force.",
          "Magnetic force.",
          "Electrostatic force.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-5-q-2",
      prompts: <String, String>{
        "en":
            "What upward force exerted by a fluid opposes the weight of a immersed object?",
        "tl":
            "Anong puwersang pataas mula sa fluid ang sumasalungat sa bigat ng nakalubog na bagay?",
        "ceb":
            "Unsang puwersa nga pataas gikan sa fluid ang mosukol sa gibug-aton sa nalubog nga butang?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Friction force",
          "Buoyant force",
          "Surface tension alone",
          "Drag force",
        ],
        "tl": <String>[
          "Friction force.",
          "Buoyant force.",
          "Surface tension lamang.",
          "Drag force.",
        ],
        "ceb": <String>[
          "Friction force.",
          "Buoyant force.",
          "Surface tension lamang.",
          "Drag force.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-5-q-3",
      prompts: <String, String>{
        "en":
            "What metric is calculated when you divide total cargo capacity increase by the baseline cargo capacity?",
        "tl":
            "Anong metric ang nakukuha kapag hinati ang kabuuang pagtaas ng cargo capacity sa baseline cargo capacity?",
        "ceb":
            "Unsang metric ang makuha kon bahinon ang total increase sa cargo capacity sa baseline cargo capacity?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Volume displacement index",
          "Percentage improvement in load capacity",
          "Fluid density factor",
          "Freeboard stability constant",
        ],
        "tl": <String>[
          "Volume displacement index.",
          "Percentage improvement in load capacity.",
          "Fluid density factor.",
          "Freeboard stability constant.",
        ],
        "ceb": <String>[
          "Volume displacement index.",
          "Percentage improvement in load capacity.",
          "Fluid density factor.",
          "Freeboard stability constant.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-5-q-4",
      prompts: <String, String>{
        "en":
            "Why does a hollow boat float while a solid block of the same material and weight might sink?",
        "tl":
            "Bakit lumulutang ang hollow boat samantalang maaaring lumubog ang solid block na gawa sa parehong materyal at may parehong bigat?",
        "ceb":
            "Nganong molutaw ang hollow boat samtang mahimong mounlod ang solid block nga pareho og materyal ug gibug-aton?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The hollow boat encloses empty air space, giving it a much larger overall volume and displacing more fluid.",
          "The solid block is affected by double gravity.",
          "Air inside the boat actively pulls the boat upward into the sky.",
          "Water refuses to touch hollow objects.",
        ],
        "tl": <String>[
          "May nakapaloob na espasyo ng hangin ang hollow boat kaya mas malaki ang kabuuang volume at mas maraming fluid ang nadidisplace.",
          "Doble ang gravity sa solid block.",
          "Hinihila pataas ng hangin ang bangka.",
          "Hindi nababasa ang hollow objects.",
        ],
        "ceb": <String>[
          "Adunay bakanteng air space ang hollow boat, busa mas dako ang kinatibuk-ang volume ug mas daghang fluid ang ma-displace.",
          "Dobli ang gravity sa solid block.",
          "Gibira pataas sa hangin ang sakayan.",
          "Dili mabasa ang hollow objects.",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s8-own-set-5-q-5",
      prompts: <String, String>{
        "en":
            "How does effective teamwork improve safety during physical model testing in a water tub?",
        "tl":
            "Paano napapahusay ng teamwork ang kaligtasan habang sinusubukan ang modelo sa water tub?",
        "ceb":
            "Sa unsang paagi mapaayo sa teamwork ang safety samtang sulayan ang modelo sa water tub?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Members can take turns throwing water at each other.",
          "Responsibilities like holding the vessel, placing weights gently, and drying spills are managed systematically.",
          "Team members can ignore the lab guidelines completely.",
          "It ensures that testing happens without using any water.",
        ],
        "tl": <String>[
          "Naghahagisan ng tubig ang mga miyembro.",
          "Maayos na pinaghahatian ang paghawak sa bangka, maingat na paglalagay ng weights, at pagpapatuyo ng natapong tubig.",
          "Binabalewala ang lab guidelines.",
          "Hindi gumagamit ng tubig.",
        ],
        "ceb": <String>[
          "Magbunalay og tubig ang mga miyembro.",
          "Organisado nga bahinon ang responsibilidad sa paghawid sa sakayan, hinay nga pagbutang sa weights, ug pagpahid sa natagak nga tubig.",
          "Balewalaon ang lab guidelines.",
          "Dili mogamit og tubig.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-5-q-6",
      prompts: <String, String>{
        "en":
            "A student needs to transport 30 metal washers across a water basin. Their initial vessel holds 15 washers before sinking. What specific modification to the vessel's base area will allow it to carry all 30 washers?",
        "tl":
            "Kailangang magdala ng 30 metal washers ang mag-aaral. 15 lamang ang kaya ng unang bangka. Anong pagbabago sa base ang makatutulong?",
        "ceb":
            "Kinahanglan magdala ang estudyante og 30 metal washers. 15 ra ang madala sa unang sakayan. Unsang kausaban sa base ang makatabang?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Reduce base area by half.",
          "At least double the enclosed base area (or total displacement volume) while keeping empty hull mass low.",
          "Make the base pointed like a needle.",
          "Paint the base green.",
        ],
        "tl": <String>[
          "Hatiin sa dalawa ang base area.",
          "Kahit doblehin ang enclosed base area o total displacement volume habang pinananatiling mababa ang mass ng empty hull.",
          "Gawing matulis na parang karayom ang base.",
          "Pinturahan ng berde.",
        ],
        "ceb": <String>[
          "Tungaon ang base area.",
          "Labing menos doblehon ang enclosed base area o total displacement volume samtang gaan gihapon ang empty hull.",
          "Himoong talinis sama sa dagom ang base.",
          "Pintalan og berde.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-5-q-7",
      prompts: <String, String>{
        "en":
            "Examine the two design profiles below:\nProfile A: Wide flat base (200 cm²), low rims (1 cm), no outriggers.\nProfile B: Moderate base (120 cm²), high rims (4 cm), attached outriggers.\nWhich profile will perform better in a scenario with choppy waves and heavy cargo load?",
        "tl":
            "Profile A: malapad na flat base, mababang rims, walang outriggers. Profile B: katamtamang base, mataas na rims, may outriggers. Alin ang mas mahusay sa maalon na tubig at mabigat na karga?",
        "ceb":
            "Profile A: lapad nga patag nga base, ubos nga rims, walay outriggers. Profile B: kasarangang base, taas nga rims, adunay outriggers. Asa ang mas maayo sa balod-balod nga tubig ug bug-at nga karga?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Profile A: High volume, but low rims allow wave spillover.",
          "Profile B: High rims prevent wave spillover while outriggers provide roll stability under load.",
          "Profile A: Performs best in all conditions.",
          "Profile B: Sinks immediately due to outrigger weight.",
        ],
        "tl": <String>[
          "Profile A dahil mataas ang volume kahit mababa ang rim.",
          "Profile B dahil pinipigilan ng mataas na rims ang pag-apaw at nagbibigay ng roll stability ang outriggers.",
          "Profile A sa lahat ng kondisyon.",
          "Agad lulubog ang Profile B dahil sa bigat ng outriggers.",
        ],
        "ceb": <String>[
          "Profile A kay dako ang volume bisan ubos ang rims.",
          "Profile B kay pugngan sa taas nga rims ang pag-awas ug mohatag og roll stability ang outriggers.",
          "Profile A sa tanang kondisyon.",
          "Mounlod dayon ang Profile B tungod sa gibug-aton sa outriggers.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-5-q-8",
      prompts: <String, String>{
        "en":
            "In a testing trial, adding 5 grams to the center of a boat lowers the waterline by 2 mm. Adding 5 grams to the far left corner causes the left rim to submerge by 12 mm and take on water. What does this comparative trial data prove?",
        "tl":
            "Ang pagdagdag ng 5 g sa gitna ay nagpababa sa waterline; ang pagdagdag ng 5 g sa dulong kaliwang sulok ay nagpalubog sa kaliwang rim at nagpasok ng tubig. Ano ang pinatutunayan nito?",
        "ceb":
            "Ang pagdugang og 5 g sa tunga mipakanaug sa waterline; ang pagdugang og 5 g sa pinakawala nga eskina mipalubog sa left rim ug misulod ang tubig. Unsay gipamatuod niini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Off-center load placement creates localized tipping torques, requiring balance or outriggers to prevent rim submersion.",
          "Center load placement increases total mass more than corner load placement.",
          "The boat's total volume decreases when cargo is placed on the left.",
          "The mass of a coin changes depending on where it is placed inside a boat.",
        ],
        "tl": <String>[
          "Ang off-center load ay lumilikha ng localized tipping torque; kailangan ang balanse o outriggers upang maiwasan ang paglubog ng rim.",
          "Mas malaki ang total mass ng center load.",
          "Lumiit ang total volume kapag nasa kaliwa ang karga.",
          "Nagbabago ang mass ng barya depende sa puwesto.",
        ],
        "ceb": <String>[
          "Ang off-center load mohimo og localized tipping torque; kinahanglan ang balanse o outriggers aron dili malubog ang rim.",
          "Mas dako ang total mass sa center load.",
          "Mokunhod ang total volume kon naa sa wala ang karga.",
          "Mausab ang mass sa sensilyo depende sa nahimutangan.",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s8-own-set-5-q-9",
      prompts: <String, String>{
        "en":
            "A student group presents their model and claims: \"Our outriggers didn't help our boat float at all because they don't touch the floor of the boat.\" How should the teacher evaluate this statement based on outrigger mechanics?",
        "tl":
            "Sinabi ng grupo na walang naitulong ang outriggers dahil hindi ito dumidikit sa sahig ng bangka. Tama ba ito?",
        "ceb":
            "Miingon ang grupo nga walay natabang ang outriggers kay dili kini modapat sa salog sa sakayan. Sakto ba?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Correct; outriggers must be attached underneath the floor to work.",
          "Incorrect; outriggers extend outward from the sides to provide lateral moment arms that resist rolling, even if attached above the floor.",
          "Correct; outriggers are purely decorative traditional items with zero physics function.",
          "Incorrect; outriggers work by making the boat heavier so it sinks faster.",
        ],
        "tl": <String>[
          "Tama; dapat nasa ilalim ng sahig ang outriggers.",
          "Mali; nakausli ang outriggers sa gilid at nagbibigay ng lateral moment arms na pumipigil sa pag-roll kahit nakakabit ang mga ito sa itaas ng sahig.",
          "Tama; dekorasyon lamang ang outriggers.",
          "Mali; pinapabigat ng outriggers ang bangka upang mas mabilis lumubog.",
        ],
        "ceb": <String>[
          "Sakto; kinahanglan naa sa ilawom sa salog ang outriggers.",
          "Sayop; mogawas ang outriggers sa kilid ug mohatag og lateral moment arms nga mosukol sa pag-roll bisan sa ibabaw sa salog kini nakataod.",
          "Sakto; dekorasyon ra ang outriggers.",
          "Sayop; gipabug-at sa outriggers ang sakayan aron mas paspas mounlod.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s8-own-set-5-q-10",
      prompts: <String, String>{
        "en":
            "You are tasked with presenting a final report on a model boat that failed 3 times before succeeding. How should you structure your presentation to demonstrate mastery of Session 8 objectives?",
        "tl":
            "Tatlong beses pumalya ang bangka bago nagtagumpay. Paano dapat ayusin ang final report upang maipakita ang pagkatuto sa Session 8?",
        "ceb":
            "Napakyas og tulo ka higayon ang bangka sa dili pa milampos. Unsaon paghan-ay sa final report aron mapakita ang nakat-onan sa Session 8?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Hide the 3 failure trials and pretend the boat worked on the first attempt.",
          "Chronologically present initial trial failures, analyze root causes (mass vs. volume), explain data-driven modifications made, and show final successful retest results.",
          "Blame team members for the first 3 failures and showcase only the final photo.",
          "Present only theoretical equations without referencing any actual trial data.",
        ],
        "tl": <String>[
          "Itago ang tatlong failure at sabihing nagtagumpay agad.",
          "Ilahad ayon sa pagkakasunod ang mga unang failure, suriin ang sanhi (mass laban sa volume), ipaliwanag ang mga pagbabagong batay sa datos, at ipakita ang matagumpay na retest.",
          "Sisihin ang mga miyembro at ipakita lang ang huling larawan.",
          "Ipakita lang ang equations at walang aktuwal na datos.",
        ],
        "ceb": <String>[
          "Itago ang tulo ka kapakyasan ug magpakaaron-ingnon nga milampos sa unang pagsulay.",
          "Ipresentar sa husto nga han-ay ang unang mga kapakyasan, susihon ang hinungdan (mass batok sa volume), ipasabot ang mga kausaban nga gibase sa datos, ug ipakita ang malampusong retest.",
          "Basolon ang mga kauban ug ipakita lang ang kataposang litrato.",
          "Ipresentar lang ang theoretical equations nga walay aktuwal nga trial data.",
        ],
      },
      answer: 1,
    ),
  ],
];

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _languageKey = 'session8_quiz_language';
  static const _scoresKey = 'session8_quiz_best_scores';
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int? setNumber;
  int questionIndex = 0;
  int score = 0;
  int unlockedSet = 1;
  int? selectedChoice;
  bool submitted = false;
  bool finished = false;
  bool savingAttempt = false;
  List<Map<String, Object?>> answers = <Map<String, Object?>>[];
  List<int> bestScores = List<int>.filled(5, 0);
  String quizLanguage = 'en';

  QuizItem get current => quizSets[setNumber! - 1][questionIndex];
  List<String> get currentChoices => current.choices(quizLanguage);

  String _label(String english, String tagalog, String bisaya) =>
      quizLanguage == 'tl'
          ? tagalog
          : quizLanguage == 'ceb'
              ? bisaya
              : english;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final savedLanguage = await _prefs.getString(_languageKey);
    final savedScores = await _prefs.getStringList(_scoresKey);
    final scores = List<int>.filled(5, 0);
    if (savedScores != null) {
      for (var i = 0; i < savedScores.length && i < scores.length; i++) {
        scores[i] = int.tryParse(savedScores[i])?.clamp(0, 10) ?? 0;
      }
    }
    var available = 1;
    while (available < 5 && scores[available - 1] >= 8) {
      available++;
    }
    if (!mounted) return;
    setState(() {
      bestScores = scores;
      unlockedSet = available;
      quizLanguage = const {'en', 'tl', 'ceb'}.contains(savedLanguage)
          ? savedLanguage!
          : (widget.state.languageCode == 'tl' ? 'tl' : 'en');
    });
  }

  Future<void> _setLanguage(String language) async {
    setState(() => quizLanguage = language);
    await _prefs.setString(_languageKey, language);
    if (mounted) Navigator.of(context).maybePop();
  }

  void _startSet(int number) {
    widget.audio.effect('tap');
    setState(() {
      setNumber = number;
      questionIndex = 0;
      score = 0;
      selectedChoice = null;
      submitted = false;
      finished = false;
      savingAttempt = false;
      answers = <Map<String, Object?>>[];
    });
  }

  void _submit() {
    if (selectedChoice == null || submitted) return;
    final correct = selectedChoice == current.answer;
    answers.add(<String, Object?>{
      'question_index': questionIndex,
      'selected_choice_index': selectedChoice,
      'correct_choice_index': current.answer,
      'is_correct': correct,
    });
    setState(() {
      submitted = true;
      if (correct) score++;
    });
    widget.audio.effect(correct ? 'correct' : 'wrong');
  }

  Future<void> _next() async {
    if (!submitted || savingAttempt) return;
    if (questionIndex < 9) {
      setState(() {
        questionIndex++;
        selectedChoice = null;
        submitted = false;
      });
      return;
    }
    setState(() => savingAttempt = true);
    await widget.state.recordQuiz(
      setNumber!,
      score,
      10,
      enumeration: false,
      sessionNumber: 8,
      answers: answers,
    );
    if (score > bestScores[setNumber! - 1]) {
      bestScores[setNumber! - 1] = score;
      await _prefs.setStringList(
        _scoresKey,
        bestScores.map((value) => '$value').toList(),
      );
    }
    if (bestScores.every((value) => value >= 8)) {
      await SessionStageProgress.complete(8, 'own', state: widget.state);
    }
    if (mounted) {
      setState(() {
        var available = 1;
        while (available < 5 && bestScores[available - 1] >= 8) {
          available++;
        }
        unlockedSet = available;
        finished = true;
        savingAttempt = false;
      });
    }
  }

  void _back() {
    if (setNumber != null && !finished) return;
    widget.audio.effect('tap');
    if (setNumber != null) {
      setState(() => setNumber = null);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = !widget.state.lightMode;
    return PopScope(
      canPop: setNumber == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && finished) _back();
      },
      child: Scaffold(
        key: _scaffoldKey,
        endDrawer: _LanguageDrawer(
          dark: dark,
          selectedLanguage: quizLanguage,
          onSelected: _setLanguage,
        ),
        backgroundColor:
            dark ? const Color(0xFF03163D) : const Color(0xFFEAF7FF),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              dark
                  ? 'assets/images/dark_mode_background.png'
                  : 'assets/images/light_mode_background.png',
              fit: BoxFit.cover,
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: setNumber == null
                      ? _setPicker(dark)
                      : finished
                          ? _results(dark)
                          : _question(dark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _setPicker(bool dark) {
    const titles = [
      'Set 1',
      'Set 2',
      'Set 3',
      'Set 4',
      'Set 5',
    ];
    return ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
        children: [
          _QuizHeader(
            dark: dark,
            title: 'Quiz Sets',
            onBack: _back,
            trailing: _LanguageButton(
              dark: dark,
              language: quizLanguage,
              onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
            ),
          ),
          const SizedBox(height: 14),
          _ProgressPanel(unlocked: unlockedSet, dark: dark),
          const SizedBox(height: 20),
          for (var number = 1; number <= quizSets.length; number++) ...[
            _SetCard(
              number: number,
              title: titles[number - 1],
              previousScore: number == 1 ? 0 : bestScores[number - 2],
              unlocked: number <= unlockedSet,
              dark: dark,
              onTap: () => _startSet(number),
            ),
            const SizedBox(height: 16),
          ],
        ]);
  }

  Widget _question(bool dark) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
        children: [
          _QuizHeader(
            dark: dark,
            title: '${_label('Set', 'Set', 'Set')} $setNumber',
            subtitle:
                '${_label('Question', 'Tanong', 'Pangutana')} ${questionIndex + 1} ${_label('of', 'sa', 'sa')} 10',
            onBack: _back,
            backLocked: true,
            trailing: _ScoreBadge(score: score, dark: dark),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (questionIndex + 1) / 10,
              minHeight: 13,
              backgroundColor:
                  dark ? const Color(0xFF183864) : const Color(0xFFC8DFEE),
              color: const Color(0xFF16D6F0),
            ),
          ),
          const SizedBox(height: 22),
          _GlassPanel(
            dark: dark,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_label('QUESTION', 'TANONG', 'PANGUTANA')} ${questionIndex + 1}',
                  style: const TextStyle(
                    color: Color(0xFF0DBBD6),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  current.prompt(quizLanguage),
                  style: TextStyle(
                    color: dark ? Colors.white : const Color(0xFF061A5B),
                    fontSize: 24,
                    height: 1.25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < currentChoices.length; i++) ...[
            _AnswerChoice(
              letter: String.fromCharCode(65 + i),
              text: currentChoices[i],
              selected: selectedChoice == i,
              submitted: submitted,
              correct: i == current.answer,
              onTap:
                  submitted ? null : () => setState(() => selectedChoice = i),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          if (!submitted)
            _QuizActionButton(
              label: _label(
                  'SUBMIT ANSWER', 'ISUMITE ANG SAGOT', 'ISUMITE ANG TUBAG'),
              icon: Icons.check_rounded,
              onTap: selectedChoice == null ? null : _submit,
            )
          else ...[
            _GlassPanel(
              dark: dark,
              padding: const EdgeInsets.all(18),
              child: Row(children: [
                Icon(
                    selectedChoice == current.answer
                        ? Icons.check_circle
                        : Icons.info,
                    color: selectedChoice == current.answer
                        ? Colors.green
                        : Colors.orange,
                    size: 34),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(
                        selectedChoice == current.answer
                            ? _label('Correct!', 'Tama!', 'Sakto!')
                            : '${_label('Correct answer', 'Tamang sagot', 'Saktong tubag')}: ${String.fromCharCode(65 + current.answer)}',
                        style: const TextStyle(fontWeight: FontWeight.w700))),
              ]),
            ),
            const SizedBox(height: 14),
            _QuizActionButton(
              label: questionIndex == 9
                  ? _label('SEE RESULTS', 'TINGNAN ANG RESULTA',
                      'TAN-AWA ANG RESULTA')
                  : _label('NEXT QUESTION', 'SUNOD NA TANONG',
                      'SUNOD NGA PANGUTANA'),
              icon: Icons.arrow_forward_rounded,
              onTap: _next,
            ),
          ],
        ],
      );

  Widget _results(bool dark) =>
      ListView(padding: const EdgeInsets.fromLTRB(18, 14, 18, 30), children: [
        _QuizHeader(dark: dark, title: 'Quiz Results', onBack: _back),
        const SizedBox(height: 24),
        _GlassPanel(
          dark: dark,
          padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
          child: Column(children: [
            Image.asset(
              score >= 8
                  ? 'assets/images/session_star_icon.png'
                  : 'assets/images/quiz_progress_button.png',
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),
            Text('SET $setNumber COMPLETE',
                style: TextStyle(
                    color: dark
                        ? const Color(0xFF70EAFF)
                        : const Color(0xFF0877B5),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4)),
            Text('$score / 10',
                style: TextStyle(
                    color: dark ? Colors.white : const Color(0xFF061A5B),
                    fontSize: 64,
                    fontWeight: FontWeight.w900)),
            Text(
                score >= 8
                    ? (setNumber == quizSets.length
                        ? 'Excellent! You completed every quiz set.'
                        : 'Great work! The next set is unlocked.')
                    : _label(
                        'Try again. You need 8 correct answers to continue.',
                        'Subukan muli. Kailangan ng 8 tamang sagot upang magpatuloy.',
                        'Sulayi pag-usab. Kinahanglan og 8 ka saktong tubag aron makapadayon.',
                      ),
                textAlign: TextAlign.center),
            const SizedBox(height: 18),
            const SizedBox(height: 22),
            _QuizActionButton(
              label: score >= 8
                  ? (setNumber! < quizSets.length
                      ? _label('NEXT SET', 'SUNOD NA SET', 'SUNOD NGA SET')
                      : _label('FINISH', 'TAPUSIN', 'HUMANA'))
                  : _label(
                      'RETAKE WITH NEXT SET',
                      'UMULIT SA SUNOD NA SET',
                      'USBA SA SUNOD NGA SET',
                    ),
              icon: score >= 8
                  ? Icons.arrow_forward_rounded
                  : Icons.refresh_rounded,
              onTap: () {
                if (score >= 8 && setNumber == quizSets.length) {
                  setState(() => setNumber = null);
                  return;
                }
                _startSet(setNumber! % quizSets.length + 1);
              },
            ),
            TextButton(
                onPressed: () => setState(() => setNumber = null),
                child: Text('BACK TO ALL SETS',
                    style: TextStyle(
                        color: dark
                            ? const Color(0xFF70EAFF)
                            : const Color(0xFF075BB0),
                        fontWeight: FontWeight.w900))),
          ]),
        ),
      ]);
}

class _QuizHeader extends StatelessWidget {
  const _QuizHeader({
    required this.dark,
    required this.title,
    required this.onBack,
    this.subtitle,
    this.trailing,
    this.backLocked = false,
  });

  final bool dark;
  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final Widget? trailing;
  final bool backLocked;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 84,
        child: Row(
          children: [
            Semantics(
              button: true,
              enabled: !backLocked,
              label: backLocked
                  ? 'Back locked until all questions are answered'
                  : 'Back',
              child: InkWell(
                onTap: backLocked ? null : onBack,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Opacity(
                        opacity: backLocked ? .48 : 1,
                        child: Image.asset(
                          dark
                              ? 'assets/images/button_back.png'
                              : 'assets/images/light_button.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      if (backLocked)
                        Center(
                          child: Container(
                            width: 35,
                            height: 35,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: dark
                                  ? const Color(0xE60B2858)
                                  : const Color(0xE6FFFFFF),
                              border: Border.all(
                                color: const Color(0xFF18CDEB),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.lock_rounded,
                              color:
                                  dark ? Colors.white : const Color(0xFF123B72),
                              size: 22,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: dark ? Colors.white : const Color(0xFF061A5B),
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: dark
                            ? const Color(0xFF9EDCF4)
                            : const Color(0xFF315677),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.dark,
    required this.language,
    required this.onTap,
  });

  final bool dark;
  final String language;
  final VoidCallback onTap;

  String get languageName => switch (language) {
        'tl' => 'Tagalog',
        'ceb' => 'Bisaya',
        _ => 'English',
      };

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Language: $languageName',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            constraints: const BoxConstraints(minWidth: 136),
            padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
            decoration: BoxDecoration(
              color: dark ? const Color(0xF20A2A59) : const Color(0xF2E8FAFF),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFF13CDE9), width: 2),
              boxShadow: const [
                BoxShadow(color: Color(0x3300AEDD), blurRadius: 10),
              ],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Image.asset(
                'assets/images/Glossy globe with E, T, and B.png',
                width: 36,
                height: 36,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 6),
              Text(
                languageName,
                style: TextStyle(
                  color: dark ? Colors.white : const Color(0xFF09245F),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 3),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: dark ? const Color(0xFF62E8FF) : const Color(0xFF0875C9),
              ),
            ]),
          ),
        ),
      );
}

class _LanguageDrawer extends StatelessWidget {
  const _LanguageDrawer({
    required this.dark,
    required this.selectedLanguage,
    required this.onSelected,
  });

  final bool dark;
  final String selectedLanguage;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    const languages = <(String, String)>[
      ('en', 'English'),
      ('tl', 'Tagalog'),
      ('ceb', 'Bisaya'),
    ];
    return Drawer(
      width: MediaQuery.sizeOf(context).width.clamp(240, 310).toDouble(),
      backgroundColor: dark ? const Color(0xFF061B42) : const Color(0xFFF2FBFF),
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 18, 12),
            child: Text(
              'Language',
              style: TextStyle(
                color: dark ? Colors.white : const Color(0xFF071D5B),
                fontSize: 25,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          for (final entry in languages)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 22),
              selected: selectedLanguage == entry.$1,
              selectedTileColor:
                  dark ? const Color(0xFF123E71) : const Color(0xFFD7F5FF),
              title: Text(
                entry.$2,
                style: TextStyle(
                  color: dark ? Colors.white : const Color(0xFF09245F),
                  fontWeight: FontWeight.w700,
                ),
              ),
              trailing: selectedLanguage == entry.$1
                  ? const Icon(Icons.check_circle, color: Color(0xFF09C5E6))
                  : null,
              onTap: () => onSelected(entry.$1),
            ),
        ]),
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({required this.unlocked, required this.dark});
  final int unlocked;
  final bool dark;

  @override
  Widget build(BuildContext context) => _GlassPanel(
        dark: dark,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: Image.asset(
                    'assets/images/quiz_progress_button.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your Quiz Progress',
                          style: TextStyle(
                              color:
                                  dark ? Colors.white : const Color(0xFF061A5B),
                              fontSize: 23,
                              fontWeight: FontWeight.w900)),
                      Text('$unlocked of 5 Sets Available',
                          style: TextStyle(
                              color: dark
                                  ? const Color(0xFFB8D9F5)
                                  : const Color(0xFF263F5E),
                              fontSize: 17)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (var i = 1; i <= 5; i++) ...[
                  Expanded(
                    child: Container(
                      height: 17,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: i <= unlocked
                            ? const LinearGradient(colors: [
                                Color(0xFF14E4F2),
                                Color(0xFF0799E8),
                              ])
                            : null,
                        color: i <= unlocked
                            ? null
                            : dark
                                ? const Color(0xFF264666)
                                : const Color(0xFFC7DCE8),
                      ),
                    ),
                  ),
                  if (i < 5) const SizedBox(width: 7),
                ],
              ],
            ),
          ],
        ),
      );
}

class _SetCard extends StatelessWidget {
  const _SetCard({
    required this.number,
    required this.title,
    required this.previousScore,
    required this.unlocked,
    required this.dark,
    required this.onTap,
  });

  final int number;
  final String title;
  final int previousScore;
  final bool unlocked;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: unlocked,
        enabled: unlocked,
        label: 'Set $number, $title',
        child: InkWell(
          onTap: unlocked ? onTap : null,
          borderRadius: BorderRadius.circular(34),
          child: Container(
            constraints: const BoxConstraints(minHeight: 124),
            padding: const EdgeInsets.fromLTRB(17, 16, 16, 16),
            decoration: BoxDecoration(
              color: dark ? const Color(0xE80A2854) : const Color(0xEFFFFFFF),
              borderRadius: BorderRadius.circular(34),
              border: Border.all(
                color: unlocked
                    ? const Color(0xFF18CDEB)
                    : dark
                        ? const Color(0xFF315A83)
                        : Colors.white,
                width: unlocked ? 3 : 2,
              ),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x33006496),
                    blurRadius: 15,
                    offset: Offset(0, 7)),
              ],
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 68,
                  height: 68,
                  child: ColorFiltered(
                    colorFilter: unlocked
                        ? const ColorFilter.mode(
                            Colors.transparent,
                            BlendMode.dst,
                          )
                        : const ColorFilter.matrix([
                            0.35,
                            0.35,
                            0.35,
                            0,
                            0,
                            0.35,
                            0.35,
                            0.35,
                            0,
                            0,
                            0.35,
                            0.35,
                            0.35,
                            0,
                            0,
                            0,
                            0,
                            0,
                            1,
                            0,
                          ]),
                    child: Image.asset(
                      'assets/images/quiz_set_number_$number.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              color:
                                  dark ? Colors.white : const Color(0xFF061A5B),
                              fontSize: 21,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text(
                        unlocked
                            ? '10 questions  -  Ready to play'
                            : 'Unlock: Score $previousScore/10 in Set ${number - 1}',
                        style: TextStyle(
                          color: unlocked
                              ? const Color(0xFF0879D4)
                              : dark
                                  ? const Color(0xFF9CBBD7)
                                  : const Color(0xFF344B66),
                          fontSize: 15,
                          fontWeight:
                              unlocked ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (unlocked)
                  SizedBox(
                    width: 138,
                    height: 60,
                    child: Image.asset(
                      'assets/images/quiz_start_button.png',
                      fit: BoxFit.contain,
                    ),
                  )
                else
                  Container(
                    width: 58,
                    height: 58,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dark
                          ? const Color(0xFF17395D)
                          : const Color(0xFFE1EFF8),
                    ),
                    child: Image.asset('assets/images/session_lock_icon.png'),
                  ),
              ],
            ),
          ),
        ),
      );
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.score, required this.dark});
  final int score;
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF0B3568) : const Color(0xFFE0F7FF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF31D4EA), width: 2),
        ),
        child: Text('Score $score',
            style: TextStyle(
                color: dark ? Colors.white : const Color(0xFF075BB0),
                fontWeight: FontWeight.w900)),
      );
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.dark,
    required this.child,
    required this.padding,
  });
  final bool dark;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: dark ? const Color(0xE80A2854) : const Color(0xEFFFFFFF),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFF70D8ED), width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x33005D88), blurRadius: 18, offset: Offset(0, 8)),
          ],
        ),
        child: child,
      );
}

class _QuizActionButton extends StatelessWidget {
  const _QuizActionButton(
      {required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onTap == null ? .45 : 1,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(32),
          child: Container(
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: const LinearGradient(
                colors: [Color(0xFF19DFF0), Color(0xFF0752EA)],
              ),
              border: Border.all(color: const Color(0xFF79F4FF), width: 2),
              boxShadow: const [
                BoxShadow(color: Color(0x6600AEEB), blurRadius: 13),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900)),
                const SizedBox(width: 10),
                Icon(icon, color: Colors.white, size: 28),
              ],
            ),
          ),
        ),
      );
}

class _AnswerChoice extends StatelessWidget {
  const _AnswerChoice(
      {required this.letter,
      required this.text,
      required this.selected,
      required this.submitted,
      required this.correct,
      required this.onTap});
  final String letter;
  final String text;
  final bool selected;
  final bool submitted;
  final bool correct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    var border = const Color(0xFF73D7E8);
    Color? color;
    if (submitted && correct) {
      border = const Color(0xFF35A85A);
      color = const Color(0xFFDDF7E6);
    } else if (submitted && selected) {
      border = const Color(0xFFE45151);
      color = const Color(0xFFFFE2E2);
    } else if (selected) {
      border = const Color(0xFF15BFD9);
      color = const Color(0xFFDDF7FC);
    }
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
              color: color ?? Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(22),
              border:
                  Border.all(color: border, width: selected || correct ? 3 : 2),
              boxShadow: const [
                BoxShadow(color: Color(0x22005D88), blurRadius: 8)
              ]),
          child: Row(children: [
            CircleAvatar(
                radius: 20,
                backgroundColor: border,
                foregroundColor: Colors.white,
                child: Text(letter,
                    style: const TextStyle(fontWeight: FontWeight.w900))),
            const SizedBox(width: 13),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
            if (submitted && correct)
              const Icon(Icons.check_circle, color: Color(0xFF269349))
            else if (submitted && selected)
              const Icon(Icons.cancel, color: Color(0xFFD63F3F)),
          ]),
        ),
      ),
    );
  }
}
