import { Platform } from 'react-native';
import TurboSqlite, { type Database } from 'react-native-turbo-sqlite';
import type { DashboardData, OutboxRecord } from '../types';

const androidFilesPath = '/data/data/com.beaconteacher/files';
const documentDirectoryPath =
  Platform.OS === 'windows'
    ? // The module is Windows-only in this project; Android uses its private files directory.
      require('@dr.pogodin/react-native-fs').DocumentDirectoryPath
    : androidFilesPath;
const databasePath = `${documentDirectoryPath}/beacon_teacher.db`;
let database: Database | undefined;
type Row = Record<string, string | number | null>;

const schema = [
  `CREATE TABLE IF NOT EXISTS classes (id TEXT PRIMARY KEY, name TEXT NOT NULL, grade_level TEXT NOT NULL, school_year TEXT NOT NULL, updated_at TEXT NOT NULL)`,
  `CREATE TABLE IF NOT EXISTS students (id TEXT PRIMARY KEY, class_id TEXT NOT NULL DEFAULT '', name TEXT NOT NULL, completion INTEGER NOT NULL DEFAULT 0, age INTEGER, grade_level TEXT NOT NULL DEFAULT '', section TEXT NOT NULL DEFAULT '', gender TEXT NOT NULL DEFAULT '', registered_at TEXT NOT NULL DEFAULT '', updated_at TEXT NOT NULL)`,
  `CREATE TABLE IF NOT EXISTS lessons (id TEXT PRIMARY KEY, class_id TEXT NOT NULL DEFAULT '', session_number INTEGER NOT NULL, title TEXT NOT NULL, summary TEXT NOT NULL, published INTEGER NOT NULL DEFAULT 0, revision INTEGER NOT NULL DEFAULT 1, updated_at TEXT NOT NULL)`,
  `CREATE TABLE IF NOT EXISTS quizzes (id TEXT PRIMARY KEY, class_id TEXT NOT NULL DEFAULT '', session_number INTEGER NOT NULL, title TEXT NOT NULL, passing_score INTEGER NOT NULL DEFAULT 6, published INTEGER NOT NULL DEFAULT 0, revision INTEGER NOT NULL DEFAULT 1, updated_at TEXT NOT NULL, item_count INTEGER)`,
  `CREATE TABLE IF NOT EXISTS results (id TEXT PRIMARY KEY, student_name TEXT NOT NULL, quiz_title TEXT NOT NULL, score INTEGER NOT NULL, total INTEGER NOT NULL, synced_at TEXT NOT NULL, student_id TEXT NOT NULL DEFAULT '', quiz_id TEXT NOT NULL DEFAULT '', class_id TEXT NOT NULL DEFAULT '', session_number INTEGER, activity TEXT NOT NULL DEFAULT 'OWN', submitted_at TEXT NOT NULL DEFAULT '', status TEXT NOT NULL DEFAULT 'graded')`,
  `CREATE TABLE IF NOT EXISTS sync_outbox (id TEXT PRIMARY KEY, entity_type TEXT NOT NULL, entity_id TEXT NOT NULL, operation TEXT NOT NULL, payload TEXT NOT NULL, state TEXT NOT NULL DEFAULT 'pending', attempts INTEGER NOT NULL DEFAULT 0, last_error TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)`,
  `CREATE INDEX IF NOT EXISTS sync_outbox_state_idx ON sync_outbox(state, created_at)`,
  `CREATE TABLE IF NOT EXISTS sync_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL)`,
  `CREATE TABLE IF NOT EXISTS stage_completions (id TEXT PRIMARY KEY, student_id TEXT NOT NULL, class_id TEXT NOT NULL, session_number INTEGER NOT NULL, stage TEXT NOT NULL, completed_at TEXT NOT NULL)`,
  `CREATE TABLE IF NOT EXISTS activity_records (id TEXT PRIMARY KEY, student_id TEXT NOT NULL, class_id TEXT NOT NULL, session_number INTEGER NOT NULL, stage TEXT NOT NULL, occurred_at TEXT NOT NULL, payload TEXT NOT NULL)`,
  `CREATE TABLE IF NOT EXISTS session_access (class_id TEXT NOT NULL, session_number INTEGER NOT NULL CHECK(session_number BETWEEN 1 AND 8), locked INTEGER NOT NULL CHECK(locked IN (0,1)), revision INTEGER NOT NULL DEFAULT 0, remote_revision INTEGER NOT NULL DEFAULT 0, sync_status TEXT NOT NULL DEFAULT 'pending', updated_at TEXT NOT NULL, PRIMARY KEY(class_id,session_number))`,
];

function uid(): string {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, token => {
    const random = Math.floor(Math.random() * 16);
    const value = token === 'x' ? random : 8 + (random % 4);
    return value.toString(16);
  });
}

export async function openTeacherDatabase(): Promise<void> {
  database ??= await TurboSqlite.openDatabaseAsync(databasePath);
  for (const statement of schema) {
    await database.executeSqlAsync(statement, []);
  }
  await database.executeSqlAsync(
    `UPDATE sync_outbox SET state='pending' WHERE state='syncing'`,
    [],
  );
  await ensureStudentColumns(database);
  await ensureResultColumns(database);
  const quizColumns = (await database.executeSqlAsync('PRAGMA table_info(quizzes)', [])).rows as Row[];
  if (!quizColumns.some(column => column.name === 'item_count')) {
    await database.executeSqlAsync('ALTER TABLE quizzes ADD COLUMN item_count INTEGER', []);
  }
  for (const table of ['lessons', 'quizzes']) {
    const columns = (await database.executeSqlAsync(`PRAGMA table_info(${table})`, [])).rows as Row[];
    if (!columns.some(column => column.name === 'class_id')) {
      await database.executeSqlAsync(`ALTER TABLE ${table} ADD COLUMN class_id TEXT NOT NULL DEFAULT ''`, []);
    }
  }
  await database.executeSqlAsync('PRAGMA user_version=4', []);
}

async function ensureStudentColumns(d: Database): Promise<void> {
  const columns = (await d.executeSqlAsync(`PRAGMA table_info(students)`, []))
    .rows as Row[];
  const existing = new Set(columns.map(row => String(row.name)));
  const additions = [
    ['age', 'INTEGER'],
    ['grade_level', `TEXT NOT NULL DEFAULT ''`],
    ['section', `TEXT NOT NULL DEFAULT ''`],
    ['gender', `TEXT NOT NULL DEFAULT ''`],
    ['registered_at', `TEXT NOT NULL DEFAULT ''`],
  ];
  for (const [name, definition] of additions) {
    if (!existing.has(name)) {
      await d.executeSqlAsync(
        `ALTER TABLE students ADD COLUMN ${name} ${definition}`,
        [],
      );
    }
  }
}

async function ensureResultColumns(d: Database): Promise<void> {
  const columns = (await d.executeSqlAsync(`PRAGMA table_info(results)`, [])).rows as Row[];
  const existing = new Set(columns.map(row => String(row.name)));
  const additions = [
    ['student_id', `TEXT NOT NULL DEFAULT ''`],
    ['quiz_id', `TEXT NOT NULL DEFAULT ''`],
    ['class_id', `TEXT NOT NULL DEFAULT ''`],
    ['session_number', 'INTEGER'],
    ['activity', `TEXT NOT NULL DEFAULT 'OWN'`],
    ['submitted_at', `TEXT NOT NULL DEFAULT ''`],
    ['status', `TEXT NOT NULL DEFAULT 'graded'`],
    ['payload', `TEXT NOT NULL DEFAULT '{}'`],
  ];
  for (const [name, definition] of additions) {
    if (!existing.has(name)) await d.executeSqlAsync(
      `ALTER TABLE results ADD COLUMN ${name} ${definition}`, [],
    );
  }
  await d.executeSqlAsync(`PRAGMA user_version=2`, []);
}

async function db(): Promise<Database> {
  if (!database) await openTeacherDatabase();
  return database!;
}

export async function loadDashboard(): Promise<DashboardData> {
  const d = await db();
  const scope = await getTeacherCacheScope();
  const classes = (
    await d.executeSqlAsync(
      `SELECT c.id,c.name,c.grade_level,COUNT(s.id) student_count FROM classes c LEFT JOIN students s ON s.class_id=c.id AND s.id!='sample-student' WHERE c.id!='sample-class' GROUP BY c.id ORDER BY c.name`,
      [],
    )
  ).rows;
  const students = (
    await d.executeSqlAsync(
      `SELECT s.id,s.class_id,s.name,COALESCE(c.name,'Not assigned') class_name,s.completion,s.age,s.grade_level,s.section,s.gender,s.registered_at FROM students s LEFT JOIN classes c ON c.id=s.class_id WHERE s.id!='sample-student' ORDER BY s.name`,
      [],
    )
  ).rows;
  const lessons = (
    await d.executeSqlAsync(
      `SELECT id,class_id,title,session_number,published FROM lessons WHERE id NOT LIKE 'sample-lesson-%' ORDER BY session_number`,
      [],
    )
  ).rows;
  const sessionAccess = (
    await d.executeSqlAsync(
      `SELECT class_id,session_number,locked,revision,sync_status FROM session_access WHERE class_id!='sample-class' ORDER BY class_id,session_number`,
      [],
    )
  ).rows;
  const quizzes = (
    await d.executeSqlAsync(
      `SELECT id,class_id,title,session_number,item_count,passing_score,published FROM quizzes WHERE id NOT LIKE 'sample-quiz-%' ORDER BY session_number`,
      [],
    )
  ).rows;
  const results = (
    await d.executeSqlAsync(
      `SELECT r.id,COALESCE(s.name,r.student_name) student_name,COALESCE(q.title,r.quiz_title) quiz_title,r.score,r.total,r.synced_at,r.student_id,r.quiz_id,r.class_id,COALESCE(r.session_number,q.session_number) session_number,r.activity,r.submitted_at,r.status,r.payload FROM results r LEFT JOIN students s ON s.id=r.student_id LEFT JOIN quizzes q ON q.id=r.quiz_id ORDER BY r.submitted_at DESC,r.synced_at DESC`,
      [],
    )
  ).rows;
  const stageCompletions = (
    await d.executeSqlAsync(
      `SELECT id,student_id,class_id,session_number,stage,completed_at FROM stage_completions`, [],
    )
  ).rows;
  const activityRecords = (await d.executeSqlAsync(
    `SELECT id,student_id,class_id,session_number,stage,occurred_at,payload FROM activity_records ORDER BY occurred_at DESC`, [],
  )).rows;
  const dashboard: DashboardData = {
    classes: (classes as Row[]).map(row => ({
      id: String(row.id),
      name: String(row.name),
      gradeLevel: String(row.grade_level),
      studentCount: Number(row.student_count),
    })),
    students: (students as Row[]).map(row => ({
      id: String(row.id),
      classId: String(row.class_id ?? ''),
      name: String(row.name),
      className: String(row.class_name),
      completion: Number(row.completion),
      age: row.age == null ? undefined : Number(row.age),
      gradeLevel: String(row.grade_level ?? ''),
      section: String(row.section ?? ''),
      gender: String(row.gender ?? ''),
      registeredAt: String(row.registered_at ?? ''),
    })),
    lessons: (lessons as Row[]).map(row => ({
      id: String(row.id),
      classId: String(row.class_id ?? ''),
      title: String(row.title),
      sessionNumber: Number(row.session_number),
      published: row.published === 1,
    })),
    sessionAccess: (sessionAccess as Row[]).map(row => ({
      classId: String(row.class_id),
      sessionNumber: Number(row.session_number),
      locked: Number(row.locked) === 1,
      revision: Number(row.revision),
      syncStatus: String(row.sync_status) as 'synced' | 'pending' | 'error' | 'conflict',
    })),
    quizzes: (quizzes as Row[]).map(row => ({
      id: String(row.id),
      classId: String(row.class_id ?? ''),
      title: String(row.title),
      sessionNumber: Number(row.session_number),
      itemCount: row.item_count == null ? undefined : Number(row.item_count),
      passingScore: Number(row.passing_score),
      published: row.published === 1,
    })),
    results: (results as Row[]).map(row => ({
      id: String(row.id),
      studentName: String(row.student_name),
      quizTitle: String(row.quiz_title),
      score: Number(row.score),
      total: Number(row.total),
      syncedAt: String(row.synced_at),
      studentId: String(row.student_id ?? ''),
      quizId: String(row.quiz_id ?? ''),
      classId: String(row.class_id ?? ''),
      sessionNumber: row.session_number == null ? undefined : Number(row.session_number),
      activity: String(row.activity ?? 'OWN'),
      submittedAt: String(row.submitted_at ?? ''),
      status: String(row.status ?? 'graded'),
      payload: parsePayload(row.payload),
    })),
    stageCompletions: (stageCompletions as Row[]).map(row => ({
      id: String(row.id), studentId: String(row.student_id),
      classId: String(row.class_id), sessionNumber: Number(row.session_number),
      stage: String(row.stage), completedAt: String(row.completed_at),
    })),
    activityRecords: (activityRecords as Row[]).map(row => ({
      id: String(row.id), studentId: String(row.student_id),
      classId: String(row.class_id), sessionNumber: Number(row.session_number),
      stage: String(row.stage), occurredAt: String(row.occurred_at),
      payload: parsePayload(row.payload),
    })),
  };
  if (!scope) return {
    classes: [], students: [], lessons: [], sessionAccess: [], quizzes: [], results: [], stageCompletions: [], activityRecords: [],
  };
  const ids = (kind: keyof TeacherCacheScope) => new Set(scope[kind]);
  const allowedClasses = ids('classes');
  return {
    classes: dashboard.classes.filter(row => allowedClasses.has(row.id)),
    students: dashboard.students.filter(row => ids('students').has(row.id)),
    lessons: dashboard.lessons.filter(row => ids('lessons').has(row.id)),
    sessionAccess: dashboard.sessionAccess.filter(row => allowedClasses.has(row.classId)),
    quizzes: dashboard.quizzes.filter(row => ids('quizzes').has(row.id)),
    results: dashboard.results.filter(row => ids('results').has(row.id)),
    stageCompletions: dashboard.stageCompletions.filter(row =>
      new Set(scope.stageCompletions ?? []).has(row.id)),
    activityRecords: dashboard.activityRecords.filter(row =>
      new Set(scope.activityRecords ?? []).has(row.id)),
  };
}

type TeacherCacheScope = {
  classes: string[];
  students: string[];
  lessons: string[];
  quizzes: string[];
  results: string[];
  stageCompletions?: string[];
  activityRecords?: string[];
};

export async function getTeacherCacheOwner(): Promise<string | undefined> {
  const d = await db();
  const row = (await d.executeSqlAsync(
    `SELECT value FROM sync_meta WHERE key='cache_owner'`, [],
  )).rows[0] as Row | undefined;
  return row?.value == null ? undefined : String(row.value);
}

async function getTeacherCacheScope(): Promise<TeacherCacheScope | undefined> {
  const d = await db();
  const row = (await d.executeSqlAsync(
    `SELECT value FROM sync_meta WHERE key='cache_scope'`, [],
  )).rows[0] as Row | undefined;
  if (!row?.value) return undefined;
  try {
    return JSON.parse(String(row.value)) as TeacherCacheScope;
  } catch {
    return undefined;
  }
}

export async function setTeacherCacheScope(
  owner: string,
  scope: TeacherCacheScope,
): Promise<void> {
  const d = await db();
  const existingOwner = await getTeacherCacheOwner();
  if (existingOwner && existingOwner !== owner) {
    throw new Error('This local cache belongs to another teacher account.');
  }
  await d.executeSqlAsync('BEGIN IMMEDIATE', []);
  try {
    await d.executeSqlAsync(
      `INSERT INTO sync_meta(key,value) VALUES('cache_owner',?) ON CONFLICT(key) DO UPDATE SET value=excluded.value`,
      [owner],
    );
    await d.executeSqlAsync(
      `INSERT INTO sync_meta(key,value) VALUES('cache_scope',?) ON CONFLICT(key) DO UPDATE SET value=excluded.value`,
      [JSON.stringify(scope)],
    );
    await d.executeSqlAsync(
      `INSERT INTO sync_meta(key,value) VALUES('last_successful_sync',?) ON CONFLICT(key) DO UPDATE SET value=excluded.value`,
      [new Date().toISOString()],
    );
    await d.executeSqlAsync('COMMIT', []);
  } catch (error) {
    await d.executeSqlAsync('ROLLBACK', []);
    throw error;
  }
}

export async function getLastSuccessfulSync(): Promise<string | undefined> {
  const d = await db();
  const row = (await d.executeSqlAsync(
    `SELECT value FROM sync_meta WHERE key='last_successful_sync'`, [],
  )).rows[0] as Row | undefined;
  return row?.value == null ? undefined : String(row.value);
}

export async function getTeacherSchemaVersion(): Promise<number> {
  const d = await db();
  const row = (await d.executeSqlAsync('PRAGMA user_version', [])).rows[0] as Row | undefined;
  return Number(row?.user_version ?? 0);
}

export async function setPublished(
  kind: 'lessons' | 'quizzes',
  id: string,
  published: boolean,
): Promise<void> {
  const d = await db();
  const updatedAt = new Date().toISOString();
  await d.executeSqlAsync(
    `UPDATE ${kind} SET published=?,revision=revision+1,updated_at=? WHERE id=?`,
    [published ? 1 : 0, updatedAt, id],
  );
  const revisionRows = (
    await d.executeSqlAsync(`SELECT revision FROM ${kind} WHERE id=?`, [id])
  ).rows as Row[];
  await queueChange(kind.slice(0, -1), id, {
    id,
    is_published: published,
    revision: Number(revisionRows[0]?.revision ?? 1),
    updated_at: updatedAt,
  });
}

export async function queueChange(
  entityType: string,
  entityId: string,
  payload: object,
): Promise<void> {
  const d = await db();
  const now = new Date().toISOString();
  await d.executeSqlAsync(
    `INSERT INTO sync_outbox(id,entity_type,entity_id,operation,payload,state,created_at,updated_at) VALUES(?,?,?,?,?,'pending',?,?)`,
    [uid(), entityType, entityId, 'upsert', JSON.stringify(payload), now, now],
  );
}

/** One transaction covers the eight rows and their corresponding outbox entries. */
export async function setSessionAccess(
  classId: string,
  sessionNumbers: number[],
  locked: boolean,
): Promise<void> {
  const unique = [...new Set(sessionNumbers)];
  if (!classId || unique.length === 0 ||
      unique.some(n => !Number.isInteger(n) || n < 1 || n > 8)) {
    throw new Error('Invalid class or session number.');
  }
  const d = await db();
  const now = new Date().toISOString();
  const batchId = unique.length > 1 ? uid() : undefined;
  await d.executeSqlAsync('BEGIN IMMEDIATE', []);
  try {
    for (const n of unique) {
      const entityId = `${classId}:${n}`;
      const old = (await d.executeSqlAsync(
        `SELECT revision,remote_revision FROM session_access WHERE class_id=? AND session_number=?`,
        [classId, n],
      )).rows[0] as Row | undefined;
      const expectedRevision = Number(old?.remote_revision ?? 0);
      await d.executeSqlAsync(
        `INSERT INTO session_access(class_id,session_number,locked,revision,remote_revision,sync_status,updated_at)
         VALUES(?,?,?,?,?,'pending',?)
         ON CONFLICT(class_id,session_number) DO UPDATE SET locked=excluded.locked,
           revision=excluded.revision,sync_status='pending',updated_at=excluded.updated_at`,
        [classId, n, locked ? 1 : 0, Number(old?.revision ?? 0) + 1, expectedRevision, now],
      );
      // Supersede stale, unsent edits for the same class/session. A syncing edit
      // is left intact; its successor will use the next fetched server revision.
      await d.executeSqlAsync(
        `DELETE FROM sync_outbox WHERE entity_type='session_access' AND entity_id=?
           AND state IN ('pending','error','conflict')`,
        [entityId],
      );
      const payload = { class_id: classId, session_number: n,
        is_locked: locked, expected_revision: expectedRevision,
        ...(batchId ? { batch_id: batchId } : {}) };
      await d.executeSqlAsync(
        `INSERT INTO sync_outbox(id,entity_type,entity_id,operation,payload,state,created_at,updated_at)
         VALUES(?,'session_access',?,'upsert',?,'pending',?,?)`,
        [uid(), entityId, JSON.stringify(payload), now, now],
      );
    }
    await d.executeSqlAsync('COMMIT', []);
  } catch (error) {
    await d.executeSqlAsync('ROLLBACK', []);
    throw error;
  }
}

export async function pendingOutbox(): Promise<OutboxRecord[]> {
  const d = await db();
  const rows = (
    await d.executeSqlAsync(
      `SELECT id,entity_type,entity_id,operation,payload,attempts FROM sync_outbox WHERE state IN ('pending','error') ORDER BY created_at`,
      [],
    )
  ).rows;
  return (rows as Row[]).map(row => ({
    id: String(row.id),
    entityType: String(row.entity_type),
    entityId: String(row.entity_id),
    operation: String(row.operation),
    payload: String(row.payload),
    attempts: Number(row.attempts),
  }));
}

export async function outboxCount(): Promise<number> {
  const d = await db();
  return Number(
    (
      await d.executeSqlAsync(
        `SELECT COUNT(*) count FROM sync_outbox WHERE state!='synced'`,
        [],
      )
    ).rows[0]?.count ?? 0,
  );
}

export async function markOutbox(
  id: string,
  state: 'syncing' | 'synced' | 'error' | 'conflict',
  error?: string,
): Promise<void> {
  const d = await db();
  await d.executeSqlAsync(
    `UPDATE sync_outbox SET state=?,attempts=attempts+1,last_error=?,updated_at=? WHERE id=?`,
    [state, error ?? null, new Date().toISOString(), id],
  );
  if (state === 'error' || state === 'conflict' || state === 'syncing') {
    await d.executeSqlAsync(
      `UPDATE session_access SET sync_status=?
       WHERE class_id || ':' || session_number =
         (SELECT entity_id FROM sync_outbox WHERE id=? AND entity_type='session_access')`,
      [state === 'syncing' ? 'pending' : state, id],
    );
  }
}

export async function cacheSessionAccess(
  rows: Array<Record<string, any>>,
): Promise<void> {
  const d = await db();
  for (const row of rows) {
    const entityId = `${row.class_id}:${row.session_number}`;
    const pending = (await d.executeSqlAsync(
      `SELECT 1 FROM sync_outbox WHERE entity_type='session_access' AND entity_id=?
       AND state IN ('pending','error','conflict','syncing') LIMIT 1`,
      [entityId],
    )).rows.length > 0;
    if (pending) {
      await d.executeSqlAsync(
        `UPDATE session_access SET remote_revision=? WHERE class_id=? AND session_number=?`,
        [row.revision, row.class_id, row.session_number],
      );
    } else {
      await d.executeSqlAsync(
        `INSERT INTO session_access(class_id,session_number,locked,revision,remote_revision,sync_status,updated_at)
         VALUES(?,?,?,?,?,'synced',?)
         ON CONFLICT(class_id,session_number) DO UPDATE SET locked=excluded.locked,
           revision=excluded.revision,remote_revision=excluded.remote_revision,
           sync_status='synced',updated_at=excluded.updated_at`,
        [row.class_id, row.session_number, row.is_locked ? 1 : 0,
          row.revision, row.revision, row.updated_at],
      );
    }
  }
}

export async function cacheRemoteData(remote: {
  classes?: Array<Record<string, any>>;
  students?: Array<Record<string, any>>;
  lessons?: Array<Record<string, any>>;
  quizzes?: Array<Record<string, any>>;
  results?: Array<Record<string, any>>;
  stageCompletions?: Array<Record<string, any>>;
  activityRecords?: Array<Record<string, any>>;
}): Promise<void> {
  const d = await db();
  if (remote.classes !== undefined) {
    await d.executeSqlAsync(`DELETE FROM classes WHERE id='sample-class'`, []);
  }
  if (remote.lessons !== undefined) {
    await d.executeSqlAsync(
      `DELETE FROM lessons WHERE id LIKE 'sample-lesson-%'`,
      [],
    );
  }
  if (remote.quizzes !== undefined) {
    await d.executeSqlAsync(
      `DELETE FROM quizzes WHERE id LIKE 'sample-quiz-%'`,
      [],
    );
  }
  for (const item of remote.classes ?? []) {
    await d.executeSqlAsync(
      `INSERT INTO classes(id,name,grade_level,school_year,updated_at) VALUES(?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET name=excluded.name,grade_level=excluded.grade_level,school_year=excluded.school_year,updated_at=excluded.updated_at`,
      [
        item.id,
        item.name,
        item.grade_level,
        item.school_year,
        item.updated_at ?? new Date().toISOString(),
      ],
    );
  }
  if (remote.students !== undefined) {
    await d.executeSqlAsync(
      `DELETE FROM students WHERE id='sample-student'`,
      [],
    );
  }
  for (const item of remote.students ?? []) {
    if (!item.id) continue;
    await d.executeSqlAsync(
      `INSERT INTO students(id,class_id,name,completion,age,grade_level,section,gender,registered_at,updated_at) VALUES(?,?,?,?,?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET class_id=excluded.class_id,name=excluded.name,completion=excluded.completion,age=excluded.age,grade_level=excluded.grade_level,section=excluded.section,gender=excluded.gender,registered_at=excluded.registered_at,updated_at=excluded.updated_at`,
      [
        item.id,
        item.class_id,
        item.name,
        item.completion ?? 0,
        item.age ?? null,
        item.grade_level ?? '',
        item.section ?? '',
        item.gender ?? '',
        item.registered_at ?? '',
        new Date().toISOString(),
      ],
    );
  }
  for (const item of remote.lessons ?? []) {
    const session = Array.isArray(item.sessions)
      ? item.sessions[0]
      : item.sessions;
    const pending =
      (
        await d.executeSqlAsync(
          `SELECT 1 found FROM sync_outbox WHERE entity_type='lesson' AND entity_id=? AND state!='synced' LIMIT 1`,
          [item.id],
        )
      ).rows.length > 0;
    if (!pending)
      await d.executeSqlAsync(
        `INSERT INTO lessons(id,class_id,session_number,title,summary,published,revision,updated_at) VALUES(?,?,?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET class_id=excluded.class_id,session_number=excluded.session_number,title=excluded.title,summary=excluded.summary,published=excluded.published,revision=excluded.revision,updated_at=excluded.updated_at`,
        [
          item.id,
          session?.class_id ?? '',
          session?.session_number ?? 1,
          item.title,
          item.summary ?? '',
          item.is_published ? 1 : 0,
          item.revision ?? 1,
          item.updated_at,
        ],
      );
  }
  for (const item of remote.quizzes ?? []) {
    const session = Array.isArray(item.sessions)
      ? item.sessions[0]
      : item.sessions;
    const pending =
      (
        await d.executeSqlAsync(
          `SELECT 1 found FROM sync_outbox WHERE entity_type='quiz' AND entity_id=? AND state!='synced' LIMIT 1`,
          [item.id],
        )
      ).rows.length > 0;
    if (!pending)
      await d.executeSqlAsync(
        `INSERT INTO quizzes(id,class_id,session_number,title,passing_score,published,revision,updated_at,item_count) VALUES(?,?,?,?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET class_id=excluded.class_id,session_number=excluded.session_number,title=excluded.title,passing_score=excluded.passing_score,published=excluded.published,revision=excluded.revision,updated_at=excluded.updated_at,item_count=excluded.item_count`,
        [
          item.id,
          session?.class_id ?? '',
          session?.session_number ?? 1,
          item.title,
          item.passing_score ?? 6,
          item.is_published ? 1 : 0,
          item.revision ?? 1,
          item.updated_at,
          item.item_count ?? null,
        ],
      );
  }
  for (const item of remote.results ?? []) {
    const profile = Array.isArray(item.profiles)
      ? item.profiles[0]
      : item.profiles;
    const quiz = Array.isArray(item.quizzes) ? item.quizzes[0] : item.quizzes;
    await d.executeSqlAsync(
      `INSERT INTO results(id,student_name,quiz_title,score,total,synced_at,student_id,quiz_id,class_id,session_number,activity,submitted_at,status,payload)
       VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET
       student_name=excluded.student_name,quiz_title=excluded.quiz_title,score=excluded.score,total=excluded.total,
       synced_at=excluded.synced_at,student_id=excluded.student_id,quiz_id=excluded.quiz_id,class_id=excluded.class_id,
       session_number=excluded.session_number,activity=excluded.activity,submitted_at=excluded.submitted_at,status=excluded.status,payload=excluded.payload`,
      [item.id, profile?.display_name ?? 'Student',
        item.activity !== 'OWN' ? `Session ${item.session_number ?? '?'} — ${item.activity}` : quiz?.title ?? 'Quiz',
        item.score, item.total ?? 0, item.synced_at,
        item.student_id ?? '', item.quiz_id ?? '', item.class_id ?? '',
        item.session_number ?? null, item.activity ?? 'OWN',
        item.submitted_at ?? item.synced_at, item.status ?? 'graded', JSON.stringify(item.payload ?? {})],
    );
  }
  for (const item of remote.stageCompletions ?? []) {
    await d.executeSqlAsync(
      `INSERT INTO stage_completions(id,student_id,class_id,session_number,stage,completed_at)
       VALUES(?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET
       student_id=excluded.student_id,class_id=excluded.class_id,
       session_number=excluded.session_number,stage=excluded.stage,completed_at=excluded.completed_at`,
      [item.id, item.student_id, item.class_id, item.session_number,
        item.stage, item.completed_at],
    );
  }
  for (const item of remote.activityRecords ?? []) {
    await d.executeSqlAsync(
      `INSERT INTO activity_records(id,student_id,class_id,session_number,stage,occurred_at,payload)
       VALUES(?,?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET
       student_id=excluded.student_id,class_id=excluded.class_id,session_number=excluded.session_number,
       stage=excluded.stage,occurred_at=excluded.occurred_at,payload=excluded.payload`,
      [item.id, item.student_id, item.class_id, item.session_number,
        item.stage, item.occurred_at, JSON.stringify(item.payload ?? {})],
    );
  }
}

function parsePayload(value: string | number | null): Record<string, unknown> {
  try {
    const parsed: unknown = JSON.parse(String(value ?? '{}'));
    return parsed && typeof parsed === 'object' && !Array.isArray(parsed)
      ? parsed as Record<string, unknown> : {};
  } catch { return {}; }
}

export const teacherDatabaseFile = databasePath;
