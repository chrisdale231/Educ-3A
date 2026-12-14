import {scorePercent} from '../utils/dashboardUtils';
import React from 'react';
import {StyleSheet,Text,View} from 'react-native';
import type {DashboardData} from '../types';
import type {TeacherInterfaceProps as Props,Page} from '../ui/types';
import {Button} from '../components/ui/Button';
import {Select} from '../components/ui/Dropdown';
import {Search} from '../components/ui/SearchInput';
import {Panel} from '../components/ui/Panel';
import {Metrics} from '../components/ui/SummaryCard';
import {Empty} from '../components/ui/EmptyState';
import {Cell} from '../components/ui/DataTable';
import {Table} from '../components/ui/DataTable';
import {Row} from '../components/ui/DataTable';
import {Donut} from '../components/ui/charts/DoughnutChart';
import {InfoLine} from '../components/ui/InfoLine';
import {average} from '../utils/dashboardUtils';
import {colors as C} from '../theme/colors';
import {sharedStyles} from '../theme/sharedStyles';

export function QuizzesScreen({
  data,
  query,
  setQuery,
  selected,
  setSelected,
  sessionFilter,
  setSessionFilter,
  statusFilter,
  setStatusFilter,
  sessionNames,
  accuracyAverage,
  onToggle,
  onNavigate,
}: {
  data: DashboardData;
  query: string;
  setQuery: (v: string) => void;
  selected?: DashboardData['quizzes'][number];
  setSelected: (v: string) => void;
  sessionFilter: string;
  setSessionFilter: (v: string) => void;
  statusFilter: string;
  setStatusFilter: (v: string) => void;
  sessionNames: string[];
  accuracyAverage?: number;
  onToggle: Props['onTogglePublished'];
  onNavigate: (v: Page) => void;
}) {
  const filtered = data.quizzes.filter(
    q =>
      q.title.toLowerCase().includes(query.toLowerCase()) &&
      (statusFilter === 'All Statuses' ||
        (statusFilter === 'Published' ? q.published : !q.published)) &&
      (sessionFilter === 'All Sessions' ||
        q.sessionNumber ===
          Number(sessionFilter.replace('Session ', ''))),
  );
  const selectedResults = selected
    ? data.results.filter(r => r.quizId === selected.id && r.total > 0 && r.status === 'graded')
    : [];
  const selectedAccuracy = average(selectedResults.map(scorePercent));
  const session4Own = data.results.filter(result => result.sessionNumber === 4 &&
    result.activity === 'OWN' && result.total > 0 && result.status === 'graded');
  return (
    <View style={S.pageBody}>
      <View style={S.controls}>
        <Search
          value={query}
          onChange={setQuery}
          placeholder="Search quizzes by title or keyword…"
        />
        <Select
          value={sessionFilter}
          options={sessionNames}
          onChange={setSessionFilter}
          width={165}
        />
        <Select
          value={statusFilter}
          options={['All Statuses', 'Published', 'Draft']}
          onChange={setStatusFilter}
          width={150}
        />
        <Button label="＋ Create Quiz" disabled />
      </View>
      <Metrics
        items={[
          { icon: '▰', value: data.quizzes.length, label: 'Total Quizzes' },
          {
            icon: '✓',
            value: data.quizzes.filter(q => q.published).length,
            label: 'Published Quizzes',
          },
          { icon: '☑', value: '—', label: 'Pending Review · not tracked' },
          {
            icon: '◎',
            value: accuracyAverage === undefined ? '—' : `${accuracyAverage}%`,
            label: 'Average Score',
          },
        ]}
      />
      <View style={S.twoColumns}>
        <View style={S.wideColumn}>
        <Panel
          title="Quiz List"
          action={<Text style={S.countBadge}>{filtered.length} Quizzes</Text>}
        >
          <Table
            headers={[
              ['#', 0.3],
              ['Quiz Title', 2],
              ['Session', 0.7],
              ['Items', 0.5],
              ['Pass', 0.6],
              ['Status', 1],
              ['Actions', 0.7],
            ]}
          >
            {filtered.map((q, i) => (
              <Row
                key={q.id}
                selected={selected?.id === q.id}
                onPress={() => setSelected(q.id)}
              >
                <Cell text={String(i + 1)} flex={0.3} />
                <Cell text={q.title} flex={2} bold />
                <Cell text={`S${q.sessionNumber}`} flex={0.7} />
                <Cell text={q.itemCount === undefined ? '—' : String(q.itemCount)} flex={0.5} />
                <Cell text={`${q.passingScore} pts`} flex={0.6} />
                <Cell
                  text={q.published ? 'Published' : 'Draft'}
                  flex={1}
                  color={q.published ? C.success : C.muted}
                />
                <Cell text="View ›" flex={0.7} color={C.blue} />
              </Row>
            ))}
          </Table>
          {!filtered.length && (
            <Empty text="No quizzes match the current filters." />
          )}
        </Panel>
        <Panel title="Session 4 OWN · Mass, Volume & Density Assessment">
          <Text style={S.muted}>Ten questions in the learner app. Showing only synchronized, graded attempts.</Text>
          <Table headers={[["Learner", 1.6], ["Score", 0.7], ["Accuracy", 0.8], ["Submitted", 1.3]]}>
            {session4Own.slice(0, 12).map(result => <Row key={result.id} onPress={() => onNavigate('Results')}>
              <Cell text={result.studentName} flex={1.6} bold />
              <Cell text={`${result.score}/${result.total}`} flex={0.7} />
              <Cell text={`${scorePercent(result)}%`} flex={0.8} />
              <Cell text={result.submittedAt ?? result.syncedAt} flex={1.3} />
            </Row>)}
          </Table>
          {!session4Own.length && <Empty text="No synchronized Session 4 OWN attempts yet." />}
        </Panel>
        </View>
        <Panel title="Quiz Details" style={S.narrowColumn}>
          {selected ? (
            <>
              <View style={S.detailHero}>
                <Text style={S.profileName}>{selected.title}</Text>
                <Text style={S.muted}>
                  {selected.published ? 'Published' : 'Draft'}
                </Text>
              </View>
              <InfoLine
                label="Passing Score"
                value={`${selected.passingScore} points`}
              />
              <InfoLine label="Session" value={`Session ${selected.sessionNumber}`} />
              <InfoLine label="Question Count" value={selected.itemCount === undefined ?
                'Unavailable' : String(selected.itemCount)} />
              <InfoLine
                label="Synced Submissions"
                value={String(selectedResults.length)}
              />
              <InfoLine
                label="Latest Class Accuracy"
                value={
                  selectedAccuracy === undefined ? '—' : `${selectedAccuracy}%`
                }
              />
              <View style={S.donutRow}>
                <Donut value={selectedAccuracy ?? 0} label="Accuracy" />
                <Text style={[S.muted, S.flexOne]}>
                  Based on synced results for this quiz.
                </Text>
              </View>
              <View style={S.inline}>
                <Button
                  label={selected.published ? 'Unpublish Metadata' : 'Publish Metadata'}
                  onPress={() =>
                    onToggle('quizzes', selected.id, !selected.published)
                  }
                  primary
                />
                <Button
                  label="View Results"
                  onPress={() => onNavigate('Results')}
                />
                <Button label="Edit" disabled />
                <Button label="Preview" disabled />
              </View>
              <Text style={S.muted}>Built-in Flutter quiz content is packaged with the learner app. Metadata publishing does not change those questions.</Text>
            </>
          ) : (
            <Empty text="No quiz is available." />
          )}
        </Panel>
      </View>
    </View>
  );
}

const S = {...sharedStyles,...StyleSheet.create({pageBody:sharedStyles.pageBody})};

