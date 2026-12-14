import { cacheRemoteData, cacheSessionAccess, getTeacherCacheOwner, markOutbox, pendingOutbox, setTeacherCacheScope } from '../data/database';
import { supabase } from './supabase';

/**
 * Conflict rules:
 * - submissions/events are append-only and de-duplicated by client UUID;
 * - teacher lesson/quiz edits are last-write-wins by updated_at and revision;
 * - published server content is authoritative when pulled to a student.
 */
export async function syncTeacherChanges(): Promise<{
  synced: number;
  error?: string;
}> {
  const client = supabase;
  if (!client || !client.auth.getSession)
    return { synced: 0, error: 'Supabase public configuration is not set.' };
  let session;
  try {
    session = await client.auth.getSession();
  } catch {
    return { synced: 0, error: 'Offline - changes remain queued locally.' };
  }
  if (!session.data.session)
    return { synced: 0, error: 'Sign in before syncing.' };
  const owner = session.data.session.user.id;
  const cacheOwner = await getTeacherCacheOwner();
  if (cacheOwner && cacheOwner !== owner)
    return { synced: 0, error: 'This local cache belongs to another teacher account. Use a separate installation or migrate the cache before switching accounts.' };
  let synced = 0;
  let uploadError: string | undefined;
  try {
    const outbox = await pendingOutbox();
    const processed = new Set<string>();
    for (const item of outbox) {
      if (processed.has(item.id)) continue;
      const itemPayload = item.entityType === 'session_access'
        ? JSON.parse(item.payload) : undefined;
      if (itemPayload?.batch_id) {
        const group = outbox.filter(candidate =>
          candidate.entityType === 'session_access' &&
          JSON.parse(candidate.payload).batch_id === itemPayload.batch_id);
        for (const member of group) {
          processed.add(member.id);
          await markOutbox(member.id, 'syncing');
        }
        try {
          const result = await client.rpc('apply_teacher_session_access_batch_operation', {
            p_items: group.map(member => ({
              operation_id: member.id,
              ...JSON.parse(member.payload),
            })),
          });
          if (result.error) {
            for (const member of group)
              await markOutbox(member.id, 'error', result.error.message);
            uploadError ??= result.error.message;
          } else if (result.data?.status === 'server_newer') {
            const reason = 'A newer teacher change exists online. Review this session and change it again to retry.';
            for (const member of group)
              await markOutbox(member.id, 'conflict', reason);
            uploadError ??= 'A newer teacher session change exists online. Review and retry it.';
          } else {
            for (const member of group) {
              await markOutbox(member.id, 'synced');
              synced += 1;
            }
          }
        } catch (error) {
          const reason = String(error);
          for (const member of group)
            await markOutbox(member.id, 'error', reason);
          uploadError ??= reason;
        }
        continue;
      }
      await markOutbox(item.id, 'syncing');
      try {
      if (item.entityType !== 'lesson' && item.entityType !== 'quiz' &&
          item.entityType !== 'session_access') {
        await markOutbox(
          item.id,
          'error',
          `Unsupported entity ${item.entityType}`,
        );
        continue;
      }
      const payload = JSON.parse(item.payload);
      const result = item.entityType === 'session_access'
        ? await client.rpc('apply_teacher_session_access_operation', {
            p_operation_id: item.id,
            p_class_id: payload.class_id,
            p_session_number: payload.session_number,
            p_is_locked: payload.is_locked,
            p_expected_revision: payload.expected_revision,
          })
        : await client.rpc('apply_teacher_sync_operation', {
            p_operation_id: item.id,
            p_entity_type: item.entityType,
            p_entity_id: item.entityId,
            p_payload: payload,
            p_client_updated_at: payload.updated_at,
          });
      if (result.error) {
        await markOutbox(item.id, 'error', result.error.message);
        uploadError ??= result.error.message;
      } else if (result.data?.status === 'server_newer') {
        await markOutbox(item.id, 'conflict',
          'A newer teacher change exists online. Review this session and change it again to retry.');
        uploadError ??= 'A newer teacher session change exists online. Review and retry it.';
      } else {
        await markOutbox(item.id, 'synced');
        synced += 1;
      }
      } catch (error) {
        const reason = String(error);
        await markOutbox(item.id, 'error', reason);
        uploadError ??= reason;
      }
    }
    const [classes, studentDirectory, lessons, quizzes, questionRows, results, assessmentEvents, stageEvents, sessionAccess] =
      await Promise.all([
        client
          .from('classes')
          .select('id,name,grade_level,school_year,created_at'),
        client.from('class_enrollments').select(
          'class_id,student_id,profiles!class_enrollments_student_id_fkey(id,display_name,age,grade_level,section,gender,updated_at),classes(name)',
        ),
        client
          .from('lessons')
          .select(
            'id,title,summary,is_published,revision,updated_at,sessions!inner(session_number,class_id)',
          ),
        client
          .from('quizzes')
          .select(
            'id,title,passing_score,is_published,revision,updated_at,sessions!inner(session_number,class_id)',
          ),
        client.from('quiz_questions').select('id,quiz_id'),
        client
          .from('submissions')
          .select(
            'id,client_submission_id,student_id,quiz_id,class_id,score,total,status,submitted_at,synced_at,profiles!submissions_student_id_fkey(display_name),quizzes(title,sessions(session_number))',
          )
          .order('synced_at', { ascending: false }),
        client.from('activity_events')
          .select('id,client_event_id,student_id,class_id,session_id,score,total,payload,occurred_at,synced_at,activity_type,sessions(session_number)')
          .in('activity_type', ['game', 'simulation', 'quiz']),
        client.from('activity_events')
          .select('id,student_id,class_id,payload,occurred_at,sessions(session_number)')
          .eq('activity_type', 'concept'),
        client.from('session_access')
          .select('class_id,session_number,is_locked,revision,updated_at'),
      ]);
    const pullError =
      classes.error ??
      studentDirectory.error ??
      lessons.error ??
      quizzes.error ?? questionRows.error ??
      results.error ?? assessmentEvents.error ?? stageEvents.error;
    const accessError = sessionAccess.error;
    if (pullError)
      return {
        synced,
        error: `Uploads kept; download failed: ${pullError.message}`,
      };
    if (accessError) return {
      synced,
      error: `Uploads kept; session access download failed: ${accessError.message}`,
    };
    const allowedStages = new Set(['begin', 'evoke', 'actualize', 'conquer', 'own']);
    const stageCompletions = (stageEvents.data ?? []).flatMap((row: Record<string, any>) => {
      const stage = String(row.payload?.stage ?? '').toLowerCase();
      const sessionRow = Array.isArray(row.sessions) ? row.sessions[0] : row.sessions;
      const sessionNumber = Number(sessionRow?.session_number);
      if (!(allowedStages.has(stage) || stage === 'reset') || !Number.isInteger(sessionNumber) ||
          sessionNumber < 1 || sessionNumber > 8) return [];
      return [{id: row.id, student_id: row.student_id, class_id: row.class_id,
        session_number: sessionNumber, stage, completed_at: row.occurred_at}];
    });
    const stageKeys = new Map<string, Set<string>>();
    for (const event of [...stageCompletions].sort((a, b) =>
      a.completed_at.localeCompare(b.completed_at))) {
      const key = stageKeys.get(event.student_id) ?? new Set<string>();
      if (event.stage === 'reset') {
        for (const value of key) {
          if (value.startsWith(`${event.session_number}:`)) key.delete(value);
        }
      } else key.add(`${event.session_number}:${event.stage}`);
      stageKeys.set(event.student_id, key);
    }
    const authorizedClassIds = new Set((classes.data ?? []).map(row => row.id));
    const directoryRows = (studentDirectory.data ?? []).filter(
      (row: Record<string, any>) => authorizedClassIds.has(row.class_id),
    ).map((row: Record<string, any>) => {
        const profile = Array.isArray(row.profiles) ? row.profiles[0] : row.profiles;
        const classRecord = Array.isArray(row.classes) ? row.classes[0] : row.classes;
        return {
          id: profile?.id ?? '', class_id: row.class_id ?? '',
          name: profile?.display_name ?? '',
          class_name: classRecord?.name ?? 'Not assigned',
          completion: Math.round((stageKeys.get(row.student_id)?.size ?? 0) * 100 / 40),
          age: profile?.age, grade_level: profile?.grade_level ?? '',
          section: profile?.section ?? '', gender: profile?.gender ?? '',
          registered_at: profile?.updated_at ?? '',
        };
    }).filter(row => row.id && row.name.trim() !== '');
    const students = Array.from(new Map(directoryRows.map(row => [row.id, row])).values());
    const studentNames = new Map<string, string>(students.map(
      (row: {id: string; name: string}) => [row.id, row.name],
    ));
    const submittedAttemptIds = new Set((results.data ?? [])
      .map((row: Record<string, any>) => row.client_submission_id).filter(Boolean));
    const eventByAttempt = new Map((assessmentEvents.data ?? []).filter(
      (row: Record<string, any>) => row.activity_type === 'quiz')
      .map((row: Record<string, any>) => [row.client_event_id, row]));
    const quizResults = (results.data ?? []).map((row: Record<string, any>) => {
      const quiz = Array.isArray(row.quizzes) ? row.quizzes[0] : row.quizzes;
      const session = Array.isArray(quiz?.sessions) ? quiz.sessions[0] : quiz?.sessions;
      return {...row, id: row.id, activity: 'OWN', session_number: session?.session_number,
        payload: eventByAttempt.get(row.client_submission_id)?.payload ?? {}};
    });
    const eventResults = (assessmentEvents.data ?? []).flatMap((row: Record<string, any>) => {
      if (row.activity_type === 'quiz' && submittedAttemptIds.has(row.client_event_id)) return [];
      if (row.score == null || (row.activity_type !== 'game' &&
          (row.total == null || Number(row.total) <= 0))) return [];
      const sessionRow = Array.isArray(row.sessions) ? row.sessions[0] : row.sessions;
      const stage = String(row.payload?.stage ?? '').toLowerCase();
      const activity = row.activity_type === 'game' ? 'CONQUER'
        : row.activity_type === 'quiz' ? 'OWN'
        : stage === 'actualize' ? 'ACTUALIZE' : 'EVOKE';
      return [{
        id: row.id, student_id: row.student_id, class_id: row.class_id,
        score: row.score, total: row.total ?? row.payload?.total ?? 0,
        status: 'graded', submitted_at: row.occurred_at, synced_at: row.synced_at,
        session_number: sessionRow?.session_number, activity,
        profiles: {display_name: studentNames.get(row.student_id) ?? 'Student'},
        payload: row.payload ?? {},
      }];
    });
    const allResults = [...quizResults, ...eventResults];
    const activityRecords = (assessmentEvents.data ?? []).flatMap((row: Record<string, any>) => {
      const sessionRow = Array.isArray(row.sessions) ? row.sessions[0] : row.sessions;
      const sessionNumber = Number(sessionRow?.session_number);
      if (!Number.isInteger(sessionNumber) || sessionNumber < 1 || sessionNumber > 8) return [];
      const stage = row.activity_type === 'game' ? 'conquer'
        : row.activity_type === 'quiz' ? 'own'
        : String(row.payload?.stage ?? 'evoke').toLowerCase();
      return [{id: row.id, student_id: row.student_id, class_id: row.class_id,
        session_number: sessionNumber, stage, occurred_at: row.occurred_at,
        payload: row.payload ?? {}}];
    });
    const questionCounts = new Map<string, number>();
    for (const question of questionRows.data ?? []) {
      questionCounts.set(question.quiz_id, (questionCounts.get(question.quiz_id) ?? 0) + 1);
    }
    const quizzesWithCounts = (quizzes.data ?? []).map(row => ({
      ...row, item_count: questionCounts.get(row.id) ?? 0,
    }));
    await cacheRemoteData({
      classes: classes.data ?? [],
      students,
      lessons: lessons.data ?? [],
      quizzes: quizzesWithCounts,
      results: allResults,
      stageCompletions,
      activityRecords,
    });
    await cacheSessionAccess(sessionAccess.data ?? []);
    await setTeacherCacheScope(owner, {
      classes: (classes.data ?? []).map(row => row.id),
      students: students.map((row: {id: string}) => row.id),
      lessons: (lessons.data ?? []).map(row => row.id),
      quizzes: (quizzes.data ?? []).map(row => row.id),
      results: allResults.map(row => row.id),
      stageCompletions: stageCompletions.map(row => row.id),
      activityRecords: activityRecords.map(row => row.id),
    });
    return { synced, error: uploadError };
  } catch (error) {
    return {
      synced,
      error: `Offline - using the last saved data (${String(error)})`,
    };
  }
}
