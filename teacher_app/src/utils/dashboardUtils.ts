import type {DashboardData} from '../types';
import type {Student,Result} from '../ui/types';
export function average(values: number[]): number | undefined {
  return values.length
    ? Math.round(values.reduce((a, b) => a + b, 0) / values.length)
    : undefined;
}

export function scorePercent(result: Result): number {
  return result.total ? Math.round((result.score / result.total) * 100) : 0;
}

export function dateText(value: string): string {
  const date = new Date(value);
  return Number.isNaN(date.getTime()) ? value : date.toLocaleString();
}

export function latestResult(student: Student, results: Result[]): Result | undefined {
  return results.filter(result => result.activity === 'OWN' && result.total > 0 &&
    result.status === 'graded' && (result.studentId
      ? result.studentId === student.id
      : result.studentName === student.name))
    .sort((a, b) => (b.submittedAt ?? b.syncedAt).localeCompare(a.submittedAt ?? a.syncedAt))[0];
}

export function sessionForTitle(
  title: string,
  data: DashboardData,
): number | undefined {
  return data.lessons.find(lesson =>
    title.toLowerCase().includes(lesson.title.toLowerCase()),
  )?.sessionNumber;
}
