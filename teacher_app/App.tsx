import React, { useCallback, useEffect, useRef, useState } from 'react';
import {
  ActivityIndicator,
  Alert,
  SafeAreaView,
  StyleSheet,
  Text,
} from 'react-native';
import { backendConfigured } from './src/config';
import AsyncStorage from '@react-native-async-storage/async-storage';
import {
  getLastSuccessfulSync,
  getTeacherCacheOwner,
  getTeacherSchemaVersion,
  loadDashboard,
  openTeacherDatabase,
  outboxCount,
  setPublished,
  setSessionAccess,
} from './src/data/database';
import { supabase } from './src/services/supabase';
import type { User } from '@supabase/supabase-js';
import { syncTeacherChanges } from './src/services/sync';
import type { DashboardData } from './src/types';
import { TeacherInterface } from './src/ui/TeacherInterface';

const emptyData: DashboardData = {
  classes: [],
  students: [],
  lessons: [],
  sessionAccess: [],
  quizzes: [],
  results: [],
  stageCompletions: [],
  activityRecords: [],
};
const verifiedTeacherKey = 'beacon_verified_teacher_v1';
type VerifiedTeacher = {id: string; email: string; name: string};

export default function App(): React.JSX.Element {
  const [data, setData] = useState<DashboardData>(emptyData);
  const [busy, setBusy] = useState(true);
  const [pending, setPending] = useState(0);
  const [message, setMessage] = useState('Opening offline database…');
  const [signedInEmail, setSignedInEmail] = useState<string>();
  const [teacherName, setTeacherName] = useState<string>();
  const [schemaVersion, setSchemaVersion] = useState<number>();
  const [syncing, setSyncing] = useState(false);
  const [autoSync, setAutoSync] = useState(true);
  const [lastSyncedAt, setLastSyncedAt] = useState<string>();
  const syncRunning = useRef(false);
  const authGeneration = useRef(0);

  const refresh = useCallback(async () => {
    setData(await loadDashboard());
    setPending(await outboxCount());
  }, []);

  useEffect(() => {
    const initialize = async () => {
      try {
        await openTeacherDatabase();
        setSchemaVersion(await getTeacherSchemaVersion());
        setAutoSync((await AsyncStorage.getItem('teacher_auto_sync')) !== 'false');
        let sessionEmail: string | undefined;
        let restoreError: string | undefined;
        let roleRejected = false;
        try {
          const session = await supabase?.auth.getSession();
          const user = session?.data.session?.user;
          if (user) {
            const profile = await supabase!.from('profiles')
              .select('role,display_name').eq('id', user.id).single();
            const cacheOwner = await getTeacherCacheOwner();
            if (profile.error && cacheOwner !== user.id) {
              restoreError = `Could not verify teacher account: ${profile.error.message}`;
            } else if (profile.data && profile.data.role !== 'teacher') {
              restoreError = 'A teacher account is required.';
              roleRejected = true;
            } else if (profile.error?.code === 'PGRST116') {
              restoreError = 'Teacher profile is missing. Apply the registration migration.';
              roleRejected = true;
            } else if (cacheOwner && cacheOwner !== user.id) {
              restoreError = 'This installation has another teacher’s offline cache.';
            } else {
              sessionEmail = user.email;
              setTeacherName(profile.data?.display_name || user.email);
              if (cacheOwner === user.id) {
                await refresh();
                setLastSyncedAt(await getLastSuccessfulSync());
              }
            }
          }
        } catch (error) {
          sessionEmail = undefined;
          restoreError = `Could not restore teacher login: ${String(error)}`;
        }
        if (!sessionEmail && !roleRejected) {
          const cachedIdentity = await AsyncStorage.getItem(verifiedTeacherKey);
          const cacheOwner = await getTeacherCacheOwner();
          if (cachedIdentity && cacheOwner) {
            try {
              const identity = JSON.parse(cachedIdentity) as VerifiedTeacher;
              if (identity.id === cacheOwner && identity.email) {
                sessionEmail = identity.email;
                setTeacherName(identity.name);
                await refresh();
                setLastSyncedAt(await getLastSuccessfulSync());
                restoreError = 'Offline SQLite cache ready. Online sign-in may be required before the next sync.';
              }
            } catch (_) {
              // Ignore a damaged local marker; never use it for server authorization.
            }
          }
        }
        setSignedInEmail(sessionEmail);
        setMessage(
          restoreError ?? (backendConfigured && sessionEmail
            ? 'Online account ready to sync'
            : backendConfigured
            ? 'Teacher sign-in required before showing learner data'
            : 'Offline demo • Supabase not configured'),
        );
      } catch (error) {
        setMessage(`Database error: ${String(error)}`);
      } finally {
        setBusy(false);
      }
    };
    initialize().catch(error => setMessage(`Database error: ${String(error)}`));
  }, [refresh]);

  const sync = useCallback(async () => {
    if (!signedInEmail) {
      setMessage('Offline cache; sign in as a teacher to sync online data');
      return;
    }
    if (syncRunning.current) return;
    syncRunning.current = true;
    const generation = authGeneration.current;
    setSyncing(true);
    setMessage('Connecting to BEACON online data...');
    try {
      const result = await syncTeacherChanges();
      if (generation !== authGeneration.current) return;
      await refresh();
      const dashboard = await loadDashboard();
      setLastSyncedAt(await getLastSuccessfulSync());
      setMessage(
        result.error ??
          (dashboard.classes.length === 0
            ? 'Signed in, but no classes are assigned. Create a class before adding learners.'
            : dashboard.students.length === 0
            ? 'No learners are enrolled yet. Add a learner ID from the student app.'
            : `Online; ${result.synced} change(s) uploaded; cache updated`),
      );
    } catch (error) {
      setMessage(`Offline cache; ${String(error)}`);
    } finally {
      syncRunning.current = false;
      setSyncing(false);
    }
  }, [refresh, signedInEmail]);

  useEffect(() => {
    if (!signedInEmail || !backendConfigured || !autoSync) return;
    sync().catch(error => setMessage(`Sync error: ${String(error)}`));
  }, [signedInEmail, sync, autoSync]);
  useEffect(() => {
    if (!autoSync) return;
    const timer = setInterval(() => {
      if (backendConfigured && signedInEmail) {
        sync().catch(error => setMessage(`Sync error: ${String(error)}`));
      }
    }, 30000);
    return () => clearInterval(timer);
  }, [signedInEmail, sync, autoSync]);

  const changeAutoSync = async (enabled: boolean) => {
    await AsyncStorage.setItem('teacher_auto_sync', String(enabled));
    setAutoSync(enabled);
  };

  const togglePublished = async (
    kind: 'lessons' | 'quizzes',
    id: string,
    value: boolean,
  ) => {
    if (!signedInEmail) throw new Error('Teacher sign-in required.');
    await setPublished(kind, id, value);
    await refresh();
    setMessage('Saved locally • pending sync');
  };

  const changeSessionAccess = async (
    classId: string,
    sessionNumbers: number[],
    locked: boolean,
  ) => {
    try {
      if (!signedInEmail) throw new Error('Teacher sign-in required.');
      await setSessionAccess(classId, sessionNumbers, locked);
      await refresh();
      setMessage('Saved locally • pending sync');
      if (signedInEmail) {
        await sync();
      }
    } catch (error) {
      setMessage(`Session access was not saved: ${String(error)}`);
    }
  };

  const completeTeacherSignIn = async (user: User): Promise<string | undefined> => {
    if (!supabase) return 'Supabase is not configured.';
    if (!user.email) return 'A verified teacher email address is required.';
    const profile = await supabase.from('profiles').select('role,display_name').eq('id', user.id).single();
    if (profile.error || profile.data?.role !== 'teacher') {
      await supabase.auth.signOut();
      return profile.error?.code === 'PGRST116' || !profile.error
        ? 'Teacher profile is missing. Apply the teacher self-registration database migration, then sign in again.'
        : `Could not verify teacher role: ${profile.error.message}`;
    }
    const owner = await getTeacherCacheOwner();
    if (owner && owner !== user.id) {
      await supabase.auth.signOut();
      return 'This installation has another teacher’s offline cache. Sign in with the original teacher account to preserve its records.';
    }
    authGeneration.current += 1;
    setSignedInEmail(user.email);
    setTeacherName(profile.data.display_name || user.email);
    await AsyncStorage.setItem(verifiedTeacherKey, JSON.stringify({
      id: user.id,
      email: user.email,
      name: profile.data.display_name || user.email,
    } satisfies VerifiedTeacher));
    if (owner === user.id) {
      await refresh();
      setLastSyncedAt(await getLastSuccessfulSync());
    } else {
      setData(emptyData);
      setPending(0);
      setLastSyncedAt(undefined);
    }
    return undefined;
  };

  const signIn = async (
    email: string,
    password: string,
  ): Promise<string | undefined> => {
    if (!supabase) {
      return 'Offline mode: configure the Supabase URL and anon key in src/config.ts.';
    }
    const response = await supabase.auth.signInWithPassword({
      email: email.trim(),
      password,
    });
    if (response.error) {
      if (response.error.code === 'invalid_credentials') {
        return 'Invalid email or password. Create a BEACON account first if you have not registered.';
      }
      return response.error.message;
    }
    return completeTeacherSignIn(response.data.user);
  };
  const register = async (name: string, email: string, password: string, invitation: string): Promise<{error?: string; message?: string}> => {
    if (!supabase) return {error: 'Supabase is not configured. Account registration requires an internet connection.'};
    const displayName = name.trim();
    const normalizedEmail = email.trim().toLowerCase();
    if (displayName.length < 2 || displayName.length > 80) return {error: 'Enter a name between 2 and 80 characters.'};
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(normalizedEmail)) return {error: 'Enter a valid email address.'};
    if (password.length < 8) return {error: 'Use a password with at least 8 characters.'};
    if (invitation.trim().length < 16) return {error: 'Enter the teacher invitation code issued by your administrator.'};
    const readiness = await supabase.rpc('teacher_invitation_ready');
    if (readiness.error || readiness.data !== true) {
      return {error: 'Invitation-based teacher registration is not ready on the server. Ask your administrator to apply the pending migration.'};
    }
    const response = await supabase.auth.signUp({
      email: normalizedEmail,
      password,
      options: {data: {display_name: displayName, teacher_invitation: invitation.trim()}},
    });
    if (response.error) return {error: response.error.message};
    if (response.data.session?.user) {
      const error = await completeTeacherSignIn(response.data.session.user);
      if (error) return {error};
      const message = 'Teacher account created. Your dashboard will sync automatically when online.';
      setMessage(message);
      return {message};
    }
    const message = 'Account created. Confirm your email using the message from Supabase, then sign in. The dashboard will sync when online.';
    setMessage(message);
    return {message};
  };
  const finishSignOut = async () => {
    authGeneration.current += 1;
    try {
      const response = await supabase?.auth.signOut();
      if (response?.error) throw response.error;
    } catch (error) {
      setMessage(`Sign out failed: ${String(error)}`);
      return;
    }
    setSignedInEmail(undefined);
    setTeacherName(undefined);
    await AsyncStorage.removeItem(verifiedTeacherKey);
    setData(emptyData);
    setPending(0);
    setLastSyncedAt(undefined);
  };
  const signOut = async () => {
    if (pending === 0) return finishSignOut();
    await new Promise<void>(resolve => Alert.alert(
      'Unsynced changes',
      `${pending} change(s) are saved locally and will remain queued after signing out. Sign out now?`,
      [
        {text: 'Stay signed in', style: 'cancel', onPress: () => resolve()},
        {text: 'Sign out', style: 'destructive', onPress: () => {
          finishSignOut().finally(resolve);
        }},
      ],
    ));
  };
  const updateTeacherName = async (name: string): Promise<string | undefined> => {
    const trimmed = name.trim();
    if (trimmed.length < 2 || trimmed.length > 80) return 'Enter a name between 2 and 80 characters.';
    const session = await supabase?.auth.getSession();
    const user = session?.data.session?.user;
    if (!user || !signedInEmail) return 'Teacher sign-in is required.';
    const response = await supabase!.from('profiles').update({
      display_name: trimmed, updated_at: new Date().toISOString(),
    }).eq('id', user.id);
    if (response.error) return response.error.message;
    setTeacherName(trimmed);
    return undefined;
  };

  const enrollLearner = async (
    learnerId: string, classId: string,
  ): Promise<string | undefined> => {
    if (!signedInEmail || !supabase) return 'Teacher sign-in is required.';
    const id = learnerId.trim();
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id)) {
      return 'Enter the Learner ID shown in the student app Sync Data screen.';
    }
    if (!data.classes.some(item => item.id === classId)) return 'Choose one of your classes.';
    const response = await supabase.rpc('teacher_enroll_learner', {
      p_student_id: id, p_class_id: classId,
    });
    if (response.error) return response.error.message;
    await sync();
    return undefined;
  };

  const createClass = async (
    name: string, grade: string, schoolYear: string,
  ): Promise<string | undefined> => {
    if (!signedInEmail || !supabase) return 'Teacher sign-in is required.';
    if (name.trim().length < 3 || !grade.trim() ||
        !/^\d{4}-\d{4}$/.test(schoolYear.trim())) {
      return 'Enter a class name, grade, and school year (YYYY-YYYY).';
    }
    const response = await supabase.rpc('teacher_create_class', {
      p_name: name.trim(), p_grade_level: grade.trim(),
      p_school_year: schoolYear.trim(),
    });
    if (response.error) return response.error.message;
    await sync();
    return undefined;
  };

  const updateClass = async (classId: string, name: string, grade: string): Promise<string | undefined> => {
    if (!signedInEmail || !supabase) return 'Teacher sign-in is required.';
    if (!data.classes.some(item => item.id === classId)) return 'Choose one of your classes.';
    if (name.trim().length < 3 || name.trim().length > 100 ||
      !grade.trim() || grade.trim().length > 20) return 'Enter a valid class name and grade.';
    const response = await supabase.rpc('teacher_update_class', {
      p_class_id: classId, p_name: name.trim(), p_grade_level: grade.trim(),
    });
    if (response.error) return response.error.message;
    await sync();
    return undefined;
  };

  if (busy)
    return (
      <SafeAreaView style={styles.loading}>
        <ActivityIndicator size="large" color="#009FE8" />
        <Text style={styles.loadingText}>{message}</Text>
      </SafeAreaView>
    );
  return (
    <TeacherInterface
      data={data}
      message={message}
      pending={pending}
      syncing={syncing}
      autoSync={autoSync}
      onChangeAutoSync={changeAutoSync}
      lastSyncedAt={lastSyncedAt}
      signedInEmail={signedInEmail}
      teacherName={teacherName}
      schemaVersion={schemaVersion}
      onUpdateTeacherName={updateTeacherName}
      onSync={sync}
      onEnrollLearner={enrollLearner}
      onCreateClass={createClass}
      onUpdateClass={updateClass}
      onSignIn={signIn}
      onRegister={register}
      onSignOut={signOut}
      onTogglePublished={togglePublished}
      onChangeSessionAccess={changeSessionAccess}
    />
  );
}

const styles = StyleSheet.create({
  loading: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 12,
    backgroundColor: '#F0F9FD',
  },
  loadingText: { fontFamily: 'Segoe UI', color: '#64748B' },
});
