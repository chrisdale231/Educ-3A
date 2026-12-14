export type SyncState = 'local' | 'pending' | 'syncing' | 'synced' | 'error';

export type DashboardData = {
  classes: Array<{
    id: string;
    name: string;
    gradeLevel: string;
    studentCount: number;
  }>;
  students: Array<{
    id: string;
    classId: string;
    name: string;
    className: string;
    completion: number;
    age?: number;
    gradeLevel: string;
    section: string;
    gender: string;
    registeredAt: string;
  }>;
  lessons: Array<{
    id: string;
    classId?: string;
    title: string;
    sessionNumber: number;
    published: boolean;
  }>;
  sessionAccess: Array<{
    classId: string;
    sessionNumber: number;
    locked: boolean;
    revision: number;
    syncStatus: 'synced' | 'pending' | 'error' | 'conflict';
  }>;
  quizzes: Array<{
    id: string;
    classId?: string;
    title: string;
    sessionNumber: number;
    itemCount?: number;
    passingScore: number;
    published: boolean;
  }>;
  results: Array<{
    id: string;
    studentId?: string;
    quizId?: string;
    classId?: string;
    sessionNumber?: number;
    activity?: string;
    submittedAt?: string;
    status?: string;
    payload?: Record<string, unknown>;
    studentName: string;
    quizTitle: string;
    score: number;
    total: number;
    syncedAt: string;
  }>;
  stageCompletions: Array<{
    id: string;
    studentId: string;
    classId: string;
    sessionNumber: number;
    stage: string;
    completedAt: string;
  }>;
  activityRecords: Array<{
    id: string;
    studentId: string;
    classId: string;
    sessionNumber: number;
    stage: string;
    occurredAt: string;
    payload: Record<string, unknown>;
  }>;
};

export type OutboxRecord = {
  id: string;
  entityType: string;
  entityId: string;
  operation: string;
  payload: string;
  attempts: number;
};
