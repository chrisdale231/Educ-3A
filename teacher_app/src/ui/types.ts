import type {DashboardData} from '../types';
import type {NAV} from '../constants/navigation';
export type Page = (typeof NAV)[number][0];
export type TeacherInterfaceProps = {
  data: DashboardData;
  message: string;
  pending: number;
  syncing: boolean;
  autoSync: boolean;
  onChangeAutoSync: (enabled: boolean) => Promise<void>;
  lastSyncedAt?: string;
  signedInEmail?: string;
  teacherName?: string;
  schemaVersion?: number;
  onUpdateTeacherName: (name: string) => Promise<string | undefined>;
  onSync: () => Promise<void>;
  onEnrollLearner: (learnerId: string, classId: string) => Promise<string | undefined>;
  onCreateClass: (name: string, grade: string, schoolYear: string) => Promise<string | undefined>;
  onUpdateClass: (classId: string, name: string, grade: string) => Promise<string | undefined>;
  onSignIn: (email: string, password: string) => Promise<string | undefined>;
  onRegister: (name: string, email: string, password: string, invitation: string) => Promise<{error?: string; message?: string}>;
  onSignOut: () => Promise<void>;
  onTogglePublished: (
    kind: 'lessons' | 'quizzes',
    id: string,
    value: boolean,
  ) => Promise<void>;
  onChangeSessionAccess: (
    classId: string,
    sessionNumbers: number[],
    locked: boolean,
  ) => Promise<void>;
};
export type Student = DashboardData['students'][number];
export type Result = DashboardData['results'][number];
