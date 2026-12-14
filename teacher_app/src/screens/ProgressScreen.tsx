import React from 'react';
import {StyleSheet, Text, View} from 'react-native';
import type {DashboardData} from '../types';
import type {Student} from '../ui/types';
import {Select} from '../components/ui/Dropdown';
import {Panel} from '../components/ui/Panel';
import {Metrics} from '../components/ui/SummaryCard';
import {ProgressBar} from '../components/ui/ProgressBar';
import {Empty} from '../components/ui/EmptyState';
import {Cell, Row, Table} from '../components/ui/DataTable';
import {Bars} from '../components/ui/charts/BarChart';
import {overallProgress, requiredStages, sessionCompletionRate, sessionProgress, stageCompleted} from '../utils/stageProgress';
import {learnersNeedingPractice} from '../utils/practice';
import {colors as C} from '../theme/colors';
import {sharedStyles} from '../theme/sharedStyles';

export function ProgressScreen({data, selected, setSelected, classFilter,
  setClassFilter, classNames, sessionFilter, setSessionFilter, sessionNames}: {
  data: DashboardData;
  selected?: Student;
  setSelected: (v: string) => void;
  progressAverage?: number;
  classFilter: string;
  setClassFilter: (v: string) => void;
  classNames: string[];
  sessionFilter: string;
  setSessionFilter: (v: string) => void;
  sessionNames: string[];
  sessionScores: Array<number | undefined>;
  sessionCompletionRates: Array<number | undefined>;
}) {
  const filtered = data.students.filter(s => classFilter === 'All Classes' || s.className === classFilter);
  const selectedSession = Number(/^Session ([1-8])$/.exec(sessionFilter)?.[1] ?? 0);
  const progress = (id: string) => selectedSession ? sessionProgress(data, id, selectedSession) : overallProgress(data, id);
  const complete = filtered.filter(s => progress(s.id) === 100).length;
  const inProgress = filtered.filter(s => progress(s.id) > 0 && progress(s.id) < 100).length;
  const average = filtered.length ? Math.round(filtered.reduce((sum, s) => sum + progress(s.id), 0) / filtered.length) : undefined;
  const completionRates = Array.from({length: 8}, (_, index) => sessionCompletionRate(data, filtered.map(s => s.id), index + 1));

  return <View style={S.pageBody}>
    <View style={S.controls}>
      <Text style={S.controlLabel}>Class</Text>
      <Select value={classFilter} options={classNames} onChange={setClassFilter} width={260} />
      <Text style={S.controlLabel}>Session</Text>
      <Select value={sessionFilter} options={sessionNames} onChange={setSessionFilter} width={220} />
    </View>
    <Metrics items={[
      {icon: '', value: average === undefined ? '—' : `${average}%`, label: 'Average Progress'},
      {icon: '', value: complete, label: 'Completed Learners'},
      {icon: '', value: inProgress, label: 'In-Progress Learners'},
      {icon: '', value: learnersNeedingPractice(data, filtered.map(s => s.id), selectedSession || undefined).length, label: 'Need Practice (latest quiz <70%)'},
    ]} />
    <View style={S.twoColumns}>
      <Panel title="Student Progress" style={S.wideColumn}>
        <Table headers={[
          ['#', 0.3], ['Learner Name', 1.6], ['Progress', 1.5], ['Status', 1], ['Latest Quiz', 0.8],
        ]}>
          {filtered.slice(0, 12).map((student, index) => {
            const value = progress(student.id);
            const latest = data.results.filter(result => result.studentId === student.id &&
              result.activity === 'OWN' && result.total > 0 && result.status === 'graded' &&
              (!selectedSession || result.sessionNumber === selectedSession))
              .sort((a, b) => (b.submittedAt ?? b.syncedAt).localeCompare(a.submittedAt ?? a.syncedAt))[0];
            return <Row key={student.id} selected={selected?.id === student.id} onPress={() => setSelected(student.id)}>
              <Cell text={String(index + 1)} flex={0.3} />
              <Cell text={student.name} flex={1.6} bold />
              <View style={S.progressCell15}>
                <ProgressBar value={value} /><Text style={S.smallText}>{value}%</Text>
              </View>
              <Cell text={value === 100 ? 'Completed' : value === 0 ? 'Not started' : 'In progress'}
                flex={1} color={value === 100 ? C.success : C.blue} />
              <Cell text={latest ? `${latest.score}/${latest.total}` : '—'} flex={0.8} />
            </Row>;
          })}
        </Table>
        {!filtered.length && <Empty text="No learners are available for this class." />}
      </Panel>
      <View style={S.narrowColumn}>
        <Panel title="Session Completion Trends">
          <Bars values={completionRates} emptyText="No enrolled learners are available." />
          <Text style={S.muted}>Learners completing all five stages / enrolled learners.</Text>
        </Panel>
        <Panel title="Class Learning by Session">
          <Text style={S.muted}>{selectedSession ? `Session ${selectedSession}: completed stages out of five.` :
            'Select a session to view individual stage completion.'}</Text>
          {selectedSession > 0 && filtered.slice(0, 5).map(student => {
            const value = sessionProgress(data, student.id, selectedSession);
            return <View key={student.id} style={S.learningRow}>
              <Text style={S.learningName} numberOfLines={1}>{student.name}</Text>
              <ProgressBar value={value} />
              <Text style={S.smallBold}>{value}%</Text>
            </View>;
          })}
        </Panel>
        {selected && selectedSession > 0 && <Panel title={`${selected.name} · Session ${selectedSession} Activities`}>
          {requiredStages.map(stage => <View key={stage} style={S.learningRow}>
            <Text style={S.learningName}>{stage.toUpperCase()}</Text>
            <Text style={S.smallBold}>{stageCompleted(data, selected.id, selectedSession, stage) ? 'Complete' : 'Incomplete'}</Text>
          </View>)}
        </Panel>}
      </View>
    </View>
  </View>;
}

const localStyles = StyleSheet.create({
  progressCell15: {flex: 1.5, flexDirection: 'row', alignItems: 'center', gap: 6},
});
const S = {...sharedStyles, ...localStyles};
