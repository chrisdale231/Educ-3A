import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/source_question.dart';
import '../../../widgets/session_stage_progress.dart';
import '../../../widgets/session_access_gate.dart';
import 'home_screen.dart';
import 'session4_language_picker.dart';

const _ink = Color(0xFF071653);
const _mascot = 'assets/images/Golden star scientist mascot with goggles-8.png';
const _asset = 'assets/images/';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  SharedPreferences? _prefs;
  final Map<int, int> _answers = {};
  int _index = 0;
  int _reviewIndex = 0;
  int? _selected;
  bool _results = false;
  bool _review = false;
  bool _saving = false;
  String? _error;
  String _attemptId = '';

  String get _language => widget.state.languageCode;
  bool get _dark => !widget.state.lightMode;
  Color get _foreground => _dark ? Colors.white : _ink;
  int get _score => _answers.entries
      .where((entry) => ownQuestions[entry.key].answer == entry.value)
      .length;
  String _tr(String en, String tl, String ceb) => switch (_language) {
        'tl' => tl,
        'ceb' => ceb,
        _ => en,
      };

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_refresh);
    _load();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _prefs = prefs;
    _attemptId = prefs.getString('session_4_own_attempt_id') ?? _newAttemptId();
    await prefs.setString('session_4_own_attempt_id', _attemptId);
    final saved = prefs.getStringList('session_4_own_answers') ?? [];
    for (var i = 0; i < saved.length && i < ownQuestions.length; i++) {
      final value = int.tryParse(saved[i]);
      if (value != null && value >= 0 && value < 4) _answers[i] = value;
    }
    _index = (prefs.getInt('session_4_own_index') ?? 0).clamp(0, 9);
    // Recover older in-progress state that did not save a question position.
    if (prefs.getInt('session_4_own_index') == null) {
      while (_index < ownQuestions.length - 1 && _answers.containsKey(_index)) {
        _index++;
      }
      await prefs.setInt('session_4_own_index', _index);
    }
    _selected = _answers[_index];
    _results = prefs.getBool('session_4_own_recorded') == true &&
        _answers.length == ownQuestions.length;
    setState(() {});
  }

  String _newAttemptId() => const Uuid().v4();

  Future<void> _submit() async {
    if (_prefs == null ||
        _selected == null ||
        _answers.containsKey(_index) ||
        _saving) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = {..._answers, _index: _selected!};
      await _prefs!.setStringList('session_4_own_answers', [
        for (var i = 0; i < ownQuestions.length; i++) '${updated[i] ?? -1}'
      ]);
      widget.audio.effect(
          _selected == ownQuestions[_index].answer ? 'correct' : 'wrong');
      if (mounted) setState(() => _answers[_index] = _selected!);
    } catch (_) {
      if (mounted) {
        setState(() => _error = _tr(
            'Could not save your answer. Try again.',
            'Hindi na-save ang sagot. Subukan muli.',
            'Wala ma-save ang tubag. Sulayi pag-usab.'));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _next() async {
    if (!_answers.containsKey(_index) || _saving) return;
    if (_index < ownQuestions.length - 1) {
      await _prefs?.setInt('session_4_own_index', _index + 1);
      setState(() {
        _index++;
        _selected = _answers[_index];
        _error = null;
      });
    } else {
      await _finish();
    }
  }

  Future<void> _finish() async {
    if (_prefs == null || _saving || _answers.length != ownQuestions.length) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_prefs!.getBool('session_4_own_recorded') != true) {
        await widget.state.recordSessionQuiz(
            4,
            _score,
            ownQuestions.length,
            [
              for (var i = 0; i < ownQuestions.length; i++)
                {
                  'quiz_id': 'session-4-own',
                  'attempt_id': _attemptId,
                  'question_id': ownQuestions[i].id,
                  'question_index': i,
                  'answer_id': String.fromCharCode(65 + _answers[i]!),
                  'selected_choice_index': _answers[i],
                  'correct_answer_id':
                      String.fromCharCode(65 + ownQuestions[i].answer),
                  'correct_choice_index': ownQuestions[i].answer,
                  'correct': _answers[i] == ownQuestions[i].answer,
                  'is_correct': _answers[i] == ownQuestions[i].answer,
                }
            ],
            attemptId: _attemptId);
        await _prefs!.setBool('session_4_own_recorded', true);
      }
      await SessionStageProgress.complete(4, 'own', state: widget.state);
      if (mounted) setState(() => _results = true);
    } catch (_) {
      if (mounted) {
        setState(() => _error = _tr(
            'Could not save your result. Try again.',
            'Hindi na-save ang resulta. Subukan muli.',
            'Wala ma-save ang resulta. Sulayi pag-usab.'));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _tryAgain() async {
    if (_prefs == null || _saving) return;
    final id = _newAttemptId();
    await _prefs!.setString('session_4_own_attempt_id', id);
    await _prefs!.setStringList('session_4_own_answers', []);
    await _prefs!.setBool('session_4_own_recorded', false);
    await _prefs!.setInt('session_4_own_index', 0);
    setState(() {
      _attemptId = id;
      _answers.clear();
      _index = 0;
      _reviewIndex = 0;
      _selected = null;
      _results = false;
      _review = false;
      _error = null;
    });
  }

  void _home() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(
              builder: (_) => Session4HomeScreen(
                  state: widget.state, audio: widget.audio)));
    }
  }

  Future<void> _back() async {
    if (_review) {
      setState(() => _review = false);
      return;
    }
    if (_results) {
      _home();
      return;
    }
    final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(_tr('Leave assessment?', 'Umalis sa pagtatasa?',
                  'Mobiya sa pagsusi?')),
              content: Text(_tr(
                  'Your submitted answers are saved. You can continue later.',
                  'Naka-save ang mga naisumiteng sagot. Maaari kang magpatuloy mamaya.',
                  'Natipig ang mga naisumite nga tubag. Makapadayon ka unya.')),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(_tr('Stay', 'Manatili', 'Pabilin'))),
                TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(_tr('Leave', 'Umalis', 'Mobiya'))),
              ],
            ));
    if (leave == true && mounted) _home();
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(4)) {
      return lockedSessionScreen(context, 4,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Image.asset(
            _asset +
                (widget.state.lightMode
                    ? 'sessions_light_background.png'
                    : 'sessions_dark_background.png'),
            fit: BoxFit.cover),
        SafeArea(
            child: Center(
                child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 30),
              children: [
                _header(),
                const SizedBox(height: 10),
                _banner(),
                const SizedBox(height: 12),
                if (_review)
                  _reviewBody()
                else if (_results)
                  _resultBody()
                else
                  _questionBody(),
              ]),
        ))),
      ]),
    );
  }

  Widget _header() => Row(children: [
        IconButton.filledTonal(
            key: const ValueKey('s4-own-back'),
            onPressed: _back,
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: _tr('Back', 'Bumalik', 'Balik')),
        const Spacer(),
        Session4LanguagePicker(
          dropdownKey: const ValueKey('s4-own-language'),
          value: _language,
          dark: _dark,
          onChanged: widget.state.setLanguage,
        ),
      ]);

  Widget _banner() => Column(children: [
        Row(children: [
          Image.asset(_mascot, width: 78, height: 82, fit: BoxFit.contain),
          const SizedBox(width: 6),
          Expanded(child: _bluePill('SESSION 4 • OWN', 20)),
        ]),
        const SizedBox(height: 8),
        if (!_results && !_review)
          _panel(Row(children: [
            Text('${_tr('Question', 'Tanong', 'Pangutana')} ${_index + 1}/10',
                style:
                    TextStyle(color: _foreground, fontWeight: FontWeight.w800)),
            const SizedBox(width: 12),
            Expanded(
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: LinearProgressIndicator(
                        value: (_index + 1) / 10,
                        minHeight: 13,
                        backgroundColor: const Color(0xFFACD4E8),
                        valueColor:
                            const AlwaysStoppedAnimation(Color(0xFF006BFA))))),
          ])),
        const SizedBox(height: 9),
        Text(
            _review
                ? _tr('Review Answers', 'Balikan ang mga Sagot',
                    'Balika ang mga Tubag')
                : _results
                    ? _tr('Quiz Results', 'Mga Resulta ng Pagsusulit',
                        'Mga Resulta sa Pagsulay')
                    : _tr('Show What You Know', 'Ipakita ang Iyong Nalalaman',
                        'Ipakita ang Imong Nahibaloan'),
            textAlign: TextAlign.center,
            style: TextStyle(
                color: _foreground, fontSize: 29, fontWeight: FontWeight.w900)),
        if (!_results && !_review)
          _panel(Text(
              _tr(
                  'Mass, Volume & Density Assessment',
                  'Pagtatasa sa Mass, Volume at Density',
                  'Pagsusi sa Mass, Volume ug Density'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: _foreground,
                  fontWeight: FontWeight.w700,
                  fontSize: 16))),
      ]);

  Widget _questionBody() {
    final submitted = _answers.containsKey(_index);
    final correct =
        submitted && _answers[_index] == ownQuestions[_index].answer;
    return Column(children: [
      const SizedBox(height: 12),
      _illustration(_index, submitted),
      const SizedBox(height: 12),
      _panel(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(ownQuestions[_index].question(_language),
            style: TextStyle(
                color: _foreground, fontWeight: FontWeight.w800, fontSize: 20)),
        const SizedBox(height: 12),
        for (var i = 0; i < 4; i++) ...[
          _choice(_index, i, _selected, submitted, () {
            if (!submitted) setState(() => _selected = i);
          }),
          const SizedBox(height: 8),
        ],
        if (submitted) _feedback(_index, correct),
      ])),
      if (_error != null)
        Padding(
            padding: const EdgeInsets.all(8),
            child: Text(_error!,
                style: const TextStyle(
                    color: Colors.red, fontWeight: FontWeight.bold))),
      const SizedBox(height: 12),
      _action(
          submitted
              ? (_index == 9
                  ? _tr('VIEW RESULTS', 'TINGNAN ANG RESULTA',
                      'TAN-AWA ANG RESULTA')
                  : _tr('NEXT QUESTION', 'SUSUNOD NA TANONG',
                      'SUNOD NGA PANGUTANA'))
              : _tr('Submit Answer', 'Isumite ang Sagot', 'Isumite ang Tubag'),
          key: const ValueKey('s4-own-main-action'),
          onPressed: _saving || (!submitted && _selected == null)
              ? null
              : (submitted ? _next : _submit)),
    ]);
  }

  Widget _choice(int questionIndex, int choiceIndex, int? selected,
      bool submitted, VoidCallback onTap) {
    final question = ownQuestions[questionIndex];
    final isSelected = selected == choiceIndex;
    final isCorrect = submitted && choiceIndex == question.answer;
    final isWrong = submitted && isSelected && !isCorrect;
    final color = isCorrect
        ? const Color(0xFF00BA29)
        : isWrong
            ? const Color(0xFFE8223B)
            : isSelected
                ? const Color(0xFF0077F5)
                : const Color(0xFF62C8F4);
    return InkWell(
        key: ValueKey('s4-own-choice-$choiceIndex'),
        onTap: submitted ? null : onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: isCorrect
                  ? const Color(0xFFD5FDE0)
                  : isWrong
                      ? const Color(0xFFFFE5E9)
                      : _dark
                          ? const Color(0xDD16345D)
                          : const Color(0xDDF2FDFF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: color,
                  width: isCorrect || isWrong || isSelected ? 3 : 1.5)),
          child: Row(children: [
            Icon(
                isCorrect
                    ? Icons.check_circle
                    : isWrong
                        ? Icons.cancel
                        : isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                color: color,
                size: 29),
            const SizedBox(width: 10),
            Expanded(
                child: Text(
                    '${String.fromCharCode(65 + choiceIndex)}. ${question.choice(choiceIndex, _language)}',
                    style: TextStyle(
                        color: isCorrect || isWrong ? _ink : _foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w700))),
          ]),
        ));
  }

  Widget _feedback(int index, bool correct) => Container(
        key: const ValueKey('s4-own-feedback'),
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: _dark ? const Color(0xFF16345D) : const Color(0xFFE8FAFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: correct ? Colors.green : Colors.red, width: 2)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(correct ? Icons.check_circle : Icons.cancel,
                color: correct ? Colors.green : Colors.red, size: 34),
            const SizedBox(width: 8),
            Expanded(
                child: Text(
                    correct
                        ? _tr('Correct!', 'Tama!', 'Sakto!')
                        : _tr('Not quite', 'Hindi pa tama', 'Dili pa sakto'),
                    style: TextStyle(
                        color: correct ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w900,
                        fontSize: 24)))
          ]),
          if (!correct)
            Text(
                '${_tr('The correct answer is', 'Ang tamang sagot ay', 'Ang saktong tubag mao ang')} '
                '${String.fromCharCode(65 + ownQuestions[index].answer)}. ${ownQuestions[index].choice(ownQuestions[index].answer, _language)}',
                style:
                    TextStyle(color: _foreground, fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text(_explanations[index][_language] ?? _explanations[index]['en']!,
              style: TextStyle(color: _foreground, fontSize: 15)),
        ]),
      );

  Widget _resultBody() => Column(children: [
        const SizedBox(height: 12),
        _panel(Column(children: [
          const Icon(Icons.assessment_rounded,
              size: 62, color: Color(0xFF0079E8)),
          Text(
              _tr('ASSESSMENT COMPLETE', 'TAPOS NA ANG PAGTATASA',
                  'NAHUMAN NA ANG PAGSUSI'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: _foreground,
                  fontSize: 20,
                  fontWeight: FontWeight.w900)),
          Text('$_score / 10',
              style: TextStyle(
                  color: _foreground,
                  fontSize: 64,
                  fontWeight: FontWeight.w900)),
          Text('${_score * 10}%',
              style:
                  TextStyle(color: _foreground, fontWeight: FontWeight.w800)),
          Text(
              _tr('10 questions completed', '10 tanong ang natapos',
                  '10 ka pangutana ang nahuman'),
              style:
                  TextStyle(color: _foreground, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(
              _score == 10
                  ? _tr(
                      'Excellent work! You answered all ten questions correctly.',
                      'Napakahusay! Nasagot mo nang tama ang lahat ng sampung tanong.',
                      'Maayo kaayo! Natubag nimo og sakto ang tanang napulo ka pangutana.')
                  : _tr(
                      'Great work! Review the questions you missed.',
                      'Magaling! Balikan ang mga tanong na hindi mo nasagot nang tama.',
                      'Maayo kaayo! Balika ang mga pangutana nga wala nimo matubag og sakto.'),
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: _foreground, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          LayoutBuilder(
              builder: (context, constraints) =>
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (var i = 0; i < 10; i++)
                      SizedBox(
                          width: constraints.maxWidth < 410
                              ? constraints.maxWidth
                              : (constraints.maxWidth - 8) / 2,
                          child: InkWell(
                              key: ValueKey('s4-own-result-$i'),
                              onTap: () => setState(() {
                                    _reviewIndex = i;
                                    _review = true;
                                  }),
                              child: Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                      color: _dark
                                          ? const Color(0xFF183C69)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                          color: const Color(0xFF60C9FC))),
                                  child: Row(children: [
                                    CircleAvatar(
                                        radius: 17,
                                        backgroundColor:
                                            const Color(0xFF11C4F1),
                                        child: Text('${i + 1}',
                                            style: const TextStyle(
                                                color: _ink,
                                                fontWeight: FontWeight.bold))),
                                    const SizedBox(width: 8),
                                    Expanded(
                                        child: Text(
                                            _resultLabels[i][_language] ??
                                                _resultLabels[i]['en']!,
                                            style: TextStyle(
                                                color: _foreground,
                                                fontWeight: FontWeight.bold))),
                                    Icon(
                                        _answers[i] == ownQuestions[i].answer
                                            ? Icons.check_circle
                                            : Icons.cancel,
                                        color: _answers[i] ==
                                                ownQuestions[i].answer
                                            ? Colors.green
                                            : Colors.red)
                                  ]))))
                  ])),
          const SizedBox(height: 10),
          Text(
              _tr(
                  '$_score correct • ${10 - _score} to review',
                  '$_score tamang sagot • ${10 - _score} na babalikan',
                  '$_score ka saktong tubag • ${10 - _score} nga balikon'),
              style:
                  TextStyle(color: _foreground, fontWeight: FontWeight.w800)),
        ])),
        const SizedBox(height: 12),
        _action(
            _tr('REVIEW ANSWERS', 'BALIKAN ANG MGA SAGOT',
                'BALIKA ANG MGA TUBAG'),
            key: const ValueKey('s4-own-review'),
            onPressed: () => setState(() {
                  _reviewIndex = 0;
                  _review = true;
                })),
        const SizedBox(height: 8),
        _action(_tr('TRY AGAIN', 'SUBUKAN MULI', 'SULAYI PAG-USAB'),
            key: const ValueKey('s4-own-retry'), onPressed: _tryAgain),
        const SizedBox(height: 8),
        _action(
            _tr('BACK TO SESSION 4', 'BUMALIK SA SESSION 4',
                'BALIK SA SESSION 4'),
            key: const ValueKey('s4-own-home'),
            onPressed: _home),
      ]);

  Widget _reviewBody() => Column(children: [
        const SizedBox(height: 10),
        Text('$_score / 10',
            style: TextStyle(
                color: _foreground, fontWeight: FontWeight.w900, fontSize: 26)),
        Text('${_tr('Question', 'Tanong', 'Pangutana')} ${_reviewIndex + 1}/10',
            style: TextStyle(color: _foreground, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        _illustration(_reviewIndex, true),
        const SizedBox(height: 10),
        _panel(
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(ownQuestions[_reviewIndex].question(_language),
              style: TextStyle(
                  color: _foreground,
                  fontWeight: FontWeight.w800,
                  fontSize: 19)),
          const SizedBox(height: 10),
          for (var i = 0; i < 4; i++) ...[
            _choice(_reviewIndex, i, _answers[_reviewIndex], true, () {}),
            const SizedBox(height: 7),
          ],
          Text(
              '${_tr('Your Answer', 'Iyong Sagot', 'Imong Tubag')}: '
              '${String.fromCharCode(65 + _answers[_reviewIndex]!)}',
              style:
                  TextStyle(color: _foreground, fontWeight: FontWeight.bold)),
          Text(
              '${_tr('Correct Answer', 'Tamang Sagot', 'Saktong Tubag')}: '
              '${String.fromCharCode(65 + ownQuestions[_reviewIndex].answer)}',
              style:
                  TextStyle(color: _foreground, fontWeight: FontWeight.bold)),
          _feedback(_reviewIndex,
              _answers[_reviewIndex] == ownQuestions[_reviewIndex].answer),
        ])),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: _action(
                  _tr('PREVIOUS QUESTION', 'NAUNANG TANONG',
                      'MIAGING PANGUTANA'),
                  onPressed: _reviewIndex == 0
                      ? null
                      : () => setState(() => _reviewIndex--))),
          const SizedBox(width: 8),
          Expanded(
              child: _action(
                  _tr('NEXT QUESTION', 'SUSUNOD NA TANONG',
                      'SUNOD NGA PANGUTANA'),
                  onPressed: _reviewIndex == 9
                      ? null
                      : () => setState(() => _reviewIndex++))),
        ]),
        const SizedBox(height: 8),
        _action(
            _tr('BACK TO RESULTS', 'BUMALIK SA MGA RESULTA',
                'BALIK SA MGA RESULTA'),
            key: const ValueKey('s4-own-back-results'),
            onPressed: () => setState(() => _review = false)),
        const SizedBox(height: 8),
        _action(
            _tr('BACK TO SESSION 4', 'BUMALIK SA SESSION 4',
                'BALIK SA SESSION 4'),
            onPressed: _home),
      ]);

  Widget _panel(Widget child) => Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
          color: _dark ? const Color(0xE6122D52) : const Color(0xDDE9FAFF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x33004C9F), blurRadius: 8, offset: Offset(0, 3))
          ]),
      child: child);

  Widget _bluePill(String label, double size) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [
            Color(0xFF00C5F6),
            Color(0xFF0054AA),
            Color(0xFF00347A)
          ]),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0xAA00BFF3), blurRadius: 12)
          ]),
      child: Text(label,
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: size)));

  Widget _action(String label, {VoidCallback? onPressed, Key? key}) => SizedBox(
      width: double.infinity,
      child: DecoratedBox(
          decoration: BoxDecoration(
              gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF00D3F6),
                    Color(0xFF0078FA),
                    Color(0xFF0045D1)
                  ]),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(color: Color(0x880067C9), blurRadius: 8)
              ]),
          child: TextButton(
              key: key,
              onPressed: onPressed,
              style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(58),
                  foregroundColor: Colors.white),
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)))));

  Widget _illustration(int index, bool revealed) {
    Widget item(String file, String label) => Container(
        width: 112,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
            color: _dark ? const Color(0xDD12355E) : const Color(0xDDF3FDFF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.cyan, width: 1.5)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          file == 'calculator'
              ? const SizedBox(
                  height: 82,
                  child: Icon(Icons.calculate_rounded,
                      size: 72, color: Color(0xFF007BE8)))
              : file == 'brick'
                  ? const SizedBox(
                      height: 82,
                      child: Center(
                          child: Text('🧱', style: TextStyle(fontSize: 65))))
                  : file == 'floating-wood'
                      ? SizedBox(
                          height: 82,
                          width: 96,
                          child: Stack(children: [
                            Image.asset(
                                '${_asset}Empty transparent glass test tank-6.png',
                                width: 96,
                                height: 82,
                                fit: BoxFit.contain),
                            Positioned(
                                top: 13,
                                left: 29,
                                child: Image.asset(
                                    '${_asset}simulation_object_cube.png',
                                    width: 45,
                                    height: 45)),
                          ]))
                      : Image.asset('$_asset$file',
                          width: 96, height: 82, fit: BoxFit.contain),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: _foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w800)),
        ]));
    final mass = _tr('Mass', 'Mass', 'Mass');
    final volume = _tr('Volume', 'Volume', 'Volume');
    final water = _tr('Water', 'Tubig', 'Tubig');
    final entries = switch (index) {
      0 => [
          ('Aqua Glossy Digital Scale-2.png', '$mass: 270 g'),
          ('Clear glass hollow cube specimen-2.png', volume),
          ('Clear Graduated Cylinder with Blue Marks-11.png', volume)
        ],
      1 => [
          ('Glossy white equal-volume cube-3.png', '80 g • 100 cm³'),
          ('Dark charcoal metallic cube specimen-1.png', '160 g • 100 cm³')
        ],
      2 => [
          ('Brushed silver and ivory cube-3.png', '100 g • 50 cm³'),
          ('Glossy white equal-volume cube-3.png', '100 g • 100 cm³')
        ],
      3 => [
          ('simulation_object_cube.png', '0.80 g/cm³'),
          (
            revealed
                ? 'floating-wood'
                : 'Empty transparent glass test tank-6.png',
            '$water: 1.00 g/cm³'
          )
        ],
      4 => [
          ('Aqua Glossy Digital Scale-2.png', '$mass: 250 g'),
          ('Clear glass hollow cube specimen-2.png', '$volume: 200 cm³'),
          ('calculator', '250 ÷ 200')
        ],
      5 => [
          ('simulation_object_sphere.png', '0.88 g/cm³'),
          (
            'Empty transparent glass test tank-6.png',
            '$water • 4°C • 1.00 g/cm³'
          )
        ],
      6 => [
          ('simulation_object_cube.png', '80 g • 100 cm³'),
          ('brick', '140 g • 100 cm³')
        ],
      7 => [
          ('Aqua Glossy Digital Scale-2.png', mass),
          ('Clear Graduated Cylinder with Blue Marks-11.png', volume),
          (
            'Empty transparent glass test tank-6.png',
            '${_tr('Seawater', 'Tubig-dagat', 'Tubig sa dagat')} 1.03 • ${_tr('Rubbing Alcohol', 'Rubbing Alcohol', 'Rubbing Alcohol')} 0.79 g/cm³'
          )
        ],
      8 => [
          (
            'Aqua Glossy Digital Scale-2.png',
            _tr('Calibrated', 'Na-calibrate', 'Na-calibrate')
          ),
          (
            'Clear Graduated Cylinder with Blue Marks-11.png',
            _tr('Meniscus at eye level', 'Meniscus sa kapantay ng mata',
                'Meniscus sa lebel sa mata')
          ),
          ('calculator', 'ρ = m ÷ V')
        ],
      _ => [
          ('Pale gray jagged rock.png', '$mass: 150 g'),
          (
            'Clear Graduated Cylinder with Blue Marks-11.png',
            '${_tr('Displaced', 'Na-displace', 'Na-displace')}: 60 mL'
          ),
          ('Empty transparent glass test tank-6.png', '$water: 1.00 g/cm³')
        ],
    };
    return Container(
        key: ValueKey('s4-own-illustration-$index'),
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: _dark ? const Color(0xC012335C) : const Color(0xCCB7F2FD),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white, width: 2)),
        child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [for (final entry in entries) item(entry.$1, entry.$2)]));
  }
}

const _resultLabels = <Map<String, String>>[
  {
    'en': 'Density formula',
    'tl': 'Formula ng density',
    'ceb': 'Formula sa density'
  },
  {'en': 'Mass increases', 'tl': 'Tumataas ang mass', 'ceb': 'Modako ang mass'},
  {
    'en': 'Volume increases',
    'tl': 'Tumataas ang volume',
    'ceb': 'Modako ang volume'
  },
  {
    'en': 'Lower than water',
    'tl': 'Mas mababa kaysa sa tubig',
    'ceb': 'Mas ubos kaysa sa tubig'
  },
  {
    'en': 'Calculate density',
    'tl': 'Kuwentahin ang density',
    'ceb': 'Kuwentaha ang density'
  },
  {'en': 'Plastic sphere', 'tl': 'Plastik na bola', 'ceb': 'Plastik nga bola'},
  {'en': 'Wood vs. brick', 'tl': 'Kahoy at brick', 'ceb': 'Kahoy ug brick'},
  {
    'en': 'Compare fluids',
    'tl': 'Ihambing ang mga fluid',
    'ceb': 'Ikumpara ang mga fluid'
  },
  {
    'en': 'Accurate measurement',
    'tl': 'Tumpak na pagsukat',
    'ceb': 'Tukmang pagsukod'
  },
  {'en': 'Stone in water', 'tl': 'Bato sa tubig', 'ceb': 'Bato sa tubig'},
];

const _explanations = <Map<String, String>>[
  {
    'en':
        "Density is calculated by dividing the mass of an object by its volume. The formula is ρ = m ÷ V.",
    'tl':
        "Nakukuha ang density sa pamamagitan ng paghahati ng mass ng isang bagay sa volume nito. Ang formula ay ρ = m ÷ V.",
    'ceb':
        "Makuwenta ang density pinaagi sa pagbahin sa mass sa usa ka butang sa volume niini. Ang formula mao ang ρ = m ÷ V.",
  },
  {
    'en':
        "When volume stays constant, increasing the mass increases density. For example, 80 g ÷ 100 cm³ = 0.80 g/cm³, while 160 g ÷ 100 cm³ = 1.60 g/cm³.",
    'tl':
        "Kapag nananatiling pareho ang volume, ang pagtaas ng mass ay nagpapataas ng density. Halimbawa, 80 g ÷ 100 cm³ = 0.80 g/cm³, samantalang 160 g ÷ 100 cm³ = 1.60 g/cm³.",
    'ceb':
        "Kung magpabiling parehas ang volume, ang pagdako sa mass makapadako sa density. Pananglitan, 80 g ÷ 100 cm³ = 0.80 g/cm³, samtang 160 g ÷ 100 cm³ = 1.60 g/cm³.",
  },
  {
    'en':
        "When mass stays constant, increasing the volume decreases density. For example, 100 g ÷ 50 cm³ = 2.00 g/cm³, while 100 g ÷ 100 cm³ = 1.00 g/cm³.",
    'tl':
        "Kapag nananatiling pareho ang mass, ang pagtaas ng volume ay nagpapababa ng density. Halimbawa, 100 g ÷ 50 cm³ = 2.00 g/cm³, samantalang 100 g ÷ 100 cm³ = 1.00 g/cm³.",
    'ceb':
        "Kung magpabiling parehas ang mass, ang pagdako sa volume makapakunhod sa density. Pananglitan, 100 g ÷ 50 cm³ = 2.00 g/cm³, samtang 100 g ÷ 100 cm³ = 1.00 g/cm³.",
  },
  {
    'en':
        "An object floats when its average density is lower than the fluid's density. In this example, 0.80 g/cm³ is lower than 1.00 g/cm³.",
    'tl':
        "Lulutang ang isang bagay kapag mas mababa ang average density nito kaysa sa density ng fluid. Sa halimbawang ito, ang 0.80 g/cm³ ay mas mababa sa 1.00 g/cm³.",
    'ceb':
        "Molutaw ang usa ka butang kung ang average density niini mas ubos kaysa sa density sa fluid. Niining pananglitan, ang 0.80 g/cm³ mas ubos kaysa sa 1.00 g/cm³.",
  },
  {
    'en': "Density = mass ÷ volume = 250 g ÷ 200 cm³ = 1.25 g/cm³.",
    'tl':
        "Ang density ay nakukuha sa paghahati ng mass sa volume: 250 g ÷ 200 cm³ = 1.25 g/cm³.",
    'ceb':
        "Makuwenta ang density pinaagi sa pagbahin sa mass sa volume: 250 g ÷ 200 cm³ = 1.25 g/cm³. Use the supplied correct and incorrect feedback reference images for Question 5 as the reusable feedback design for all questions.",
  },
  {
    'en':
        "The plastic sphere floats because its density of 0.88 g/cm³ is lower than the density of pure water, which is 1.00 g/cm³.",
    'tl':
        "Lulutang ang plastik na bola dahil ang density nito na 0.88 g/cm³ ay mas mababa kaysa sa density ng purong tubig na 1.00 g/cm³.",
    'ceb':
        "Molutaw ang plastik nga bola tungod kay ang density niini nga 0.88 g/cm³ mas ubos kaysa sa density sa limpyo nga tubig nga 1.00 g/cm³.",
  },
  {
    'en':
        "The wood has a density of 80 ÷ 100 = 0.80 g/cm³. The brick has a density of 140 ÷ 100 = 1.40 g/cm³. Therefore, the brick has the greater density.",
    'tl':
        "Ang kahoy ay may density na 80 ÷ 100 = 0.80 g/cm³. Ang brick ay may density na 140 ÷ 100 = 1.40 g/cm³. Samakatuwid, mas mataas ang density ng brick.",
    'ceb':
        "Ang kahoy adunay density nga 80 ÷ 100 = 0.80 g/cm³. Ang brick adunay density nga 140 ÷ 100 = 1.40 g/cm³. Busa, mas taas ang density sa brick. Preserve the original English wording, including “Wooden wood” and “Neither objects has density,” until the client approves grammatical revisions.",
  },
  {
    'en':
        "Measure the object's mass and volume, calculate its average density, and compare it with each fluid. Under the usual buoyancy model, an object that floats in seawater but sinks in rubbing alcohol has a density greater than 0.79 g/cm³ and lower than 1.03 g/cm³.",
    'tl':
        "Sukatin ang mass at volume ng bagay, kuwentahin ang average density nito, at ihambing sa density ng bawat fluid. Ang bagay na lumulutang sa tubig-dagat ngunit lumulubog sa rubbing alcohol ay may density na mas mataas sa 0.79 g/cm³ at mas mababa sa 1.03 g/cm³.",
    'ceb':
        "Sukda ang mass ug volume sa butang, kuwentaha ang average density niini, ug ikumpara sa density sa matag fluid. Ang butang nga molutaw sa tubig-dagat apan molubog sa rubbing alcohol adunay density nga mas taas sa 0.79 g/cm³ ug mas ubos sa 1.03 g/cm³.",
  },
  {
    'en':
        "Accurate measurements of mass and volume help calculate an object's density correctly. Comparing this density with the fluid's density helps predict whether the object will float or sink.",
    'tl':
        "Ang tumpak na pagsukat ng mass at volume ay nakatutulong upang makuwenta nang tama ang density ng bagay. Ang paghahambing nito sa density ng fluid ay nakatutulong sa paghula kung lulutang o lulubog ang bagay.",
    'ceb':
        "Ang tukmang pagsukod sa mass ug volume makatabang sa hustong pagkuwenta sa density sa butang. Ang pagkumpara niini sa density sa fluid makatabang sa pagtagna kung molutaw o molubog ang butang.",
  },
  {
    'en':
        "The displaced water volume is 60 mL, equivalent to 60 cm³. Density = 150 g ÷ 60 cm³ = 2.50 g/cm³. Since the stone is denser than water, it sinks.",
    'tl':
        "Ang volume ng tubig na na-displace ay 60 mL, na katumbas ng 60 cm³. Ang density ay 150 g ÷ 60 cm³ = 2.50 g/cm³. Dahil mas mataas ang density ng bato kaysa sa tubig, lulubog ito.",
    'ceb':
        "Ang volume sa tubig nga na-displace mao ang 60 mL, nga katumbas sa 60 cm³. Ang density mao ang 150 g ÷ 60 cm³ = 2.50 g/cm³. Tungod kay mas taas ang density sa bato kaysa sa tubig, molubog kini. After submitting Question 10, display its feedback first. The next button must become VIEW RESULTS.",
  },
];

const ownQuestions = <SourceQuestion>[
  SourceQuestion(
    id: 's4-quiz-1',
    prompt: {
      'en': "What mathematical relationship is used to determine density?",
      'tl':
          "Anong ugnayang matematikal ang ginagamit upang matukoy ang density?",
      'ceb':
          "Unsa nga relasyon sa matematika ang gigamit aron mahibaw-an ang density?",
    },
    choices: [
      {
        'en': "Density = Mass × Volume",
        'tl': "Density = mass × volume",
        'ceb': "Density = mass × voluome",
      },
      {
        'en': "Density = Mass ÷ Volume",
        'tl': "Density = mass ÷ volume",
        'ceb': "Density = mass ÷ volume",
      },
      {
        'en': "Density = Volume ÷ Mass",
        'tl': "Density = volume ÷ mass",
        'ceb': "Density = volume ÷ mass",
      },
      {
        'en': "Density = Mass + Volume",
        'tl': "Density = mass + volume",
        'ceb': "Density = mass + volume",
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-2',
    prompt: {
      'en':
          "What happens to density when mass increases while volume stays constant?",
      'tl':
          "Ano ang mangyayari sa density kapag tumaas ang mass habang nananatiling pareho ang volume?",
      'ceb':
          "Unsa ang mahitabo sa density kung modako ang mass samtang nagpabiling parehas ang volume?",
    },
    choices: [
      {
        'en': "Density increases.",
        'tl': "Tataas ang density.",
        'ceb': "Modako ang density.",
      },
      {
        'en': "Density decreases.",
        'tl': "Bababa ang density.",
        'ceb': "Mobaba ang density.",
      },
      {
        'en': "Density stays the same.",
        'tl': "Mananatiling pareho ang density.",
        'ceb': "Magpabiling parehas ang density.",
      },
      {
        'en': "Density becomes zero.",
        'tl': "Magiging zero ang density.",
        'ceb': "Mahimong zero ang density.",
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's4-quiz-3',
    prompt: {
      'en':
          "What happens to density when volume increases while mass stays constant?",
      'tl':
          "Ano ang mangyayari sa density kapag tumaas ang volume habang nananatiling pareho ang mass?",
      'ceb':
          "Unsa ang mahitabo sa densidad kung modako ang volume samtang nagpabiling parehas ang mass?",
    },
    choices: [
      {
        'en': "Density increases.",
        'tl': "Tataas ang density.",
        'ceb': "Modako ang density.",
      },
      {
        'en': "Density decreases.",
        'tl': "Bababa ang density.",
        'ceb': "Mobaba ang density.",
      },
      {
        'en': "Density stays the same.",
        'tl': "Mananatiling pareho ang density.",
        'ceb': "Magpabiling parehas ang density.",
      },
      {
        'en': "Density doubles.",
        'tl': "Dodoble ang density.",
        'ceb': "Modoble ang density.",
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-4',
    prompt: {
      'en': "An object has a density lower than water. What will happen?",
      'tl':
          "Ang isang bagay ay may density na mas mababa kaysa sa tubig. Ano ang mangyayari dito?",
      'ceb':
          "Ang usa ka butang adunay density nga mas ubos kaysa sa tubig. Unsa ang mahitabo niini?",
    },
    choices: [
      {
        'en': "It will sink.",
        'tl': "Lulubog ito.",
        'ceb': "Molubog kini.",
      },
      {
        'en': "It will float.",
        'tl': "Lulutang ito.",
        'ceb': "Molutaw kini.",
      },
      {
        'en': "It will disappear.",
        'tl': "Mawawala ito.",
        'ceb': "Mawala kini.",
      },
      {
        'en': "It will break apart.",
        'tl': "Madudurog ito.",
        'ceb': "Madugmok kini.",
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-5',
    prompt: {
      'en':
          "An object has a measured mass of 250 g and a volume of 200 cm³. What is its calculated density?",
      'tl':
          "Ang isang bagay ay may mass na 250 g at volume na 200 cm³. Ano ang calculated density nito?",
      'ceb':
          "Ang usa ka butang adunay mass nga 250 g ug volume nga 200 cm³. Pila ang makuwentang density niini?",
    },
    choices: [
      {
        'en': "0.80 g/cm³",
        'tl': "0.80 g/cm³",
        'ceb': "0.80 g/cm³",
      },
      {
        'en': "1.25 g/cm³",
        'tl': "1.25 g/cm³",
        'ceb': "1.25 g/cm³",
      },
      {
        'en': "50 g/cm³",
        'tl': "50 g/cm³",
        'ceb': "50 g/cm³",
      },
      {
        'en': "450 g/cm³",
        'tl': "450 g/cm³",
        'ceb': "450 g/cm³",
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-6',
    prompt: {
      'en':
          "A plastic sphere has a density of 0.88 g/cm³. What will happen when it is placed in pure water at 4°C (ρ = 1.00 g/cm³)?",
      'tl':
          "Ang plastik na bola ay may density na 0.88 g/cm³. Ano ang mangyayari kapag inilagay ito sa purong tubig na may temperaturang 4°C (ρ = 1.00 g/cm³)?",
      'ceb':
          "Ang plastik nga bola adunay density nga 0.88 g/cm³. Unsa ang mahitabo kung kini ibutang sa limpyo nga tubig nga adunay temperatura nga 4°C (ρ = 1.00 g/cm³)?",
    },
    choices: [
      {
        'en': "It will sink to the bottom.",
        'tl': "Lulubog ito hanggang sa ilalim.",
        'ceb': "Molubog kini hangtod sa ilalom.",
      },
      {
        'en':
            "It will float because its density is lower than water's density.",
        'tl':
            "Lutang ito dahil mas mababa ang density nito kaysa sa density ng tubig.",
        'ceb':
            "Molutaw kini tungod kay mas ubos ang density niini kaysa sa density sa tubig.",
      },
      {
        'en': "It will remain suspended mid-water.",
        'tl': "Mananatili ito sa gitna ng tubig.",
        'ceb': "Magpabilin kini nga naglutaw sa tunga-tunga sa tubig.",
      },
      {
        'en': "It will dissolve immediately.",
        'tl': "Matutunaw ito kaagad.",
        'ceb': "Matunaw kini dayon.",
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-7',
    prompt: {
      'en':
          "Two objects have the same volume (100 cm³). Wooden wood has a mass of 80 g and brick has a mass of 140 g. Which object has the greater density?",
      'tl':
          "Dalawang bagay ang may magkaparehong volume (100 cm³). Ang kahoy ay may mass na 80 g at ang brick ay may mass na 140 g. Aling bagay ang may mas mataas na density?",
      'ceb':
          "Duha ka butang ang adunay parehas nga volume (100 cm³). Ang kahoy adunay mass nga 80 g, samtang ang brick adunay mass nga 140 g. Asa sa duha ka butang ang adunay mas taas nga density?",
    },
    choices: [
      {
        'en': "Wooden wood (0.80 g/cm³)",
        'tl': "Kahoy (0.80 g/cm³)",
        'ceb': "Kahoy (0.80 g/cm³)",
      },
      {
        'en': "Brick (1.40 g/cm³)",
        'tl': "Brick (1.40 g/cm³)",
        'ceb': "Brick (1.40 g/cm³)",
      },
      {
        'en': "Both have equal density.",
        'tl': "Magkapareho ang density ng dalawa.",
        'ceb': "Parehas ang density sa duha ka butang.",
      },
      {
        'en': "Neither objects has density.",
        'tl': "Walang density ang alinman sa dalawang bagay.",
        'ceb': "Walay density ang duha ka butang.",
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-8',
    prompt: {
      'en':
          "What evidence is needed to explain scientifically why an object floats in seawater (1.03 g/cm³) but sinks in rubbing alcohol (0.79 g/cm³)?",
      'tl':
          "Anong ebidensya ang kailangan upang maipaliwanag sa paraang siyentipiko kung bakit lumulutang ang isang bagay sa tubig-dagat (1.03 g/cm³) ngunit lumulubog naman sa rubbing alcohol (0.79 g/cm³)?",
      'ceb':
          "Unsa nga ebidensya ang gikinahanglan aron matubag kung nganong ang usa ka butang molutaw sa tubig-dagat (1.03 g/cm³) apan molubog sa rubbing alcohol (0.79 g/cm³)?",
    },
    choices: [
      {
        'en': "Its color, texture, and container shape.",
        'tl': "Ang kulay, tekstura, at hugis ng lalagyan nito.",
        'ceb': "Ang kolor, tekstura, ug porma sa sudlanan niini.",
      },
      {
        'en':
            "Its measured mass and volume, its calculated average density, and a comparison with each fluid's density.",
        'tl':
            "Ang nasukat na mass at volume nito, ang nakuwentang average density, at ang paghahambing nito sa density ng bawat fluid.",
        'ceb':
            "Ang gisukod nga mass ug volume niini, ang nakuwentang average density, ug ang pagkalahi-lahi niini sa density sa matag fluid.",
      },
      {
        'en': "Its weight in air alone without measuring volume.",
        'tl':
            "Ang bigat nito sa hangin lamang nang hindi sinusukat ang volume.",
        'ceb':
            "Ang kabug-aton niini sa hangin lamang nga walay pagsukod sa volume.",
      },
      {
        'en': "The temperature of the room only.",
        'tl': "Ang temperatura ng silid lamang.",
        'ceb': "Ang temperatura sa kwarto lamang.",
      },
    ],
    answer: 1,
  ),
  SourceQuestion(
    id: 's4-quiz-9',
    prompt: {
      'en': "How can accurate measurements help predict floating behavior?",
      'tl':
          "Paano makatutulong ang mga tumpak na sukat sa paghula kung lulutang o lulubog ang isang bagay?",
      'ceb':
          "Sa unsang paagi makatabang ang tukmang pagsukod sa pagtag-na kung molutaw ba o molubog ang usa ka butang?",
    },
    choices: [
      {
        'en': "They help determine an object's density.",
        'tl':
            "Nakakatulong ang mga ito upang matukoy ang density ng isang bagay.",
        'ceb': "Makatabang kini mahibal-an ang density sa usa ka butang.",
      },
      {
        'en': "They change the object's mass.",
        'tl': "Binabago ng mga ito ang mass ng isang bagay.",
        'ceb': "Mausab niini ang mass sa usa ka butang.",
      },
      {
        'en': "They make all objects float.",
        'tl': "Pinapalutang ng mga ito ang lahat ng bagay.",
        'ceb': "Makaplutaw kini sa tanang butang.",
      },
      {
        'en': "They remove the object's volume.",
        'tl': "Inaalis ng mga ito ang volume ng isang bagay.",
        'ceb': "Tangtangon niini ang bolyum sa usa ka butang.",
      },
    ],
    answer: 0,
  ),
  SourceQuestion(
    id: 's4-quiz-10',
    prompt: {
      'en':
          "A stone has a mass of 150 g and displaces 60 mL of water. Based on its calculated density (2.50 g/cm³), what will happen when placed in water (1.00 g/cm³)?",
      'tl':
          "Ang bato ay may mass na 150 g at nakatapon nang 60 mL na tubig. Base sa calculated density (2.50 g/cm³), anong mangyayari kapag inilagay ito sa tubig (1.00 g/cm³)?",
      'ceb':
          "Ang bato adunay mass nga 150 g ug nakataboy og 60 mL nga tubig. Base sa nakuwentang density niini (2.50 g/cm³), unsay mahitabo kung ibutang kini sa tubig (1.00 g/cm³)?",
    },
    choices: [
      {
        'en': "It will float on the surface.",
        'tl': "Lulutang ito sa ibabaw ng tubig.",
        'ceb': "Molutaw kini sa ibabaw sa tubig.",
      },
      {
        'en': "It will remain suspended in the middle.",
        'tl': "Mananatili ito sa gitna ng tubig.",
        'ceb': "Magpabilin kini nga naglutaw sa tunga-tunga sa tubig.",
      },
      {
        'en': "It will sink because 2.50 g/cm³ > 1.00 g/cm³.",
        'tl':
            "Lulubog ito dahil mas mataas ang 2.50 g/cm³ kaysa sa 1.00 g/cm³.",
        'ceb': "Molubog kini tungod kay 2.50 g/cm³ > 1.00 g/cm³.",
      },
      {
        'en': "It will float if the container is deeper.",
        'tl': "Lulutang ito kung mas malalim ang lalagyan.",
        'ceb': "Molutaw kini kung mas lawom ang sudlanan.",
      },
    ],
    answer: 2,
  ),
];
