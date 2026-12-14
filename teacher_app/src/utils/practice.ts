import type {DashboardData} from '../types';

// Count learners whose latest graded OWN attempt in the selected session scored below 70%.
export function learnersNeedingPractice(data: DashboardData, studentIds: string[], sessionNumber?: number): string[] {
  return studentIds.filter(studentId => {
    const latest = data.results.filter(result => result.studentId === studentId &&
      result.activity === 'OWN' && result.status === 'graded' && result.total > 0 &&
      (!sessionNumber || result.sessionNumber === sessionNumber))
      .sort((a, b) => (b.submittedAt || b.syncedAt).localeCompare(a.submittedAt || a.syncedAt))[0];
    return !!latest && latest.score / latest.total < 0.7;
  });
}
