import React from 'react';
import {StyleSheet,Text,View} from 'react-native';

import type {TeacherInterfaceProps as Props,Page} from '../ui/types';
import {Button} from '../components/ui/Button';
import {Panel} from '../components/ui/Panel';
import {Metrics} from '../components/ui/SummaryCard';
import {ProgressBar} from '../components/ui/ProgressBar';
import {Empty} from '../components/ui/EmptyState';
import {Cell} from '../components/ui/DataTable';
import {Table} from '../components/ui/DataTable';
import {Row} from '../components/ui/DataTable';
import {Donut} from '../components/ui/charts/DoughnutChart';
import {Bars} from '../components/ui/charts/BarChart';
import {dateText} from '../utils/dashboardUtils';
import {sharedStyles} from '../theme/sharedStyles';

export function DashboardScreen({
  data,
  progressAverage,
  accuracyAverage,
  sessionScores,
  onNavigate,
}: Props & {
  progressAverage?: number;
  accuracyAverage?: number;
  sessionScores: Array<number | undefined>;
  onNavigate: (page: Page) => void;
}) {
  const published = data.lessons.filter(l => l.published).length;
  return (
    <View style={S.pageBody}>
      <Metrics
        items={[
          { icon: '♟', value: data.students.length, label: 'Learners' },
          { icon: '☑', value: data.results.length, label: 'Submissions' },
          {
            icon: '◎',
            value: accuracyAverage === undefined ? '—' : `${accuracyAverage}%`,
            label: 'Class Accuracy',
          },
          { icon: '◆', value: published, label: 'Published Lessons' },
        ]}
      />
      <View style={S.twoColumns}>
        <Panel title="Class Performance by Session" style={S.wideColumn}>
          <Bars
            values={sessionScores}
            emptyText="No per-session quiz results are available yet."
          />
        </Panel>
        <Panel title="Lesson Publishing" style={S.narrowColumn}>
          <View style={S.donutRow}>
            <Donut
              value={
                data.lessons.length
                  ? Math.round((published / data.lessons.length) * 100)
                  : 0
              }
              label="Published"
            />
            <View style={S.legend}>
              <Text style={S.legendText}>● Published {published}</Text>
              <Text style={S.legendText}>
                ○ Draft {data.lessons.length - published}
              </Text>
              <Text style={S.muted}>
                Learner completion is not available in the current records.
              </Text>
            </View>
          </View>
        </Panel>
      </View>
      <View style={S.twoColumns}>
        <Panel
          title="Recent Student Submissions"
          style={S.wideColumn}
          action={
            <Button label="View All ›" onPress={() => onNavigate('Results')} />
          }
        >
          <Table
            headers={[
              ['#', 0.3],
              ['Student Name', 1.5],
              ['Activity', 1.5],
              ['Score', 0.6],
              ['Submitted', 1.2],
            ]}
          >
            {data.results.slice(0, 5).map((r, i) => (
              <Row key={r.id}>
                <Cell text={String(i + 1)} flex={0.3} />
                <Cell text={r.studentName} flex={1.5} bold />
                <Cell text={r.quizTitle} flex={1.5} />
                <Cell text={`${r.score} / ${r.total}`} flex={0.6} />
                <Cell text={dateText(r.syncedAt)} flex={1.2} />
              </Row>
            ))}
          </Table>
          {!data.results.length && <Empty text="No synced submissions yet." />}
        </Panel>
        <Panel title="Class Learning" style={S.narrowColumn}>
          <Text style={S.muted}>Learner progress from the local cache</Text>
          {data.students.slice(0, 5).map(s => (
            <View key={s.id} style={S.learningRow}>
              <Text style={S.learningName} numberOfLines={1}>
                {s.name}
              </Text>
              <ProgressBar value={s.completion} />
              <Text style={S.smallBold}>{s.completion}%</Text>
            </View>
          ))}
          {!data.students.length && <Empty text="No learners cached yet." />}
          <Text style={S.muted}>
            Average progress:{' '}
            {progressAverage === undefined ? '—' : `${progressAverage}%`}
          </Text>
        </Panel>
      </View>
    </View>
  );
}

const S = {...sharedStyles,...StyleSheet.create({pageBody:sharedStyles.pageBody})};

