import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/widgets/session_access_gate.dart';
import 'package:physics_of_fluids/services/offline_database.dart';
import 'package:physics_of_fluids/services/student_sync_service.dart';

void main() {
  testWidgets('known teacher lock blocks a direct session-home entry',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) => lockedSessionScreen(context, 3)),
    ));
    expect(find.text(teacherLockedMessage), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    expect(find.text('Session 3'), findsOneWidget);
  });

  testWidgets('unknown access shows a sync requirement at direct entry',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
          builder: (context) =>
              lockedSessionScreen(context, 2, accessKnown: false)),
    ));
    expect(find.text(sessionAccessUnknownMessage), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });

  test('only Sessions 1–3 open before teacher access settings synchronize', () {
    final sync = StudentSyncService(OfflineDatabase());
    for (var session = 1; session <= 3; session++) {
      expect(sync.canOpenSession(session), isTrue);
    }
    for (var session = 4; session <= 8; session++) {
      expect(sync.canOpenSession(session), isFalse);
    }
    expect(sync.canOpenSession(0), isFalse);
    expect(sync.canOpenSession(9), isFalse);
    sync.sessionAccessKnown = true;
    expect(sync.canOpenSession(1), isTrue);
    expect(sync.canOpenSession(4), isTrue);
  });
}
