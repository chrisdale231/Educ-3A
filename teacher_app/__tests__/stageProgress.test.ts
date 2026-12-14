import {completedStages, overallProgress, sessionCompletionRate, sessionProgress} from '../src/utils/stageProgress';
import type {DashboardData} from '../src/types';

const empty: DashboardData = {
  classes: [], students: [], lessons: [], sessionAccess: [], quizzes: [], results: [],
  stageCompletions: [],
  activityRecords: [],
};

test('a repeated stage counts once and a completed session has five distinct stages', () => {
  const stages = ['begin', 'begin', 'evoke', 'actualize', 'conquer', 'own'];
  const data: DashboardData = {...empty, stageCompletions: stages.map((stage, index) => ({
    id: String(index), studentId: 'learner-1', classId: 'class-1',
    sessionNumber: 2, stage, completedAt: '2026-12-08T00:00:00Z',
  }))};
  expect(completedStages(data, 'learner-1', 2)).toBe(5);
  expect(sessionProgress(data, 'learner-1', 2)).toBe(100);
  expect(overallProgress(data, 'learner-1')).toBe(13);
  expect(sessionCompletionRate(data, ['learner-1', 'learner-2'], 2)).toBe(50);
  expect(sessionCompletionRate(data, [], 2)).toBeUndefined();
});

test('assessment scores do not imply stage completion', () => {
  const data: DashboardData = {...empty, results: [{
    id: 'result-1', studentId: 'learner-1', studentName: 'Learner', quizTitle: 'Quiz',
    score: 10, total: 10, syncedAt: '2026-12-08T00:00:00Z',
  }]};
  expect(sessionProgress(data, 'learner-1', 1)).toBe(0);
});

test('a reset clears stage completion without deleting historical events', () => {
  const data: DashboardData = {...empty, stageCompletions: [
    {id: 'old', studentId: 'learner-1', classId: 'class-1', sessionNumber: 2,
      stage: 'begin', completedAt: '2026-12-01T00:00:00Z'},
    {id: 'reset', studentId: 'learner-1', classId: 'class-1', sessionNumber: 2,
      stage: 'reset', completedAt: '2026-12-02T00:00:00Z'},
    {id: 'new', studentId: 'learner-1', classId: 'class-1', sessionNumber: 2,
      stage: 'evoke', completedAt: '2026-12-03T00:00:00Z'},
  ]};
  expect(completedStages(data, 'learner-1', 2)).toBe(1);
  expect(sessionProgress(data, 'learner-1', 2)).toBe(20);
});
