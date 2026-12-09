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
      'Which instrument is commonly used to measure the mass of an object?',
      [
        'Graduated cylinder',
        'Balance or weighing scale',
        'Thermometer',
        'Ruler'
      ],
      1,
    ),
    QuizItem(
      'Which term refers to the space occupied by an object?',
      ['Mass', 'Buoyant force', 'Volume', 'Density'],
      2,
    ),
    QuizItem(
      'Which unit is most suitable for measuring the volume of water in a small container?',
      ['Gram (g)', 'Kilogram (kg)', 'Newton (N)', 'Milliliter (mL)'],
      3,
    ),
    QuizItem(
      'Which statement best describes density?',
      [
        'The amount of mass in a given volume',
        'The space occupied by an object',
        'The upward force exerted by a fluid',
        'The total amount of matter regardless of volume',
      ],
      0,
    ),
    QuizItem(
      'What happens to fluid pressure as the depth of a liquid increases?',
      [
        'It decreases.',
        'It remains constant.',
        'It increases.',
        'It disappears.'
      ],
      2,
    ),
    QuizItem(
      'A metal object has a mass of 200 grams and a volume of 50 cm³. What is its density?',
      ['2 g/cm³', '4 g/cm³', '5 g/cm³', '10 g/cm³'],
      1,
    ),
    QuizItem(
      'A diver swims deeper into a swimming pool. What happens to the water pressure acting on the diver?',
      [
        'It decreases as the diver goes deeper.',
        'It remains the same at all depths.',
        'It increases as the diver goes deeper.',
        'It disappears underwater.',
      ],
      2,
    ),
    QuizItem(
      'Three objects are placed in water. Object X floats, Object Y remains suspended in the middle, and Object Z sinks. Which statement correctly explains their behavior?',
      [
        'Object X has lower density than water, Object Y has approximately equal density, and Object Z has greater density than water.',
        'Object X has greater density than water, Object Y has lower density, and Object Z has equal density.',
        'All three objects have the same density.',
        'All three objects have lower density than water.',
      ],
      0,
    ),
    QuizItem(
      'A student claims, “An object will always sink if it is heavier than another object.” Is this statement correct?',
      [
        'Yes, because mass alone determines whether an object floats or sinks.',
        'No, because floating and sinking depend on the object’s average density relative to the liquid, not mass alone.',
        'Yes, because all heavy objects are denser than water.',
        'No, because gravity does not act on objects in water.',
      ],
      1,
    ),
    QuizItem(
      'A stone is completely submerged in water. It experiences an upward buoyant force of 8 N and a downward gravitational force of 12 N. What will happen to the stone?',
      [
        'It will rise to the surface.',
        'It will remain suspended in the middle.',
        'It will sink toward the bottom.',
        'It will float without moving.',
      ],
      2,
    ),
  ],
  'tl': [
    QuizItem(
      'Aling instrumento ang karaniwang ginagamit upang sukatin ang mass ng isang bagay?',
      ['Graduated cylinder', 'Balanse o timbangan', 'Thermometer', 'Ruler'],
      1,
    ),
    QuizItem(
      'Anong termino ang tumutukoy sa espasyong sinasakop ng isang bagay?',
      ['Mass', 'Buoyant force', 'Volume', 'Density'],
      2,
    ),
    QuizItem(
      'Aling yunit ang pinakaangkop gamitin sa pagsukat ng volume ng tubig sa isang maliit na lalagyan?',
      ['Gramo (g)', 'Kilogramo (kg)', 'Newton (N)', 'Milliliter (mL)'],
      3,
    ),
    QuizItem(
      'Aling pahayag ang pinakamahusay na naglalarawan sa density?',
      [
        'Dami ng mass sa isang takdang volume',
        'Espasyong sinasakop ng isang bagay',
        'Puwersang pataas na ginagawa ng isang fluid',
        'Kabuuang dami ng materya anuman ang volume nito',
      ],
      0,
    ),
    QuizItem(
      'Ano ang nangyayari sa fluid pressure habang tumataas ang lalim ng isang liquid?',
      [
        'Bumababa ito.',
        'Nananatili itong pareho.',
        'Tumataas ito.',
        'Nawawala ito.'
      ],
      2,
    ),
    QuizItem(
      'Ang isang metal na bagay ay may mass na 200 gramo at volume na 50 cm³. Ano ang density nito?',
      ['2 g/cm³', '4 g/cm³', '5 g/cm³', '10 g/cm³'],
      1,
    ),
    QuizItem(
      'Isang maninisid ang lumalangoy nang mas malalim sa isang swimming pool. Ano ang nangyayari sa water pressure na kumikilos sa kanya?',
      [
        'Bumababa ito habang lumalalim ang maninisid.',
        'Nananatili itong pareho sa lahat ng lalim.',
        'Tumataas ito habang lumalalim ang maninisid.',
        'Nawawala ito kapag nasa ilalim ng tubig.',
      ],
      2,
    ),
    QuizItem(
      'Tatlong bagay ang inilagay sa tubig. Ang Object X ay lumulutang, ang Object Y ay nananatiling nakasuspinde sa gitna ng tubig, at ang Object Z ay lumulubog. Aling pahayag ang wastong nagpapaliwanag sa kanilang kilos?',
      [
        'Ang density ng Object X ay mas mababa kaysa sa tubig, ang Object Y ay halos kapantay ng density ng tubig, at ang Object Z ay mas mataas ang density kaysa sa tubig.',
        'Ang density ng Object X ay mas mataas kaysa sa tubig, ang Object Y ay mas mababa, at ang Object Z ay magkapantay ang density.',
        'Magkakapareho ang density ng tatlong bagay.',
        'Ang density ng lahat ng tatlong bagay ay mas mababa kaysa sa tubig.',
      ],
      0,
    ),
    QuizItem(
      'Iginiit ng isang mag-aaral na, “Palaging lulubog ang isang bagay kung mas mabigat ito kaysa sa ibang bagay.” Tama ba ang pahayag na ito?',
      [
        'Oo, dahil mass lamang ang nagtatakda kung lulutang o lulubog ang isang bagay.',
        'Hindi, dahil ang paglutang at paglubog ay nakadepende sa average density ng bagay kumpara sa density ng liquid, at hindi lamang sa mass nito.',
        'Oo, dahil lahat ng mabibigat na bagay ay mas mataas ang density kaysa sa tubig.',
        'Hindi, dahil walang gravity na kumikilos sa mga bagay kapag nasa tubig.',
      ],
      1,
    ),
    QuizItem(
      'Ang isang bato ay lubusang nakalubog sa tubig. Nakakaranas ito ng pataas na buoyant force na 8 N at pababang gravitational force na 12 N. Ano ang mangyayari sa bato?',
      [
        'Aakyat ito sa ibabaw ng tubig.',
        'Mananatili itong nakasuspinde sa gitna.',
        'Lulubog ito patungo sa ilalim.',
        'Lulutang ito nang hindi gumagalaw.',
      ],
      2,
    ),
  ],
  'ceb': [
    QuizItem(
      'Unsang instrumento ang kasagarang gigamit sa pagsukod sa mass sa usa ka butang?',
      ['Graduated cylinder', 'Timbangan', 'Thermometer', 'Ruler'],
      1,
    ),
    QuizItem(
      'Unsang termino ang nagtumong sa luna nga giokupar sa usa ka butang?',
      ['Mass', 'Buoyant force', 'Volume', 'Density'],
      2,
    ),
    QuizItem(
      'Unsang yunit ang labing angay gamiton sa pagsukod sa volume sa tubig sulod sa gamay nga sudlanan?',
      ['Gramo (g)', 'Kilogramo (kg)', 'Newton (N)', 'Milliliter (mL)'],
      3,
    ),
    QuizItem(
      'Unsang pahayag ang labing tukma nga naghulagway sa density?',
      [
        'Ang gidaghanon sa mass sulod sa usa ka takdang volume',
        'Ang luna nga giokupar sa usa ka butang',
        'Ang pataas nga puwersa nga gihimo sa usa ka fluid',
        'Ang kinatibuk-ang gidaghanon sa materya bisan unsa pa ang volume niini',
      ],
      0,
    ),
    QuizItem(
      'Unsa ang mahitabo sa fluid pressure samtang nagkadako ang giladmon sa usa ka liquid?',
      [
        'Mokunhod kini.',
        'Magpabilin kini nga pareho.',
        'Modako kini.',
        'Mawagtang kini.'
      ],
      2,
    ),
    QuizItem(
      'Ang usa ka metal nga butang adunay mass nga 200 gramos ug volume nga 50 cm³. Unsa ang density niini?',
      ['2 g/cm³', '4 g/cm³', '5 g/cm³', '10 g/cm³'],
      1,
    ),
    QuizItem(
      'Adunay mananalom nga naglangoy paingon sa mas lawom nga bahin sa swimming pool. Unsa ang mahitabo sa water pressure nga naglihok kaniya?',
      [
        'Mokunhod kini samtang nagkalawom ang mananalom.',
        'Magpabilin kini nga pareho sa tanang giladmon.',
        'Modako kini samtang nagkalawom ang mananalom.',
        'Mawagtang kini kon anaa na siya ilalom sa tubig.',
      ],
      2,
    ),
    QuizItem(
      'Adunay tulo ka butang nga gibutang sa tubig. Ang Object X molutaw, ang Object Y magpabiling nagbitay sa tunga sa tubig, ug ang Object Z mounlod. Unsang pahayag ang hustong nagpasabot sa ilang pamatasan?',
      [
        'Ang density sa Object X mas ubos kaysa tubig, ang Object Y halos pareho sa density sa tubig, ug ang Object Z mas taas ang density kaysa tubig.',
        'Ang density sa Object X mas taas kaysa tubig, ang Object Y mas ubos, ug ang Object Z pareho ang density sa tubig.',
        'Parehas ang density sa tulo ka butang.',
        'Ang density sa tulo ka butang mas ubos kaysa tubig.',
      ],
      0,
    ),
    QuizItem(
      'Miingon ang usa ka estudyante, “Ang usa ka butang kanunay mounlod kon mas bug-at kini kaysa sa laing butang.” Husto ba kini nga pahayag?',
      [
        'Oo, kay ang mass lamang ang magbuot kung ang butang molutaw o mounlod.',
        'Dili, kay ang paglutaw ug pag-unlod nagdepende sa average density sa butang kon itandi sa density sa liquid, dili lamang sa mass niini.',
        'Oo, kay ang tanang bug-at nga butang mas taas ang density kaysa tubig.',
        'Dili, kay walay gravity nga molihok sa mga butang kon anaa na kini sa tubig.',
      ],
      1,
    ),
    QuizItem(
      'Ang usa ka bato hingpit nga nalubog sa tubig. Nakasinati kini og pataas nga buoyant force nga 8 N ug paubos nga gravitational force nga 12 N. Unsa ang mahitabo sa bato?',
      [
        'Mosaka kini paingon sa ibabaw sa tubig.',
        'Magpabilin kini nga nagbitay sa tunga.',
        'Mounlod kini paingon sa ilalom.',
        'Molutaw kini nga walay paglihok.',
      ],
      2,
    ),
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
      setState(() {
        questionIndex++;
        selectedChoice = null;
        submitted = false;
      });
      return;
    }
    await widget.state.recordQuiz(
      1,
      score,
      ownQuizQuestionCount,
      enumeration: false,
      answers: answers,
    );
    await SessionStageProgress.complete(1, 'own', state: widget.state);
    if (mounted) {
      setState(() => finished = true);
    }
  }

  void _back() {
    if (reviewingAnswers) {
      setState(() => reviewingAnswers = false);
      return;
    }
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
            title: 'Session 1 Own',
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
            title: 'Level 1',
            subtitle: 'Question ${questionIndex + 1} of $ownQuizQuestionCount',
            onBack: _back,
            backLocked: true,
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
                'SESSION 1 · OWN',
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
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/concept/balance_scale.png',
                      width: 105,
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18),
                      child: Icon(
                        Icons.water_drop_rounded,
                        size: 70,
                        color: Color(0xFF20C7F2),
                      ),
                    ),
                    Image.asset(
                      'assets/images/concept/buoyancy_icon.png',
                      width: 86,
                      height: 86,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Review mass, volume, density, pressure, and buoyancy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: dark ? Colors.white : const Color(0xFF09245F),
                    fontSize: 19,
                  ),
                ),
                const SizedBox(height: 18),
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
