import type {DashboardData} from '../types';
import {scorePercent} from './dashboardUtils';
import {requiredStages, sessionProgress} from './stageProgress';
import {learnersNeedingPractice} from './practice';

export function csvRow(values: unknown[]): string {
  return values.map(value => `"${String(value ?? '').replace(/"/g, '""')}"`).join(',');
}

export function reportCsv(data: DashboardData, type: string, classId?: string,
  sessionNumber?: number, cutoff?: Date): string {
  const students = data.students.filter(s => !classId || s.classId === classId);
  const studentIds = new Set(students.map(s => s.id));
  const sessions = sessionNumber ? [sessionNumber] : Array.from({length: 8}, (_, i) => i + 1);
  const results = data.results.filter(r => r.studentId && studentIds.has(r.studentId) &&
    (!sessionNumber || r.sessionNumber === sessionNumber) &&
    (!cutoff || new Date(r.submittedAt || r.syncedAt) >= cutoff));
  const output: unknown[][] = [];
  if (type === 'Learner Progress Report' || type === 'Session Completion Report') {
    output.push(['Learner ID', 'Learner', 'Class', 'Session', 'BEGIN', 'EVOKE', 'ACTUALIZE', 'CONQUER', 'OWN', 'Progress %', 'Completed']);
    for (const student of students) for (const session of sessions) {
      const events = data.stageCompletions.filter(e => e.studentId === student.id && e.sessionNumber === session &&
        (!cutoff || new Date(e.completedAt) >= cutoff));
      const resetAt = events.filter(e => e.stage === 'reset').reduce((v, e) => e.completedAt > v ? e.completedAt : v, '');
      const stages = requiredStages.map(stage => events.some(e => e.stage === stage && e.completedAt > resetAt));
      const progress = cutoff ? stages.filter(Boolean).length * 20 : sessionProgress(data, student.id, session);
      output.push([student.id, student.name, student.className, session, ...stages.map(v => v ? 'Complete' : 'Incomplete'), progress, progress === 100 ? 'Yes' : 'No']);
    }
  } else if (type === 'Quiz Summary Report') {
    output.push(['Learner ID', 'Learner', 'Class', 'Session', 'Activity', 'Assessment', 'Score', 'Maximum', 'Accuracy %', 'Status', 'Submitted']);
    for (const r of results) output.push([r.studentId, r.studentName,
      students.find(s => s.id === r.studentId)?.className ?? '', r.sessionNumber,
      r.activity, r.quizTitle, r.total > 0 ? r.score : '', r.total > 0 ? r.total : '',
      r.total > 0 ? scorePercent(r) : '', r.status, r.submittedAt || r.syncedAt]);
  } else {
    output.push(['Class', 'Session', 'Enrolled Learners', 'Completed Learners', 'Completion %', 'Graded OWN Attempts', 'Average Accuracy %', 'Learners Needing Practice']);
    for (const cls of data.classes.filter(c => !classId || c.id === classId)) for (const session of sessions) {
      const members = students.filter(s => s.classId === cls.id);
      const attempts = results.filter(r => r.classId === cls.id && r.sessionNumber === session && r.activity === 'OWN' && r.status === 'graded' && r.total > 0);
      const completed = members.filter(s => sessionProgress(data, s.id, session) === 100).length;
      output.push([cls.name, session, members.length, completed,
        members.length ? Math.round(100 * completed / members.length) : '', attempts.length,
        attempts.length ? Math.round(attempts.reduce((sum, r) => sum + scorePercent(r), 0) / attempts.length) : '',
        learnersNeedingPractice(data, members.map(s => s.id), session).length]);
    }
  }
  return output.map(csvRow).join('\r\n');
}
