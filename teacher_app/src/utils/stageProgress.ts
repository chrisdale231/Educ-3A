import type {DashboardData} from '../types';

export const requiredStages = ['begin', 'evoke', 'actualize', 'conquer', 'own'] as const;

export function stageCompleted(data: DashboardData, studentId: string,
  sessionNumber: number, stage: typeof requiredStages[number]): boolean {
  const events = data.stageCompletions.filter(event => event.studentId === studentId &&
    event.sessionNumber === sessionNumber);
  const resetAt = events.filter(event => event.stage === 'reset')
    .reduce((latest, event) => event.completedAt > latest ? event.completedAt : latest, '');
  return events.some(event => event.stage === stage && event.completedAt > resetAt);
}

export function completedStages(data: DashboardData, studentId: string, sessionNumber: number): number {
  const events = data.stageCompletions.filter(event => event.studentId === studentId &&
    event.sessionNumber === sessionNumber);
  const resetAt = events.filter(event => event.stage === 'reset')
    .reduce((latest, event) => event.completedAt > latest ? event.completedAt : latest, '');
  return new Set(events
    .filter(event => event.studentId === studentId && event.sessionNumber === sessionNumber &&
      event.completedAt > resetAt && requiredStages.includes(event.stage as typeof requiredStages[number]))
    .map(event => event.stage)).size;
}

export function sessionProgress(data: DashboardData, studentId: string, sessionNumber: number): number {
  return completedStages(data, studentId, sessionNumber) * 20;
}

export function overallProgress(data: DashboardData, studentId: string): number {
  return Math.round(Array.from({length: 8}, (_, i) => completedStages(data, studentId, i + 1))
    .reduce((sum, count) => sum + count, 0) * 100 / 40);
}

export function sessionCompletionRate(data: DashboardData, studentIds: string[], sessionNumber: number): number | undefined {
  if (!studentIds.length) return undefined;
  return Math.round(studentIds.filter(id => completedStages(data, id, sessionNumber) === 5).length * 100 / studentIds.length);
}
