import {navIcons} from './assets';
export const NAV = [
  ['Overview', navIcons[0]],
  ['Students', navIcons[1]],
  ['Classes', navIcons[2]],
  ['Lessons / Sessions', navIcons[3]],
  ['Quizzes', navIcons[4]],
  ['Results', navIcons[5]],
  ['Progress', navIcons[6]],
  ['Reports', navIcons[7]],
  ['Settings', navIcons[8]]
] as const;
export const descriptions: Record<(typeof NAV)[number][0], string> = {
  Overview: 'Manage classes, lessons, assessments, and learner progress',
  Students: 'Manage learner records, profiles, and learning progress',
  Classes: 'Organize sections and learner groups for teaching and tracking',
  'Lessons / Sessions': 'Manage learning sessions and learner access',
  Quizzes: 'Review assessments and measure student learning',
  Results: 'View learner quiz outcomes and assessment records',
  Progress: 'Monitor learner achievement across sessions 1 to 8',
  Reports: 'Review summaries and analytics for classes and learners',
  Settings: 'Manage your account, sync, and application preferences',
};
