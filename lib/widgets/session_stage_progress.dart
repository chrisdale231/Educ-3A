import 'package:shared_preferences/shared_preferences.dart';
import '../services/app_state.dart';

/// Local, additive stage state. Keys are scoped by session and never overwrite
/// the existing concept, quiz, or game result records.
class SessionStageProgress {
  static String key(int session, String stage) =>
      'session_${session}_${stage.toLowerCase()}_completed';

  static Future<void> complete(int session, String stage,
      {AppState? state}) async {
    if (state != null) await state.recordStageCompletion(session, stage);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key(session, stage), true);
  }

  static Future<Map<String, bool>> load(int session) async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final stage in const [
        'begin',
        'evoke',
        'actualize',
        'conquer',
        'own'
      ])
        stage: prefs.getBool(key(session, stage)) ?? false,
    };
  }
}
