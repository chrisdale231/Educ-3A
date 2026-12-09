import 'package:flutter/material.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';

class QuizItem {
  const QuizItem(this.prompt, this.choices, this.answer);
  final String prompt;
  final List<String> choices;
  final int answer;
}

const ownQuizByLanguage = <String, List<QuizItem>>{
  'en': [
    QuizItem(
        'What is the correct instrument for measuring the mass of an object?',
        ['Digital balance', 'Graduated cylinder', 'Ruler', 'Stopwatch'],
        0),
    QuizItem(
        'When mass increases while external volume remains constant, what happens to the object\'s density (ρ = m/V)?',
        [
          'It decreases',
          'It increases',
          'It remains unchanged',
          'It becomes zero'
        ],
        1),
    QuizItem(
        'A block\'s average density is less than water\'s density (1.00 g/cm³). What is its likely behavior in water?',
        [
          'It must sink to the bottom',
          'It floats',
          'It dissolves immediately',
          'It has no gravitational weight'
        ],
        1),
    QuizItem(
        'Which data record is most essential after testing each equal-volume object in water?',
        [
          'Measured mass (with units) and observed floating/sinking behavior',
          'Object color only',
          'Student\'s favorite object',
          'Laboratory table number'
        ],
        0),
    QuizItem(
        'How should a student place an object into the water container during the investigation?',
        [
          'By dropping it from a high position',
          'By pushing it forcefully against the bottom',
          'By tossing it onto the container\'s rim',
          'Gently and carefully into the water'
        ],
        3),
    QuizItem(
        'A sealed block has a mass of 40 g and a volume of 80 cm³. Using ρ = m/V, what is its density and how will it behave in water (ρwater = 1.00 g/cm³)?',
        [
          '2.0 g/cm³ — it will sink',
          '0.5 g/cm³ — it will float',
          '40 g/cm³ — it will sink',
          '120 g/cm³ — it will float'
        ],
        1),
    QuizItem(
        'A 20 g block and a 60 g block have identical volumes of 50 cm³. Why does the 60 g block sink while the 20 g block floats in water?',
        [
          'The 60 g block experiences zero buoyant force.',
          'The 20 g block has greater density than water.',
          'Both blocks have identical weight (W = mg).',
          'The 60 g block has greater weight (W = mg), and its average density (1.2 g/cm³) is greater than water\'s density.'
        ],
        3),
    QuizItem(
        'Why does adding weights inside a floating sealed container cause it to sit lower in water before eventually sinking?',
        [
          'The water loses its upward buoyant force.',
          'Its external volume shrinks as weights are added.',
          'Its downward gravitational weight (W = mg) increases, requiring more displaced water until its weight exceeds the maximum buoyant force.',
          'Gravity stops acting once it is submerged.'
        ],
        2),
    QuizItem(
        'A student wants to fairly test how mass alone affects floating behavior. Which experimental setup should they choose?',
        [
          'Use objects with different volumes and different masses in saltwater and freshwater.',
          'Use different liquids for each object tested.',
          'Use objects with identical external shape and volume, varying only their mass in the same water.',
          'Change both the object\'s shape and mass simultaneously.'
        ],
        2),
    QuizItem(
        'During an experiment, a group notices their digital balance reads 2.5 g when empty, yet they weigh a block and record the unadjusted number without units. How does this affect their investigation?',
        [
          'It invalidates their mass and density (ρ = m/V) comparisons due to systematic measurement error and missing units.',
          'It improves the accuracy of their floating predictions.',
          'It changes the actual gravitational weight of the block.',
          'It has no effect because zeroing the scale is optional.'
        ],
        0),
  ],
  'tl': [
    QuizItem(
        'Ano ang tamang instrumento na ginagamit sa pagsukat ng mass ng isang bagay?',
        ['Digital balance', 'Graduated cylinder', 'Ruler', 'Stopwatch'],
        0),
    QuizItem(
        'Kapag tumaas ang mass habang nananatiling pareho ang external volume, ano ang mangyayari sa density ng isang bagay (ρ = m/V)?',
        [
          'Bababa ito.',
          'Tataas ito.',
          'Mananatili itong pareho.',
          'Magiging zero ito.'
        ],
        1),
    QuizItem(
        'Ang average density ng isang bloke ay mas mababa kaysa sa density ng tubig (1.00 g/cm³). Ano ang malamang na mangyari rito kapag inilagay sa tubig?',
        [
          'Tiyak na lulubog ito sa ilalim.',
          'Lulutang ito.',
          'Agad itong matutunaw.',
          'Mawawalan ito ng gravitational weight.'
        ],
        1),
    QuizItem(
        'Aling tala ng datos ang pinakamahalagang itala pagkatapos subukan sa tubig ang bawat bagay na may magkaparehong volume?',
        [
          'Sinukat na mass (kasama ang unit) at naobserbahang paglutang o paglubog ng bagay.',
          'Kulay lamang ng bagay.',
          'Paboritong bagay ng mag-aaral.',
          'Numero ng mesa sa laboratoryo.'
        ],
        0),
    QuizItem(
        'Paano dapat ilagay ng isang mag-aaral ang isang bagay sa lalagyan ng tubig habang isinasagawa ang pagsisiyasat?',
        [
          'Ihulog ito mula sa mataas na lugar.',
          'Pilit itong itulak hanggang sa ilalim.',
          'Ihagis ito sa gilid ng lalagyan.',
          'Dahan-dahan at maingat itong ilagay sa tubig.'
        ],
        3),
    QuizItem(
        'Ang isang selyadong bloke ay may mass na 40 g at volume na 80 cm³. Gamit ang ρ = m/V, ano ang density nito at ano ang magiging kilos nito sa tubig (1.00 g/cm³)?',
        [
          '2.0 g/cm³ — lulubog ito.',
          '0.5 g/cm³ — lulutang ito.',
          '40 g/cm³ — lulubog ito.',
          '120 g/cm³ — lulutang ito.'
        ],
        1),
    QuizItem(
        'Ang isang bloke na may mass na 20 g at isa pang bloke na may mass na 60 g ay may magkaparehong volume na 50 cm³. Bakit lumulubog ang bloke na 60 g samantalang lumulutang ang bloke na 20 g sa tubig?',
        [
          'Walang nararanasang buoyant force ang bloke na 60 g.',
          'Mas mataas ang density ng bloke na 20 g kaysa sa tubig.',
          'Magkapareho ang timbang ng dalawang bloke (W = mg).',
          'Mas mataas ang timbang ng bloke na 60 g (W = mg), at ang average density nito (1.2 g/cm³) ay mas mataas kaysa sa density ng tubig.'
        ],
        3),
    QuizItem(
        'Bakit mas lumulubog sa tubig ang isang nakalutang na selyadong lalagyan kapag dinagdagan ito ng mga pabigat bago tuluyang lumubog?',
        [
          'Nawawala ang pataas na buoyant force ng tubig.',
          'Lumiliit ang external volume nito habang dinadagdagan ng mga pabigat.',
          'Tumataas ang pababang gravitational weight nito (W = mg), kaya kailangan nitong magpalitaw ng mas maraming tubig hanggang lumampas ang timbang nito sa pinakamataas na buoyant force.',
          'Humihinto ang gravity kapag lubusan na itong nakalubog.'
        ],
        2),
    QuizItem(
        'Nais ng isang mag-aaral na patas na masubukan kung paano naaapektuhan ng mass lamang ang kakayahan ng isang bagay na lumutang. Aling eksperimental na setup ang dapat niyang piliin?',
        [
          'Gumamit ng mga bagay na may magkakaibang volume at mass sa saltwater at freshwater.',
          'Gumamit ng magkakaibang liquid para sa bawat bagay na susubukan.',
          'Gumamit ng mga bagay na may magkaparehong external shape at volume, at baguhin lamang ang mass ng mga ito habang gumagamit ng iisang tubig.',
          'Sabay na baguhin ang hugis at mass ng mga bagay.'
        ],
        2),
    QuizItem(
        'Habang nagsasagawa ng eksperimento, napansin ng isang grupo na ang digital balance ay nagpapakita ng 2.5 g kahit walang laman ito. Gayunpaman, sinukat nila ang isang bloke at itinala ang numerong ipinakita nang hindi ito itinama at walang unit. Paano nito maaapektuhan ang kanilang pagsisiyasat?',
        [
          'Magiging hindi wasto ang kanilang paghahambing ng mass at density (ρ = m/V) dahil sa sistematikong pagkakamali sa pagsukat at kawalan ng unit.',
          'Mapapabuti nito ang katumpakan ng kanilang mga hula tungkol sa paglutang.',
          'Mabago nito ang aktuwal na gravitational weight ng bloke.',
          'Wala itong epekto dahil opsyonal lamang ang pag-zero sa scale.'
        ],
        0),
  ],
  'ceb': [
    QuizItem(
        'Unsa ang hustong instrumento nga gamiton sa pagsukod sa mass sa usa ka butang?',
        ['Digital balance', 'Graduated cylinder', 'Ruler', 'Stopwatch'],
        0),
    QuizItem(
        'Kung modaghan ang mass samtang nagpabiling parehas ang external volume, unsa ang mahitabo sa density sa usa ka butang (ρ = m/V)?',
        [
          'Mokunhod kini.',
          'Modaghan kini.',
          'Magpabiling parehas kini.',
          'Mahimong zero kini.'
        ],
        1),
    QuizItem(
        'Ang average density sa usa ka bloke mas ubos kaysa sa density sa tubig (1.00 g/cm³). Unsa ang lagmit nga mahitabo niini kung ibutang sa tubig?',
        [
          'Siguradong malunod kini hangtod sa ilalom.',
          'Molutaw kini.',
          'Matunaw dayon kini.',
          'Mawad-an kini og gravitational weight.'
        ],
        1),
    QuizItem(
        'Unsang talaan sa datos ang labing importante nga irekord human sulayan sa tubig ang matag butang nga adunay parehas nga volume?',
        [
          'Gisukod nga mass (uban ang unit) ug naobserbahang paglutaw o pagkalunod sa butang.',
          'Kolor lamang sa butang.',
          'Paboritong butang sa estudyante.',
          'Numero sa lamesa sa laboratoryo.'
        ],
        0),
    QuizItem(
        'Giunsa pagbutang sa estudyante ang usa ka butang ngadto sa sudlanan sa tubig panahon sa imbestigasyon?',
        [
          'Ihulog kini gikan sa taas nga lugar.',
          'Pugson kini og tulod hangtod sa ilalom.',
          'Iitsa kini ngadto sa ngilit sa sudlanan.',
          'Hinay-hinay ug maampingong ibutang kini sa tubig.'
        ],
        3),
    QuizItem(
        'Ang usa ka siradong bloke adunay mass nga 40 g ug volume nga 80 cm³. Gamit ang ρ = m/V, unsa ang density niini ug unsa ang mahitabo niini sa tubig (1.00 g/cm³)?',
        [
          '2.0 g/cm³ — malunod kini.',
          '0.5 g/cm³ — molutaw kini.',
          '40 g/cm³ — malunod kini.',
          '120 g/cm³ — molutaw kini.'
        ],
        1),
    QuizItem(
        'Ang usa ka bloke nga adunay mass nga 20 g ug laing bloke nga adunay mass nga 60 g adunay parehas nga volume nga 50 cm³. Ngano nga malunod ang bloke nga 60 g samtang molutaw ang bloke nga 20 g sa tubig?',
        [
          'Walay buoyant force nga masinati ang bloke nga 60 g.',
          'Mas taas ang density sa bloke nga 20 g kaysa sa tubig.',
          'Parehas ang gibug-aton sa duha ka bloke (W = mg).',
          'Mas dako ang gibug-aton sa bloke nga 60 g (W = mg), ug ang average density niini (1.2 g/cm³) mas taas kaysa sa density sa tubig.'
        ],
        3),
    QuizItem(
        'Ngano nga mas molalom sa tubig ang usa ka siradong sudlanan nga naglutaw kung dugangan kini og mga pabug-at sa sulod sa dili pa kini hingpit nga malunod?',
        [
          'Mawala ang pataas nga buoyant force sa tubig.',
          'Mokunhod ang external volume niini samtang gidugangan og mga pabug-at.',
          'Modaghan ang paubos nga gravitational weight niini (W = mg), busa kinahanglan kini mopahawa og mas daghang tubig hangtod molapas ang gibug-aton niini sa pinakataas nga buoyant force.',
          'Mohunong ang gravity kung hingpit na kini nga nalubog.'
        ],
        2),
    QuizItem(
        'Gusto sa usa ka estudyante nga patas nga masulayan kung giunsa pag-apekto sa mass lamang ang abilidad sa usa ka butang nga molutaw. Unsang experimental setup ang angay niyang pilion?',
        [
          'Mogamit og mga butang nga lahi-lahi ang volume ug mass sa saltwater ug freshwater.',
          'Mogamit og lain-laing liquid para sa matag butang nga sulayan.',
          'Mogamit og mga butang nga parehas ang external shape ug volume, ug ang mass lamang ang usbon samtang mogamit sa samang tubig.',
          'Dungan nga usbon ang porma ug mass sa mga butang.'
        ],
        2),
    QuizItem(
        'Samtang nagahimo og eksperimento, namatikdan sa usa ka grupo nga ang digital balance nagpakita og 2.5 g bisan walay sulod niini. Bisan pa niini, gisukod nila ang usa ka bloke ug girekord ang numero nga gipakita nga wala kini gitul-id ug walay unit. Unsa ang epekto niini sa ilang imbestigasyon?',
        [
          'Mahimong dili balido ang ilang pagtandi sa mass ug density (ρ = m/V) tungod sa sistematikong sayop sa pagsukod ug kakulang sa unit.',
          'Mapauswag niini ang katukma sa ilang mga panagna bahin sa paglutaw.',
          'Mausab niini ang aktuwal nga gravitational weight sa bloke.',
          'Wala kini\'y epekto tungod kay dili kinahanglan ang pag-zero sa scale.'
        ],
        0),
  ],
};

const ownQuizQuestionCount = 10;

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int? setNumber;
  int questionIndex = 0;
  int score = 0;
  int? selectedChoice;
  bool submitted = false;
  bool finished = false;
  bool reviewingAnswers = false;
  String quizLanguage = 'en';
  List<Map<String, Object?>> answers = <Map<String, Object?>>[];

  QuizItem get current => ownQuizByLanguage[quizLanguage]![questionIndex];

  @override
  void initState() {
    super.initState();
    quizLanguage = widget.state.languageCode;
  }

  void _setQuizLanguage(String language) {
    setState(() => quizLanguage = language);
    if (language == 'en' || language == 'tl') {
      widget.state.setLanguage(language);
    }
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
      reviewingAnswers = false;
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
    if (questionIndex < ownQuizQuestionCount - 1) {
      _showQuestion(questionIndex + 1);
      return;
    }
    await widget.state.recordQuiz(
      3,
      score,
      ownQuizQuestionCount,
      enumeration: false,
      answers: answers,
    );
    await SessionStageProgress.complete(3, 'own', state: widget.state);
    if (mounted) {
      setState(() => finished = true);
    }
  }

  void _back() {
    if (reviewingAnswers) {
      setState(() => reviewingAnswers = false);
      return;
    }
    if (setNumber != null && !finished) {
      if (questionIndex > 0) {
        _showQuestion(questionIndex - 1);
      } else {
        setState(() => setNumber = null);
      }
      return;
    }
    widget.audio.effect('tap');
    if (setNumber != null) {
      setState(() => setNumber = null);
    } else {
      Navigator.pop(context);
    }
  }

  void _showQuestion(int index) {
    final savedAnswer = index < answers.length ? answers[index] : null;
    setState(() {
      questionIndex = index;
      selectedChoice = savedAnswer?['selected_choice_index'] as int?;
      submitted = savedAnswer != null;
    });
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
                          ? reviewingAnswers
                              ? _reviewAnswers(dark)
                              : _results(dark)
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
    return ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
        children: [
          _QuizHeader(
            dark: dark,
            title: '',
            titleWidget: _OwnSessionBadge(dark: dark),
            onBack: _back,
            trailing: _LanguageButton(
              dark: dark,
              language: quizLanguage,
              onSelected: _setQuizLanguage,
            ),
          ),
          const SizedBox(height: 14),
          _ProgressPanel(dark: dark),
          const SizedBox(height: 20),
          _SetCard(
            number: 1,
            title: 'Multiple-Choice',
            unlocked: true,
            dark: dark,
            onTap: () => _startSet(1),
          ),
        ]);
  }

  Widget _question(bool dark) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
        children: [
          _QuizHeader(
            dark: dark,
            title: 'Own Quiz',
            subtitle: 'Question ${questionIndex + 1} of $ownQuizQuestionCount',
            onBack: _back,
            trailing: _ScoreBadge(score: score, dark: dark),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (questionIndex + 1) / ownQuizQuestionCount,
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
                  'QUESTION ${questionIndex + 1}',
                  style: const TextStyle(
                    color: Color(0xFF0DBBD6),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  current.prompt,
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
          for (var i = 0; i < current.choices.length; i++) ...[
            _AnswerChoice(
              letter: String.fromCharCode(65 + i),
              text: current.choices[i],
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
            _SubmitAnswerButton(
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
                            ? 'Correct!'
                            : 'Correct answer: ${String.fromCharCode(65 + current.answer)}',
                        style: const TextStyle(fontWeight: FontWeight.w700))),
              ]),
            ),
            const SizedBox(height: 14),
            if (questionIndex == ownQuizQuestionCount - 1)
              _SeeResultButton(onTap: _next)
            else
              _NextQuestionButton(onTap: _next),
          ],
        ],
      );

  Widget _results(bool dark) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
        children: [
          _QuizHeader(dark: dark, title: 'Quiz Results', onBack: _back),
          const SizedBox(height: 14),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 9),
              decoration: BoxDecoration(
                color: dark ? const Color(0xE60B2858) : Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFF19CDEB), width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x44009EEB), blurRadius: 12),
                ],
              ),
              child: Text(
                'SESSION 3 • OWN',
                style: TextStyle(
                  color: dark ? Colors.white : const Color(0xFF082568),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _GlassPanel(
            dark: dark,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
            child: Column(
              children: [
                Image.asset(
                  'assets/images/quiz_progress_button.png',
                  width: 128,
                  height: 128,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Expanded(child: Divider(color: Color(0xFF50D7E9))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Text(
                        'QUIZ COMPLETE',
                        style: TextStyle(
                          color: dark
                              ? const Color(0xFF70EAFF)
                              : const Color(0xFF0877B5),
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: Color(0xFF50D7E9))),
                  ],
                ),
                Text(
                  '$score / $ownQuizQuestionCount',
                  style: TextStyle(
                    color: dark ? Colors.white : const Color(0xFF061A5B),
                    fontSize: 72,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '$ownQuizQuestionCount questions completed',
                  style: TextStyle(
                    color: dark
                        ? const Color(0xFFB8D9F5)
                        : const Color(0xFF304768),
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 24),
                _AnimatedTryAgainButton(onTap: () => _startSet(1)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 62,
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => reviewingAnswers = true),
                    icon: const Icon(Icons.menu_book_rounded, size: 30),
                    label: const Text('REVIEW ANSWERS'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: dark
                          ? const Color(0xFF70EAFF)
                          : const Color(0xFF075BB0),
                      side:
                          const BorderSide(color: Color(0xFF12C6E8), width: 2),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setState(() => setNumber = null),
                  child: Text(
                    'BACK TO ALL SETS',
                    style: TextStyle(
                      color: dark
                          ? const Color(0xFF70EAFF)
                          : const Color(0xFF075BB0),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _reviewAnswers(bool dark) {
    final questions = ownQuizByLanguage[quizLanguage]!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
      children: [
        _QuizHeader(dark: dark, title: 'Review Answers', onBack: _back),
        const SizedBox(height: 16),
        for (var index = 0; index < questions.length; index++) ...[
          _ReviewAnswerCard(
            dark: dark,
            number: index + 1,
            question: questions[index],
            selectedIndex: answers[index]['selected_choice_index']! as int,
          ),
          const SizedBox(height: 14),
        ],
        OutlinedButton.icon(
          onPressed: () => setState(() => reviewingAnswers = false),
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text('BACK TO RESULTS'),
        ),
      ],
    );
  }
}

class _QuizHeader extends StatelessWidget {
  const _QuizHeader({
    required this.dark,
    required this.title,
    required this.onBack,
    this.subtitle,
    this.trailing,
    this.titleWidget,
  });

  final bool dark;
  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final Widget? trailing;
  final Widget? titleWidget;

  Widget _backButton() => Semantics(
        button: true,
        label: 'Back',
        child: InkWell(
          onTap: onBack,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 68,
            height: 68,
            child: Image.asset(
              dark
                  ? 'assets/images/button_back.png'
                  : 'assets/images/light_button.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (titleWidget != null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final badgeWidth = constraints.maxWidth >= 560
              ? 220.0
              : constraints.maxWidth >= 440
                  ? 170.0
                  : 120.0;
          return SizedBox(
            height: 104,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _backButton(),
                ),
                Center(
                  child: SizedBox(
                    width: badgeWidth,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: titleWidget!,
                    ),
                  ),
                ),
                if (trailing != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: trailing!,
                  ),
              ],
            ),
          );
        },
      );
    }

    return SizedBox(
      height: 84,
      child: Row(
        children: [
          _backButton(),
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
}

class _OwnSessionBadge extends StatelessWidget {
  const _OwnSessionBadge({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 210,
          height: 96,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 47,
                    height: 43,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          Icons.adjust_rounded,
                          size: 43,
                          color: dark
                              ? const Color(0xFF61E9FF)
                              : const Color(0xFF0758B5),
                        ),
                        const Positioned(
                          right: -1,
                          top: -4,
                          child: Icon(
                            Icons.star_rounded,
                            size: 20,
                            color: Color(0xFFFFD21C),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'OWN',
                    style: TextStyle(
                      color: dark ? Colors.white : const Color(0xFF071052),
                      fontSize: 38,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Container(
                width: 160,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: dark
                        ? const [Color(0xFF074780), Color(0xFF0873B5)]
                        : const [Color(0xFFE8FDFF), Color(0xFFA9F4F9)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF13D4E8), width: 2),
                  boxShadow: const [
                    BoxShadow(color: Color(0x5500D6F4), blurRadius: 5),
                  ],
                ),
                child: Text(
                  'SESSION 3',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: dark ? Colors.white : const Color(0xFF071052),
                    fontSize: 16,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .4,
                  ),
                ),
              ),
            ],
          ),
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
        constraints: const BoxConstraints(minWidth: 196, maxWidth: 220),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF13CDE9), width: 2),
        ),
        itemBuilder: (context) => [
          for (final entry in languages)
            PopupMenuItem<String>(
              value: entry.$1,
              child: Row(children: [
                Expanded(
                  child: Text(
                    entry.$2,
                    style: TextStyle(
                      color: dark ? Colors.white : const Color(0xFF09245F),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (language == entry.$1)
                  const Icon(Icons.check_rounded, color: Color(0xFF058DFF)),
              ]),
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
  const _ProgressPanel({required this.dark});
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
                      Text('1 of 1 Level Available',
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
                Expanded(
                  child: Container(
                    height: 17,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(colors: [
                        Color(0xFF14E4F2),
                        Color(0xFF0799E8),
                      ]),
                    ),
                  ),
                ),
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
    required this.unlocked,
    required this.dark,
    required this.onTap,
  });

  final int number;
  final String title;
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
                            : 'Unlock: Finish all questions in Set ${number - 1}',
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
                  _AnimatedStartButton(onTap: onTap)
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

class _AnimatedStartButton extends StatefulWidget {
  const _AnimatedStartButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_AnimatedStartButton> createState() => _AnimatedStartButtonState();
}

class _AnimatedStartButtonState extends State<_AnimatedStartButton> {
  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (_pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 1.10 : 1,
          duration: const Duration(milliseconds: 170),
          curve: _pressed ? Curves.easeOutBack : Curves.easeOutCubic,
          child: SizedBox(
            width: 138,
            height: 60,
            child: Image.asset(
              'assets/images/quiz_start_button.png',
              fit: BoxFit.contain,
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

class _SubmitAnswerButton extends StatelessWidget {
  const _SubmitAnswerButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: onTap != null,
        label: 'Submit Answer',
        child: Opacity(
          opacity: onTap == null ? .45 : 1,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(48),
              child: SizedBox(
                width: double.infinity,
                height: 104,
                child: Image.asset(
                  'assets/images/Glossy Submit Answer Button.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                  semanticLabel: 'Submit Answer',
                ),
              ),
            ),
          ),
        ),
      );
}

class _NextQuestionButton extends StatelessWidget {
  const _NextQuestionButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Next Question',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(48),
            child: SizedBox(
              width: double.infinity,
              height: 104,
              child: Image.asset(
                'assets/images/Glossy blue Next Question button.png',
                fit: BoxFit.contain,
                alignment: Alignment.center,
                semanticLabel: 'Next Question',
              ),
            ),
          ),
        ),
      );
}

class _SeeResultButton extends StatelessWidget {
  const _SeeResultButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'See Result',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(48),
            child: SizedBox(
              width: double.infinity,
              height: 104,
              child: Image.asset(
                'assets/images/Glossy Aqua See Result Button.png',
                fit: BoxFit.contain,
                alignment: Alignment.center,
                semanticLabel: 'See Result',
              ),
            ),
          ),
        ),
      );
}

class _AnimatedTryAgainButton extends StatefulWidget {
  const _AnimatedTryAgainButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_AnimatedTryAgainButton> createState() =>
      _AnimatedTryAgainButtonState();
}

class _AnimatedTryAgainButtonState extends State<_AnimatedTryAgainButton> {
  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (_pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 1.08 : 1,
          duration: const Duration(milliseconds: 170),
          curve: _pressed ? Curves.easeOutBack : Curves.easeOutCubic,
          child: AspectRatio(
            aspectRatio: 2172 / 724,
            child: Image.asset(
              'assets/images/session1_quiz_try_again.png',
              fit: BoxFit.contain,
              semanticLabel: 'Try Again',
            ),
          ),
        ),
      );
}

class _ReviewAnswerCard extends StatelessWidget {
  const _ReviewAnswerCard({
    required this.dark,
    required this.number,
    required this.question,
    required this.selectedIndex,
  });

  final bool dark;
  final int number;
  final QuizItem question;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final isCorrect = selectedIndex == question.answer;
    final selectedLetter = String.fromCharCode(65 + selectedIndex);
    final correctLetter = String.fromCharCode(65 + question.answer);
    final foreground = dark ? Colors.white : const Color(0xFF071D5A);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark ? const Color(0xE80A2854) : const Color(0xF5FFFFFF),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isCorrect ? const Color(0xFF35A85A) : const Color(0xFFE45151),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x25005D88), blurRadius: 12),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'QUESTION $number',
                  style: const TextStyle(
                    color: Color(0xFF0DBBD6),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isCorrect
                      ? const Color(0xFFDDF7E6)
                      : const Color(0xFFFFE2E2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCorrect ? Icons.check_circle : Icons.cancel,
                      size: 18,
                      color: isCorrect
                          ? const Color(0xFF238B49)
                          : const Color(0xFFD83D3D),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isCorrect ? 'CORRECT' : 'WRONG',
                      style: TextStyle(
                        color: isCorrect
                            ? const Color(0xFF238B49)
                            : const Color(0xFFD83D3D),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            question.prompt,
            style: TextStyle(
              color: foreground,
              fontSize: 19,
              height: 1.25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Your answer: $selectedLetter. ${question.choices[selectedIndex]}',
            style: TextStyle(
              color:
                  isCorrect ? const Color(0xFF238B49) : const Color(0xFFD83D3D),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!isCorrect) ...[
            const SizedBox(height: 8),
            Text(
              'Correct answer: $correctLetter. ${question.choices[question.answer]}',
              style: const TextStyle(
                color: Color(0xFF238B49),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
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
