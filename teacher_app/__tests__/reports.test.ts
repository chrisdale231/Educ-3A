import type {DashboardData} from '../src/types';
import {reportCsv} from '../src/utils/reports';
import {learnersNeedingPractice} from '../src/utils/practice';

const data: DashboardData = {
  classes: [{id: 'class-1', name: 'Grade 11 A', gradeLevel: '11', studentCount: 1}],
  students: [{id: 'student-1', classId: 'class-1', name: 'Sample, Learner',
    className: 'Grade 11 A', completion: 0, gradeLevel: '11', section: 'A',
    gender: '', registeredAt: ''}],
  lessons: [], sessionAccess: [], quizzes: [], activityRecords: [],
  results: [{id: 'r1', studentId: 'student-1', classId: 'class-1', sessionNumber: 4,
    activity: 'OWN', studentName: 'Sample, Learner', quizTitle: 'Density', score: 6,
    total: 10, status: 'graded', submittedAt: '2026-12-10T00:00:00Z', syncedAt: '2026-12-10T00:00:00Z'}],
  stageCompletions: ['begin', 'evoke', 'actualize', 'conquer'].map((stage, index) => ({
    id: String(index), studentId: 'student-1', classId: 'class-1', sessionNumber: 4,
    stage, completedAt: '2026-12-10T00:00:00Z',
  })),
};

test('reports use cached scores and five-stage completion, with CSV quoting', () => {
  const progress = reportCsv(data, 'Learner Progress Report', 'class-1', 4);
  expect(progress).toContain('"Sample, Learner"');
  expect(progress).toContain('"80"');
  expect(progress).toContain('"Incomplete"');
  const quiz = reportCsv(data, 'Quiz Summary Report', 'class-1', 4);
  expect(quiz).toContain('"6","10","60"');
  expect(learnersNeedingPractice(data, ['student-1'], 4)).toEqual(['student-1']);
});
