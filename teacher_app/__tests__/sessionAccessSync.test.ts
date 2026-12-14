import { syncTeacherChanges } from '../src/services/sync';
import {
  cacheRemoteData,
  cacheSessionAccess,
  markOutbox,
  pendingOutbox,
  getTeacherCacheOwner,
  setTeacherCacheScope,
} from '../src/data/database';
import { supabase } from '../src/services/supabase';

jest.mock('../src/data/database', () => ({
  cacheRemoteData: jest.fn(),
  cacheSessionAccess: jest.fn(),
  markOutbox: jest.fn(),
  pendingOutbox: jest.fn(),
  getTeacherCacheOwner: jest.fn(),
  setTeacherCacheScope: jest.fn(),
}));
jest.mock('../src/services/supabase', () => ({ supabase: {
  auth: { getSession: jest.fn() },
  rpc: jest.fn(),
  from: jest.fn(),
} }));

const dbPending = pendingOutbox as jest.Mock;
const dbMark = markOutbox as jest.Mock;
const client = supabase!;

beforeEach(() => {
  jest.clearAllMocks();
  (client.auth.getSession as jest.Mock).mockResolvedValue({
    data: { session: { user: { id: 'teacher-id' } } },
  });
  dbPending.mockResolvedValue([{
    id: 'operation-id',
    entityType: 'session_access',
    entityId: 'class-id:1',
    operation: 'upsert',
    payload: JSON.stringify({
      class_id: 'class-id',
      session_number: 1,
      is_locked: true,
      expected_revision: 2,
    }),
    attempts: 0,
  }]);
  dbMark.mockResolvedValue(undefined);
  (getTeacherCacheOwner as jest.Mock).mockResolvedValue(undefined);
  (setTeacherCacheScope as jest.Mock).mockResolvedValue(undefined);
  (cacheRemoteData as jest.Mock).mockResolvedValue(undefined);
  (cacheSessionAccess as jest.Mock).mockResolvedValue(undefined);
  (client.from as jest.Mock).mockImplementation((table: string) => ({
    select: () => table === 'submissions'
      ? { order: () => Promise.resolve({ data: [], error: null }) }
      : table === 'activity_events'
      ? { eq: () => Promise.resolve({ data: [], error: null }),
          in: () => Promise.resolve({ data: [], error: null }) }
      : Promise.resolve({ data: [], error: null }),
  }));
});

test('uploads one class-specific lock through the access RPC and caches the pull', async () => {
  (client.rpc as jest.Mock).mockImplementation((name: string) =>
    Promise.resolve(name === 'teacher_list_students'
      ? { data: [], error: null }
      : { data: { status: 'applied', revision: 3 }, error: null }));
  const result = await syncTeacherChanges();
  expect(result).toEqual({ synced: 1, error: undefined });
  expect(client.rpc).toHaveBeenCalledWith(
    'apply_teacher_session_access_operation',
    {
      p_operation_id: 'operation-id',
      p_class_id: 'class-id',
      p_session_number: 1,
      p_is_locked: true,
      p_expected_revision: 2,
    },
  );
  expect(dbMark).toHaveBeenCalledWith('operation-id', 'synced');
  expect(cacheSessionAccess).toHaveBeenCalledWith([]);
});

test('a newer server revision is reported and not marked synced', async () => {
  (client.rpc as jest.Mock).mockImplementation((name: string) =>
    Promise.resolve(name === 'teacher_list_students'
      ? { data: [], error: null }
      : { data: { status: 'server_newer', revision: 4 }, error: null }));
  const result = await syncTeacherChanges();
  expect(result.synced).toBe(0);
  expect(result.error).toMatch(/newer teacher session change/i);
  expect(dbMark).toHaveBeenCalledWith(
    'operation-id',
    'conflict',
    expect.stringContaining('newer teacher change'),
  );
  expect(dbMark).not.toHaveBeenCalledWith('operation-id', 'synced');
});

test('Lock All uploads as one atomic remote operation', async () => {
  const batchId = 'batch-id';
  dbPending.mockResolvedValue(Array.from({ length: 8 }, (_, index) => ({
    id: `operation-${index + 1}`,
    entityType: 'session_access',
    entityId: `class-id:${index + 1}`,
    operation: 'upsert',
    payload: JSON.stringify({ class_id: 'class-id',
      session_number: index + 1, is_locked: true,
      expected_revision: 0, batch_id: batchId }),
    attempts: 0,
  })));
  (client.rpc as jest.Mock).mockImplementation((name: string) =>
    Promise.resolve(name === 'teacher_list_students'
      ? { data: [], error: null }
      : { data: { status: 'applied', applied: 8 }, error: null }));
  const result = await syncTeacherChanges();
  expect(result).toEqual({ synced: 8, error: undefined });
  expect(client.rpc).toHaveBeenCalledWith(
    'apply_teacher_session_access_batch_operation',
    { p_items: expect.arrayContaining([
      expect.objectContaining({ operation_id: 'operation-1', session_number: 1 }),
      expect.objectContaining({ operation_id: 'operation-8', session_number: 8 }),
    ]) },
  );
  expect((client.rpc as jest.Mock).mock.calls.filter(
    ([name]) => name === 'apply_teacher_session_access_batch_operation')).toHaveLength(1);
  expect(dbMark.mock.calls.filter(([, state]) => state === 'synced')).toHaveLength(8);
});

test('uses authorized enrollment rows and deduplicates stage events', async () => {
  dbPending.mockResolvedValue([]);
  (client.from as jest.Mock).mockImplementation((table: string) => ({
    select: () => {
      if (table === 'classes') return Promise.resolve({data: [{id: 'class-1'}], error: null});
      if (table === 'class_enrollments') return Promise.resolve({data: [
        {class_id: 'class-1', student_id: 'learner-1',
          profiles: {id: 'learner-1', display_name: 'Test Learner'}, classes: {name: 'Class 1'}},
        {class_id: 'other-class', student_id: 'learner-2',
          profiles: {id: 'learner-2', display_name: 'Other Learner'}, classes: {name: 'Other'}},
      ], error: null});
      if (table === 'activity_events') return {in: () =>
        Promise.resolve({data: [], error: null}), eq: (_field: string, type: string) =>
        Promise.resolve({data: type === 'concept' ? [
          {id: 'stage-1', student_id: 'learner-1', class_id: 'class-1',
            payload: {stage: 'begin'}, occurred_at: '2026-12-08T00:00:00Z',
            sessions: {session_number: 2}},
          {id: 'stage-2', student_id: 'learner-1', class_id: 'class-1',
            payload: {stage: 'begin'}, occurred_at: '2026-12-08T00:01:00Z',
            sessions: {session_number: 2}},
        ] : [], error: null})};
      if (table === 'submissions') return {order: () => Promise.resolve({data: [], error: null})};
      return Promise.resolve({data: [], error: null});
    },
  }));
  const result = await syncTeacherChanges();
  expect(result.error).toBeUndefined();
  expect(client.rpc).not.toHaveBeenCalledWith('teacher_list_students');
  expect(cacheRemoteData).toHaveBeenCalledWith(expect.objectContaining({
    students: [expect.objectContaining({id: 'learner-1', completion: 3})],
    stageCompletions: expect.arrayContaining([
      expect.objectContaining({id: 'stage-1', stage: 'begin'}),
    ]),
  }));
});

test('imports scored stage attempts and does not count a quiz twice', async () => {
  dbPending.mockResolvedValue([]);
  (client.from as jest.Mock).mockImplementation((table: string) => ({
    select: () => {
      if (table === 'classes') return Promise.resolve({data: [{id: 'class-1'}], error: null});
      if (table === 'class_enrollments') return Promise.resolve({data: [{
        class_id: 'class-1', student_id: 'learner-1',
        profiles: {id: 'learner-1', display_name: 'Learner'}, classes: {name: 'Class 1'},
      }], error: null});
      if (table === 'submissions') return {order: () => Promise.resolve({data: [{
        id: 'submission-1', client_submission_id: 'quiz-attempt-1',
        student_id: 'learner-1', class_id: 'class-1', score: 8, total: 10,
        quizzes: {title: 'Quiz 2', sessions: {session_number: 2}},
      }], error: null})};
      if (table === 'activity_events') return {
        in: () => Promise.resolve({data: [
          {id: 'event-quiz', client_event_id: 'quiz-attempt-1', activity_type: 'quiz',
            student_id: 'learner-1', class_id: 'class-1', score: 8, total: 10,
            sessions: {session_number: 2}},
          {id: 'event-evoke', activity_type: 'simulation', payload: {stage: 'evoke'},
            student_id: 'learner-1', class_id: 'class-1', score: 3, total: 4,
            sessions: {session_number: 2}},
          {id: 'event-actualize', activity_type: 'simulation', payload: {stage: 'actualize'},
            student_id: 'learner-1', class_id: 'class-1', score: 2, total: 3,
            sessions: {session_number: 2}},
        ], error: null}),
        eq: () => Promise.resolve({data: [], error: null}),
      };
      return Promise.resolve({data: [], error: null});
    },
  }));
  const result = await syncTeacherChanges();
  expect(result.error).toBeUndefined();
  const cached = (cacheRemoteData as jest.Mock).mock.calls[0][0];
  expect(cached.results).toHaveLength(3);
  expect(cached.results).toEqual(expect.arrayContaining([
    expect.objectContaining({id: 'submission-1', activity: 'OWN', session_number: 2}),
    expect.objectContaining({id: 'event-evoke', activity: 'EVOKE'}),
    expect.objectContaining({id: 'event-actualize', activity: 'ACTUALIZE'}),
  ]));
});
