import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session2/game_screen.dart'
    as s2_game;
import 'package:physics_of_fluids/screens/sessions/session2/quiz_screen.dart'
    as s2_quiz;
import 'package:physics_of_fluids/screens/sessions/session4/game_screen.dart'
    as s4_game;
import 'package:physics_of_fluids/screens/sessions/session4/quiz_screen.dart'
    as s4_quiz;
import 'package:physics_of_fluids/screens/sessions/session5/game_screen.dart'
    as s5_game;
import 'package:physics_of_fluids/screens/sessions/session5/quiz_screen.dart'
    as s5_quiz;
import 'package:physics_of_fluids/screens/sessions/session6/game_screen.dart'
    as s6_game;
import 'package:physics_of_fluids/screens/sessions/session6/quiz_screen.dart'
    as s6_quiz;
import 'package:physics_of_fluids/widgets/session_physics.dart';
import 'package:physics_of_fluids/widgets/source_question.dart';

void main() {
  test('source question counts, stable IDs, choices and translations', () {
    final sets =
        <int, ({List<SourceQuestion> game, List<SourceQuestion> quiz})>{
      2: (game: s2_game.conquerQuestions, quiz: s2_quiz.ownQuestions),
      4: (game: s4_game.conquerQuestions, quiz: s4_quiz.ownQuestions),
      5: (game: s5_game.conquerQuestions, quiz: s5_quiz.ownQuestions),
      6: (game: s6_game.conquerQuestions, quiz: s6_quiz.ownQuestions),
    };
    for (final entry in sets.entries) {
      expect(entry.value.game.length, entry.key == 2 ? 10 : 5);
      expect(entry.value.quiz.length, entry.key == 6 ? 50 : 10);
      final ids = <String>{};
      for (final q in [...entry.value.game, ...entry.value.quiz]) {
        expect(ids.add(q.id), isTrue, reason: 'duplicate ${q.id}');
        expect(q.answer, inInclusiveRange(0, 3));
        expect(q.choices.length, 4);
        for (final lang in ['en', 'tl', 'ceb']) {
          expect(q.prompt[lang], isNotEmpty, reason: '${q.id} $lang');
          for (final choice in q.choices) {
            expect(choice[lang], isNotEmpty, reason: '${q.id} $lang option');
          }
        }
      }
    }
  });

  test('density, floating, displacement and buoyant force use consistent units',
      () {
    expect(SessionPhysics.density(85, 100), closeTo(.85, .00001));
    expect(SessionPhysics.behavior(.85, 1), 'Floats');
    expect(SessionPhysics.behavior(1.03, 1.03), 'Suspended');
    expect(SessionPhysics.behavior(1.1, 1), 'Sinks');
    expect(SessionPhysics.displacedVolume(100, 125), 25);
    expect(SessionPhysics.buoyantForce(1, 100), closeTo(.981, .00001));
    expect(SessionPhysics.submergedFraction(.8, 1), closeTo(.8, .00001));
    expect(() => SessionPhysics.density(10, 0), throwsArgumentError);
    expect(() => SessionPhysics.displacedVolume(100, 99), throwsArgumentError);
  });

  test('explicit source OWN keys retain their original choice order', () {
    String key(List<SourceQuestion> questions) =>
        questions.map((q) => String.fromCharCode(65 + q.answer)).join();
    expect(key(s5_quiz.ownQuestions), 'BABBABCCBC');
    expect(key(s5_game.conquerQuestions), 'BBAAB');
    expect(key(s6_quiz.ownQuestions.sublist(0, 10)), 'BCADBADCAB');
    expect(key(s6_quiz.ownQuestions.sublist(10, 20)), 'DBACBDACBD');
    expect(key(s6_quiz.ownQuestions.sublist(20, 30)), 'ACDBCADBAC');
    expect(key(s6_quiz.ownQuestions.sublist(30, 40)), 'DBCADBCADB');
    expect(key(s6_quiz.ownQuestions.sublist(40, 50)), 'CADBCADBCA');
    expect(key(s2_game.conquerQuestions), 'BABCAADCAA');
    expect(key(s2_quiz.ownQuestions), 'ACDBBCADBA');
    // Session 4 has no explicit key in the supplied source; these are
    // calculation-derived candidates awaiting client verification.
    expect(key(s4_game.conquerQuestions), 'ABCBC');
    expect(key(s4_quiz.ownQuestions), 'BABBBBBBAC');
  });

  test('Session 2 OWN keeps the supplied LOTS/HOTS labels by language', () {
    expect(s2_quiz.ownQuestions[0].categoryFor('en'), 'LOTS – Applying');
    expect(s2_quiz.ownQuestions[0].categoryFor('tl'), 'LOTS – Paglalapat');
    expect(s2_quiz.ownQuestions[0].categoryFor('ceb'), 'LOTS – Pag-aplikar');
    expect(s2_quiz.ownQuestions[7].categoryFor('en'), 'HOTS – Analyzing');
    expect(s2_quiz.ownQuestions[7].categoryFor('tl'), 'HOTS – Pagsusuri');
    expect(s2_quiz.ownQuestions[7].categoryFor('ceb'), 'HOTS – Pagsusi');
  });
}
