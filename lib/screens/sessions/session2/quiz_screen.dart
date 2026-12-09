import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/source_question.dart';
import '../../../widgets/session_stage_progress.dart';
import '../../../widgets/session_access_gate.dart';
import 'home_screen.dart';

const _ink = Color(0xFF071653);
const _purple = Color(0xFF803BEA);
const _mascot = 'assets/images/Golden star scientist mascot with goggles-8.png';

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
  int? _selected;
  bool _finished = false;
  bool _saving = false;
  String? _error;

  String get _language => widget.state.languageCode;
  bool get _dark => !widget.state.lightMode;
  Color get _textColor => _dark ? Colors.white : _ink;
  SourceQuestion get _question => ownQuestions[_index];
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
    final saved = prefs.getStringList('session_2_own_set0_answers') ?? [];
    for (var i = 0; i < saved.length && i < ownQuestions.length; i++) {
      final answer = int.tryParse(saved[i]);
      if (answer != null && answer >= 0 && answer < 4) _answers[i] = answer;
    }
    _index = 0;
    while (_index < ownQuestions.length - 1 && _answers.containsKey(_index)) {
      _index++;
    }
    _selected = _answers[_index];
    _finished = _answers.length == ownQuestions.length &&
        prefs.getBool('session_2_own_set0_recorded') == true;
    setState(() {});
    if (_answers.length == ownQuestions.length && !_finished) {
      await _finish();
    }
  }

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
      await _prefs!.setStringList('session_2_own_set0_answers',
          List.generate(ownQuestions.length, (i) => '${updated[i] ?? -1}'));
      widget.audio
          .effect(updated[_index] == _question.answer ? 'correct' : 'wrong');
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
      setState(() {
        _index++;
        _selected = _answers[_index];
        _error = null;
      });
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    if (_saving || _answers.length != ownQuestions.length) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_prefs?.getBool('session_2_own_set0_recorded') != true) {
        await widget.state.recordSessionQuiz(2, _score, ownQuestions.length, [
          for (var i = 0; i < ownQuestions.length; i++)
            {
              'question_id': ownQuestions[i].id,
              'answer_id': String.fromCharCode(65 + _answers[i]!),
              'correct': _answers[i] == ownQuestions[i].answer,
            }
        ]);
        await _prefs?.setBool('session_2_own_set0_recorded', true);
      }
      await _prefs?.setInt('session_2_own_set0_score', _score);
      await SessionStageProgress.complete(2, 'own', state: widget.state);
      if (mounted) setState(() => _finished = true);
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

  void _home() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
          builder: (_) =>
              Session2HomeScreen(state: widget.state, audio: widget.audio)));
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(2)) {
      return lockedSessionScreen(context, 2,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 370;
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        Image.asset(
            widget.state.lightMode
                ? 'assets/images/light_mode_background.png'
                : 'assets/images/dark_mode_background.png',
            fit: BoxFit.cover),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                    compact ? 10 : 16, 10, compact ? 10 : 16, 26),
                children: [
                  _header(compact),
                  const SizedBox(height: 10),
                  _stageLabel(),
                  const SizedBox(height: 12),
                  if (_finished)
                    _result()
                  else ...[
                    _progress(),
                    const SizedBox(height: 12),
                    _intro(compact),
                    const SizedBox(height: 12),
                    _OwnPanel(
                        dark: _dark,
                        child: _OwnIllustration(index: _index, dark: _dark)),
                    const SizedBox(height: 12),
                    _OwnPanel(
                        dark: _dark,
                        child: Row(children: [
                          Container(
                              width: 7,
                              height: 50,
                              decoration: BoxDecoration(
                                  color: _purple,
                                  borderRadius: BorderRadius.circular(8))),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(_question.question(_language),
                                  style: TextStyle(
                                      color: _textColor,
                                      fontSize: compact ? 20 : 23,
                                      fontWeight: FontWeight.w800))),
                        ])),
                    const SizedBox(height: 12),
                    for (var choice = 0; choice < 4; choice++) ...[
                      _choice(choice, compact),
                      const SizedBox(height: 9),
                    ],
                    const SizedBox(height: 10),
                    _OwnButton(
                      label: _answers.containsKey(_index)
                          ? _index == ownQuestions.length - 1
                              ? _tr('View Result', 'Tingnan ang Resulta',
                                  'Tan-awa ang Resulta')
                              : _tr('Next Question', 'Susunod na Tanong',
                                  'Sunod nga Pangutana')
                          : _tr('Submit Answer', 'Ipasa ang Sagot',
                              'Isumite ang Tubag'),
                      onTap: _saving || _prefs == null
                          ? null
                          : _answers.containsKey(_index)
                              ? _next
                              : _selected == null
                                  ? null
                                  : _submit,
                    ),
                    const SizedBox(height: 9),
                    if (_error != null)
                      Text(_error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold))
                    else if (_answers.containsKey(_index))
                      Text(
                          _answers[_index] == _question.answer
                              ? _tr('Correct! Great work.', 'Tama! Mahusay.',
                                  'Sakto! Maayo kaayo.')
                              : _tr(
                                  'Not quite. The correct answer is ${String.fromCharCode(65 + _question.answer)}.',
                                  'Hindi pa tama. Ang tamang sagot ay ${String.fromCharCode(65 + _question.answer)}.',
                                  'Dili pa sakto. Ang hustong tubag kay ${String.fromCharCode(65 + _question.answer)}.'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: _answers[_index] == _question.answer
                                  ? const Color(0xFF087C37)
                                  : const Color(0xFFB02837),
                              fontWeight: FontWeight.w800))
                    else
                      Text(
                          _tr(
                              'Select one answer before submitting.',
                              'Pumili ng isang sagot bago ipasa.',
                              'Pili og usa ka tubag sa dili pa isumite.'),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _textColor, fontSize: 14)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _header(bool compact) => Row(children: [
        IconButton.filledTonal(
            tooltip: _tr('Back', 'Bumalik', 'Balik'),
            onPressed: _home,
            icon: const Icon(Icons.arrow_back_rounded, size: 27)),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 10),
          decoration: BoxDecoration(
              color: _dark ? const Color(0xDD102A55) : const Color(0xDDEBFAFF),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFF00CBF0), width: 1.6)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              key: const ValueKey('s2-own-language'),
              value: _language,
              dropdownColor: _dark ? const Color(0xFF102A55) : Colors.white,
              onChanged: (value) {
                if (value != null) widget.state.setLanguage(value);
              },
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'tl', child: Text('Tagalog')),
                DropdownMenuItem(value: 'ceb', child: Text('Bisaya')),
              ],
            ),
          ),
        ),
      ]);

  Widget _stageLabel() => Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [
              Color(0xFFEAF4FF),
              Color(0xFFD8C5FF),
              Color(0xFFF9F6FF)
            ]),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x550076C3), blurRadius: 12)
            ],
          ),
          child: const Text('SESSION 2 • OWN',
              style: TextStyle(
                  color: _ink, fontWeight: FontWeight.w900, fontSize: 22)),
        ),
      );

  Widget _progress() => _OwnPanel(
        dark: _dark,
        child: Row(children: [
          Text('${_tr('Question', 'Tanong', 'Pangutana')} ${_index + 1}/10',
              style: TextStyle(color: _textColor, fontWeight: FontWeight.w800)),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: LinearProgressIndicator(
                value: (_index + 1) / ownQuestions.length,
                minHeight: 12,
                backgroundColor: const Color(0xFFB9DDF4),
                valueColor: const AlwaysStoppedAnimation(_purple),
              ),
            ),
          ),
        ]),
      );

  Widget _intro(bool compact) => _OwnPanel(
        dark: _dark,
        child: Row(children: [
          Container(
              width: 7,
              height: 66,
              decoration: BoxDecoration(
                  color: _purple, borderRadius: BorderRadius.circular(8))),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                    _tr('Show What You Know', 'Ipakita ang Iyong Kaalaman',
                        'Ipakita ang Imong Nahibaloan'),
                    style: TextStyle(
                        color: _textColor,
                        fontWeight: FontWeight.w900,
                        fontSize: compact ? 23 : 27)),
                Text(
                    _tr(
                        'Volume & Fluid Displacement Assessment',
                        'Pagsusulit sa Volume at Fluid Displacement',
                        'Pagsusi sa Volume ug Fluid Displacement'),
                    style: TextStyle(color: _textColor, fontSize: 14)),
              ])),
          Image.asset(_mascot,
              width: compact ? 58 : 76,
              height: compact ? 66 : 82,
              fit: BoxFit.contain),
        ]),
      );

  Widget _choice(int choice, bool compact) {
    final answered = _answers.containsKey(_index);
    final chosen = _selected == choice;
    final correct = _question.answer == choice;
    final background = answered && correct
        ? const Color(0xFFD5F8E4)
        : answered && chosen
            ? const Color(0xFFFFE2E5)
            : chosen
                ? const Color(0xFFE5D8FF)
                : _dark
                    ? const Color(0xE01E355D)
                    : const Color(0xEAF7FCFF);
    return Semantics(
      button: true,
      selected: chosen,
      child: InkWell(
        key: ValueKey('s2-own-choice-$choice'),
        onTap: answered ? null : () => setState(() => _selected = choice),
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(
                  color: answered && correct
                      ? Colors.green
                      : chosen
                          ? _purple
                          : Colors.white,
                  width: 2),
              boxShadow: const [
                BoxShadow(color: Color(0x22007AC3), blurRadius: 6)
              ]),
          child: Row(children: [
            Icon(
                chosen
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: chosen ? _purple : const Color(0xFF6C7786)),
            const SizedBox(width: 12),
            Expanded(
                child: Text(
                    '${String.fromCharCode(65 + choice)}. ${_question.choice(choice, _language)}',
                    style: TextStyle(
                        color:
                            answered && (correct || chosen) ? _ink : _textColor,
                        fontSize: compact ? 16 : 18,
                        fontWeight: FontWeight.w700))),
          ]),
        ),
      ),
    );
  }

  Widget _result() => Column(children: [
        _OwnPanel(
            dark: _dark,
            child: Column(children: [
              Image.asset('assets/images/session_star_icon.png',
                  width: 94, height: 94),
              Text(
                  _tr('Activity Completed!', 'Tapos na ang Gawain!',
                      'Nahuman ang Buluhaton!'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: _textColor,
                      fontSize: 25,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('$_score / ${ownQuestions.length}',
                  style: const TextStyle(
                      color: _purple,
                      fontSize: 40,
                      fontWeight: FontWeight.w900)),
              Text(
                  _tr(
                      'Review your answers below.',
                      'Suriin ang iyong mga sagot sa ibaba.',
                      'Tan-awa ang imong mga tubag sa ubos.'),
                  style: TextStyle(color: _textColor)),
            ])),
        const SizedBox(height: 12),
        for (var i = 0; i < ownQuestions.length; i++) ...[
          _OwnPanel(
              dark: _dark,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${i + 1}. ${ownQuestions[i].question(_language)}',
                        style: TextStyle(
                            color: _textColor, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    Text(
                        '${_tr('Your answer', 'Iyong sagot', 'Imong tubag')}: '
                        '${String.fromCharCode(65 + _answers[i]!)}. '
                        '${ownQuestions[i].choice(_answers[i]!, _language)}',
                        style: TextStyle(
                            color: _answers[i] == ownQuestions[i].answer
                                ? const Color(0xFF07833F)
                                : const Color(0xFFD02436))),
                    if (_answers[i] != ownQuestions[i].answer)
                      Text(
                          '${_tr('Correct answer', 'Tamang sagot', 'Hustong tubag')}: '
                          '${String.fromCharCode(65 + ownQuestions[i].answer)}. '
                          '${ownQuestions[i].choice(ownQuestions[i].answer, _language)}',
                          style: TextStyle(color: _textColor)),
                  ])),
          const SizedBox(height: 9),
        ],
        _OwnButton(
            label: _tr('Back to Session 2', 'Bumalik sa Session 2',
                'Balik sa Session 2'),
            onTap: _home),
      ]);
}

class _OwnPanel extends StatelessWidget {
  const _OwnPanel({required this.dark, required this.child});
  final bool dark;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: dark ? const Color(0xE617315A) : const Color(0xEAF3FAFF),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 1.7),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x330079C1),
                  blurRadius: 10,
                  offset: Offset(0, 4))
            ]),
        child: child,
      );
}

class _OwnButton extends StatelessWidget {
  const _OwnButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Opacity(
            opacity: onTap == null ? .55 : 1,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 62),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF32E6FC),
                        Color(0xFF008FF7),
                        Color(0xFF0347DE)
                      ]),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x99005CCC),
                        blurRadius: 9,
                        offset: Offset(0, 5))
                  ]),
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900)),
            ),
          ),
        ),
      );
}

class _OwnIllustration extends StatelessWidget {
  const _OwnIllustration({required this.index, required this.dark});
  final int index;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    Widget cylinder(double level, {double height = 160}) => SizedBox(
          width: 90,
          height: height,
          child: CustomPaint(painter: _OwnCylinderPainter(level: level)),
        );
    Widget art(String path, {double width = 92, double height = 100}) =>
        Image.asset(path, width: width, height: height, fit: BoxFit.contain);
    Widget fittedRow(List<Widget> children) => FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 335,
            height: 175,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: children),
          ),
        );
    Widget levels(double before, double after, Widget object) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Flexible(child: object),
            Column(mainAxisSize: MainAxisSize.min, children: [
              cylinder(before),
              Text('${before.toInt()} mL',
                  style: TextStyle(
                      color: dark ? Colors.white : _ink,
                      fontWeight: FontWeight.bold)),
            ]),
            Column(mainAxisSize: MainAxisSize.min, children: [
              cylinder(after),
              Text('${after.toInt()} mL',
                  style: TextStyle(
                      color: dark ? Colors.white : _ink,
                      fontWeight: FontWeight.bold)),
            ]),
          ],
        );
    final child = switch (index) {
      0 => levels(
          25,
          39,
          const Icon(Icons.vpn_key_rounded,
              size: 65, color: Color(0xFF8497AA))),
      1 => fittedRow([
          art('assets/images/Standalone digital laboratory balance-1.png',
              width: 65),
          art('assets/images/Polished Laboratory Thermometer Icon-10.png',
              width: 36),
          cylinder(18, height: 145),
          const Icon(Icons.straighten_rounded,
              size: 52, color: Color(0xFFD69A24)),
          art('assets/images/Pale gray jagged rock.png', width: 55),
        ]),
      2 => const _DimensionBox(),
      3 => art('assets/images/session2_begin_07_displaced_volume.png',
          width: 300, height: 185),
      4 => Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          art('assets/images/Pale gray jagged rock.png', width: 125),
          cylinder(35),
        ]),
      5 => Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          cylinder(25),
          const Icon(Icons.zoom_in_rounded, size: 70, color: _purple),
          const _MeniscusZoom(),
        ]),
      6 => Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          const Icon(Icons.remove_red_eye_rounded, size: 50, color: _purple),
          cylinder(25),
          const _MeniscusZoom(),
        ]),
      7 => art('assets/images/session2_begin_09_careful_handling.png',
          width: 300, height: 185),
      8 => levels(
          32, 47, art('assets/images/Pale gray jagged rock.png', width: 75)),
      _ => fittedRow([
          const _DimensionBox(small: true),
          art('assets/images/Pale gray jagged rock.png', width: 90),
          cylinder(25, height: 145),
        ]),
    };
    return SizedBox(height: 190, child: Center(child: child));
  }
}

class _DimensionBox extends StatelessWidget {
  const _DimensionBox({this.small = false});
  final bool small;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: small ? 135 : 250,
        height: small ? 120 : 170,
        child: CustomPaint(painter: _DimensionBoxPainter()),
      );
}

class _DimensionBoxPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = const Color(0xFF1356A4)
      ..strokeWidth = 2;
    final front = Path()
      ..moveTo(size.width * .14, size.height * .30)
      ..lineTo(size.width * .72, size.height * .30)
      ..lineTo(size.width * .72, size.height * .77)
      ..lineTo(size.width * .14, size.height * .77)
      ..close();
    canvas.drawPath(front, Paint()..color = const Color(0xFF80CFFF));
    canvas.drawPath(front, pen..style = PaintingStyle.stroke);
    final top = Path()
      ..moveTo(size.width * .14, size.height * .30)
      ..lineTo(size.width * .31, size.height * .12)
      ..lineTo(size.width * .89, size.height * .12)
      ..lineTo(size.width * .72, size.height * .30)
      ..close();
    canvas.drawPath(top, Paint()..color = const Color(0xFFB9EAFF));
    canvas.drawPath(top, pen);
    final side = Path()
      ..moveTo(size.width * .72, size.height * .30)
      ..lineTo(size.width * .89, size.height * .12)
      ..lineTo(size.width * .89, size.height * .58)
      ..lineTo(size.width * .72, size.height * .77)
      ..close();
    canvas.drawPath(side, Paint()..color = const Color(0xFF2C9EE8));
    canvas.drawPath(side, pen);
    _paintLabel(canvas, '4 cm', Offset(size.width * .33, size.height * .79));
    _paintLabel(canvas, '3 cm', Offset(size.width * .74, size.height * .82));
    _paintLabel(canvas, '2 cm', Offset(size.width * .01, size.height * .44));
  }

  void _paintLabel(Canvas canvas, String label, Offset position) {
    final tp = TextPainter(
        text: TextSpan(
            text: label,
            style: const TextStyle(
                color: _purple, fontWeight: FontWeight.bold, fontSize: 12)),
        textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MeniscusZoom extends StatelessWidget {
  const _MeniscusZoom();
  @override
  Widget build(BuildContext context) => Container(
        width: 104,
        height: 104,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFE7F9FF),
            border: Border.all(color: _purple, width: 4)),
        child: ClipOval(child: CustomPaint(painter: _MeniscusZoomPainter())),
      );
}

class _MeniscusZoomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final water = Path()
      ..moveTo(0, size.height * .51)
      ..quadraticBezierTo(
          size.width * .5, size.height * .76, size.width, size.height * .51)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(water, Paint()..color = const Color(0xFF37BDF2));
    canvas.drawPath(
        Path()
          ..moveTo(0, size.height * .51)
          ..quadraticBezierTo(size.width * .5, size.height * .76, size.width,
              size.height * .51),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OwnCylinderPainter extends CustomPainter {
  const _OwnCylinderPainter({required this.level});
  final double level;
  @override
  void paint(Canvas canvas, Size size) {
    final left = size.width * .14;
    final right = size.width * .76;
    final top = size.height * .10;
    final bottom = size.height * .88;
    final body = RRect.fromRectAndRadius(
        Rect.fromLTRB(left, top, right, bottom), const Radius.circular(12));
    canvas.drawRRect(body, Paint()..color = const Color(0x99C8EDFF));
    canvas.drawRRect(
        body,
        Paint()
          ..color = const Color(0xFF127FC9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2);
    final y = bottom - (level.clamp(0, 50) / 50) * (bottom - top);
    canvas.save();
    canvas.clipRRect(body);
    final water = Path()
      ..moveTo(left, y)
      ..quadraticBezierTo((left + right) / 2, y + 5, right, y)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..close();
    canvas.drawPath(
        water,
        Paint()
          ..shader = const LinearGradient(
                  colors: [Color(0xFF7CE9FA), Color(0xFF008DE8)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter)
              .createShader(Rect.fromLTRB(left, y, right, bottom)));
    canvas.drawPath(
        Path()
          ..moveTo(left, y)
          ..quadraticBezierTo((left + right) / 2, y + 5, right, y),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    canvas.restore();
    final tick = Paint()
      ..color = _ink
      ..strokeWidth = 1.3;
    for (var i = 0; i <= 50; i += 2) {
      final ty = bottom - i / 50 * (bottom - top);
      canvas.drawLine(Offset(left + 5, ty),
          Offset(left + (i % 10 == 0 ? 24 : 13), ty), tick);
      if (i % 10 == 0) {
        final label = TextPainter(
            text: TextSpan(
                text: '$i',
                style: const TextStyle(
                    color: _ink, fontSize: 10, fontWeight: FontWeight.bold)),
            textDirection: TextDirection.ltr)
          ..layout();
        label.paint(canvas, Offset(right + 2, ty - 6));
      }
    }
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(size.width * .45, top),
            width: right - left + 12,
            height: 12),
        Paint()
          ..color = const Color(0xFF147FC8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(size.width * .45, bottom + 4),
            width: right - left + 18,
            height: 10),
        Paint()
          ..color = const Color(0xFF147FC8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant _OwnCylinderPainter oldDelegate) =>
      oldDelegate.level != level;
}

const ownQuestions = <SourceQuestion>[
  SourceQuestion(
    id: 's2-quiz-1',
    prompt: {
      'en':
          'The water level rises from 25 mL to 39 mL when a key is submerged. What is the key\'s volume?',
      'tl':
          'Tumaas ang antas ng tubig mula 25 mL hanggang 39 mL nang ilubog ang isang susi. Ano ang volume ng susi?',
      'ceb':
          'Misaka ang lebel sa tubig gikan sa 25 mL ngadto sa 39 mL sa dihang giunlod ang usa ka yawi. Pila ang volume sa yawi?'
    },
    choices: [
      {'en': '14 mL', 'tl': '14 mL', 'ceb': '14 mL'},
      {'en': '25 mL', 'tl': '25 mL', 'ceb': '25 mL'},
      {'en': '39 mL', 'tl': '39 mL', 'ceb': '39 mL'},
      {'en': '64 mL', 'tl': '64 mL', 'ceb': '64 mL'},
    ],
    answer: 0,
    category: 'LOTS – Applying',
    categoryTranslations: {
      'tl': 'LOTS – Paglalapat',
      'ceb': 'LOTS – Pag-aplikar'
    },
  ),
  SourceQuestion(
    id: 's2-quiz-2',
    prompt: {
      'en':
          'Which tool is best for measuring an irregular object\'s volume by displacement?',
      'tl':
          'Aling kagamitan ang pinakamainam sa pagsukat ng volume ng irregular na bagay gamit ang displacement?',
      'ceb':
          'Unsa nga kagamitan ang labing angay sa pagsukod sa volume sa irregular nga butang pinaagi sa displacement?'
    },
    choices: [
      {
        'en': 'Digital balance',
        'tl': 'Digital na timbangan',
        'ceb': 'Digital nga timbangan'
      },
      {'en': 'Thermometer', 'tl': 'Termometro', 'ceb': 'Termometro'},
      {
        'en': 'Graduated cylinder',
        'tl': 'Graduated cylinder',
        'ceb': 'Graduated cylinder'
      },
      {'en': 'Ruler alone', 'tl': 'Ruler lamang', 'ceb': 'Ruler lamang'},
    ],
    answer: 2,
    category: 'LOTS – Understanding',
    categoryTranslations: {'tl': 'LOTS – Pag-unawa', 'ceb': 'LOTS – Pagsabot'},
  ),
  SourceQuestion(
    id: 's2-quiz-3',
    prompt: {
      'en': 'A box is 4 cm long, 3 cm wide, and 2 cm high. What is its volume?',
      'tl':
          'Ang isang kahon ay may habang 4 cm, lapad na 3 cm, at taas na 2 cm. Ano ang volume nito?',
      'ceb':
          'Ang usa ka kahon adunay gitas-on nga 4 cm, gilapdon nga 3 cm, ug kahabogon nga 2 cm. Pila ang volume niini?'
    },
    choices: [
      {'en': '9 cm³', 'tl': '9 cm³', 'ceb': '9 cm³'},
      {'en': '12 cm³', 'tl': '12 cm³', 'ceb': '12 cm³'},
      {'en': '18 cm³', 'tl': '18 cm³', 'ceb': '18 cm³'},
      {'en': '24 cm³', 'tl': '24 cm³', 'ceb': '24 cm³'},
    ],
    answer: 3,
    category: 'LOTS – Applying',
    categoryTranslations: {
      'tl': 'LOTS – Paglalapat',
      'ceb': 'LOTS – Pag-aplikar'
    },
  ),
  SourceQuestion(
    id: 's2-quiz-4',
    prompt: {
      'en': 'What does fluid displacement mean?',
      'tl': 'Ano ang ibig sabihin ng fluid displacement?',
      'ceb': 'Unsa ang gipasabot sa fluid displacement?'
    },
    choices: [
      {
        'en': 'The object\'s mass on a scale',
        'tl': 'Ang mass ng bagay sa timbangan',
        'ceb': 'Ang mass sa butang sa timbangan'
      },
      {
        'en': 'The fluid moved aside by an immersed object',
        'tl':
            'Ang fluid na naitutulak o naililipat ng isang bagay na inilubog dito',
        'ceb':
            'Ang fluid nga natulod o napalhin tungod sa butang nga giunlod niini'
      },
      {
        'en': 'The object\'s temperature',
        'tl': 'Ang temperatura ng bagay',
        'ceb': 'Ang temperatura sa butang'
      },
      {
        'en': 'The color of the liquid',
        'tl': 'Ang kulay ng likido',
        'ceb': 'Ang kolor sa likido'
      },
    ],
    answer: 1,
    category: 'LOTS – Remembering',
    categoryTranslations: {
      'tl': 'LOTS – Pag-alala',
      'ceb': 'LOTS – Paghinumdom'
    },
  ),
  SourceQuestion(
    id: 's2-quiz-5',
    prompt: {
      'en':
          'If a fully submerged object has a volume of 35 cm³, how much fluid volume does it displace?',
      'tl':
          'Kung ang isang bagay na lubusang nakalubog ay may volume na 35 cm³, gaano karaming volume ng fluid ang naililipat nito?',
      'ceb':
          'Kung ang usa ka butang nga hingpit nga nalubog adunay volume nga 35 cm³, pila ka volume sa fluid ang mapalhin niini?'
    },
    choices: [
      {'en': '70 mL', 'tl': '70 mL', 'ceb': '70 mL'},
      {
        'en': '35 cm³ (or 35 mL for water)',
        'tl': '35 cm³ (o 35 mL para sa tubig)',
        'ceb': '35 cm³ (o 35 mL kon tubig ang gamiton)'
      },
      {'en': '17.5 mL', 'tl': '17.5 mL', 'ceb': '17.5 mL'},
      {'en': '0 mL', 'tl': '0 mL', 'ceb': '0 mL'},
    ],
    answer: 1,
    category: 'LOTS – Applying',
    categoryTranslations: {
      'tl': 'LOTS – Paglalapat',
      'ceb': 'LOTS – Pag-aplikar'
    },
  ),
  SourceQuestion(
    id: 's2-quiz-6',
    prompt: {
      'en':
          'What is the curved surface of liquid in a graduated cylinder called?',
      'tl':
          'Ano ang tawag sa kurbadong ibabaw ng likido sa graduated cylinder?',
      'ceb':
          'Unsa ang tawag sa kurbadong nawong sa likido sulod sa graduated cylinder?'
    },
    choices: [
      {'en': 'Density', 'tl': 'Density', 'ceb': 'Density'},
      {'en': 'Buoyancy', 'tl': 'Buoyancy', 'ceb': 'Buoyancy'},
      {'en': 'Meniscus', 'tl': 'Meniscus', 'ceb': 'Meniscus'},
      {
        'en': 'Displacement force',
        'tl': 'Puwersa ng displacement',
        'ceb': 'Puwersa sa displacement'
      },
    ],
    answer: 2,
    category: 'LOTS – Remembering',
    categoryTranslations: {
      'tl': 'LOTS – Pag-alala',
      'ceb': 'LOTS – Paghinumdom'
    },
  ),
  SourceQuestion(
    id: 's2-quiz-7',
    prompt: {
      'en':
          'For water in a graduated cylinder, which part of the meniscus should be read?',
      'tl':
          'Kapag tubig ang nasa graduated cylinder, aling bahagi ng meniscus ang dapat basahin?',
      'ceb':
          'Kung tubig ang anaa sulod sa graduated cylinder, hain nga bahin sa meniscus ang angay basahon?'
    },
    choices: [
      {
        'en': 'The bottom of the curve',
        'tl': 'Ang ibabang bahagi ng kurba',
        'ceb': 'Ang ubos nga bahin sa kurba'
      },
      {
        'en': 'The top of the curve',
        'tl': 'Ang itaas na bahagi ng kurba',
        'ceb': 'Ang ibabaw nga bahin sa kurba'
      },
      {
        'en': 'The outside rim',
        'tl': 'Ang panlabas na gilid',
        'ceb': 'Ang gawas nga ngilit'
      },
      {
        'en': 'The cylinder\'s base',
        'tl': 'Ang ilalim ng silindro',
        'ceb': 'Ang ilawom sa silindro'
      },
    ],
    answer: 0,
    category: 'LOTS – Understanding',
    categoryTranslations: {'tl': 'LOTS – Pag-unawa', 'ceb': 'LOTS – Pagsabot'},
  ),
  SourceQuestion(
    id: 's2-quiz-8',
    prompt: {
      'en': 'Why should an object be lowered gently into a cylinder?',
      'tl':
          'Bakit kailangang dahan-dahang ibaba ang isang bagay sa loob ng silindro?',
      'ceb':
          'Ngano nga kinahanglan hinay-hinay nga ipaubos ang usa ka butang sulod sa silindro?'
    },
    choices: [
      {
        'en': 'To increase its volume',
        'tl': 'Upang madagdagan ang volume nito',
        'ceb': 'Aron madugangan ang volume niini'
      },
      {
        'en': 'To change the water\'s density',
        'tl': 'Upang mabago ang density ng tubig',
        'ceb': 'Aron mausab ang density sa tubig'
      },
      {
        'en': 'To make the water level stay unchanged',
        'tl': 'Upang manatiling hindi nagbabago ang antas ng tubig',
        'ceb': 'Aron magpabiling parehas ang lebel sa tubig'
      },
      {
        'en': 'To prevent splashing, breakage, and measurement error',
        'tl':
            'Upang maiwasan ang pagtalsik, pagkabasag, at pagkakamali sa pagsukat',
        'ceb':
            'Aron malikayan ang pagsabwag sa tubig, pagkabuak sa silindro, ug sayop sa pagsukod'
      },
    ],
    answer: 3,
    category: 'HOTS – Analyzing',
    categoryTranslations: {'tl': 'HOTS – Pagsusuri', 'ceb': 'HOTS – Pagsusi'},
  ),
  SourceQuestion(
    id: 's2-quiz-9',
    prompt: {
      'en':
          'An object has an initial water level of 32 mL and a final level of 47 mL. What is its volume?',
      'tl':
          'Ang unang antas ng tubig ay 32 mL at ang huling antas ay 47 mL. Ano ang volume ng bagay?',
      'ceb':
          'Ang unang lebel sa tubig kay 32 mL ug ang katapusang lebel kay 47 mL. Pila ang volume sa butang?'
    },
    choices: [
      {'en': '32 mL', 'tl': '32 mL', 'ceb': '32 mL'},
      {'en': '15 mL', 'tl': '15 mL', 'ceb': '15 mL'},
      {'en': '47 mL', 'tl': '47 mL', 'ceb': '47 mL'},
      {'en': '79 mL', 'tl': '79 mL', 'ceb': '79 mL'},
    ],
    answer: 1,
    category: 'LOTS – Applying',
    categoryTranslations: {
      'tl': 'LOTS – Paglalapat',
      'ceb': 'LOTS – Pag-aplikar'
    },
  ),
  SourceQuestion(
    id: 's2-quiz-10',
    prompt: {
      'en':
          'A student needs to measure a rectangular block and an irregular stone. Which plan is the most appropriate?',
      'tl':
          'Kailangang sukatin ng isang mag-aaral ang isang rectangular block at isang irregular na bato. Aling plano ang pinakaangkop?',
      'ceb':
          'Kinahanglan sukdon sa estudyante ang usa ka rectangular block ug usa ka irregular nga bato. Hain nga plano ang labing angay?'
    },
    choices: [
      {
        'en':
            'Measure the block\'s length, width, and height; use water displacement for the stone',
        'tl':
            'Sukatin ang haba, lapad, at taas ng bloke; gamitin ang water displacement para sa bato',
        'ceb':
            'Sukdon ang gitas-on, gilapdon, ug kahabogon sa bloke; gamiton ang water displacement para sa bato'
      },
      {
        'en': 'Use only color to estimate both volumes',
        'tl': 'Gamitin lamang ang kulay upang tantiyahin ang volume ng dalawa',
        'ceb': 'Gamita lamang ang kolor aron banabanaon ang volume sa duha'
      },
      {
        'en': 'Measure the mass of both and call it volume',
        'tl': 'Sukatin ang mass ng dalawa at ituring itong volume',
        'ceb': 'Sukdon ang mass sa duha ug tawgon kini nga volume'
      },
      {
        'en': 'Estimate both without using instruments',
        'tl': 'Tantiyahin ang dalawa nang walang panukat',
        'ceb': 'Banabanaon ang duha nga walay instrument'
      },
    ],
    answer: 0,
    category: 'HOTS – Evaluating',
    categoryTranslations: {
      'tl': 'HOTS – Pagtataya',
      'ceb': 'HOTS – Pagtimbang-timbang'
    },
  ),
];
