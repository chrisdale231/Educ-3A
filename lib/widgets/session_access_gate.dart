import 'package:flutter/material.dart';
import '../services/app_state.dart';

const teacherLockedMessage =
    'This session is currently locked by your teacher. Please wait until your teacher unlocks it.';
const sessionAccessUnknownMessage =
    'Teacher access settings have not synchronized yet. Connect to the internet and sync before opening this session.';

class SessionAccessGate extends StatelessWidget {
  const SessionAccessGate({
    super.key,
    required this.state,
    required this.sessionNumber,
    required this.child,
  });
  final AppState state;
  final int sessionNumber;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) => !state.sync.canOpenSession(sessionNumber)
            ? lockedSessionScreen(context, sessionNumber,
                accessKnown: state.sync.sessionAccessKnown)
            : child,
      );
}

/// Use at session home entry points so a pushed route cannot bypass a known lock.
Widget lockedSessionScreen(BuildContext context, int sessionNumber,
    {bool accessKnown = true}) {
  return Scaffold(
    appBar: AppBar(title: Text('Session $sessionNumber')),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_rounded, size: 64),
            const SizedBox(height: 16),
            Text(
                accessKnown
                    ? teacherLockedMessage
                    : sessionAccessUnknownMessage,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}
