import React, {useState} from 'react';
import {Modal,StyleSheet,Text,TextInput,View} from 'react-native';
import type {DashboardData} from '../types';
import type {Page} from '../ui/types';
import {Button} from '../components/ui/Button';
import {Search} from '../components/ui/SearchInput';
import {Panel} from '../components/ui/Panel';
import {Metrics} from '../components/ui/SummaryCard';
import {ProgressBar} from '../components/ui/ProgressBar';
import {Empty} from '../components/ui/EmptyState';
import {Cell} from '../components/ui/DataTable';
import {Table} from '../components/ui/DataTable';
import {Row} from '../components/ui/DataTable';
import {Donut} from '../components/ui/charts/DoughnutChart';
import {InfoLine} from '../components/ui/InfoLine';
import {average, scorePercent} from '../utils/dashboardUtils';
import {sessionCompletionRate} from '../utils/stageProgress';
import {colors as C} from '../theme/colors';
import {sharedStyles} from '../theme/sharedStyles';

export function ClassesScreen({
  data,
  query,
  setQuery,
  selected,
  setSelected,
  progressAverage,
  accuracyAverage,
  onNavigate,
  signedIn,
  onCreateClass,
  onUpdateClass,
}: {
  data: DashboardData;
  query: string;
  setQuery: (v: string) => void;
  selected?: DashboardData['classes'][number];
  setSelected: (v: string) => void;
  progressAverage?: number;
  accuracyAverage?: number;
  onNavigate: (v: Page) => void;
  signedIn: boolean;
  onCreateClass: (name: string, grade: string, schoolYear: string) => Promise<string | undefined>;
  onUpdateClass: (classId: string, name: string, grade: string) => Promise<string | undefined>;
}) {
  const [createOpen, setCreateOpen] = useState(false);
  const [editingClassId, setEditingClassId] = useState<string>();
  const [className, setClassName] = useState('');
  const [grade, setGrade] = useState('11');
  const [schoolYear, setSchoolYear] = useState(() => {
    const year = new Date().getFullYear();
    return `${year}-${year + 1}`;
  });
  const [createError, setCreateError] = useState<string>();
  const [createBusy, setCreateBusy] = useState(false);
  const create = async () => {
    setCreateBusy(true);
    try {
      const error = editingClassId ? await onUpdateClass(editingClassId, className, grade) :
        await onCreateClass(className, grade, schoolYear);
      setCreateError(error);
      if (!error) {
        setCreateOpen(false);
        setEditingClassId(undefined);
        setClassName('');
      }
    } catch (error) {
      setCreateError(String(error));
    } finally {
      setCreateBusy(false);
    }
  };
  const filtered = data.classes.filter(c =>
    [c.name, c.gradeLevel].some(value => value.toLowerCase().includes(query.toLowerCase())),
  );
  const classStudents = data.students.filter(
    s => s.classId === selected?.id,
  );
  const classProgress = average(classStudents.map(s => s.completion));
  const classAccuracy = average(data.results.filter(result => result.classId === selected?.id &&
    result.activity === 'OWN' && result.status === 'graded' && result.total > 0).map(scorePercent));
  return (
    <View style={S.pageBody}>
      <Metrics
        items={[
          { icon: '◆', value: data.classes.length, label: 'Total Classes' },
          { icon: '♟', value: data.students.length, label: 'Total Learners' },
          {
            icon: '▰',
            value: data.lessons.filter(l => l.published).length,
            label: 'Published Lessons',
          },
          {
            icon: '◎',
            value: accuracyAverage === undefined ? '—' : `${accuracyAverage}%`,
            label: 'Assessment Average',
          },
        ]}
      />
      <View style={S.controls}>
        <Search
          value={query}
          onChange={setQuery}
          placeholder="Search classes…"
        />
        <Button label="＋ Add Class" disabled={!signedIn} onPress={() => {
          setCreateError(undefined);
          setEditingClassId(undefined);
          setCreateOpen(true);
        }} />
      </View>
      <Panel title="Class List">
        <Table
          headers={[
            ['#', 0.4],
            ['Class / Section', 2],
            ['Grade', 0.7],
            ['Learners', 0.8],
            ['Progress', 1.4],
            ['Actions', 0.8],
          ]}
        >
          {filtered.map((c, i) => {
            const p = average(
              data.students
                .filter(s => s.classId === c.id)
                .map(s => s.completion),
            );
            return (
              <Row
                key={c.id}
                selected={selected?.id === c.id}
                onPress={() => setSelected(c.id)}
              >
                <Cell text={String(i + 1)} flex={0.4} />
                <Cell text={c.name} flex={2} bold />
                <Cell text={c.gradeLevel} flex={0.7} />
                <Cell text={String(c.studentCount)} flex={0.8} />
                <View style={S.progressCell14}>
                  <ProgressBar value={p ?? 0} />
                  <Text style={S.smallText}>
                    {p === undefined ? '—' : `${p}%`}
                  </Text>
                </View>
                <Cell text="View ›" flex={0.8} color={C.blue} />
              </Row>
            );
          })}
        </Table>
        {!filtered.length && <Empty text={signedIn && !query
          ? 'No assigned classes yet. Create a class to enroll learners.'
          : 'No classes match your search.'} />}
      </Panel>
      <Panel
        title={selected ? `${selected.name} — Class Details` : 'Class Details'}
      >
        {selected ? (
          <View style={S.twoColumns}>
            <View style={S.wideColumn}>
              <InfoLine label="Adviser" value="Not set" />
              <InfoLine label="Subject" value="Physics of Fluids" />
              <InfoLine label="Grade Level" value={selected.gradeLevel} />
              <Button label="Edit Class" disabled={!signedIn} onPress={() => {
                setClassName(selected.name);
                setGrade(selected.gradeLevel);
                setEditingClassId(selected.id);
                setCreateError(undefined);
                setCreateOpen(true);
              }} />
              <InfoLine label="Class Schedule" value="Not set" />
              <InfoLine
                label="Enrolled Learners"
                value={String(selected.studentCount)}
              />
              <InfoLine
                label="Average Progress"
                value={classProgress === undefined ? '—' : `${classProgress}%`}
              />
              <InfoLine label="Assessment Average" value={classAccuracy === undefined ? '—' : `${classAccuracy}%`} />
              <View style={S.inline}>
                <Button
                  label="View Learners"
                  onPress={() => onNavigate('Students')}
                />
                <Button
                  label="Open Results"
                  onPress={() => onNavigate('Results')}
                />
                <Button
                  label="Manage Lessons"
                  onPress={() => onNavigate('Lessons / Sessions')}
                  primary
                />
              </View>
            </View>
            <View style={S.narrowColumn}>
              <View style={S.donutRow}>
                <Donut value={classProgress ?? 0} label="Progress" />
                <View style={S.legend}>
                  <Text style={S.legendText}>
                    {classStudents.length} learners
                  </Text>
                  <Text style={S.muted}>
                    Overall average:{' '}
                    {classProgress === undefined
                      ? '—'
                      : `${classProgress}%`}
                  </Text>
                </View>
              </View>
            </View>
          </View>
        ) : (
          <Empty text="No class is available in the local cache." />
        )}
      </Panel>
      {selected && <Panel title="Session Progress">
        <Text style={S.muted}>Learners who completed all five stages in each session.</Text>
        <View style={S.sessionGrid}>
          {Array.from({length: 8}, (_, index) => {
            const rate = sessionCompletionRate(data, classStudents.map(student => student.id), index + 1);
            return <View key={index} style={S.sessionItem}>
              <Text style={S.cardTitle}>Session {index + 1}</Text>
              <ProgressBar value={rate ?? 0} />
              <Text style={S.smallText}>{rate === undefined ? 'No learners' : `${rate}%`}</Text>
            </View>;
          })}
        </View>
      </Panel>}
      <Modal visible={createOpen} transparent animationType="fade"
        onRequestClose={() => setCreateOpen(false)}>
        <View style={S.modalBackdrop}>
          <View style={S.modalCard}>
            <Text style={S.modalTitle}>{editingClassId ? 'Edit Class' : 'Add Class'}</Text>
            <TextInput accessibilityLabel="Class name" placeholder="Class / Section"
              value={className} onChangeText={setClassName} style={S.modalInput} />
            <TextInput accessibilityLabel="Grade level" placeholder="Grade level"
              value={grade} onChangeText={setGrade} style={S.modalInput} />
            {!editingClassId && <TextInput accessibilityLabel="School year" placeholder="School year (YYYY-YYYY)"
              value={schoolYear} onChangeText={setSchoolYear} style={S.modalInput} />}
            {createError ? <Text style={S.modalError}>{createError}</Text> : null}
            <View style={S.modalActions}>
              <Button label="Cancel" onPress={() => setCreateOpen(false)} />
              <Button label={createBusy ? 'Saving…' : editingClassId ? 'Save Class' : 'Create Class'}
                onPress={create} disabled={createBusy} primary />
            </View>
          </View>
        </View>
      </Modal>
    </View>
  );
}

const localStyles = StyleSheet.create({
progressCell14: {
    flex: 1.4,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
  },
  sessionGrid: {flexDirection: 'row', flexWrap: 'wrap', gap: 10, marginTop: 12},
  sessionItem: {width: '23%', minWidth: 155, gap: 5},
  modalBackdrop: {flex: 1, alignItems: 'center', justifyContent: 'center',
    backgroundColor: '#00183F99'},
  modalCard: {width: 520, maxWidth: '90%', padding: 24, borderRadius: 18,
    backgroundColor: '#FFFFFF', borderWidth: 2, borderColor: C.blue, gap: 12},
  modalTitle: {fontSize: 23, fontWeight: '800', color: C.text},
  modalInput: {borderWidth: 1, borderColor: C.blue, borderRadius: 8,
    paddingHorizontal: 12, paddingVertical: 9, color: C.text},
  modalError: {color: '#B42318'},
  modalActions: {flexDirection: 'row', gap: 10, justifyContent: 'flex-end'},
});
const S = {...sharedStyles, ...localStyles};

