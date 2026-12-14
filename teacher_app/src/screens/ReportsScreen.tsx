import React, {useState} from 'react';
import {Pressable, StyleSheet, Text, View} from 'react-native';
import {DownloadDirectoryPath, writeFile} from '@dr.pogodin/react-native-fs';
import type {DashboardData} from '../types';
import {Button} from '../components/ui/Button';
import {Select} from '../components/ui/Dropdown';
import {Panel} from '../components/ui/Panel';
import {Metrics} from '../components/ui/SummaryCard';
import {ProgressBar} from '../components/ui/ProgressBar';
import {Empty} from '../components/ui/EmptyState';
import {Bars} from '../components/ui/charts/BarChart';
import {InfoLine} from '../components/ui/InfoLine';
import {average, scorePercent} from '../utils/dashboardUtils';
import {sessionCompletionRate, sessionProgress} from '../utils/stageProgress';
import {learnersNeedingPractice} from '../utils/practice';
import {reportCsv} from '../utils/reports';
import {colors as C} from '../theme/colors';
import {sharedStyles} from '../theme/sharedStyles';

const reportTypes = [
  'Class Performance Report', 'Learner Progress Report',
  'Quiz Summary Report', 'Session Completion Report',
];

export function ReportsScreen({data, type, setType, classFilter, setClassFilter,
  classNames, sessionFilter, setSessionFilter, sessionNames}: {
  data: DashboardData;
  type: string;
  setType: (value: string) => void;
  classFilter: string;
  setClassFilter: (value: string) => void;
  classNames: string[];
  sessionFilter: string;
  setSessionFilter: (value: string) => void;
  sessionNames: string[];
  accuracyAverage?: number;
  progressAverage?: number;
  sessionScores: Array<number | undefined>;
}) {
  const [dateFilter, setDateFilter] = useState('All Dates');
  const [generated, setGenerated] = useState<string[]>([]);
  const [reportMessage, setReportMessage] = useState<string>();
  const [generating, setGenerating] = useState(false);
  const classId = data.classes.find(item => item.name === classFilter)?.id;
  const sessionNumber = Number(/^Session ([1-8])$/.exec(sessionFilter)?.[1] ?? 0);
  const cutoff = new Date();
  cutoff.setHours(0, 0, 0, 0);
  cutoff.setDate(cutoff.getDate() - (dateFilter === 'Last 7 Days' ? 6 : 29));
  const students = data.students.filter(student => classFilter === 'All Classes' ||
    student.className === classFilter);
  const results = data.results.filter(result =>
    (classFilter === 'All Classes' || result.classId === classId) &&
    (!sessionNumber || result.sessionNumber === sessionNumber) &&
    (dateFilter === 'All Dates' ||
      new Date(result.submittedAt || result.syncedAt).getTime() >= cutoff.getTime()));
  const validQuizResults = results.filter(result => result.activity === 'OWN' &&
    result.total > 0 && result.status === 'graded');
  const scores = validQuizResults.map(scorePercent);
  const accuracy = average(scores);
  const progress = average(students.map(student => sessionNumber
    ? sessionProgress(data, student.id, sessionNumber) : student.completion));
  const lessons = data.lessons.filter(lesson =>
    (classFilter === 'All Classes' || lesson.classId === classId) &&
    (!sessionNumber || lesson.sessionNumber === sessionNumber));
  const quizzes = data.quizzes.filter(quiz =>
    (classFilter === 'All Classes' || quiz.classId === classId) &&
    (!sessionNumber || quiz.sessionNumber === sessionNumber));
  const chart = Array.from({length: 8}, (_, index) => average(validQuizResults
    .filter(result => result.sessionNumber === index + 1).map(scorePercent)));
  const completion = Array.from({length: 8}, (_, index) =>
    sessionNumber && sessionNumber !== index + 1 ? undefined : sessionCompletionRate(
      data, students.map(student => student.id), index + 1));
  const generate = async () => {
    if (!DownloadDirectoryPath) {
      setReportMessage('The Windows Downloads folder is unavailable.');
      return;
    }
    setGenerating(true);
    try {
      const fileName = `BEACON-${type.replace(/\s+/g, '-')}-${new Date().toISOString().replace(/[:.]/g, '-')}.csv`;
      const path = `${DownloadDirectoryPath}\\${fileName}`;
      await writeFile(path, reportCsv(data, type, classId, sessionNumber || undefined,
        dateFilter === 'All Dates' ? undefined : cutoff), 'utf8');
      setGenerated(previous => [path, ...previous]);
      setReportMessage(`Saved report to ${path}`);
    } catch (error) {
      setReportMessage(`Report generation failed: ${String(error)}`);
    } finally {
      setGenerating(false);
    }
  };

  return <View style={S.pageBody}>
    <View style={S.controls}>
      <Text style={S.controlLabel}>Report Type</Text>
      <Select value={type} options={reportTypes} onChange={setType} width={225} />
      <Text style={S.controlLabel}>Class</Text>
      <Select value={classFilter} options={classNames} onChange={setClassFilter} width={195} />
      <Text style={S.controlLabel}>Session</Text>
      <Select value={sessionFilter} options={sessionNames} onChange={setSessionFilter} width={155} />
      <Text style={S.controlLabel}>Date Range</Text>
      <Select value={dateFilter} options={['All Dates', 'Last 7 Days', 'Last 30 Days']}
        onChange={setDateFilter} width={150} />
      <Button label={generating ? 'Generating…' : 'Generate Report'} onPress={generate} disabled={generating} />
    </View>
    {reportMessage ? <Text style={S.muted}>{reportMessage}</Text> : null}
    <Metrics items={[
      {icon: '', value: reportTypes.length, label: 'Available Report Types'},
      {icon: '', value: generated.length, label: 'Generated This Run'},
      {icon: '', value: learnersNeedingPractice(data, students.map(st => st.id), sessionNumber || undefined).length, label: 'Need Practice (latest quiz <70%)'},
      {icon: '', value: accuracy === undefined ? '—' : `${accuracy}%`, label: 'Class Quiz Average'},
    ]} />
    <View style={S.twoColumns}>
      <View style={S.wideColumn}>
        <Panel title="Report Options">
          <View style={S.reportOptions}>
            {reportTypes.map(option => <Pressable key={option} onPress={() => setType(option)}
              style={[S.reportOption, type === option && S.reportOptionActive]}>
              <View style={S.flexOne}>
                <Text style={S.cardTitle}>{option}</Text>
                <Text style={S.muted}>{option === reportTypes[0] ? 'Evaluated quiz scores by session' :
                  option === reportTypes[1] ? 'Learner stage completion and progress' :
                  option === reportTypes[2] ? 'Published quizzes and evaluated attempts' :
                  'Learners completing all five stages in each session'}</Text>
              </View>
              <Text style={S.selectArrow}>›</Text>
            </Pressable>)}
          </View>
        </Panel>
        <Panel title="Recent Generated Reports">
          {generated.length ? generated.map(path => <Text key={path} style={S.muted}>{path}</Text>) :
            <Empty text="No report files have been generated in this run." />}
        </Panel>
      </View>
      <Panel title="Report Preview" style={S.narrowColumn}>
        <Text style={S.sectionLead}>{type}</Text>
        {type === reportTypes[0] ? <Bars values={chart}
          emptyText="No evaluated quiz results in this scope." /> :
        type === reportTypes[1] ? <View>{students.slice(0, 6).map(student =>
          <View key={student.id} style={S.learningRow}>
            <Text style={S.learningName} numberOfLines={1}>{student.name}</Text>
            <ProgressBar value={sessionNumber ? sessionProgress(data, student.id, sessionNumber) : student.completion} />
            <Text style={S.smallBold}>{sessionNumber
              ? sessionProgress(data, student.id, sessionNumber) : student.completion}%</Text>
          </View>)}</View> :
        type === reportTypes[2] ? <View>{quizzes.slice(0, 6).map(quiz => {
          const attempts = validQuizResults.filter(result => result.quizId === quiz.id);
          const quizAverage = average(attempts.map(scorePercent));
          return <InfoLine key={quiz.id} label={quiz.title}
            value={`${attempts.length} attempts · ${quizAverage === undefined ? 'No scores' : `${quizAverage}% average`}`} />;
        })}</View> :
        <Bars values={completion} emptyText="No enrolled learners in this scope." />}
        <Text style={S.panelTitle}>Report Snapshot</Text>
        <InfoLine label="Class" value={classFilter} />
        <InfoLine label="Session" value={sessionFilter} />
        <InfoLine label="Date Range" value={dateFilter} />
        <InfoLine label="Learners" value={String(students.length)} />
        <InfoLine label="Evaluated Quiz Attempts" value={String(validQuizResults.length)} />
        <InfoLine label="Class Quiz Average" value={accuracy === undefined ? '—' : `${accuracy}%`} />
        <InfoLine label={sessionNumber ? 'Average Session Progress' : 'Average Overall Progress'}
          value={progress === undefined ? '—' : `${progress}%`} />
        <InfoLine label="Highest Score" value={scores.length ? `${Math.max(...scores)}%` : '—'} />
        <InfoLine label="Lowest Score" value={scores.length ? `${Math.min(...scores)}%` : '—'} />
        <InfoLine label="Published Lessons" value={String(lessons.filter(lesson => lesson.published).length)} />
      </Panel>
    </View>
  </View>;
}

const localStyles = StyleSheet.create({
  reportOptions: {flexDirection: 'row', flexWrap: 'wrap', gap: 10},
  reportOption: {width: '49%', flexDirection: 'row', alignItems: 'center',
    minHeight: 82, borderWidth: 1, borderColor: C.border,
    borderRadius: 12, padding: 10},
  reportOptionActive: {borderColor: C.blue, backgroundColor: C.light},
});
const S = {...sharedStyles, ...localStyles};
