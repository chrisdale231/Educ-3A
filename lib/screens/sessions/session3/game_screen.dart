import 'dart:convert';
import 'package:path/path.dart' as path;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';

const navy = Color(0xff071657),
    cyan = Color(0xff04cde9),
    blue = Color(0xff075bea);
const imageRoot = 'assets/images/';
const keys = [1, 0, 3, 1, 2, 1, 3, 0, 2, 3];
const kinds = [0, 1, 2, 0, 1, 2, 1, 2, 2, 2];
const questionJson =
    r'''[{"en":["Two blocks have the same volume (100 cm³) but different masses (50 g and 150 g). If placed in water, which block is more likely to sink?",["The block with smaller mass (50 g)","The block with greater mass (150 g)","Both blocks will always float.","Both blocks will have the same density."],"At equal volume, 150 g has density 1.50 g/cm³, greater than water, so it sinks."],"tl":["Ang dalawang bloke ay may magkaparehong volume (100 cm³) ngunit magkaiba ang mass (50 g at 150 g). Kapag inilagay sa tubig, aling bloke ang mas malamang na lumubog?",["Ang bloke na may mas maliit na mass (50 g)","Ang bloke na may mas malaking mass (150 g)","Parehong laging lulutang ang dalawang bloke.","Magkakaroon ng parehong density ang dalawang bloke."],"Sa parehong volume, ang 150 g ay may density na 1.50 g/cm³, higit sa tubig, kaya lumulubog."],"ceb":["Ang duha ka bloke adunay parehas nga volume (100 cm³) apan lahi ang ilang mass (50 g ug 150 g). Kung ibutang kini sa tubig, hain nga bloke ang mas lagmit nga malunod?",["Ang bloke nga adunay mas gamay nga mass (50 g)","Ang bloke nga adunay mas dako nga mass (150 g)","Parehong kanunay molutaw ang duha ka bloke.","Parehong adunay parehas nga density ang duha ka bloke."],"Sa parehas nga volume, ang 150 g adunay density nga 1.50 g/cm³, labaw sa tubig, busa malunod."]},{"en":["What happens to an object's density (ρ = m/V) when its mass increases while its volume remains constant?",["Its density increases.","Its density decreases.","Its density remains the same.","Its density becomes zero."],"Density is mass divided by volume. More mass at constant volume increases density."],"tl":["Ano ang mangyayari sa density ng isang bagay (ρ = m/V) kapag tumaas ang mass nito habang nananatiling pareho ang volume?",["Tataas ang density nito.","Bababa ang density nito.","Mananatiling pareho ang density nito.","Magiging zero ang density nito."],"Ang density ay mass na hinati sa volume. Kapag tumataas ang mass sa parehong volume, tumataas ang density."],"ceb":["Unsa ang mahitabo sa density sa usa ka butang (ρ = m/V) kung modaghan ang mass niini samtang nagpabiling parehas ang volume?",["Modaghan ang density niini.","Mokunhod ang density niini.","Magpabiling parehas ang density niini.","Mahimong zero ang density niini."],"Ang density mao ang mass nga gibahin sa volume. Kung motaas ang mass sa parehas nga volume, motaas ang density."]},{"en":["Which instrument should be used to measure the mass of an object?",["Graduated cylinder","Thermometer","Meter stick","Digital balance or weighing scale"],"A digital balance measures mass in grams."],"tl":["Anong instrumento ang dapat gamitin upang sukatin ang mass ng isang bagay?",["Graduated cylinder","Thermometer","Meter stick","Digital balance o timbangan"],"Ang digital balance ay sumusukat ng mass sa gramo."],"ceb":["Unsang instrumento ang angay gamiton aron masukod ang mass sa usa ka butang?",["Graduated cylinder","Thermometer","Meter stick","Digital balance o timbangan"],"Ang digital balance mosukod sa mass sa gramo."]},{"en":["A sealed box is floating in water. What will happen when extra mass is added inside it without changing its external shape or volume?",["It will float higher.","It will sit deeper in the water or sink.","It will immediately lose all weight.","It will have no change in its floating position."],"Added mass makes a fixed-volume box displace more water. It sits deeper and may sink."],"tl":["Ang isang nakasarang kahon ay lumulutang sa tubig. Ano ang mangyayari kapag dinagdagan ito ng mass sa loob nang hindi binabago ang panlabas na hugis o volume nito?",["Mas mataas itong lulutang sa tubig.","Mas lulubog ito sa tubig o tuluyang lulubog.","Agad nitong mawawala ang lahat ng timbang nito.","Walang pagbabago sa posisyon nito habang lumulutang."],"Kapag nadagdagan ang mass sa parehong volume, mas malalim lulutang ang kahon at maaari itong lumubog."],"ceb":["Ang usa ka siradong kahon naglutaw sa tubig. Unsa ang mahitabo kung dugangan kini og mass sa sulod nga dili usbon ang gawasnong porma o volume niini?",["Mas taas kini nga molutaw sa tubig.","Mas molalom kini sa tubig o malunod.","Mawagtang dayon ang tanan nga gibug-aton niini.","Walay kausaban sa posisyon niini samtang naglutaw."],"Kung dugangan ang mass sa parehas nga volume, mas molalom ang kahon ug mahimong malunod."]},{"en":["Why does an object sink in water when its mass increases while keeping its volume constant?",["Its buoyant force disappears completely.","Its volume shrinks to zero.","Its weight (W = mg) exceeds the buoyant force and its density becomes greater than water.","Gravity stops acting on the water."],"At fixed volume, more mass increases weight and density; above water density it sinks."],"tl":["Bakit lumulubog sa tubig ang isang bagay kapag tumataas ang mass nito habang nananatiling pareho ang volume?",["Tuluyang nawawala ang buoyant force nito.","Lumiit ang volume nito hanggang maging zero.","Ang timbang nito (W = mg) ay lumalampas sa buoyant force at nagiging mas mataas ang density nito kaysa sa tubig.","Humihinto ang gravity sa pagkilos sa tubig."],"Sa parehong volume, tumataas ang timbang at density kapag nadagdagan ang mass; kapag higit sa tubig, lumulubog."],"ceb":["Ngano nga malunod sa tubig ang usa ka butang kung modaghan ang mass niini samtang nagpabiling parehas ang volume?",["Hingpit nga mawala ang buoyant force niini.","Mokunhod ang volume niini hangtod mahimong zero.","Ang gibug-aton niini (W = mg) molapas sa buoyant force ug mahimong mas taas ang density niini kaysa sa tubig.","Mohunong ang gravity sa paglihok sa tubig."],"Sa parehas nga volume, motaas ang gibug-aton ug density kung dugangan ang mass; kung labaw sa tubig, malunod."]},{"en":["Why should students use the same calibrated weighing instrument when measuring the masses of different objects?",["To make all objects have equal masses.","To ensure consistent, accurate, and fair measurements.","To make the objects float.","To avoid recording the measurements."],"Using the same calibrated balance keeps measurements consistent and fair."],"tl":["Bakit dapat gumamit ang mga mag-aaral ng iisang calibrated weighing instrument sa pagsukat ng mass ng iba't ibang bagay?",["Upang maging magkakapareho ang mass ng lahat ng bagay.","Upang matiyak ang pare-pareho, tumpak, at patas na mga sukat.","Upang mapalutang ang mga bagay.","Upang maiwasan ang pagtatala ng mga sukat."],"Ang iisang calibrated balance ay nagbibigay ng pare-pareho at patas na sukat."],"ceb":["Ngano nga ang mga estudyante kinahanglan mogamit sa samang calibrated weighing instrument sa pagsukod sa mass sa lain-laing mga butang?",["Aron mahimong parehas ang mass sa tanang butang.","Aron masiguro ang makanunayon, tukma, ug patas nga mga sukod.","Aron mapalutaw ang mga butang.","Aron malikayan ang pagrekord sa mga sukod."],"Ang samang calibrated balance naghatag og makanunayon ug patas nga mga sukod."]},{"en":["Which unit is appropriate for recording the mass of a small laboratory block?",["Milliliter (mL)","Centimeter (cm)","Degree Celsius (°C)","Gram (g)"],"Gram (g) is a unit of mass; the other units measure volume, length, or temperature."],"tl":["Aling unit ang angkop gamitin sa pagtatala ng mass ng isang maliit na laboratory block?",["Milliliter (mL)","Centimeter (cm)","Degree Celsius (°C)","Gram (g)"],"Ang gramo (g) ay unit ng mass; ang iba ay para sa volume, haba, o temperatura."],"ceb":["Unsang unit ang angay gamiton sa pagrekord sa mass sa usa ka gamay nga laboratory block?",["Milliliter (mL)","Centimeter (cm)","Degree Celsius (°C)","Gram (g)"],"Ang gramo (g) yunit sa mass; ang uban para sa volume, gitas-on, o temperatura."]},{"en":["What should students do immediately after measuring the mass of a block and placing it gently in water?",["Record the mass with its unit and observe whether it floats or sinks.","Ignore the balance reading.","Change the recorded mass to match their guess.","Remove the block quickly without observing its behavior."],"Record the measured mass with g and observe the actual floating behavior."],"tl":["Ano ang dapat gawin ng mga mag-aaral kaagad pagkatapos sukatin ang mass ng isang bloke at marahang ilagay ito sa tubig?",["Itala ang mass kasama ang unit nito at obserbahan kung ito ay lulutang o lulubog.","Huwag pansinin ang ipinakitang sukat ng weighing scale.","Baguhin ang naitalang mass upang tumugma ito sa kanilang hula.","Agad na alisin ang bloke nang hindi inoobserbahan ang kilos nito sa tubig."],"Itala ang mass kasama ang g at obserbahan ang tunay na kilos sa tubig."],"ceb":["Unsa ang angay buhaton sa mga estudyante dayon human masukod ang mass sa usa ka bloke ug hinay-hinay kining ibutang sa tubig?",["Irekord ang mass uban sa unit niini ug obserbahan kung kini molutaw ba o malunod.","Dili tagdon ang gipakita nga sukod sa weighing scale.","Usbon ang nairekord nga mass aron motakdo kini sa ilang gihunahuna.","Kuhaon dayon ang bloke nga walay pag-obserbar sa lihok niini sa tubig."],"Irekord ang mass uban sa g ug obserbahi ang tinuod nga lihok sa tubig."]},{"en":["Which action demonstrates responsibility when using a digital weighing scale?",["Dropping heavy objects forcefully onto the weighing pan.","Recording numbers without checking if the scale started at zero.","Handling the instrument gently, zeroing it properly, and recording accurate readings.","Leaving water spills on the electronic balance."],"Handle the balance gently, zero it, keep it dry, and record its reading accurately."],"tl":["Aling kilos ang nagpapakita ng pagiging responsable sa paggamit ng digital weighing scale?",["Marahas na ihulog ang mabibigat na bagay sa panukat na bahagi nito.","Magtala ng mga numero nang hindi tinitingnan kung nakatakda sa zero ang scale.","Maingat na gamitin ang instrumento, itakda ito nang tama sa zero, at itala ang mga tumpak na sukat.","Iwanan ang natapong tubig sa electronic balance."],"Gamitin nang maingat ang timbangan, i-zero, panatilihing tuyo, at itala nang tama ang sukat."],"ceb":["Hain niini nga lihok ang nagpakita sa responsableng paggamit sa digital weighing scale?",["Kusog nga ihulog ang bug-at nga mga butang sa weighing pan niini.","Magrekord og mga numero nga wala susiha kung ang scale nagsugod ba sa zero.","Ampingan ang instrumento, husto nga i-zero kini, ug irekord ang tukmang mga sukod.","Pasagdan ang natagak nga tubig sa electronic balance."],"Ampingi ang timbangan, i-zero, hupti nga uga, ug irekord sa tukma ang sukod."]},{"en":["Why should students carefully follow procedures when measuring mass and observing objects in water?",["To force all objects to float.","To finish the activity without recording data.","To change the actual mass of the objects.","To ensure accurate scientific observations and maintain safety during the activity."],"Careful procedures support accurate observations and safe laboratory work."],"tl":["Bakit kailangang maingat na sundin ng mga mag-aaral ang mga pamamaraan sa pagsukat ng mass at pagmamasid sa mga bagay sa tubig?",["Upang piliting lumutang ang lahat ng bagay.","Upang matapos ang gawain nang hindi nagtatala ng datos.","Upang mabago ang aktuwal na mass ng mga bagay.","Upang matiyak ang tumpak na siyentipikong obserbasyon at mapanatili ang kaligtasan habang isinasagawa ang gawain."],"Ang maingat na pamamaraan ay tumutulong sa tumpak at ligtas na gawain sa lab."],"ceb":["Ngano nga kinahanglan nga maampingong sundon sa mga estudyante ang mga pamaagi sa pagsukod sa mass ug pag-obserbar sa mga butang diha sa tubig?",["Aron pugson nga molutaw ang tanang butang.","Aron mahuman ang kalihokan nga walay pagrekord sa datos.","Aron mausab ang aktuwal nga mass sa mga butang.","Aron masiguro ang tukmang siyentipikong obserbasyon ug mapadayon ang kaluwasan panahon sa kalihokan."],"Ang maampingong pamaagi makatabang sa tukma ug luwas nga buluhaton sa lab."]}]''';

class Session3GameRules {
  static double density(int mass) => mass / 100;
  static int behavior(int mass) => mass < 70
      ? 0
      : mass < 100
          ? 1
          : mass == 100
              ? 2
              : 3;
  static bool procedureComplete(List<int> order) =>
      order.length == 4 &&
      List.generate(4, (i) => i).every((i) => order[i] == i);
  static int correctCount(List<int?> answers) => List.generate(10, (i) => i)
      .where((i) => i < answers.length && answers[i] == keys[i])
      .length;
  static int bestStreak(List<int?> answers) {
    int run = 0, best = 0;
    for (var i = 0; i < answers.length && i < 10; i++) {
      run = answers[i] == keys[i] ? run + 1 : 0;
      if (run > best) best = run;
    }
    return best;
  }

  static List<int> levelScores(List<int?> answers) => List.generate(
      5,
      (level) => List.generate(2, (j) => level * 2 + j)
          .where((i) => i < answers.length && answers[i] == keys[i])
          .length);

  static int completedLevels(List<bool> labs, List<int?> answers) =>
      List.generate(5, (i) => i)
          .where((i) =>
              labs.length > 2 * i + 1 &&
              answers.length > 2 * i + 1 &&
              labs[2 * i] &&
              labs[2 * i + 1] &&
              answers[2 * i] != null &&
              answers[2 * i + 1] != null)
          .length;
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.state, required this.audio});
  final AppState state;
  final AudioService audio;
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  static const saveKey = 'session3_conquer_attempt_v1';
  static const historyKey = 'session3_conquer_history_v1';
  final prefs = SharedPreferencesAsync();
  Database? database;
  Future<void> pendingSave = Future<void>.value();
  late final AnimationController dropAnimation;
  final answers = List<int?>.filled(10, null);
  final labs = List<bool>.filled(10, false);
  final order = <int>[];
  int index = 0, mass = 50, missionStep = 0, points = 0;
  int? choice, prediction;
  bool started = false, tested = false, submitted = false, finished = false;
  bool review = false, tared = false, weighed = false, orderError = false;
  String language = 'en';
  String? message;
  List<dynamic> get questions => jsonDecode(questionJson) as List<dynamic>;
  String get lang => language == 'tl'
      ? 'tl'
      : language == 'ceb'
          ? 'ceb'
          : 'en';
  String t(String en, String tl, String ceb) => language == 'tl'
      ? tl
      : language == 'ceb'
          ? ceb
          : en;
  List<dynamic> variant(int i) =>
      (questions[i] as Map<String, dynamic>)[lang] as List<dynamic>;
  String question(int i) => variant(i)[0] as String;
  List<dynamic> options(int i) => variant(i)[1] as List<dynamic>;
  String explanation(int i) => variant(i)[2] as String;
  int get kind => kinds[index];
  int get completedLevels => Session3GameRules.completedLevels(labs, answers);
  @override
  void initState() {
    super.initState();
    dropAnimation = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 950));
    language = widget.state.languageCode;
    restore();
  }

  Future<void> restore() async {
    String? raw;
    try {
      final root = await getDatabasesPath();
      database = await openDatabase(
          path.join(root, 'physics_of_fluids', 'session3_conquer.db'));
      await database!.execute('''CREATE TABLE IF NOT EXISTS conquer_attempts (
        id TEXT PRIMARY KEY, state_json TEXT NOT NULL, completed_at TEXT
      )''');
      final rows = await database!.query('conquer_attempts',
          columns: ['state_json'], where: 'id = ?', whereArgs: ['current']);
      if (rows.isNotEmpty) raw = rows.first['state_json'] as String?;
    } catch (_) {
      database = null;
    }
    raw ??= await prefs.getString(saveKey);
    if (raw == null || !mounted) return;
    try {
      final d = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        index = ((d['index'] as num?)?.toInt() ?? 0).clamp(0, 9);
        mass = ((d['mass'] as num?)?.toInt() ?? 50).clamp(10, 250);
        missionStep = ((d['missionStep'] as num?)?.toInt() ?? 0).clamp(0, 4);
        points = ((d['points'] as num?)?.toInt() ?? 0).clamp(0, 10000);
        started = d['started'] == true;
        tested = d['tested'] == true;
        dropAnimation.value = tested ? 1 : 0;
        submitted = d['submitted'] == true;
        finished = d['finished'] == true;
        tared = d['tared'] == true;
        weighed = d['weighed'] == true;
        orderError = d['orderError'] == true;
        choice = (d['choice'] as num?)?.toInt();
        prediction = (d['prediction'] as num?)?.toInt();
        if (['en', 'tl', 'ceb'].contains(d['language'])) {
          language = d['language'] as String;
        }
        final a = d['answers'] as List? ?? [], l = d['labs'] as List? ?? [];
        for (var i = 0; i < 10; i++) {
          answers[i] = i < a.length ? (a[i] as num?)?.toInt() : null;
          labs[i] = i < l.length && l[i] == true;
        }
        order.addAll(
            (d['order'] as List? ?? []).whereType<num>().map((x) => x.toInt()));
      });
    } catch (_) {/* Damaged saved attempt. */}
  }

  Future<void> save() async {
    final stateJson = jsonEncode({
      'index': index,
      'mass': mass,
      'missionStep': missionStep,
      'points': points,
      'started': started,
      'tested': tested,
      'submitted': submitted,
      'finished': finished,
      'tared': tared,
      'weighed': weighed,
      'orderError': orderError,
      'choice': choice,
      'prediction': prediction,
      'language': language,
      'answers': answers,
      'labs': labs,
      'order': order,
    });
    pendingSave = pendingSave.then((_) async {
      await prefs.setString(saveKey, stateJson);
      try {
        await database?.insert('conquer_attempts',
            {'id': 'current', 'state_json': stateJson, 'completed_at': null},
            conflictAlgorithm: ConflictAlgorithm.replace);
      } catch (_) {/* Shared preferences remains the offline fallback. */}
    });
    await pendingSave;
  }

  void change(VoidCallback fn) {
    final wasTested = tested;
    setState(fn);
    if (!tested) {
      dropAnimation.reset();
    } else if (!wasTested) {
      dropAnimation.forward(from: 0);
    }
    save();
  }

  void setLanguage(String value) {
    change(() => language = value);
    if (value != 'ceb') widget.state.setLanguage(value);
  }

  void resetLab() => change(() {
        mass = kind == 1
            ? 80
            : kind == 0
                ? 50
                : 150;
        prediction = null;
        tested = false;
        tared = false;
        weighed = false;
        missionStep = 0;
        orderError = false;
        order.clear();
        message = null;
      });
  void completeLab() {
    if (!labs[index]) {
      labs[index] = true;
      points += 20;
      if (kind == 0 &&
          prediction ==
              (mass > 100
                  ? 2
                  : mass == 100
                      ? 1
                      : 0)) {
        points += 20;
      }
      if (kind == 1 && mass == 110) {
        points += 20;
      }
      if (kind == 2 && !orderError) {
        points += 20;
      }
    }
  }

  String get behaviorLabel => [
        t('Floats high', 'Lumutang nang mataas', 'Milutaw sa taas'),
        t('Floats lower', 'Lumutang nang mas mababa', 'Milutaw nga mas ubos'),
        t('Suspended', 'Nakalutang sa gitna', 'Naglutaw sa tunga'),
        t('Sinks', 'Lumulubog', 'Malunod')
      ][Session3GameRules.behavior(mass)];
  void testWater() => change(() {
        if (kind == 0 && prediction == null) {
          message = t('Choose a prediction first.', 'Pumili muna ng hula.',
              'Pagpili una og tagna.');
          return;
        }
        tested = true;
        if (kind == 1 && mass <= 100) {
          message = t(
              'Add pellets until mass exceeds 100 g.',
              'Magdagdag ng pellet hanggang lumampas sa 100 g.',
              'Dugangi og pellet hangtod molapas sa 100 g.');
        } else {
          completeLab();
          message = behaviorLabel;
        }
      });
  void submit() {
    if (choice == null || submitted || !labs[index]) return;
    change(() {
      answers[index] = choice;
      submitted = true;
    });
    widget.audio.effect(choice == keys[index] ? 'correct' : 'wrong');
  }

  Future<void> next() async {
    if (!submitted) return;
    if (index == 9) {
      if (completedLevels != 5) return;
      change(() => finished = true);
      final old = await prefs.getString(historyKey);
      final history =
          old == null ? <dynamic>[] : jsonDecode(old) as List<dynamic>;
      history.add({
        'date': DateTime.now().toUtc().toIso8601String(),
        'answers': List<int?>.from(answers),
        'points': points,
        'correct': Session3GameRules.correctCount(answers)
      });
      await prefs.setString(historyKey, jsonEncode(history));
      try {
        await database?.insert('conquer_attempts', {
          'id': DateTime.now().toUtc().microsecondsSinceEpoch.toString(),
          'state_json': jsonEncode({
            'answers': answers,
            'labs': labs,
            'points': points,
            'correct': Session3GameRules.correctCount(answers)
          }),
          'completed_at': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (_) {/* Preference history remains available. */}
      await widget.state.recordGame(points, sessionNumber: 3);
      await SessionStageProgress.complete(3, 'conquer', state: widget.state);
      return;
    }
    change(() {
      index++;
      choice = answers[index];
      submitted = choice != null;
      mass = kind == 1
          ? 80
          : kind == 0
              ? 50
              : 150;
      prediction = null;
      tested = false;
      tared = false;
      weighed = false;
      missionStep = 0;
      orderError = false;
      order.clear();
      message = null;
    });
  }

  void playAgain() => change(() {
        index = 0;
        mass = 50;
        missionStep = 0;
        orderError = false;
        points = 0;
        started = true;
        tested = false;
        submitted = false;
        finished = false;
        review = false;
        tared = false;
        weighed = false;
        choice = null;
        prediction = null;
        message = null;
        order.clear();
        for (var i = 0; i < 10; i++) {
          answers[i] = null;
          labs[i] = false;
        }
      });
  @override
  void dispose() {
    dropAnimation.dispose();
    pendingSave.then((_) => database?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
          body: Stack(fit: StackFit.expand, children: [
        Image.asset(
            '${imageRoot}concept/Luminous aquatic learning background-1.png',
            fit: BoxFit.cover),
        SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 660),
                    child: Column(children: [
                      header(),
                      Expanded(
                          child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              child: finished
                                  ? (review ? reviewPage() : results())
                                  : !started
                                      ? intro()
                                      : activity()))
                    ])))),
      ]));
  Widget header() => Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
      child: Row(children: [
        IconButton(
            tooltip: t('Back', 'Bumalik', 'Balik'),
            icon: const Icon(Icons.arrow_back, color: navy),
            onPressed: () {
              if (review) {
                setState(() => review = false);
              } else {
                Navigator.maybePop(context);
              }
            }),
        Expanded(
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Image.asset('${imageRoot}Glossy blue game controller icon-12.png',
              width: 34, height: 34),
          const Flexible(
              child: Text('CONQUER',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: navy, fontSize: 22, fontWeight: FontWeight.w900)))
        ])),
        DropdownButton<String>(
            value: language,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'tl', child: Text('Tagalog')),
              DropdownMenuItem(value: 'ceb', child: Text('Bisaya'))
            ],
            onChanged: (v) {
              if (v != null) setLanguage(v);
            })
      ]));
  Widget title(String value, {double size = 25}) => Text(value,
      textAlign: TextAlign.center,
      style:
          TextStyle(color: navy, fontSize: size, fontWeight: FontWeight.w900));
  Widget panel(Widget child) => Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 7),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .84),
          border: Border.all(color: cyan, width: 2),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
                color: Color(0x5500bce8), blurRadius: 10, offset: Offset(0, 3))
          ]),
      child: child);
  Widget button(String text, VoidCallback? action, {bool primary = true}) =>
      SizedBox(
          width: double.infinity,
          child: InkWell(
              onTap: action,
              borderRadius: BorderRadius.circular(28),
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: LinearGradient(
                          colors: primary
                              ? [cyan, blue]
                              : [Colors.white, const Color(0xff9cefff)]),
                      border: Border.all(color: Colors.white, width: 2)),
                  child: Text(text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: primary ? Colors.white : navy,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)))));
  Widget intro() => Column(children: [
        title(t(
            'SESSION 3 · BUOYANCY LAB',
            'SESYON 3 · LABORATORYO NG PAGLUTANG',
            'SESYON 3 · LABORATORYO SA PAGLUTAW')),
        panel(Column(children: [
          Image.asset(
              '${imageRoot}Golden star scientist mascot with goggles-8.png',
              height: 190),
          Text(
              t(
                  'Measure, predict, and test. Complete five levels and answer ten questions.',
                  'Sukatin, hulaan, at subukan. Tapusin ang limang antas at sampung tanong.',
                  'Sukda, tagnaa, ug sulayi. Humana ang lima ka ang-ang ug napulo ka pangutana.'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: navy, fontSize: 18))
        ])),
        button(t('START LAB', 'SIMULAN ANG LAB', 'SUGDI ANG LAB'),
            () => change(() => started = true))
      ]);
  Widget activity() =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        title(
            t(
                'Level ${index ~/ 2 + 1}/5 · Question ${index + 1}/10',
                'Antas ${index ~/ 2 + 1}/5 · Tanong ${index + 1}/10',
                'Ang-ang ${index ~/ 2 + 1}/5 · Pangutana ${index + 1}/10'),
            size: 17),
        title(kind == 0
            ? t('FLOAT OR SINK LAB', 'LULUTANG O LULUBOG', 'MOLUTAW O MALUNOD')
            : kind == 1
                ? t('DENSITY BUILDER', 'TAGABUO NG DENSITY',
                    'MAGTUTUKOD SA DENSITY')
                : t('LAB MISSION: MEASURE & TEST', 'MISYON: SUKATIN AT SUBUKAN',
                    'MISYON: SUKDA UG SULAYI')),
        panel(kind == 0
            ? floatLab()
            : kind == 1
                ? densityLab()
                : missionLab()),
        if (message != null)
          panel(Text(message!,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(color: navy, fontWeight: FontWeight.bold))),
        if (labs[index]) ...[
          panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(question(index),
                style: const TextStyle(
                    color: navy, fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            ...List.generate(
                4,
                (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Semantics(
                        button: true,
                        selected: choice == i,
                        label:
                            '${String.fromCharCode(65 + i)}. ${options(index)[i]}',
                        child: InkWell(
                            onTap: submitted
                                ? null
                                : () => change(() => choice = i),
                            child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(11),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    color: choice == i
                                        ? const Color(0xffb3f2ff)
                                        : Colors.white,
                                    border: Border.all(
                                        color: choice == i ? blue : cyan,
                                        width: 2)),
                                child: Text(
                                    '${String.fromCharCode(65 + i)}. ${options(index)[i]}',
                                    style: const TextStyle(
                                        color: navy,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)))))))
          ])),
          if (submitted)
            panel(Text(
                '${choice == keys[index] ? t('Correct!', 'Tama!', 'Sakto!') : t('Learn from this:', 'Alamin ito:', 'Kat-oni kini:')}\n${explanation(index)}',
                style: const TextStyle(color: navy, fontSize: 16))),
          button(
              submitted
                  ? (index == 9
                      ? t('FINISH', 'TAPUSIN', 'HUMANA')
                      : t('NEXT', 'SUSUNOD', 'SUNOD'))
                  : t('CHECK ANSWER', 'SURIIN ANG SAGOT', 'SUSIHA ANG TUBAG'),
              submitted
                  ? next
                  : choice == null
                      ? null
                      : submit),
        ],
        const SizedBox(height: 8),
        button(
            t('Reset current lab', 'Ulitin ang kasalukuyang lab',
                'Usba ang kasamtangang lab'),
            resetLab,
            primary: false)
      ]);
  Widget floatLab() => Column(children: [
        Text(
            t(
                'Choose mass for a 100 cm³ object. Predict, then test in water.',
                'Pumili ng mass para sa 100 cm³ na bagay. Hulaan, saka subukan.',
                'Pagpili og mass sa 100 cm³ nga butang. Tagnaa, unya sulayi.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: navy)),
        Wrap(
            spacing: 7,
            children: [50, 80, 100, 150]
                .map((m) => ChoiceChip(
                    label: Text('$m g'),
                    selected: mass == m,
                    onSelected: (_) => change(() {
                          mass = m;
                          tested = false;
                          message = null;
                        })))
                .toList()),
        scale(),
        tank(),
        Text(t('Predict:', 'Hulaan:', 'Tagnaa:'),
            style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
        Wrap(
            spacing: 5,
            children: List.generate(
                3,
                (i) => ChoiceChip(
                    label: Text([
                      t('Float', 'Lulutang', 'Molutaw'),
                      t('Suspend', 'Nakalutang', 'Maglutaw'),
                      t('Sink', 'Lulubog', 'Malunod')
                    ][i]),
                    selected: prediction == i,
                    onSelected: (_) => change(() => prediction = i)))),
        button(t('TEST IN WATER', 'SUBUKAN SA TUBIG', 'SULAYI SA TUBIG'),
            testWater),
        if (tested)
          Text(
              '${Session3GameRules.density(mass).toStringAsFixed(2)} g/cm³ · $behaviorLabel',
              style: const TextStyle(color: navy, fontWeight: FontWeight.bold))
      ]);
  Widget densityLab() => Column(children: [
        Text(
            t(
                'Fixed volume: 100 cm³. Add pellets until the object sinks.',
                'Nakapirming volume: 100 cm³. Magdagdag ng pellet hanggang lumubog.',
                'Pirming volume: 100 cm³. Dugangi og pellet hangtod malunod.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: navy)),
        tank(),
        scale(),
        Text(
            'ρ = m/V = $mass g ÷ 100 cm³ = ${Session3GameRules.density(mass).toStringAsFixed(2)} g/cm³',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: navy, fontSize: 17, fontWeight: FontWeight.w800)),
        Row(children: [
          Expanded(
              child: button(
                  t('−10 g REMOVE', '−10 g ALISIN', '−10 g KUHAA'),
                  mass <= 10
                      ? null
                      : () => change(() {
                            mass -= 10;
                            tested = false;
                          }),
                  primary: false)),
          const SizedBox(width: 8),
          Expanded(
              child: button(
                  t('+10 g ADD', '+10 g IDAGDAG', '+10 g DUGANGI'),
                  mass >= 250
                      ? null
                      : () => change(() {
                            mass += 10;
                            tested = false;
                          })))
        ]),
        const SizedBox(height: 8),
        button(t('TEST IN WATER', 'SUBUKAN SA TUBIG', 'SULAYI SA TUBIG'),
            testWater)
      ]);
  String stepLabel(int i) => [
        t('ZERO SCALE', 'I-ZERO ANG TIMBANGAN', 'I-ZERO ANG TIMBANGAN'),
        t('WEIGH CUBE', 'TIMBANGIN ANG KUBO', 'TIMBANGA ANG KUBO'),
        t('TEST IN WATER', 'SUBUKAN SA TUBIG', 'SULAYI SA TUBIG'),
        t('RECORD RESULT', 'ITALA ANG RESULTA', 'IREKORD ANG RESULTA')
      ][i];
  Widget missionLab() => Column(children: [
        Text(
            t(
                'Order the cards, then perform each step. Keep the balance dry.',
                'Ayusin ang mga kard, saka gawin ang bawat hakbang. Panatilihing tuyo ang timbangan.',
                'Han-aya ang mga kard, unya buhata ang matag lakang. Hupti nga uga ang timbangan.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: navy)),
        Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: List.generate(
                4,
                (i) => ActionChip(
                    label: Text(stepLabel(i)),
                    onPressed: () => change(() {
                          if (!order.contains(i)) order.add(i);
                          if (order.length == 4 &&
                              !Session3GameRules.procedureComplete(order)) {
                            message = t(
                                'Check the order and try again.',
                                'Suriin ang ayos at ulitin.',
                                'Susiha ang han-ay ug usba.');
                            orderError = true;
                            order.clear();
                          }
                        })))),
        if (order.isNotEmpty)
          Text(
              '${t('Your order', 'Iyong ayos', 'Imong han-ay')}: ${order.map((i) => i + 1).join(' → ')}',
              style: const TextStyle(color: navy)),
        if (Session3GameRules.procedureComplete(order)) ...[
          scale(),
          tank(),
          ...List.generate(
              4,
              (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: button(
                      stepLabel(i),
                      missionStep == i
                          ? () => change(() {
                                if (i == 0) tared = true;
                                if (i == 1) weighed = true;
                                if (i == 2) {
                                  tested = true;
                                  weighed = false;
                                }
                                missionStep++;
                                if (i == 3) completeLab();
                              })
                          : null))),
          if (missionStep == 4)
            Text(
                '${t('Notebook', 'Kuwaderno', 'Notebook')}: $mass g · $behaviorLabel',
                style:
                    const TextStyle(color: navy, fontWeight: FontWeight.bold)),
        ]
      ]);
  String get specimenAsset => kind == 0 && index == 3
      ? '${imageRoot}Sealed white lab box-25.png'
      : '${imageRoot}Brushed silver cube specimen-4.png';

  Widget scale() => Center(
      child: SizedBox(
          width: 300,
          height: 155,
          child: Stack(alignment: Alignment.bottomCenter, children: [
            Positioned(
                top: 0,
                child: AnimatedOpacity(
                    opacity: tested ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: Image.asset(specimenAsset,
                        width: 66, height: 66, fit: BoxFit.contain))),
            Positioned(
                bottom: 0,
                child: Image.asset(
                    '${imageRoot}Aqua Glossy Digital Scale-2.png',
                    width: 280,
                    height: 125,
                    fit: BoxFit.contain)),
            Positioned(
                left: 58,
                bottom: 23,
                child: Text(
                    kind == 2 && !tared
                        ? '— —'
                        : kind == 2 && !weighed
                            ? '0.0 g'
                            : '${mass.toStringAsFixed(1)} g',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        shadows: [Shadow(color: cyan, blurRadius: 6)])))
          ])));
  Widget tank() => LayoutBuilder(builder: (context, constraints) {
        final tankWidth =
            constraints.maxWidth < 340 ? constraints.maxWidth : 340.0;
        return Center(
            child: SizedBox(
                width: tankWidth,
                height: 170,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                      left: tankWidth * 0.126,
                      right: tankWidth * 0.126,
                      top: (170 - tankWidth / 2) / 2 + tankWidth * 0.115,
                      bottom: (170 - tankWidth / 2) / 2 + tankWidth * 0.085,
                      child: const ClipRRect(
                          borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(5),
                              bottomRight: Radius.circular(5)),
                          child: ColoredBox(color: Color(0x9900CDE8)))),
                  if (tested)
                    AnimatedBuilder(
                        animation: dropAnimation,
                        builder: (context, child) {
                          final target = Session3GameRules.behavior(mass) == 3
                              ? 105.0
                              : Session3GameRules.behavior(mass) == 2
                                  ? 78.0
                                  : Session3GameRules.behavior(mass) == 1
                                      ? 65.0
                                      : 50.0;
                          final progress = Curves.easeInOutCubic
                              .transform(dropAnimation.value);
                          return Positioned(
                              left: (tankWidth - 58) / 2,
                              top: -95 + (target + 95) * progress,
                              child: child!);
                        },
                        child: Image.asset(specimenAsset,
                            width: 58, height: 58, fit: BoxFit.contain)),
                  Positioned.fill(
                      child: Image.asset(
                          '${imageRoot}Empty transparent glass test tank-6.png',
                          fit: BoxFit.contain)),
                ])));
      });
  Widget stat(String label, String value) => Column(children: [
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: navy, fontWeight: FontWeight.w800)),
        Text(value,
            style: const TextStyle(
                color: blue, fontSize: 25, fontWeight: FontWeight.w900))
      ]);
  Widget results() {
    final scores = Session3GameRules.levelScores(answers);
    return Column(children: [
      panel(Column(children: [
        Image.asset(
            '${imageRoot}Golden star scientist mascot with goggles-8.png',
            height: 160),
        title(t('LAB COMPLETE!', 'TAPOS NA ANG LAB!', 'NAHUMAN ANG LAB!')),
        title('${Session3GameRules.correctCount(answers)}/10', size: 48),
        Text(t('QUESTIONS CORRECT', 'TAMANG SAGOT', 'SAKTONG TUBAG'))
      ])),
      panel(Wrap(
          spacing: 18,
          runSpacing: 10,
          alignment: WrapAlignment.spaceEvenly,
          children: [
            stat(t('GAME POINTS', 'PUNTOS SA LARO', 'PUNTOS SA DULA'),
                '$points'),
            stat(
                t('BEST STREAK', 'PINAKAMAHABANG SUNOD-SUNOD',
                    'PINAKATAAS NGA SUNOD-SUNOD'),
                '${Session3GameRules.bestStreak(answers)}'),
            stat(t('LABS COMPLETED', 'NATAPOS NA LAB', 'NAHUMANG LAB'),
                '$completedLevels/5')
          ])),
      panel(Column(children: [
        title(t('LEVEL RESULTS', 'RESULTA NG ANTAS', 'RESULTA SA ANG-ANG'),
            size: 21),
        ...List.generate(
            5,
            (i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  Icon(
                      labs[2 * i] && labs[2 * i + 1]
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color:
                          labs[2 * i] && labs[2 * i + 1] ? Colors.green : blue),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text('${t('Level', 'Antas', 'Ang-ang')} ${i + 1}',
                          style: const TextStyle(
                              color: navy,
                              fontSize: 18,
                              fontWeight: FontWeight.bold))),
                  Text('${scores[i]}/2',
                      style: const TextStyle(
                          color: navy,
                          fontSize: 20,
                          fontWeight: FontWeight.w900))
                ])))
      ])),
      button(
          t('REVIEW ANSWERS', 'BALIKAN ANG MGA SAGOT', 'TAN-AWA ANG MGA TUBAG'),
          () => setState(() => review = true),
          primary: false),
      const SizedBox(height: 8),
      button(t('PLAY AGAIN', 'MAGLARO MULI', 'DULA PAG-USAB'), playAgain,
          primary: false),
      const SizedBox(height: 8),
      button(t('CONTINUE', 'MAGPATULOY', 'PADAYON'),
          () => Navigator.maybePop(context))
    ]);
  }

  Widget reviewPage() => Column(children: [
        title(t('REVIEW ANSWERS', 'BALIKAN ANG MGA SAGOT',
            'TAN-AWA ANG MGA TUBAG')),
        ...List.generate(
            10,
            (i) => panel(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${i + 1}. ${question(i)}',
                          style: const TextStyle(
                              color: navy,
                              fontWeight: FontWeight.w800,
                              fontSize: 17)),
                      Text(
                          '${t('Your answer', 'Iyong sagot', 'Imong tubag')}: ${String.fromCharCode(65 + (answers[i] ?? 0))}. ${options(i)[answers[i] ?? 0]}',
                          style: TextStyle(
                              color: answers[i] == keys[i]
                                  ? Colors.green.shade800
                                  : Colors.red.shade800)),
                      Text(
                          '${t('Correct answer', 'Tamang sagot', 'Saktong tubag')}: ${String.fromCharCode(65 + keys[i])}. ${options(i)[keys[i]]}',
                          style: const TextStyle(
                              color: navy, fontWeight: FontWeight.bold)),
                      Text(explanation(i), style: const TextStyle(color: navy))
                    ]))),
        button(t('BACK TO RESULTS', 'BALIK SA RESULTA', 'BALIK SA RESULTA'),
            () => setState(() => review = false))
      ]);
}
