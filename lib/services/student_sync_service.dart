import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend_config.dart';
import 'offline_database.dart';

enum SyncPhase { local, pending, syncing, synced, error }

class StudentSyncService extends ChangeNotifier {
  StudentSyncService(this._database);

  final OfflineDatabase _database;
  SupabaseClient? _client;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  StreamSubscription<AuthState>? _authSubscription;
  Timer? _profileRetryTimer;
  int _profileRetryAttempt = 0;
  bool _authRunning = false;
  bool _syncRunning = false;
  bool _syncRequested = false;
  bool _databaseReady = false;
  SyncPhase phase = SyncPhase.local;
  int pendingCount = 0;
  String? lastError;
  DateTime? lastSyncedAt;
  SyncPhase profilePhase = SyncPhase.local;
  DateTime? profileLastSyncedAt;
  String? profileLastError;
  bool connectionOnline = true;
  final Map<int, bool> _teacherLocks = <int, bool>{};
  bool sessionAccessKnown = false;
  String? sessionAccessClassId;
  DateTime? sessionAccessSyncedAt;
  bool isTeacherLocked(int sessionNumber) =>
      _teacherLocks[sessionNumber] == true;
  bool canOpenSession(int sessionNumber) {
    if (sessionNumber < 1 || sessionNumber > 8) return false;
    if (!sessionAccessKnown) return sessionNumber <= 4;
    return !isTeacherLocked(sessionNumber);
  }

  Future<void> _restoreSessionAccess(String userId) async {
    if (!_databaseReady) return;
    final snapshot = await _database.readSessionAccess(userId);
    _teacherLocks.clear();
    sessionAccessKnown = snapshot.isNotEmpty;
    sessionAccessClassId = snapshot['class_id'] as String?;
    sessionAccessSyncedAt =
        DateTime.tryParse(snapshot['synced_at']?.toString() ?? '');
    for (final row in (snapshot['rows'] as List? ?? const <Object>[])) {
      if (row is Map) {
        final number = (row['session_number'] as num?)?.toInt();
        if (number != null && number >= 1 && number <= 8) {
          _teacherLocks[number] =
              row['is_locked'] == 1 || row['is_locked'] == true;
        }
      }
    }
    notifyListeners();
  }

  bool get configured => BackendConfig.isConfigured;
  bool get hasLearnerIdentity => _client?.auth.currentUser != null;
  String? get learnerId => _client?.auth.currentUser?.id;

  Future<Map<String, Object?>?> findLearnerProfile(String name) async {
    final client = _client;
    final normalizedName = name.trim();
    if (client == null || normalizedName.isEmpty) return null;
    try {
      final response = await client.rpc<Object?>(
        'find_learner_profile',
        params: <String, Object?>{'p_display_name': normalizedName},
      );
      if (response is! List || response.isEmpty) return null;
      final row = response.first;
      if (row is! Map) return null;
      return row.map<String, Object?>(
        (key, value) => MapEntry(key.toString(), value),
      );
    } on Object catch (error, stackTrace) {
      debugPrint('Online learner lookup unavailable: $error');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }

  Future<void> initialize({required bool databaseReady}) async {
    _databaseReady = databaseReady;
    if (databaseReady) {
      await _database.resetInterruptedMutations();
      pendingCount = await _database.pendingMutationCount();
      phase = pendingCount == 0 ? SyncPhase.local : SyncPhase.pending;
      final state = await _database.readState();
      profileLastSyncedAt =
          DateTime.tryParse(state['profile_last_synced_at']?.toString() ?? '');
      final pendingProfile = await _database.latestPendingProfileMutation();
      profileLastError = pendingProfile?['last_error']?.toString();
      profilePhase = pendingProfile != null
          ? pendingProfile['status'] == 'error'
              ? SyncPhase.error
              : SyncPhase.pending
          : profileLastSyncedAt == null
              ? SyncPhase.local
              : SyncPhase.synced;
    }
    try {
      connectionOnline = (await Connectivity().checkConnectivity())
          .any((result) => result != ConnectivityResult.none);
    } on Object {
      // Unknown connectivity still permits a server attempt; the response is
      // the authority for whether a profile was actually synchronized.
      connectionOnline = true;
    }
    if (configured) {
      _client = Supabase.instance.client;
      final currentUser = _client!.auth.currentUser;
      if (currentUser != null && _databaseReady) {
        await _restoreSessionAccess(currentUser.id);
      }
      _authSubscription = _client!.auth.onAuthStateChange.listen((event) {
        final user = event.session?.user;
        if (user != null) {
          unawaited(_restoreSessionAccess(user.id));
          unawaited(_bindAndSync(user.id));
        } else {
          _teacherLocks.clear();
          sessionAccessKnown = false;
          sessionAccessClassId = null;
          notifyListeners();
        }
      });
      _connectivitySubscription =
          Connectivity().onConnectivityChanged.listen((results) {
        connectionOnline =
            results.any((result) => result != ConnectivityResult.none);
        notifyListeners();
        if (connectionOnline) {
          unawaited(syncNow());
        }
      });
      if (_databaseReady) unawaited(syncNow());
    }
    notifyListeners();
  }

  Future<User?> _ensureAnonymousLearner() async {
    final client = _client;
    if (client == null) return null;
    final existing = client.auth.currentUser;
    if (existing != null) return existing;
    if (_authRunning) return null;
    _authRunning = true;
    try {
      final response = await client.auth.signInAnonymously(
        data: const <String, Object?>{'role': 'student'},
      );
      final user = response.user;
      if (user != null) await _database.bindUnownedMutations(user.id);
      return user;
    } finally {
      _authRunning = false;
    }
  }

  Future<void> _bindAndSync(String userId) async {
    if (!_databaseReady) return;
    await _database.bindUnownedMutations(userId);
    await syncNow();
  }

  Future<void> localChanged() async {
    pendingCount = await _database.pendingMutationCount(
      userId: _client?.auth.currentUser?.id,
    );
    phase = pendingCount == 0 ? SyncPhase.local : SyncPhase.pending;
    notifyListeners();
    unawaited(syncNow());
  }

  Future<void> profileChanged() async {
    markProfilePending();
    if (connectionOnline) unawaited(syncProfileNow());
  }

  void markProfilePending() {
    profilePhase = SyncPhase.pending;
    profileLastError = null;
    notifyListeners();
  }

  Future<void> syncProfileNow() => syncNow(profileOnly: true);

  void _scheduleProfileRetry() {
    if (_profileRetryTimer?.isActive == true) return;
    final seconds = (5 * (1 << _profileRetryAttempt.clamp(0, 6))).clamp(5, 300);
    _profileRetryAttempt++;
    _profileRetryTimer = Timer(Duration(seconds: seconds), () {
      _profileRetryTimer = null;
      unawaited(syncProfileNow());
    });
  }

  Future<void> _syncPendingProfiles(
      SupabaseClient client, String userId) async {
    final mutations = await _database.pendingProfileMutations(userId);
    if (mutations.isEmpty) return;
    profilePhase = SyncPhase.syncing;
    profileLastError = null;
    notifyListeners();
    for (final mutation in mutations) {
      final id = mutation['id'] as String;
      await _database.markMutationSyncing(id);
      try {
        final payload = jsonDecode(mutation['payload_json'] as String)
            as Map<String, dynamic>;
        final response = await client.rpc<Map<String, dynamic>>(
          'apply_student_sync_operation',
          params: <String, Object?>{
            'p_operation_id': id,
            'p_entity_type': 'learner_profile',
            'p_entity_id': mutation['entity_id'],
            'p_operation': mutation['operation'],
            'p_payload': payload,
            'p_client_updated_at': payload['updated_at'],
          },
        ).timeout(const Duration(seconds: 18));
        if (response['status'] != 'applied' &&
            response['status'] != 'duplicate') {
          throw StateError('Profile update was not accepted by the server.');
        }
        final remote = await client
            .from('profiles')
            .select('display_name,age,grade_level,section,gender')
            .eq('id', userId)
            .single()
            .timeout(const Duration(seconds: 18));
        if (remote['display_name'] != payload['name'] ||
            remote['age'] != payload['age'] ||
            remote['grade_level'] != payload['grade_level'] ||
            remote['section'] != payload['section'] ||
            remote['gender'] != payload['gender']) {
          throw StateError('Server profile does not match the saved profile.');
        }
        await _database.markMutationSynced(id);
      } on Object catch (error) {
        await _database.markMutationError(id, error.toString());
        profilePhase = SyncPhase.error;
        profileLastError = error.toString();
        _scheduleProfileRetry();
        notifyListeners();
        return;
      }
    }
    if (await _database.pendingProfileMutationCount(userId: userId) == 0) {
      profileLastSyncedAt = DateTime.now();
      await _database.saveSetting('profile_last_synced_at',
          profileLastSyncedAt!.toUtc().toIso8601String());
      profilePhase = SyncPhase.synced;
      profileLastError = null;
      _profileRetryAttempt = 0;
      _profileRetryTimer?.cancel();
      _profileRetryTimer = null;
      notifyListeners();
    } else {
      profilePhase = SyncPhase.pending;
      notifyListeners();
    }
  }

  Future<void> syncNow({bool profileOnly = false}) async {
    final client = _client;
    if (client == null || !_databaseReady) return;
    if (!connectionOnline) {
      if (await _database.pendingProfileMutationCount() > 0) {
        profilePhase = SyncPhase.pending;
        notifyListeners();
      }
      return;
    }
    if (_syncRunning) {
      if (!profileOnly || profilePhase == SyncPhase.pending) {
        _syncRequested = true;
      }
      return;
    }
    _syncRunning = true;
    _syncRequested = false;
    User? user;
    try {
      user = client.auth.currentUser;
      user ??=
          await _ensureAnonymousLearner().timeout(const Duration(seconds: 18));
    } on Object catch (error, stackTrace) {
      debugPrint('Learner authentication deferred: $error');
      debugPrintStack(stackTrace: stackTrace);
      pendingCount = await _database.pendingMutationCount();
      phase = pendingCount == 0 ? SyncPhase.local : SyncPhase.pending;
      lastError = 'Waiting for an internet connection to create learner sync.';
      if (await _database.pendingProfileMutationCount() > 0) {
        profilePhase = SyncPhase.error;
        profileLastError = lastError;
        _scheduleProfileRetry();
      }
      notifyListeners();
      _syncRunning = false;
      return;
    }
    if (user == null) {
      _syncRunning = false;
      return;
    }
    phase = SyncPhase.syncing;
    lastError = null;
    notifyListeners();

    try {
      await _database.bindUnownedMutations(user.id);
      await _syncPendingProfiles(client, user.id);
      if (profileOnly) {
        pendingCount = await _database.pendingMutationCount(userId: user.id);
        phase = profilePhase == SyncPhase.error
            ? SyncPhase.error
            : pendingCount == 0
                ? SyncPhase.synced
                : SyncPhase.pending;
        return;
      }
      await _restoreSessionAccess(user.id);
      final enrollment = await client
          .from('class_enrollments')
          .select('class_id')
          .eq('student_id', user.id)
          .order('enrolled_at', ascending: false)
          .limit(1)
          .maybeSingle();
      final classId = enrollment?['class_id']?.toString();
      if (classId != null) {
        final access = await client
            .from('session_access')
            .select('session_number,is_locked,revision,updated_at')
            .eq('class_id', classId);
        await _database.cacheSessionAccess(
            user.id,
            classId,
            access
                .map<Map<String, Object?>>((row) => <String, Object?>{...row})
                .toList());
        await _restoreSessionAccess(user.id);
      } else {
        await _database.clearSessionAccess(user.id);
        _teacherLocks.clear();
        sessionAccessKnown = false;
        sessionAccessClassId = null;
        notifyListeners();
      }
      String? uploadError;
      final mutations = await _database.pendingMutations(user.id);
      for (final mutation in mutations) {
        if (mutation['entity_type'] == 'learner_profile') continue;
        final id = mutation['id']! as String;
        await _database.markMutationSyncing(id);
        try {
          final payload = jsonDecode(mutation['payload_json']! as String)
              as Map<String, dynamic>;
          await client.rpc<Object?>(
            'apply_student_sync_operation',
            params: <String, Object?>{
              'p_operation_id': id,
              'p_entity_type': mutation['entity_type'],
              'p_entity_id': mutation['entity_id'],
              'p_operation': mutation['operation'],
              'p_payload': payload,
              'p_client_updated_at': mutation['updated_at'],
            },
          );
          await _database.markMutationSynced(id);
        } on Object catch (error) {
          await _database.markMutationError(id, error.toString());
          uploadError ??= error.toString();
        }
      }

      final lessons = await client
          .from('lessons')
          .select('id,session_id,title,summary,content,revision,published_at')
          .eq('is_published', true);
      await _database.cacheDownloadedContent(
        lessons
            .map<Map<String, Object?>>(
              (row) => <String, Object?>{
                ...row,
                'content_type': 'lesson',
              },
            )
            .toList(),
      );
      final quizzes = await client
          .from('quizzes')
          .select('id,session_id,title,instructions,revision,published_at')
          .eq('is_published', true);
      await _database.cacheDownloadedContent(
        quizzes
            .map<Map<String, Object?>>(
              (row) => <String, Object?>{
                ...row,
                'content_type': 'quiz',
              },
            )
            .toList(),
      );
      final questions = await client
          .from('quiz_questions')
          .select('id,quiz_id,prompt,position,quiz_options(id,label,position)');
      await _database.cacheDownloadedContent(
        questions
            .map<Map<String, Object?>>(
              (row) => <String, Object?>{
                ...row,
                'content_type': 'quiz_question',
              },
            )
            .toList(),
      );
      pendingCount = await _database.pendingMutationCount(userId: user.id);
      if (uploadError == null) {
        phase = pendingCount == 0 ? SyncPhase.synced : SyncPhase.pending;
        lastSyncedAt = DateTime.now();
      } else {
        phase = SyncPhase.error;
        lastError = uploadError;
      }
    } on Object catch (error, stackTrace) {
      debugPrint('Learner synchronization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      pendingCount = await _database.pendingMutationCount(userId: user.id);
      phase = SyncPhase.error;
      lastError = error.toString();
    } finally {
      _syncRunning = false;
      notifyListeners();
      if (_syncRequested) {
        _syncRequested = false;
        scheduleMicrotask(() => unawaited(syncNow()));
      }
    }
  }

  @override
  void dispose() {
    _profileRetryTimer?.cancel();
    _connectivitySubscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}
