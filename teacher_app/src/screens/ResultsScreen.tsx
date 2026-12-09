import React, {useState} from 'react';
import {StyleSheet,Text,TextInput,View} from 'react-native';
import type {DashboardData} from '../types';
import type {Result} from '../ui/types';
import {Button} from '../components/ui/Button';
import {Select} from '../components/ui/Dropdown';
import {Panel} from '../components/ui/Panel';
import {Metrics} from '../components/ui/SummaryCard';
import {Empty} from '../components/ui/EmptyState';
import {Pagination} from '../components/ui/Pagination';
import {Cell} from '../components/ui/DataTable';
import {Table} from '../components/ui/DataTable';
import {Row} from '../components/ui/DataTable';
import {Donut} from '../components/ui/charts/DoughnutChart';
import {average,scorePercent,dateText,sessionForTitle} from '../utils/dashboardUtils';
import {colors as C} from '../theme/colors';
import {sharedStyles} from '../theme/sharedStyles';

export function ResultsScreen({
  data,
  selected,
  setSelected,
  classFilter,
  setClassFilter,
  classNames,
  sessionFilter,
  setSessionFilter,
  sessionNames,
}: {
  data: DashboardData;
  selected?: Result;
  setSelected: (v: string) => void;
  accuracyAverage?: number;
  classFilter: string;
  setClassFilter: (v: string) => void;
  classNames: string[];
  sessionFilter: string;
  setSessionFilter: (v: string) => void;
  sessionNames: string[];
}) {
  const [learnerQuery, setLearnerQuery] = useState('');
  const [dateFilter, setDateFilter] = useState('All Dates');
  const [page, setPage] = useState(0);
  const [rowsPerPage, setRowsPerPage] = useState(10);
  const startOfToday = new Date();
  startOfToday.setHours(0, 0, 0, 0);
  const cutoff = new Date(startOfToday);
  cutoff.setDate(cutoff.getDate() - (dateFilter === 'Last 7 Days' ? 6 : 29));
  const classId = data.classes.find(c => c.name === classFilter)?.id;
  const filtered = data.results.filter(
    r =>
      (classFilter === 'All Classes' ||
        (r.classId ? r.classId === classId : data.students.some(
          s => s.name === r.studentName && s.className === classFilter))) &&
      (sessionFilter === 'All Sessions' ||
        (r.sessionNumber ?? sessionForTitle(r.quizTitle, data)) ===
          Number(sessionFilter.replace('Session ', ''))) &&
      [r.studentName, r.studentId ?? ''].some(value =>
        value.toLowerCase().includes(learnerQuery.trim().toLowerCase())) &&
      (dateFilter === 'All Dates' ||
        new Date(r.submittedAt || r.syncedAt).getTime() >= cutoff.getTime()),
  );
  const pageCount = Math.max(1, Math.ceil(filtered.length / rowsPerPage));
  const safePage = Math.min(page, pageCount - 1);
  const visible = filtered.slice(safePage * rowsPerPage, (safePage + 1) * rowsPerPage);
  const activeSelected = filtered.find(r => r.id === selected?.id) ?? filtered[0];
  const student = data.students.find(s => s.id === activeSelected?.studentId ||
    (!activeSelected?.studentId && s.name === activeSelected?.studentName));
  const evaluated = filtered.filter(r => r.status === 'graded' && r.total > 0);
  const pendingChecks = filtered.filter(r => r.status !== 'graded').length;
  const classAverage = average(evaluated.filter(r => r.activity !== 'CONQUER').map(scorePercent));
  return (
    <View style={S.pageBody}>
      <View style={S.controls}>
        <Text style={S.controlLabel}>Filters:</Text>
        <Select
          value={classFilter}
          options={classNames}
          onChange={value => {setClassFilter(value); setPage(0);}}
          width={220}
        />
        <Select
          value={sessionFilter}
          options={sessionNames}
          onChange={value => {setSessionFilter(value); setPage(0);}}
          width={170}
        />
        <TextInput value={learnerQuery} onChangeText={value => {setLearnerQuery(value); setPage(0);}}
          placeholder="Learner name or ID" accessibilityLabel="Filter results by learner"
          style={S.learnerFilter} />
        <Select value={dateFilter} options={['All Dates', 'Last 7 Days', 'Last 30 Days']}
          onChange={value => {setDateFilter(value); setPage(0);}} width={150} />
      </View>
      <Metrics
        items={[
          { icon: '☑', value: filtered.length, label: 'Total Submissions' },
          { icon: '✓', value: evaluated.length, label: 'Evaluated Results' },
          { icon: '◷', value: pendingChecks, label: 'Pending Checks' },
          {
            icon: '◎',
            value: classAverage === undefined ? 'N/A' : `${classAverage}%`,
            label: 'Class Average',
          },
        ]}
      />
      <View style={S.twoColumns}>
        <Panel
          title="Results List"
          style={S.wideColumn}
          action={
            <Text style={S.muted}>
              Displaying {filtered.length} cached attempts
            </Text>
          }
        >
          <Table
            headers={[
              ['#', 0.3],
              ['Learner Name', 1.3],
              ['Activity', 1.3],
              ['Score', 0.6],
              ['Accuracy', 0.7],
              ['Submitted', 1.2],
              ['Status', 0.8],
              ['Action', 0.5],
            ]}
          >
            {visible.map((r, i) => (
              <Row
                key={r.id}
                selected={activeSelected?.id === r.id}
                onPress={() => setSelected(r.id)}
              >
                <Cell text={String(safePage * rowsPerPage + i + 1)} flex={0.3} />
                <Cell text={r.studentName} flex={1.3} bold />
                <Cell text={r.quizTitle} flex={1.3} />
                <Cell text={r.total > 0 ? `${r.score}/${r.total}` :
                  r.activity === 'CONQUER' ? `${r.score} pts` : 'N/A'} flex={0.6} />
                <Cell text={r.total > 0 ? `${scorePercent(r)}%` : 'N/A'} flex={0.7} />
                <Cell text={dateText(r.submittedAt || r.syncedAt)} flex={1.2} />
                <Cell text={r.status === 'graded' ? 'Evaluated' : 'Pending'} flex={0.8}
                  color={r.status === 'graded' ? C.success : C.warning} />
                <Cell text="View" flex={0.5} color={C.blue} />
              </Row>
            ))}
          </Table>
          {!filtered.length && (
            <Empty text="No synced submissions for this class." />
          )}
          <Pagination total={filtered.length} page={safePage} pageCount={pageCount}
            rowsPerPage={rowsPerPage} onPageChange={setPage}
            onRowsPerPageChange={value => {setRowsPerPage(value); setPage(0);}} />
        </Panel>
        <Panel title="Learner Result Breakdown" style={S.narrowColumn}>
          {activeSelected ? (
            <>
              <View style={S.detailHero}>
                <Text style={S.profileName}>{activeSelected.studentName}</Text>
                <Text style={S.muted}>
                  {student?.className ?? 'Class not available'}
                </Text>
                <Text style={S.muted}>
                  Submitted: {dateText(activeSelected.submittedAt || activeSelected.syncedAt)}
                </Text>
              </View>
              <View style={S.donutRow}>
                <Donut value={activeSelected.total > 0 ? scorePercent(activeSelected) : 0} label="Accuracy" />
                <View style={S.legend}>
                  <Text style={S.profileName}>
                    {activeSelected.total > 0 ? `${activeSelected.score} / ${activeSelected.total}` :
                      activeSelected.activity === 'CONQUER' ? `${activeSelected.score} points` : 'N/A'}
                  </Text>
                  <Text style={S.muted}>{activeSelected.quizTitle}</Text>
                </View>
              </View>
              <Text style={S.muted}>
                Item categories are not present in the synced result records.
              </Text>
              <View style={S.inline}>
                <Button label="View Details" disabled />
                <Button label="Export" disabled />
                <Button label="Recheck" disabled />
              </View>
            </>
          ) : (
            <Empty text="Select a result to view its score." />
          )}
        </Panel>
      </View>
    </View>
  );
}

const S = {...sharedStyles,...StyleSheet.create({
  pageBody: sharedStyles.pageBody,
  learnerFilter: {minWidth: 170, borderWidth: 1, borderColor: C.border, borderRadius: 8, paddingHorizontal: 10},
})};

