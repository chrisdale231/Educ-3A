import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';

// Independent Session 7 OWN quiz implementation.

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
      id: "s7-own-set-1-q-1",
      prompts: <String, String>{
        "en":
            "Which property must be maximized in a floating craft's hull design to push more water away and generate a larger buoyant force?",
        "tl":
            "Aling property ang dapat palakihin sa hull design ng bangkang lulutang upang makapagtulak ng mas maraming tubig at makalikha ng mas malaking buoyant force?",
        "ceb":
            "Unsang property ang angay padak-on sa hull design sa bangkang molutaw aron makapahawa og mas daghang tubig ug makahimo og mas dako nga buoyant force?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Downward weight",
          "Total volume",
          "Density of cargo",
          "Material hardness",
        ],
        "tl": <String>[
          "Pababang weight",
          "Kabuuang volume",
          "Density ng cargo",
          "Tigas ng material",
        ],
        "ceb": <String>[
          "Paubos nga weight",
          "Total volume",
          "Density sa cargo",
          "Katig-a sa material",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-1-q-2",
      prompts: <String, String>{
        "en":
            "In a practical floating activity, what happens to a foil boat when you add 1-peso coins inside it?",
        "tl":
            "Sa praktikal na floating activity, ano ang nangyayari sa foil boat kapag naglagay ka ng 1-peso coins sa loob?",
        "ceb":
            "Sa practical floating activity, unsay mahitabo sa foil boat kon butangan nimo og 1-peso coins sa sulod?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Its volume increases rapidly",
          "Its total mass increases, pulling it deeper",
          "The water density increases",
          "The buoyant force automatically doubles",
        ],
        "tl": <String>[
          "Mabilis na lumalaki ang volume nito",
          "Tumataas ang total mass nito kaya mas lumulubog",
          "Tumataas ang density ng tubig",
          "Awtomatikong dumodoble ang buoyant force",
        ],
        "ceb": <String>[
          "Dali nga modako ang volume niini",
          "Modako ang total mass niini, busa mas molalom ang paglutaw",
          "Modako ang density sa tubig",
          "Awtomatikong modoble ang buoyant force",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-1-q-3",
      prompts: <String, String>{
        "en":
            "When organizing variables for an investigation, what role do the 1-peso coins play when placed one by one into the boat?",
        "tl":
            "Kapag inaayos ang variables sa isang investigation, ano ang papel ng 1-peso coins na isa-isang inilalagay sa bangka?",
        "ceb":
            "Sa paghan-ay sa variables sa usa ka investigation, unsay papel sa 1-peso coins nga ibutang tagsa-tagsa sulod sa bangka?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Controlled variable",
          "Independent variable (cargo mass)",
          "Dependent variable (fluid type)",
          "Environmental factor",
        ],
        "tl": <String>[
          "Controlled variable",
          "Independent variable (cargo mass)",
          "Dependent variable (fluid type)",
          "Environmental factor",
        ],
        "ceb": <String>[
          "Controlled variable",
          "Independent variable (cargo mass)",
          "Dependent variable (fluid type)",
          "Environmental factor",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-1-q-4",
      prompts: <String, String>{
        "en":
            "Why are bamboo outriggers (katyig) attached to the sides of traditional Filipino boats?",
        "tl":
            "Bakit ikinakabit ang bamboo outriggers (katyig) sa mga gilid ng tradisyonal na bangkang Filipino?",
        "ceb":
            "Nganong ikabit man ang bamboo outriggers (katyig) sa kilid sa tradisyonal nga mga bangkang Filipino?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "To add extra mass to sink the craft",
          "To trap air and increase overall volume without adding heavy weight",
          "To increase fluid friction",
          "To reduce total buoyant force",
        ],
        "tl": <String>[
          "Para dagdagan ang mass at palubugin ang bangka",
          "Para makulong ang hangin at madagdagan ang kabuuang volume nang hindi nagdaragdag ng mabigat na weight",
          "Para pataasin ang fluid friction",
          "Para bawasan ang total buoyant force",
        ],
        "ceb": <String>[
          "Aron modugang ang mass ug malunod ang bangka",
          "Aron ma-trap ang hangin ug modako ang total volume nga walay dakong dugang nga timbang",
          "Aron modako ang fluid friction",
          "Aron mokunhod ang total buoyant force",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-1-q-5",
      prompts: <String, String>{
        "en":
            "A student shapes a 20 g piece of aluminum foil into a tight solid ball and drops it in water; it sinks. They then reshape the exact same 20 g foil into a wide hollow barge; it floats. What best justifies this result?",
        "tl":
            "Ginawang masikip at solidong bola ng isang mag-aaral ang 20 g na aluminum foil at inilagay ito sa tubig; lumubog ito. Pagkatapos, hinubog niya ang parehong foil bilang malapad at hollow na barge; lumutang ito. Alin ang pinakamahusay na paliwanag?",
        "ceb":
            "Gihulma sa estudyante ang 20 g nga aluminum foil nga hugot ug solid nga bola ug gihulog sa tubig; milunod kini. Dayon gihulma niya ang mao gihapong foil nga lapad ug hollow nga barge; milutaw kini. Unsay pinakamaayong rason niini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The hollow barge shape has more mass than the ball.",
          "The hollow barge increases the displaced fluid volume, generating a buoyant force greater than its 20 g weight.",
          "Foil becomes less dense when folded into a barge.",
          "The solid ball lost mass when submerged.",
        ],
        "tl": <String>[
          "Mas malaki ang mass ng hollow barge kaysa sa bola.",
          "Mas maraming fluid ang na-displace ng hollow barge, kaya ang buoyant force ay naging mas malaki kaysa sa weight nito.",
          "Naging mas mababa ang density ng foil nang tiklupin ito bilang barge.",
          "Nawalan ng mass ang solid ball nang ilubog sa tubig.",
        ],
        "ceb": <String>[
          "Mas dako ang mass sa hollow barge kaysa bola.",
          "Mas daghang fluid ang ma-displace sa hollow barge, busa mas dako ang buoyant force kaysa sa iyang weight.",
          "Nahimong mas ubos ang density sa foil paghulma niini nga barge.",
          "Nawad-an og mass ang solid ball sa dihang nalubog.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-1-q-6",
      prompts: <String, String>{
        "en":
            "You are designing a practical floating model using a plastic tub, coins, and tap water. Which procedural setup correctly maintains controlled variables across trials?",
        "tl":
            "Gumagawa ka ng floating model gamit ang plastic tub, coins, at tap water. Aling procedure ang wastong nagpapanatili ng controlled variables sa bawat trial?",
        "ceb":
            "Naghimo ka og floating model gamit ang plastic tub, coins, ug tap water. Unsang procedure ang husto aron magpabiling controlled ang variables sa matag trial?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Changing from tap water to saltwater in Trial 2 while adding coins.",
          "Using the exact same boat hull and water container while systematically changing only the coin count.",
          "Using a different boat shape for every single coin added.",
          "Changing the fluid level and container size between every coin trial.",
        ],
        "tl": <String>[
          "Palitan ang tap water ng saltwater sa Trial 2 habang nagdadagdag ng coins.",
          "Gamitin ang parehong boat hull at water container habang sistematikong binabago lamang ang bilang ng coins.",
          "Gumamit ng ibang boat shape sa bawat coin na idinadagdag.",
          "Baguhin ang fluid level at laki ng container sa bawat trial.",
        ],
        "ceb": <String>[
          "Ilisan ang tap water og saltwater sa Trial 2 samtang modugang og coins.",
          "Gamita ang samang boat hull ug water container, ug usba lamang ang gidaghanon sa coins sa sistematikong paagi.",
          "Lahi-lahi nga boat shape ang gamiton sa matag dugang nga coin.",
          "Usbon ang fluid level ug gidak-on sa container sa matag trial.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-1-q-7",
      prompts: <String, String>{
        "en":
            "During a classroom test, Group A's boat holds 15 coins before sinking, while Group B's boat holds only 6 coins. Both boats were made from identical 30 cmÃ—30 cm foil sheets. What is the most plausible analysis of Group A's design superiority?",
        "tl":
            "Sa classroom test, nakapagdala ang bangka ng Group A ng 15 coins bago lumubog, samantalang 6 coins lamang ang kaya ng Group B. Magkapareho ang foil sheets na ginamit. Ano ang pinakamakatwirang paliwanag sa mas mahusay na design ng Group A?",
        "ceb":
            "Sa classroom test, ang bangka sa Group A nakadala og 15 ka coins sa dili pa malunod, samtang 6 ra ang kaya sa Group B. Parehas ang foil sheets nga gigamit. Unsay pinakatarong nga pagpasabot nganong mas maayo ang design sa Group A?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Group A made their boat taller and narrower with a small base.",
          "Group A folded their foil into a wider, hollow shape with higher vertical sides, maximizing displaced water volume.",
          "Group A used lighter coins than Group B.",
          "Group A's boat had lower buoyant force.",
        ],
        "tl": <String>[
          "Ginawang mas mataas at mas makitid ang bangka na may maliit na base.",
          "Tinupi nila ang foil upang maging mas malapad at hollow ang hugis, na may mas mataas na gilid, kaya mas maraming tubig ang na-displace.",
          "Mas magagaan ang coins na ginamit ng Group A.",
          "Mas mababa ang buoyant force ng bangka ng Group A.",
        ],
        "ceb": <String>[
          "Gihimo nila nga taas ug pig-ot ang bangka nga gamay ang base.",
          "Gipilo nila ang foil nga mahimong mas lapad ug hollow nga porma nga adunay mas taas nga kilid, aron mas daghang tubig ang ma-displace.",
          "Mas gaan ang coins nga gigamit sa Group A.",
          "Mas ubos ang buoyant force sa bangka sa Group A.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-1-q-8",
      prompts: <String, String>{
        "en":
            "A student wants to test if adding bamboo outriggers (katyig) improves payload capacity. Which experiment design provides the most valid comparison?",
        "tl":
            "Nais malaman ng isang mag-aaral kung napapabuti ng bamboo outriggers (katyig) ang payload capacity. Aling experiment design ang nagbibigay ng pinaka-valid na paghahambing?",
        "ceb":
            "Gustong sulayan sa estudyante kon mapataas ba sa bamboo outriggers (katyig) ang payload capacity. Unsang experiment design ang labing valid nga comparison?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Test Boat 1 with outriggers in water, and Test Boat 2 without outriggers in oil.",
          "Test the same hull design twice: first without outriggers, then with bamboo outriggers attached, keeping cargo mass increments identical in the same water basin.",
          "Compare a heavy wooden boat with outriggers against a light plastic cup without outriggers.",
          "Measure only the boat's mass without putting it in water.",
        ],
        "tl": <String>[
          "Subukan ang Boat 1 na may outriggers sa tubig at Boat 2 na walang outriggers sa oil.",
          "Subukan nang dalawang beses ang parehong hull design: una ay walang outriggers, pagkatapos ay may nakakabit na bamboo outriggers; panatilihing pareho ang dagdag na cargo mass sa iisang water basin.",
          "Ihambing ang mabigat na wooden boat na may outriggers sa magaan na plastic cup na walang outriggers.",
          "Sukatin lamang ang mass ng bangka nang hindi ito inilalagay sa tubig.",
        ],
        "ceb": <String>[
          "Sulayan ang Boat 1 nga adunay outriggers sa tubig, ug Boat 2 nga walay outriggers sa oil.",
          "Sulayan kaduha ang samang hull design: una walay outriggers, dayon ikabit ang bamboo outriggers; parehas ang gidaghanon sa cargo mass nga idugang ug gamiton ang samang water basin.",
          "Itandi ang bug-at nga wooden boat nga adunay outriggers sa gaan nga plastic cup nga walay outriggers.",
          "Sukdon lamang ang mass sa bangka nga dili ibutang sa tubig.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-1-q-9",
      prompts: <String, String>{
        "en":
            "You are evaluating two model plans for a flood rescue barge. Plan X uses a deep, narrow rectangular hull. Plan Y uses a wide, flat-bottomed hull with hollow side floats. Which plan should be selected for carrying maximum cargo weight safely, and why?",
        "tl":
            "Sinusuri mo ang dalawang plano para sa flood rescue barge. Ang Plan X ay may malalim at makitid na rectangular hull. Ang Plan Y ay may malapad at flat-bottomed hull na may hollow side floats. Alin ang dapat piliin upang ligtas na makapagdala ng pinakamabigat na cargo, at bakit?",
        "ceb":
            "Nag-evaluate ka og duha ka plano para sa flood rescue barge. Ang Plan X adunay lawom ug pig-ot nga rectangular hull. Ang Plan Y adunay lapad ug flat-bottomed hull nga adunay hollow side floats. Asa ang angay pilion aron makadala og pinakadakong cargo weight nga luwas, ug ngano?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Plan X, because narrow hulls cut through water faster.",
          "Plan Y, because its wide base and hollow floats maximize displaced water volume and lower the draft line under heavy loads.",
          "Plan X, because high walls increase total craft mass.",
          "Plan Y, because flat bottoms decrease buoyant force.",
        ],
        "tl": <String>[
          "Plan X, dahil mas mabilis tumagos sa tubig ang makitid na hull.",
          "Plan Y, dahil mas malapad ang base at may hollow floats na nagpapalaki sa displaced water volume at tumutulong mapanatiling ligtas ang draft line kapag mabigat ang load.",
          "Plan X, dahil pinapataas ng matataas na gilid ang total craft mass.",
          "Plan Y, dahil binabawasan ng flat bottom ang buoyant force.",
        ],
        "ceb": <String>[
          "Plan X, kay mas paspas molusot sa tubig ang pig-ot nga hull.",
          "Plan Y, kay ang lapad nga base ug hollow floats mopadako sa displaced water volume ug makatabang nga luwas ang draft line bisan bug-at ang load.",
          "Plan X, kay ang taas nga kilid modugang sa total craft mass.",
          "Plan Y, kay ang flat bottom mopakunhod sa buoyant force.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-1-q-10",
      prompts: <String, String>{
        "en":
            "While performing the boat loading activity, water splashes near a digital tablet being used to record data. Which safety and cooperative protocol should be executed immediately?",
        "tl":
            "Habang naglo-load ng bangka, tumalsik ang tubig malapit sa digital tablet na ginagamit sa pag-record ng data. Anong safety at cooperation protocol ang dapat gawin agad?",
        "ceb":
            "Samtang nag-load sa bangka, natalsikan og tubig ang duol sa digital tablet nga gigamit sa pagrekord sa data. Unsang safety ug cooperation protocol ang angay buhaton dayon?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Ignore the water and keep placing coins to finish faster.",
          "Immediately move all digital devices to a designated dry zone, wipe the spill, and reassign one team member as the dedicated dry-hand recorder.",
          "Pour more water into the basin to balance the spill.",
          "Stop the experiment permanently and throw away the model.",
        ],
        "tl": <String>[
          "Huwag pansinin ang tubig at magpatuloy sa paglalagay ng coins upang matapos agad.",
          "Ilipat agad ang lahat ng digital devices sa tuyong lugar, punasan ang natapong tubig, at magtalaga ng isang miyembro bilang recorder na mananatiling nasa tuyong lugar.",
          "Dagdagan ang tubig sa basin upang mabalanse ang natapon.",
          "Itigil nang tuluyan ang experiment at itapon ang model.",
        ],
        "ceb": <String>[
          "Pasagdan ang tubig ug ipadayon ang pagbutang og coins aron mahuman dayon.",
          "Ibalhin dayon ang tanang digital devices sa uga nga lugar, pahiran ang natagak nga tubig, ug mag-assign og usa ka miyembro isip recorder nga magpabilin sa uga nga lugar.",
          "Dugangan ang tubig sa basin aron mabalanse ang natagak.",
          "Hunongon na gyud ang experiment ug ilabay ang model.",
        ],
      },
      answer: 1,
    ),
  ],
  <QuizItem>[
    QuizItem(
      id: "s7-own-set-2-q-1",
      prompts: <String, String>{
        "en":
            "To make an object float higher in a fluid, what adjustment should be made to its physical structure?",
        "tl":
            "Upang mas mataas na lumutang ang isang bagay sa fluid, anong pagbabago ang dapat gawin sa physical structure nito?",
        "ceb":
            "Aron mas taas nga molutaw ang usa ka butang sa fluid, unsang kausaban ang angay buhaton sa iyang physical structure?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Increase mass while keeping volume small",
          "Increase overall volume space without adding excessive mass",
          "Remove all hollow spaces",
          "Increase material density",
        ],
        "tl": <String>[
          "Dagdagan ang mass habang maliit ang volume",
          "Palakihin ang kabuuang volume nang hindi nagdaragdag ng sobrang mass",
          "Alisin ang lahat ng hollow spaces",
          "Dagdagan ang density ng material",
        ],
        "ceb": <String>[
          "Dugangan ang mass samtang gamay ang volume",
          "Padak-on ang total volume nga walay sobra nga dugang sa mass",
          "Kuhaon ang tanang hollow spaces",
          "Dugangan ang density sa material",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-2-q-2",
      prompts: <String, String>{
        "en":
            "In a model boat experiment, what metric is being directly measured when recording how many coins the craft holds before sinking?",
        "tl":
            "Sa model boat experiment, anong metric ang direktang sinusukat kapag itinatala kung ilang coins ang kayang dalhin ng bangka bago lumubog?",
        "ceb":
            "Sa model boat experiment, unsang metric ang direktang gisukod kon irekord kung pila ka coins ang madala sa bangka sa dili pa malunod?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Maximum payload capacity (mass limit)",
          "Fluid density change",
          "Atmospheric pressure",
          "Hull friction coefficient",
        ],
        "tl": <String>[
          "Maximum payload capacity (mass limit)",
          "Pagbabago sa fluid density",
          "Atmospheric pressure",
          "Hull friction coefficient",
        ],
        "ceb": <String>[
          "Maximum payload capacity (mass limit)",
          "Kausaban sa fluid density",
          "Atmospheric pressure",
          "Hull friction coefficient",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s7-own-set-2-q-3",
      prompts: <String, String>{
        "en":
            "In an investigation testing how hull shape affects floating, which variable must be kept constant (controlled)?",
        "tl":
            "Sa investigation tungkol sa epekto ng hull shape sa floating, aling variable ang dapat panatilihing constant (controlled)?",
        "ceb":
            "Sa investigation nga nagsulay sa epekto sa hull shape sa paglutaw, unsang variable ang kinahanglan magpabiling constant (controlled)?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The shape of the boat",
          "The total water volume and fluid type in the basin",
          "The number of coins added",
          "The depth of the waterline",
        ],
        "tl": <String>[
          "Hugis ng bangka",
          "Kabuuang water volume at uri ng fluid sa basin",
          "Bilang ng coins na idinadagdag",
          "Lalim ng waterline",
        ],
        "ceb": <String>[
          "Porma sa bangka",
          "Total water volume ug klase sa fluid sa basin",
          "Gidaghanon sa coins nga idugang",
          "Giladmon sa waterline",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-2-q-4",
      prompts: <String, String>{
        "en":
            "What physical property of hollow bamboo poles makes them effective as outriggers (katyig) on a bangka?",
        "tl":
            "Anong physical property ng hollow bamboo poles ang dahilan kung bakit epektibo ang mga ito bilang outriggers (katyig) ng bangka?",
        "ceb":
            "Unsang physical property sa hollow bamboo poles ang naghimo niini nga epektibo isip outriggers (katyig) sa bangka?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "High density and heavy mass",
          "Low mass with high trapped-air volume",
          "Flexible metallic structure",
          "High water absorption",
        ],
        "tl": <String>[
          "Mataas na density at mabigat na mass",
          "Mababa ang mass ngunit malaki ang trapped-air volume",
          "Flexible metallic structure",
          "Mataas ang water absorption",
        ],
        "ceb": <String>[
          "Taas nga density ug bug-at nga mass",
          "Gamay nga mass apan dako nga trapped-air volume",
          "Flexible metallic structure",
          "Kusog mosuyop og tubig",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-2-q-5",
      prompts: <String, String>{
        "en":
            "A student compresses a 15 g foil boat into a compact wad, reducing its volume from 180 cmÂ³ to 12 cmÂ³. What change occurs regarding its floating ability?",
        "tl":
            "Pinisil ng isang mag-aaral ang foil boat hanggang maging maliit na kumpol at lumiit ang volume nito mula 180 cmÂ³ hanggang 12 cmÂ³. Ano ang mangyayari sa kakayahan nitong lumutang?",
        "ceb":
            "Gipislit sa estudyante ang foil boat hangtod nahimong gamay nga kumpol ug mikunhod ang volume niini gikan sa 180 cmÂ³ ngadto sa 12 cmÂ³. Unsay mahitabo sa abilidad niini sa paglutaw?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "It floats higher because it is smaller.",
          "It sinks because its reduced volume displaces less water than its 15 g weight requires for equilibrium.",
          "Its weight decreases, allowing it to float easily.",
          "Its buoyant force increases significantly.",
        ],
        "tl": <String>[
          "Mas mataas itong lulutang dahil mas maliit na ito.",
          "Lulubog ito dahil mas kaunting tubig ang madi-displace ng nabawasang volume kaysa sa kailangan upang mabalanse ang weight nito.",
          "Bumababa ang weight nito kaya madali itong lulutang.",
          "Lubhang tumataas ang buoyant force nito.",
        ],
        "ceb": <String>[
          "Mas taas kini molutaw tungod kay mas gamay na.",
          "Malunod kini kay mas gamay na ang tubig nga ma-displace sa mikunhod nga volume kaysa gikinahanglan aron mabalanse ang weight.",
          "Mokunhod ang weight niini busa sayon na kini molutaw.",
          "Modako pag-ayo ang buoyant force niini.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-2-q-6",
      prompts: <String, String>{
        "en":
            "Group 2 wants to test how hull volume affects floating depth. They build three boats using equal mass (25 g) but different volume sizes: 100 cmÂ³, 200 cmÂ³, and 300 cmÂ³. What result should they expect when placing them in water?",
        "tl":
            "Nais subukan ng Group 2 kung paano naaapektuhan ng hull volume ang lalim ng paglutang. Gumawa sila ng tatlong bangka na pare-pareho ang mass na 25 g ngunit magkakaiba ang volume: 100 cmÂ³, 200 cmÂ³, at 300 cmÂ³. Ano ang dapat nilang asahan kapag inilagay ang mga ito sa tubig?",
        "ceb":
            "Gustong sulayan sa Group 2 kung giunsa pag-apekto sa hull volume ang giladmon sa paglutaw. Naghimo sila og tulo ka bangka nga parehas og mass nga 25 g apan nagkalahi ang volume: 100 cmÂ³, 200 cmÂ³, ug 300 cmÂ³. Unsay angay nilang mapaabot kon ibutang kini sa tubig?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The 100 cmÂ³ boat will float highest.",
          "The 300 cmÂ³ boat will float highest because it displaces more water relative to its weight.",
          "All three boats will sit at the exact same depth.",
          "The 300 cmÂ³ boat will sink immediately.",
        ],
        "tl": <String>[
          "Ang 100 cmÂ³ na bangka ang pinakamataas na lulutang.",
          "Ang 300 cmÂ³ na bangka ang pinakamataas na lulutang dahil mas maraming tubig ang kaya nitong i-displace kaugnay ng weight nito.",
          "Magkakapareho ang lalim ng tatlong bangka.",
          "Agad na lulubog ang 300 cmÂ³ na bangka.",
        ],
        "ceb": <String>[
          "Ang 100 cmÂ³ nga bangka mao ang pinakataas molutaw.",
          "Ang 300 cmÂ³ nga bangka mao ang pinakataas molutaw kay mas daghang tubig ang ma-displace niini kon itandi sa iyang weight.",
          "Parehas ra og giladmon ang tulo ka bangka.",
          "Malunod dayon ang 300 cmÂ³ nga bangka.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-2-q-7",
      prompts: <String, String>{
        "en":
            "Analyze the data from a student experiment:\nHull A (100 cmÂ³ volume): Sinks at 8 coins\nHull B (250 cmÂ³ volume): Sinks at 22 coins\nWhat conclusion is directly supported by this data?",
        "tl":
            "Suriin ang data mula sa experiment:\nâ€¢ Hull A (100 cmÂ³): lumubog sa 8 coins.\nâ€¢ Hull B (250 cmÂ³): lumubog sa 22 coins.\nAnong konklusyon ang direktang sinusuportahan ng data?",
        "ceb":
            "Susiha ang data sa experiment:\nâ€¢ Hull A (100 cmÂ³): malunod sa 8 ka coins.\nâ€¢ Hull B (250 cmÂ³): malunod sa 22 ka coins.\nUnsang conclusion ang direktang gipamatud-an sa data?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Increasing hull volume decreases buoyant force.",
          "Increasing hull volume increases maximum cargo capacity before sinking.",
          "Coin weight changes depending on hull size.",
          "Hull A has a higher buoyant force than Hull B.",
        ],
        "tl": <String>[
          "Ang pagtaas ng hull volume ay nagpapababa sa buoyant force.",
          "Ang pagtaas ng hull volume ay nagpapalaki sa maximum cargo capacity bago lumubog.",
          "Nagbabago ang weight ng coin depende sa laki ng hull.",
          "Mas mataas ang buoyant force ng Hull A kaysa Hull B.",
        ],
        "ceb": <String>[
          "Ang pagpadako sa hull volume mopakunhod sa buoyant force.",
          "Ang pagpadako sa hull volume mopataas sa maximum cargo capacity sa dili pa malunod.",
          "Mausab ang weight sa coin depende sa gidak-on sa hull.",
          "Mas taas ang buoyant force sa Hull A kaysa Hull B.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-2-q-8",
      prompts: <String, String>{
        "en":
            "Suppose you are tasked with upgrading a simple foil boat that sinks after holding only 4 pebbles. Without adding new materials, how can you redesign the boat to carry 10 pebbles?",
        "tl":
            "Nais pagandahin ang foil boat na lumulubog matapos lagyan ng 4 pebbles. Paano ito muling ididisenyo upang makapagdala ng 10 pebbles nang hindi nagdaragdag ng bagong materials?",
        "ceb":
            "Gustong pauswagon sa estudyante ang foil boat nga malunod human butangan og 4 ka pebbles. Unsaon niya pag-usab sa porma niini aron makadala og 10 ka pebbles nga walay bag-ong materials?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Crumple the foil tighter to make it solid.",
          "Unfold the foil and reshape it into a wider, hollow box with broader surface area to maximize volume displacement.",
          "Cut the foil in half to make it lighter.",
          "Punch small holes in the bottom to let air out.",
        ],
        "tl": <String>[
          "Lukutin nang mas mahigpit ang foil upang maging solid.",
          "Ibuka ang foil at hubugin bilang mas malapad at hollow na kahon upang madagdagan ang surface area at ma-maximize ang volume displacement.",
          "Hatiin sa dalawa ang foil upang gumaan.",
          "Butasan ang ilalim upang makalabas ang hangin.",
        ],
        "ceb": <String>[
          "Lukoton pag-ayo ang foil aron mahimong solid.",
          "Bukhadon pag-usab ang foil ug hulmaon nga mas lapad ug hollow nga kahon aron modako ang surface area ug ma-maximize ang volume displacement.",
          "Putlon sa duha ang foil aron mogaan.",
          "Buhatan og gagmay nga buslot ang ubos aron makagawas ang hangin.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-2-q-9",
      prompts: <String, String>{
        "en":
            "An engineering team is designing a heavy-cargo transport boat. They propose attaching sealed plastic bottles filled with air along the outer sides of the boat. How do you evaluate this proposal?",
        "tl":
            "Nagmumungkahi ang engineering team na magkabit ng mga selyadong plastic bottle na may hangin sa magkabilang gilid ng heavy-cargo transport boat. Paano mo susuriin ang mungkahing ito?",
        "ceb":
            "Nagsugyot ang engineering team nga magkabit og sealed plastic bottles nga puno og hangin sa gawas nga kilid sa heavy-cargo transport boat. Giunsa nimo pag-evaluate kini nga proposal?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Ineffective; bottles add unnecessary mass.",
          "Effective; sealed air bottles increase total displaced volume with minimal added weight, raising total buoyant force.",
          "Ineffective; plastic lowers the buoyant force of water.",
          "Effective; bottles fill the hull with water to keep it stable.",
        ],
        "tl": <String>[
          "Hindi epektibo; hindi kailangang bigat lamang ang idinadagdag ng mga bote.",
          "Epektibo; dinaragdagan ng mga selyadong bote na may hangin ang displaced volume nang kaunti lamang ang dagdag na weight, kaya tumataas ang total buoyant force.",
          "Hindi epektibo; pinapababa ng plastic ang buoyant force ng tubig.",
          "Epektibo; pinupuno ng mga bote ng tubig ang hull upang maging stable.",
        ],
        "ceb": <String>[
          "Dili epektibo; wala kinahanglana nga dugang nga timbang ra ang idugang sa mga botelya.",
          "Epektibo; modugang ang sealed air bottles sa displaced volume nga gamay ra ang dugang nga weight, busa motaas ang total buoyant force.",
          "Dili epektibo; mopakunhod ang plastic sa buoyant force sa tubig.",
          "Epektibo; pun-on sa mga botelya og tubig ang hull aron mahimong stable.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-2-q-10",
      prompts: <String, String>{
        "en":
            "During group testing, Team Member A wants to throw extra coins into the boat quickly, while Team Member B suggests placing coins gently one by one. Which approach is scientifically valid, and why?",
        "tl":
            "Sa group testing, nais ni Team Member A na mabilis na ihulog ang maraming coins sa bangka, samantalang iminumungkahi ni Team Member B na maingat na ilagay ang coins nang paisa-isa. Aling paraan ang scientifically valid, at bakit?",
        "ceb":
            "Sa group testing, gusto ni Team Member A nga paspas ihulog ang daghang coins sa bangka, samtang si Team Member B mosugyot nga hinay-hinay ibutang ang coins tagsa-tagsa. Unsang pamaagi ang scientifically valid, ug ngano?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Team Member A, because dropping coins quickly speeds up data collection.",
          "Team Member B, because gentle placement prevents artificial water splashes and dynamic forces from prematurely sinking the craft.",
          "Team Member A, because dynamic impact increases buoyant force.",
          "Team Member B, because coins weigh less when placed slowly.",
        ],
        "tl": <String>[
          "Team Member A, dahil mas mabilis ang pagkuha ng data kapag mabilis ang paghuhulog.",
          "Team Member B, dahil naiiwasan ng maingat na paglalagay ang artipisyal na splashes at dynamic forces na maaaring magpalubog agad sa bangka.",
          "Team Member A, dahil pinapataas ng impact ang buoyant force.",
          "Team Member B, dahil mas magaan ang coins kapag dahan-dahang inilagay.",
        ],
        "ceb": <String>[
          "Team Member A, kay mas paspas makuha ang data kon paspas ihulog ang coins.",
          "Team Member B, kay malikayan sa hinay ug maampingong pagbutang ang artipisyal nga splashes ug dynamic forces nga mahimong hinungdan sa sayong pagkalunod.",
          "Team Member A, kay ang impact makapadako sa buoyant force.",
          "Team Member B, kay mas gaan ang coins kon hinay ibutang.",
        ],
      },
      answer: 1,
    ),
  ],
  <QuizItem>[
    QuizItem(
      id: "s7-own-set-3-q-1",
      prompts: <String, String>{
        "en":
            "What force acts in the upward direction on a floating model craft submerged in water?",
        "tl":
            "Anong force ang kumikilos paitaas sa isang model craft na lumulutang sa tubig?",
        "ceb":
            "Unsang force ang molihok pataas sa usa ka model craft nga naglutaw sa tubig?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Gravitational force",
          "Buoyant force",
          "Dynamic friction",
          "Tension force",
        ],
        "tl": <String>[
          "Gravitational force",
          "Buoyant force",
          "Dynamic friction",
          "Tension force",
        ],
        "ceb": <String>[
          "Gravitational force",
          "Buoyant force",
          "Dynamic friction",
          "Tension force",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-3-q-2",
      prompts: <String, String>{
        "en":
            "If a floating boat's total weight exceeds the maximum buoyant force of the water it displaces, what happens to the boat?",
        "tl":
            "Kung mas malaki ang kabuuang weight ng bangka kaysa sa maximum buoyant force ng tubig na dini-displace nito, ano ang mangyayari?",
        "ceb":
            "Kon mas dako ang total weight sa floating boat kaysa maximum buoyant force sa tubig nga iyang ma-displace, unsay mahitabo?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "It rises higher",
          "It sinks to the bottom",
          "It remains stationary at the surface",
          "Its volume expands automatically",
        ],
        "tl": <String>[
          "Mas tataas ang paglutang nito.",
          "Lulubog ito hanggang ilalim.",
          "Mananatili ito sa ibabaw nang hindi gumagalaw.",
          "Awtomatikong lalaki ang volume nito.",
        ],
        "ceb": <String>[
          "Mas mosaka ang iyang paglutaw.",
          "Malunod kini hangtod sa ilawom.",
          "Magpabilin kini nga dili molihok sa ibabaw.",
          "Awtomatikong modako ang volume niini.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-3-q-3",
      prompts: <String, String>{
        "en":
            "In a practical activity measuring boat stability, what is the dependent variable?",
        "tl":
            "Sa practical activity na sumusukat sa stability ng bangka, ano ang dependent variable?",
        "ceb":
            "Sa practical activity nga nagsukod sa stability sa bangka, unsa ang dependent variable?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The type of coins used",
          "The floating depth / number of coins held before sinking",
          "The material chosen for the hull",
          "The temperature of the room",
        ],
        "tl": <String>[
          "Uri ng coins na ginamit",
          "Lalim ng paglutang / bilang ng coins na kayang dalhin bago lumubog",
          "Material na pinili para sa hull",
          "Temperatura ng silid",
        ],
        "ceb": <String>[
          "Klase sa coins nga gigamit",
          "Giladmon sa paglutaw / gidaghanon sa coins nga madala sa dili pa malunod",
          "Material nga gipili para sa hull",
          "Temperatura sa lawak",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-3-q-4",
      prompts: <String, String>{
        "en":
            "Which material represents an ideal choice for constructing a lightweight, large-volume test boat during a classroom activity?",
        "tl":
            "Aling material ang mainam para gumawa ng magaan at malaking-volume na test boat sa classroom activity?",
        "ceb":
            "Unsang material ang angay gamiton sa paghimo og gaan ug dako og volume nga test boat sa classroom activity?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Solid steel block",
          "Folded aluminum foil or hollow plastic vessel",
          "Dense clay cube",
          "Solid glass rod",
        ],
        "tl": <String>[
          "Solid steel block",
          "Nakatuping aluminum foil o hollow plastic vessel",
          "Dense clay cube",
          "Solid glass rod",
        ],
        "ceb": <String>[
          "Solid steel block",
          "Gipilo nga aluminum foil o hollow plastic vessel",
          "Dense clay cube",
          "Solid glass rod",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-3-q-5",
      prompts: <String, String>{
        "en":
            "A boat builder increases a craft's hull volume by 50% while keeping its overall structural mass the same. How does this modification affect the craft's performance when loading heavy cargo?",
        "tl":
            "Pinalaki ng boat builder nang 50% ang hull volume habang pinananatiling pareho ang structural mass. Paano nito maaapektuhan ang bangka kapag nilagyan ng mabigat na cargo?",
        "ceb":
            "Gipadako sa boat builder og 50% ang hull volume samtang gipabiling parehas ang structural mass. Unsaon niini pag-apekto sa bangka kon butangan og bug-at nga cargo?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The craft sinks faster under light loads.",
          "The craft can carry significantly more cargo weight before its waterline reaches the rim.",
          "The craft loses all buoyant support.",
          "The draft depth remains unchanged.",
        ],
        "tl": <String>[
          "Mas mabilis itong lulubog kahit magaan ang load.",
          "Mas marami itong kayang dalhing cargo weight bago umabot sa gilid ang waterline.",
          "Mawawala ang lahat ng buoyant support nito.",
          "Hindi magbabago ang draft depth.",
        ],
        "ceb": <String>[
          "Mas paspas kini malunod bisan gaan ang load.",
          "Mas daghan kini og madalang cargo weight sa dili pa moabot sa ngilit ang waterline.",
          "Mawagtang ang tanang buoyant support niini.",
          "Dili mausab ang draft depth.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-3-q-6",
      prompts: <String, String>{
        "en":
            "Consider a student trial where a flat foil barge carries 10 peso coins, but when the coins are stacked in one single corner, the barge capsizes and sinks. What analysis explains this failure?",
        "tl":
            "Sa isang trial, nakapagdala ang flat foil barge ng 10 peso coins. Ngunit nang pagsama-samahin ang coins sa iisang sulok, tumaob at lumubog ang barge. Anong pagsusuri ang nagpapaliwanag sa nangyari?",
        "ceb":
            "Sa usa ka trial, ang flat foil barge nakadala og 10 peso coins. Apan sa dihang gitapok ang coins sa usa ra ka eskina, natumba ug nalunod ang barge. Unsang analysis ang nagpasabot sa kapakyasan?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Stacking coins increased their total mass.",
          "Uneven mass distribution caused localized submergence, allowing water to breach the low rim despite having sufficient overall volume.",
          "Stacking coins reduced the buoyant force of the water.",
          "The foil barge lost its overall volume when coins were stacked.",
        ],
        "tl": <String>[
          "Nadagdagan ang kabuuang mass ng coins nang pagsama-samahin ang mga ito.",
          "Hindi pantay ang mass distribution kaya mas lumubog ang isang bahagi at nakapasok ang tubig sa mababang gilid kahit sapat ang kabuuang volume.",
          "Nabawasan ng pagpatong-patong ng coins ang buoyant force ng tubig.",
          "Nawala ang kabuuang volume ng foil barge nang pinagsama-sama ang coins.",
        ],
        "ceb": <String>[
          "Modako ang total mass sa coins tungod sa pagtapok niini.",
          "Dili patas ang mass distribution, busa usa ka bahin ang mas molalom ug makasulod ang tubig sa ubos nga kilid bisan igo ang total volume.",
          "Gipakunhod sa pagtapok sa coins ang buoyant force sa tubig.",
          "Nawagtang ang total volume sa foil barge sa dihang gitapok ang coins.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-3-q-7",
      prompts: <String, String>{
        "en":
            "You have two identical plastic containers (200 cmÂ³ each). Container 1 is open and hollow. Container 2 is filled with solid sand. When placed in water, Container 1 floats while Container 2 sinks. What accounts for this difference?",
        "tl":
            "May dalawang magkaparehong plastic containers na tig-200 cmÂ³. Bukas at hollow ang Container 1. Puno naman ng solid sand ang Container 2. Kapag inilagay sa tubig, lumulutang ang Container 1 samantalang lumulubog ang Container 2. Ano ang dahilan?",
        "ceb":
            "Adunay duha ka parehas nga plastic containers nga tag-200 cmÂ³. Bukas ug hollow ang Container 1. Ang Container 2 napuno og solid sand. Kon ibutang sa tubig, molutaw ang Container 1 samtang malunod ang Container 2. Unsay hinungdan niini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Container 1 displaces more water than Container 2.",
          "Container 2's total mass creates a downward gravitational force greater than the 200 g maximum buoyant force provided by its volume.",
          "Sand alters the chemical property of water.",
          "Container 1 has a higher density than Container 2.",
        ],
        "tl": <String>[
          "Mas maraming tubig ang dini-displace ng Container 1 kaysa Container 2.",
          "Ang total mass ng Container 2 ay lumilikha ng pababang gravitational force na mas malaki kaysa 200 g na maximum buoyant force na kayang ibigay ng volume nito.",
          "Binabago ng sand ang chemical property ng tubig.",
          "Mas mataas ang density ng Container 1 kaysa Container 2.",
        ],
        "ceb": <String>[
          "Mas daghang tubig ang ma-displace sa Container 1 kaysa Container 2.",
          "Ang total mass sa Container 2 nagmugna og paubos nga gravitational force nga mas dako kaysa 200 g nga maximum buoyant force nga mahatag sa volume niini.",
          "Mausab sa sand ang chemical property sa tubig.",
          "Mas taas ang density sa Container 1 kaysa Container 2.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-3-q-8",
      prompts: <String, String>{
        "en":
            "How can a student modify a simple plastic cup boat to replicate the physics of a traditional Philippine katyig outrigger system?",
        "tl":
            "Paano mababago ng mag-aaral ang simpleng plastic cup boat upang gayahin ang physics ng tradisyonal na Philippine katyig outrigger system?",
        "ceb":
            "Unsaon pag-usab sa estudyante sa simple plastic cup boat aron masundog ang physics sa tradisyonal nga Philippine katyig outrigger system?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Drill holes in the sides of the cup.",
          "Attach two sealed, air-filled drinking straws horizontally across the sides using light tape.",
          "Fill the cup with water before adding coins.",
          "Wrap heavy wire tightly around the bottom of the cup.",
        ],
        "tl": <String>[
          "Butasan ang mga gilid ng cup.",
          "Ikabit nang pahalang sa magkabilang gilid ang dalawang selyadong drinking straw na may hangin gamit ang magaan na tape.",
          "Lagyan muna ng tubig ang cup bago maglagay ng coins.",
          "Balutan nang mahigpit ng mabigat na wire ang ilalim ng cup.",
        ],
        "ceb": <String>[
          "Buhatan og buslot ang kilid sa cup.",
          "Ikabit nga pinahigda sa duha ka kilid ang duha ka sealed drinking straws nga adunay hangin, gamit ang gaan nga tape.",
          "Pun-on og tubig ang cup sa dili pa butangan og coins.",
          "Putosan og bug-at nga wire ang ubos sa cup.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-3-q-9",
      prompts: <String, String>{
        "en":
            "Evaluate the following student proposal: \"To prevent our model boat from sinking, we should use a very thick, heavy iron sheet instead of thin aluminum foil, keeping the dimensions the same.\" Is this proposal sound?",
        "tl":
            "Suriin ang mungkahi ng mag-aaral: â€œUpang hindi lumubog ang model boat, gagamit kami ng napakakapal at mabigat na iron sheet sa halip na manipis na aluminum foil, ngunit pananatilihin ang parehong dimensions.â€ Tama ba ang mungkahing ito?",
        "ceb":
            "I-evaluate ang proposal sa estudyante: â€œAron dili malunod ang among model boat, mogamit mi og baga ug bug-at nga iron sheet imbes nga nipis nga aluminum foil, apan parehas gihapon ang dimensions.â€ Maayo ba kini nga proposal?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Yes; heavier materials automatically displace more water.",
          "No; iron has a much higher density, adding large structural mass that consumes available buoyant force before cargo is even added.",
          "Yes; iron is waterproof while foil is not.",
          "No; iron expands when placed in tap water.",
        ],
        "tl": <String>[
          "Oo; awtomatikong mas maraming tubig ang dini-displace ng mas mabibigat na material.",
          "Hindi; mas mataas ang density ng iron kaya malaki ang madadagdag na structural mass at mababawasan ang available buoyant force bago pa maglagay ng cargo.",
          "Oo; waterproof ang iron samantalang hindi waterproof ang foil.",
          "Hindi; lumalawak ang iron kapag inilagay sa tap water.",
        ],
        "ceb": <String>[
          "Oo; awtomatikong mas daghang tubig ang ma-displace sa bug-at nga materials.",
          "Dili; mas taas ang density sa iron, busa modugang og dako nga structural mass ug mahurot ang available buoyant force bisan wala pa butangi og cargo.",
          "Oo; waterproof ang iron samtang dili waterproof ang foil.",
          "Dili; molapad ang iron kon ibutang sa tap water.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-3-q-10",
      prompts: <String, String>{
        "en":
            "A student group is assigning roles for their floating model activity: Partner 1 crafts the hull, Partner 2 adds test weights gently, and Partner 3 records data in the table. How does this setup support activity success?",
        "tl":
            "Nagtatalaga ng roles ang isang student group: si Partner 1 ang gagawa ng hull, si Partner 2 ang maingat na maglalagay ng test weights, at si Partner 3 ang magtatala ng data. Paano nakatutulong ang setup na ito?",
        "ceb":
            "Nagbahin og roles ang usa ka student group: si Partner 1 ang mohimo sa hull, si Partner 2 ang maampingong modugang sa test weights, ug si Partner 3 ang morekord sa data sa table. Giunsa niini pagtabang sa kalampusan sa activity?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "It wastes time by involving too many people.",
          "It demonstrates effective cooperation and procedural consistency, minimizing observational errors during testing.",
          "It allows Partner 2 to change the rules during testing.",
          "It reduces the weight of the coins being tested.",
        ],
        "tl": <String>[
          "Nag-aaksaya ito ng oras dahil maraming taong kasali.",
          "Ipinapakita nito ang mahusay na cooperation at pare-parehong pagsunod sa procedure, kaya nababawasan ang observational errors habang nagte-test.",
          "Nagbibigay ito ng pagkakataon kay Partner 2 na baguhin ang rules habang nagte-test.",
          "Binabawasan nito ang weight ng coins.",
        ],
        "ceb": <String>[
          "Nag-usik kini og oras kay daghan kaayog tawo.",
          "Nagpakita kini og maayong cooperation ug consistent nga pagsunod sa procedure, busa maminusan ang observational errors sa testing.",
          "Makahatag kini kang Partner 2 og higayon nga usbon ang rules samtang nag-test.",
          "Moubos ang weight sa coins tungod niini.",
        ],
      },
      answer: 1,
    ),
  ],
  <QuizItem>[
    QuizItem(
      id: "s7-own-set-4-q-1",
      prompts: <String, String>{
        "en":
            "What occurs when the downward gravitational force of a model boat equals the upward buoyant force of the displaced water?",
        "tl":
            "Ano ang nangyayari kapag magkapantay ang pababang gravitational force ng model boat at pataas na buoyant force ng tubig na dini-displace nito?",
        "ceb":
            "Unsay mahitabo kon magkaparehas ang paubos nga gravitational force sa model boat ug ang pataas nga buoyant force sa tubig nga iyang na-displace?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The boat accelerates upwards",
          "The boat floats in static equilibrium",
          "The boat sinks rapidly",
          "The boat turns upside down",
        ],
        "tl": <String>[
          "Bumibilis paitaas ang bangka.",
          "Lumulutang ang bangka sa static equilibrium.",
          "Mabilis na lumulubog ang bangka.",
          "Tumataob ang bangka.",
        ],
        "ceb": <String>[
          "Mopaspas pataas ang bangka.",
          "Molutaw ang bangka sa static equilibrium.",
          "Paspas nga malunod ang bangka.",
          "Matumba ang bangka.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-4-q-2",
      prompts: <String, String>{
        "en":
            "When planning an activity to compare two boat models, why is it necessary to use the same size and type of coins across all trials?",
        "tl":
            "Kapag naghahambing ng dalawang boat models, bakit kailangang pareho ang size at type ng coins na gagamitin sa lahat ng trials?",
        "ceb":
            "Sa pagplano og activity aron itandi ang duha ka boat models, nganong kinahanglan parehas ang size ug klase sa coins sa tanang trials?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "To ensure the independent variable of mass added per coin is uniform and measurable",
          "To make the activity look colorful",
          "To change the density of the water",
          "To increase the overall volume of the basin",
        ],
        "tl": <String>[
          "Upang pare-pareho at nasusukat ang independent variable na mass na idinadagdag sa bawat coin.",
          "Para maging makulay ang activity.",
          "Para mabago ang density ng tubig.",
          "Para madagdagan ang kabuuang volume ng basin.",
        ],
        "ceb": <String>[
          "Aron parehas ug masukod ang independent variable nga mass nga idugang sa matag coin.",
          "Aron nindot tan-awon ang activity.",
          "Aron mausab ang density sa tubig.",
          "Aron modako ang total volume sa basin.",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s7-own-set-4-q-3",
      prompts: <String, String>{
        "en":
            "What happens to the waterline of a floating craft as cargo mass is added?",
        "tl":
            "Ano ang nangyayari sa waterline ng lumulutang na bangka habang dinadagdagan ito ng cargo mass?",
        "ceb":
            "Unsay mahitabo sa waterline sa naglutaw nga craft samtang modugang ang cargo mass?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The waterline drops lower relative to the craft (craft rises)",
          "The waterline moves higher up the craft's hull (craft sinks deeper)",
          "The waterline stays completely still",
          "The craft's volume shrinks",
        ],
        "tl": <String>[
          "Bumaba ang waterline kaugnay ng bangka (umaangat ang bangka).",
          "Umaakyat ang waterline sa hull ng bangka (mas lumulubog ang bangka).",
          "Hindi gumagalaw ang waterline.",
          "Lumiliit ang volume ng bangka.",
        ],
        "ceb": <String>[
          "Moubos ang waterline kon itandi sa bangka (mosaka ang bangka).",
          "Mosaka ang waterline sa hull (mas molalom ang bangka).",
          "Dili gyud molihok ang waterline.",
          "Mokunhod ang volume sa bangka.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-4-q-4",
      prompts: <String, String>{
        "en":
            "Which item serves as a safe, accessible household substitute for heavy commercial test weights in a student physics activity?",
        "tl":
            "Aling bagay ang ligtas at madaling makuhang pamalit sa mabibigat na commercial test weights para sa student physics activity?",
        "ceb":
            "Unsang butanga ang luwas ug dali makit-an sa balay nga kapuli sa bug-at nga commercial test weights sa student physics activity?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Mercury liquid",
          "Uniform Philippine 1-peso coins or small equal-sized pebbles",
          "Sharp metal blades",
          "Large lead blocks",
        ],
        "tl": <String>[
          "Liquid mercury",
          "Pare-parehong Philippine 1-peso coins o maliliit na pebbles na magkakapareho ang laki",
          "Matutulis na metal blades",
          "Malalaking lead blocks",
        ],
        "ceb": <String>[
          "Liquid mercury",
          "Parehas nga Philippine 1-peso coins o gagmay nga pebbles nga parehas og gidak-on",
          "Hait nga metal blades",
          "Dagkong lead blocks",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-4-q-5",
      prompts: <String, String>{
        "en":
            "A student team builds a model boat that floats well when empty. However, when loaded with 5 coins, water enters through low side walls and it sinks. Which targeted redesign directly solves this issue?",
        "tl":
            "Maayos na lumulutang ang model boat ng isang team kapag walang laman. Ngunit nang lagyan ito ng 5 coins, pumasok ang tubig sa mabababang side walls at lumubog ito. Aling redesign ang direktang makalulutas sa problema?",
        "ceb":
            "Maayo molutaw ang model boat sa usa ka team kon walay sulod. Apan sa dihang butangan og 5 ka coins, mosulod ang tubig sa ubos nga side walls ug malunod kini. Unsang redesign ang direktang makasulbad niini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Add 5 more coins to press it down.",
          "Increase vertical wall height while maintaining base area to increase maximum hollow volume without adding significant mass.",
          "Make the bottom smaller and thicker.",
          "Use saltwater instead of tap water without altering the boat.",
        ],
        "tl": <String>[
          "Magdagdag pa ng 5 coins upang mas madiin ito pababa.",
          "Taasan ang vertical walls habang pinananatili ang base area upang madagdagan ang maximum hollow volume nang hindi gaanong nadaragdagan ang mass.",
          "Paliitin at pakapalin ang ilalim.",
          "Gumamit ng saltwater sa halip na tap water nang hindi binabago ang bangka.",
        ],
        "ceb": <String>[
          "Dugangan pa og 5 ka coins aron mas mapugos kini paubos.",
          "Taasan ang vertical walls samtang parehas ang base area aron modako ang maximum hollow volume nga gamay ra ang dugang nga mass.",
          "Pahig-ot ug pakapalan ang ubos.",
          "Ilisan og saltwater ang tap water nga walay usbon sa bangka.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-4-q-6",
      prompts: <String, String>{
        "en":
            "Analyze the trade-off in boat design: Increasing hull size increases volume (buoyancy), but requires more material (mass). What is the optimal strategy for maximum cargo capacity?",
        "tl":
            "Suriin ang trade-off sa boat design: pinalalaki ng hull size ang volume at buoyancy, ngunit nangangailangan ito ng mas maraming material at mass. Ano ang pinakamainam na strategy para sa maximum cargo capacity?",
        "ceb":
            "Susiha ang trade-off sa boat design: ang pagpadako sa hull mopadako sa volume ug buoyancy, apan nagkinahanglan usab og dugang material ug mass. Unsay pinakamaayong strategy aron makadala og pinakadaghang cargo?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Use thick, heavy materials to build small hulls.",
          "Use thin, rigid, low-density materials to form large, hollow shapes that maximize enclosed volume per unit mass.",
          "Minimize volume to keep total mass as low as possible.",
          "Fill the inside of the hull with solid plastic.",
        ],
        "tl": <String>[
          "Gumamit ng makakapal at mabibigat na material upang gumawa ng maliliit na hull.",
          "Gumamit ng manipis, matibay, at low-density materials upang makabuo ng malalaki at hollow na hugis na may pinakamalaking enclosed volume sa bawat unit ng mass.",
          "Bawasan ang volume hangga't maaari upang mababa ang total mass.",
          "Punuin ng solid plastic ang loob ng hull.",
        ],
        "ceb": <String>[
          "Mogamit og baga ug bug-at nga materials sa paghimo og gagmay nga hull.",
          "Mogamit og nipis, lig-on, ug low-density nga materials aron makahimo og dako ug hollow nga porma nga adunay pinakadakong enclosed volume matag unit sa mass.",
          "Pamenosan ang volume aron gamay ang total mass.",
          "Pun-on og solid plastic ang sulod sa hull.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-4-q-7",
      prompts: <String, String>{
        "en":
            "Two student groups present their practical testing logs:\nGroup X: Uses a 100 cmÂ³ barge; holds 12 coins.\nGroup Y: Uses a 100 cmÂ³ barge with plastic straw outriggers; holds 19 coins.\nWhat conclusion can be drawn regarding the outriggers?",
        "tl":
            "Nagpakita ang dalawang grupo ng kanilang practical testing logs:\nâ€¢ Group X: gumagamit ng 100 cmÂ³ na barge at nakapagdala ng 12 coins.\nâ€¢ Group Y: gumagamit ng 100 cmÂ³ na barge na may plastic straw outriggers at nakapagdala ng 19 coins.\nAnong konklusyon ang maaaring gawin tungkol sa outriggers?",
        "ceb":
            "Gipakita sa duha ka student groups ang ilang practical testing logs:\nâ€¢ Group X: naggamit og 100 cmÂ³ nga barge ug nakadala og 12 ka coins.\nâ€¢ Group Y: naggamit og 100 cmÂ³ nga barge nga adunay plastic straw outriggers ug nakadala og 19 ka coins.\nUnsang conclusion ang makuha bahin sa outriggers?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Outriggers reduced the buoyant force.",
          "Outriggers added trapped air volume and stability, allowing the boat to carry higher mass before tipping or submerging.",
          "Group Y used lighter coins than Group X.",
          "Outriggers increased the total weight of the boat beyond its limit.",
        ],
        "tl": <String>[
          "Binawasan ng outriggers ang buoyant force.",
          "Nagdagdag ang outriggers ng trapped-air volume at stability kaya mas malaking mass ang kayang dalhin bago tumagilid o lumubog.",
          "Mas magagaan ang coins ng Group Y kaysa Group X.",
          "Dinagdagan ng outriggers ang total weight lampas sa limit ng bangka.",
        ],
        "ceb": <String>[
          "Gipakunhod sa outriggers ang buoyant force.",
          "Midugang ang outriggers og trapped-air volume ug stability, busa mas bug-at nga mass ang madala sa bangka sa dili pa kini motagilid o malunod.",
          "Mas gaan ang coins sa Group Y kaysa Group X.",
          "Gipabug-at sa outriggers ang bangka labaw sa iyang limit.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-4-q-8",
      prompts: <String, String>{
        "en":
            "You are tasked with creating a step-by-step activity guide for Grade 11 peers to test floating models. Which order of steps is logically sound?",
        "tl":
            "Inatasan kang gumawa ng step-by-step activity guide para sa Grade 11 peers na susubok ng floating models. Aling pagkakasunod-sunod ang lohikal?",
        "ceb":
            "Gisugo ka sa paghimo og step-by-step activity guide para sa Grade 11 peers nga mosulay og floating models. Unsang han-ay sa steps ang lohikal?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Add coins â†’ Calculate density â†’ Choose materials â†’ Build hull",
          "Select lightweight materials â†’ Plan variables â†’ Build model â†’ Conduct trial loadings â†’ Log data",
          "Log data â†’ Sink boat â†’ Select materials â†’ Measure water volume",
          "Build model â†’ Log data â†’ Change water â†’ Plan variables",
        ],
        "tl": <String>[
          "Magdagdag ng coins â†’ kalkulahin ang density â†’ pumili ng materials â†’ buuin ang hull.",
          "Pumili ng magagaan na materials â†’ planuhin ang variables â†’ buuin ang model â†’ magsagawa ng loading trials â†’ itala ang data.",
          "Itala ang data â†’ palubugin ang bangka â†’ pumili ng materials â†’ sukatin ang water volume.",
          "Buuin ang model â†’ itala ang data â†’ palitan ang tubig â†’ planuhin ang variables.",
        ],
        "ceb": <String>[
          "Dugang coins â†’ kwentahon ang density â†’ pilion ang materials â†’ himoon ang hull.",
          "Pilion ang gaan nga materials â†’ planohon ang variables â†’ himoon ang model â†’ buhaton ang loading trials â†’ irekord ang data.",
          "Irekord ang data â†’ palunuron ang bangka â†’ pilion ang materials â†’ sukdon ang water volume.",
          "Himoong model â†’ irekord ang data â†’ ilisan ang tubig â†’ planohon ang variables.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-4-q-9",
      prompts: <String, String>{
        "en":
            "A flood response team needs a lightweight, makeshift raft that can carry heavy emergency supplies across a river. Based on Session 7 concepts, which design is most effective?",
        "tl":
            "Kailangan ng flood response team ng magaan na pansamantalang raft na kayang magdala ng mabibigat na emergency supplies sa ilog. Batay sa Session 7, aling design ang pinakamabisa?",
        "ceb":
            "Nagkinahanglan ang flood response team og gaan nga temporary raft nga makadala og bug-at nga emergency supplies tabok sa suba. Base sa Session 7, unsang design ang labing epektibo?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "A platform made of solid wooden logs bound tightly with zero air space.",
          "A wide platform mounted on hollow, sealed plastic drums arranged symmetrically on both sides.",
          "A narrow, deep metal box with high density.",
          "A thin sheet of plastic floating flat without sidewalls.",
        ],
        "tl": <String>[
          "Platform na gawa sa solid wooden logs na mahigpit na pinagdugtong at walang air space.",
          "Malapad na platform na nakakabit sa mga selyadong plastic drums na may hangin at maayos ang pagkakaayos sa magkabilang gilid.",
          "Makitid at malalim na metal box na may mataas na density.",
          "Manipis na plastic sheet na nakalutang nang patag at walang sidewalls.",
        ],
        "ceb": <String>[
          "Platform nga hinimo sa solid wooden logs nga hugot nga gihiusa ug walay air space.",
          "Lapad nga platform nga gitaoran og sealed plastic drums nga adunay hangin ug patas ang pagkahan-ay sa duha ka kilid.",
          "Pig-ot ug lawom nga metal box nga taas og density.",
          "Nipis nga plastic sheet nga naglutaw nga patag ug walay sidewalls.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-4-q-10",
      prompts: <String, String>{
        "en":
            "During a laboratory activity, a group notices their water basin is sliding on a smooth desk. What safety adjustment should be made immediately?",
        "tl":
            "Habang nasa laboratory activity, napansin ng grupo na dumudulas ang water basin sa makinis na desk. Anong safety adjustment ang dapat gawin agad?",
        "ceb":
            "Sa laboratory activity, namatikdan sa grupo nga nag-slide ang water basin sa hamis nga lamesa. Unsang safety adjustment ang angay buhaton dayon?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Continue testing quickly before it slips further.",
          "Place a non-slip rubber mat or dry towel beneath the basin and secure all electrical equipment away from the desk.",
          "Pour out half the water onto the desk surface.",
          "Hold the basin with one hand while loading weights with the other.",
        ],
        "tl": <String>[
          "Ipagpatuloy agad ang testing bago pa ito tuluyang dumulas.",
          "Maglagay ng non-slip rubber mat o tuyong towel sa ilalim ng basin at ilayo ang lahat ng electrical equipment sa desk.",
          "Itapon ang kalahati ng tubig sa ibabaw ng desk.",
          "Hawakan ang basin gamit ang isang kamay habang naglalagay ng weights gamit ang isa pa.",
        ],
        "ceb": <String>[
          "Padayonon dayon ang testing sa dili pa kini mas mo-slide.",
          "Butangan og non-slip rubber mat o uga nga towel ilalom sa basin ug ipahilayo ang tanang electrical equipment sa lamesa.",
          "Ibubo ang katunga sa tubig sa ibabaw sa lamesa.",
          "Kupotan ang basin sa usa ka kamot samtang magbutang og weights sa pikas kamot.",
        ],
      },
      answer: 1,
    ),
  ],
  <QuizItem>[
    QuizItem(
      id: "s7-own-set-5-q-1",
      prompts: <String, String>{
        "en":
            "What relationship exists between the volume of water displaced by a boat hull and the buoyant force acting on it?",
        "tl":
            "Ano ang ugnayan ng volume ng tubig na dini-displace ng hull ng bangka at ng buoyant force na kumikilos dito?",
        "ceb":
            "Unsay relasyon tali sa volume sa tubig nga ma-displace sa hull sa bangka ug sa buoyant force nga molihok niini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "As displaced volume increases, buoyant force increases",
          "As displaced volume increases, buoyant force decreases",
          "Displaced volume has no effect on buoyant force",
          "Displaced volume equals total gravitational force",
        ],
        "tl": <String>[
          "Habang tumataas ang displaced volume, tumataas din ang buoyant force.",
          "Habang tumataas ang displaced volume, bumababa ang buoyant force.",
          "Walang epekto ang displaced volume sa buoyant force.",
          "Katumbas ng displaced volume ang total gravitational force.",
        ],
        "ceb": <String>[
          "Kon modako ang displaced volume, modako usab ang buoyant force.",
          "Kon modako ang displaced volume, mokunhod ang buoyant force.",
          "Walay epekto ang displaced volume sa buoyant force.",
          "Parehas ang displaced volume ug total gravitational force.",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s7-own-set-5-q-2",
      prompts: <String, String>{
        "en":
            "What primary function does a data logging table serve during a floating boat activity?",
        "tl":
            "Ano ang pangunahing gamit ng data logging table sa floating boat activity?",
        "ceb":
            "Unsa ang pangunang gamit sa data logging table sa floating boat activity?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "To decorate the lab report",
          "To systematically record variable inputs (mass/volume) and observed outcomes (float/sink) across trials",
          "To calculate the cost of materials",
          "To measure room temperature",
        ],
        "tl": <String>[
          "Palamuti sa laboratory report.",
          "Sistematikong pagtatala ng variable inputs (mass/volume) at nakitang outcomes (float/sink) sa bawat trial.",
          "Pagkalkula sa halaga ng materials.",
          "Pagsukat sa room temperature.",
        ],
        "ceb": <String>[
          "Pangdekorasyon sa laboratory report.",
          "Sistematikong pagrekord sa variable inputs (mass/volume) ug naobserbahang outcomes (float/sink) sa matag trial.",
          "Pagkwenta sa gasto sa materials.",
          "Pagsukod sa room temperature.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-5-q-3",
      prompts: <String, String>{
        "en":
            "In an experiment testing floating capacity, what is the independent variable when testing a single boat design?",
        "tl":
            "Sa experiment na sumusubok sa floating capacity ng iisang boat design, ano ang independent variable?",
        "ceb":
            "Sa experiment nga nagsulay sa floating capacity sa usa ra ka boat design, unsa ang independent variable?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "The volume of the boat",
          "The amount of cargo mass (number of coins) added",
          "The density of water",
          "The size of the basin",
        ],
        "tl": <String>[
          "Volume ng bangka",
          "Dami ng cargo mass (bilang ng coins) na idinadagdag",
          "Density ng tubig",
          "Laki ng basin",
        ],
        "ceb": <String>[
          "Volume sa bangka",
          "Kadaghanon sa cargo mass (gidaghanon sa coins) nga idugang",
          "Density sa tubig",
          "Gidak-on sa basin",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-5-q-4",
      prompts: <String, String>{
        "en":
            "Why is aluminum foil a popular material for student model-building activities?",
        "tl":
            "Bakit karaniwang ginagamit ang aluminum foil sa student model-building activities?",
        "ceb":
            "Nganong kasagarang gamiton ang aluminum foil sa student model-building activities?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "It is heavy and dense",
          "It is flexible, lightweight, and easy to mold into wide, hollow structures",
          "It dissolves in water",
          "It absorbs fluid quickly",
        ],
        "tl": <String>[
          "Mabigat at mataas ang density nito.",
          "Flexible, magaan, at madaling hubugin bilang malapad at hollow na structure.",
          "Natutunaw ito sa tubig.",
          "Mabilis itong sumisipsip ng fluid.",
        ],
        "ceb": <String>[
          "Bug-at kini ug taas og density.",
          "Flexible, gaan, ug sayon hulmaon nga mahimong lapad ug hollow nga structure.",
          "Matunaw kini sa tubig.",
          "Dali kini mosuyop og fluid.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-5-q-5",
      prompts: <String, String>{
        "en":
            "A student places an empty 30 g plastic container in water; it floats, displacing 30 mL of water. They then load 70 g of coins inside it. Assuming it still floats, how much total water does it now displace?",
        "tl":
            "Naglagay ang isang mag-aaral ng walang lamang plastic container na may mass na 30 g sa tubig. Lumulutang ito at nagdi-displace ng 30 mL na tubig. Pagkatapos, nilagyan niya ito ng 70 g na coins. Kung patuloy itong lumulutang, gaano karaming tubig ang kabuuang madi-displace nito?",
        "ceb":
            "Gibutang sa estudyante ang walay sulod nga plastic container nga adunay mass nga 30 g sa tubig. Milutaw kini ug nag-displace og 30 mL nga tubig. Dayon gibutangan niya kini og 70 g nga coins. Kon naglutaw gihapon kini, pila na ang total nga tubig nga ma-displace niini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "30 mL",
          "70 mL",
          "100 mL",
          "140 mL",
        ],
        "tl": <String>[
          "30 mL",
          "70 mL",
          "100 mL",
          "140 mL",
        ],
        "ceb": <String>[
          "30 mL",
          "70 mL",
          "100 mL",
          "140 mL",
        ],
      },
      answer: 2,
    ),
    QuizItem(
      id: "s7-own-set-5-q-6",
      prompts: <String, String>{
        "en":
            "A model boat design has a maximum volume capacity of 250 cmÂ³ and a structural hull mass of 20 g. Assuming water density is 1 g/cmÂ³, what is the absolute maximum cargo mass this boat can hold before sinking?",
        "tl":
            "Ang isang model boat ay may maximum volume capacity na 250 cmÂ³ at structural hull mass na 20 g. Kung ang density ng tubig ay 1 g/cmÂ³, ano ang absolute maximum cargo mass na kaya nitong dalhin bago lumubog?",
        "ceb":
            "Ang usa ka model boat adunay maximum volume capacity nga 250 cmÂ³ ug structural hull mass nga 20 g. Kon ang density sa tubig kay 1 g/cmÂ³, unsa ang absolute maximum cargo mass nga madala niini sa dili pa malunod?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "250 g",
          "230 g",
          "270 g",
          "20 g",
        ],
        "tl": <String>[
          "250 g",
          "230 g",
          "270 g",
          "20 g",
        ],
        "ceb": <String>[
          "250 g",
          "230 g",
          "270 g",
          "20 g",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-5-q-7",
      prompts: <String, String>{
        "en":
            "Comparing two boats made from identical foil sheets:\nBoat A: Wide flat floor, low 1 cm walls.\nBoat B: Moderate floor area, high 3 cm walls.\nWhen loading coins in calm water, Boat A capsizes early due to small waves touching the rim, while Boat B holds more weight. What design lesson does this demonstrate?",
        "tl":
            "Paghambingin ang dalawang bangkang gawa sa magkaparehong foil sheets:\nBoat A: Malapad ang flat floor ngunit 1 cm ang taas ng walls.\nBoat B: Katamtaman ang floor area ngunit 3 cm ang taas ng walls.\nKapag nilagyan ng coins sa kalmadong tubig, maagang tumataob ang Boat A dahil madaling umabot sa rim ang maliliit na alon, samantalang mas maraming weight ang kaya ng Boat B. Anong design lesson ang ipinapakita nito?",
        "ceb":
            "Itandi ang duha ka bangka nga gihimo gikan sa parehas nga foil sheets:\nBoat A: Lapad ang flat floor apan 1 cm ang gitas-on sa walls.\nBoat B: Katamtaman ang floor area apan 3 cm ang gitas-on sa walls.\nSa pagbutang og coins sa malinawon nga tubig, sayo nga matumba ang Boat A kay ang gagmay nga balod moabot dayon sa rim, samtang mas daghang weight ang madala sa Boat B. Unsang design lesson ang gipakita niini?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Wall height provides essential freeboard margin, preventing water entry when cargo presses the hull deeper.",
          "Flat floors eliminate buoyant force.",
          "Boat A has higher total volume than Boat B.",
          "Wall height increases the mass of coins.",
        ],
        "tl": <String>[
          "Mahalaga ang wall height dahil nagbibigay ito ng freeboard margin at nakatutulong pigilan ang pagpasok ng tubig habang mas lumulubog ang hull dahil sa cargo.",
          "Inaalis ng flat floors ang buoyant force.",
          "Mas malaki ang total volume ng Boat A kaysa Boat B.",
          "Pinapataas ng wall height ang mass ng coins.",
        ],
        "ceb": <String>[
          "Importante ang wall height kay naghatag kini og freeboard margin nga mopugong sa pagsulod sa tubig samtang molalom ang hull tungod sa cargo.",
          "Gikuha sa flat floors ang buoyant force.",
          "Mas dako ang total volume sa Boat A kaysa Boat B.",
          "Gipadako sa wall height ang mass sa coins.",
        ],
      },
      answer: 0,
    ),
    QuizItem(
      id: "s7-own-set-5-q-8",
      prompts: <String, String>{
        "en":
            "You are assigned to evaluate a peer's activity plan for testing boat buoyancy:\nPeer's Plan: \"We will build one foil boat, test it in tap water with coins, then test it in saltwater with rocks, and compare which holds more items.\"\nWhat critical flaw should you point out?",
        "tl":
            "Inatasan kang suriin ang activity plan ng kaklase:\nâ€œGagawa kami ng isang foil boat, susubukan ito sa tap water gamit ang coins, pagkatapos ay susubukan sa saltwater gamit ang rocks at ihahambing kung alin ang mas maraming kayang dalhin.â€\nAnong mahalagang problema ang dapat mong ituro?",
        "ceb":
            "Gisugo ka sa pag-evaluate sa activity plan sa imong kauban:\nâ€œMaghimo mi og usa ka foil boat, sulayan kini sa tap water gamit ang coins, dayon sulayan sa saltwater gamit ang rocks ug itandi kung asa ang mas daghang madala.â€\nUnsang importanteng sayop ang angay nimong ipunting?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Foil cannot float in saltwater.",
          "Too many variables (fluid type AND cargo mass type) are changed at once, making it impossible to isolate the cause of performance differences.",
          "Rocks are too heavy for physics testing.",
          "Coins should only be used in oil.",
        ],
        "tl": <String>[
          "Hindi lumulutang ang foil sa saltwater.",
          "Dalawang variables ang sabay na binabago (fluid type at cargo mass/type), kaya hindi matutukoy kung alin ang dahilan ng pagkakaiba sa performance.",
          "Masyadong mabigat ang rocks para sa physics testing.",
          "Sa oil lamang dapat gumamit ng coins.",
        ],
        "ceb": <String>[
          "Dili molutaw ang foil sa saltwater.",
          "Duha ka variables ang giusab dungan (fluid type ug cargo mass/type), busa dili mailhan kung hain niini ang hinungdan sa kalainan sa performance.",
          "Bug-at ra kaayo ang rocks para sa physics testing.",
          "Sa oil ra ang coins gamiton.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-5-q-9",
      prompts: <String, String>{
        "en":
            "To design a low-cost flood disaster activity for high school students, which material combination best aligns with resourcefulness and session objectives?",
        "tl":
            "Para sa low-cost flood disaster activity ng high school students, aling kombinasyon ng materials ang pinakaangkop sa resourcefulness at objectives ng session?",
        "ceb":
            "Para sa low-cost flood disaster activity sa high school students, unsang kombinasyon sa materials ang labing angay sa resourcefulness ug objectives sa session?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Expensive fiberglass hulls and calibrated brass weights",
          "Recycled PET plastic bottles, discarded aluminum foil, and 1-peso coins",
          "Solid metal blocks and digital force sensors",
          "Single-use plastic bags filled with sand",
        ],
        "tl": <String>[
          "Mahal na fiberglass hulls at calibrated brass weights.",
          "Recycled PET plastic bottles, itinapong aluminum foil, at 1-peso coins.",
          "Solid metal blocks at digital force sensors.",
          "Single-use plastic bags na puno ng sand.",
        ],
        "ceb": <String>[
          "Mahal nga fiberglass hulls ug calibrated brass weights.",
          "Recycled PET plastic bottles, gigamit na nga aluminum foil, ug 1-peso coins.",
          "Solid metal blocks ug digital force sensors.",
          "Single-use plastic bags nga puno og sand.",
        ],
      },
      answer: 1,
    ),
    QuizItem(
      id: "s7-own-set-5-q-10",
      prompts: <String, String>{
        "en":
            "During testing, a group's model boat begins leaking through a small tear in the foil bottom. What cooperative step should the group take to maintain test integrity?",
        "tl":
            "Habang nagte-test, nagsimulang tumagas ang model boat ng isang grupo dahil sa maliit na punit sa foil bottom. Anong cooperative step ang dapat gawin upang mapanatiling valid ang testing?",
        "ceb":
            "Samtang nag-test, nagsugod og tagas ang model boat sa grupo tungod sa gamay nga gisi sa foil bottom. Unsang cooperative step ang angay buhaton aron magpabiling valid ang testing?",
      },
      options: <String, List<String>>{
        "en": <String>[
          "Ignore the leak and record false floating numbers.",
          "Pause testing, dry the hull, repair the tear with a small piece of tape (noting the minor added mass), or reconstruct an identical hull before re-running trials.",
          "Blame the student who built the boat and leave the group.",
          "Pour glue directly into the water basin.",
        ],
        "tl": <String>[
          "Huwag pansinin ang tagas at magtala ng maling floating numbers.",
          "Itigil muna ang testing, patuyuin ang hull, ayusin ang punit gamit ang maliit na tape (at itala ang kaunting dagdag na mass nito), o gumawa ng kaparehong hull bago ulitin ang trials.",
          "Sisihin ang gumawa ng bangka at iwan ang grupo.",
          "Direktang magbuhos ng glue sa water basin.",
        ],
        "ceb": <String>[
          "Pasagdan ang tagas ug irekord ang sayop nga floating numbers.",
          "Hunongon una ang testing, pamalahon ang hull, ayohon ang gisi gamit ang gamay nga tape (ug irekord ang gamay nga dugang nga mass), o maghimo og parehas nga hull sa dili pa usbon ang trials.",
          "Basulon ang estudyante nga naghimo sa bangka ug biyaan ang grupo.",
          "Ibubo diretso ang glue sa water basin.\n\nSHARED",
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
  static const _languageKey = 'session7_quiz_language';
  static const _scoresKey = 'session7_quiz_best_scores';
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  int? setNumber;
  int questionIndex = 0;
  int score = 0;
  int unlockedSet = 1;
  int? selectedChoice;
  bool submitted = false;
  bool finished = false;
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
    if (!submitted) return;
    if (questionIndex < 9) {
      setState(() {
        questionIndex++;
        selectedChoice = null;
        submitted = false;
      });
      return;
    }
    await widget.state.recordQuiz(
      setNumber!,
      score,
      10,
      enumeration: false,
      sessionNumber: 7,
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
      await SessionStageProgress.complete(7, 'own', state: widget.state);
    }
    if (mounted) {
      setState(() {
        var available = 1;
        while (available < 5 && bestScores[available - 1] >= 8) {
          available++;
        }
        unlockedSet = available;
        finished = true;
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
              onSelected: _setLanguage,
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
                label: 'TRY AGAIN',
                icon: Icons.refresh_rounded,
                onTap: () => _startSet(setNumber!)),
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
    required this.onSelected,
  });

  final bool dark;
  final String language;
  final ValueChanged<String> onSelected;

  String get languageName => switch (language) {
        'tl' => 'Filipino',
        'ceb' => 'Bisaya',
        _ => 'English',
      };

  @override
  Widget build(BuildContext context) {
    const languages = <(String, String)>[
      ('en', 'English'),
      ('tl', 'Filipino'),
      ('ceb', 'Bisaya'),
    ];
    return Semantics(
      button: true,
      label: 'Language: $languageName',
      child: PopupMenuButton<String>(
        tooltip: 'Choose language',
        onSelected: onSelected,
        offset: const Offset(0, 58),
        color: dark ? const Color(0xFF071F49) : const Color(0xFFF1FBFF),
        elevation: 10,
        constraints: const BoxConstraints(minWidth: 220, maxWidth: 240),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF13CDE9), width: 2),
        ),
        itemBuilder: (context) => [
          for (final entry in languages)
            PopupMenuItem<String>(
              value: entry.$1,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                decoration: BoxDecoration(
                  color: language == entry.$1
                      ? dark
                          ? const Color(0xFF124979)
                          : const Color(0xFFCFF3FF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(children: [
                  Expanded(
                    child: Text(
                      entry.$2,
                      style: TextStyle(
                        color: dark ? Colors.white : const Color(0xFF09245F),
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (language == entry.$1)
                    const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF058DFF),
                      size: 27,
                    ),
                ]),
              ),
            ),
        ],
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
