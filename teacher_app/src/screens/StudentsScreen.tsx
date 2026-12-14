import {Pagination} from '../components/ui/Pagination';
import React, {useState} from 'react';
import {Modal,Pressable,StyleSheet,Text,TextInput,View} from 'react-native';
import type {DashboardData} from '../types';
import type {Page,Student} from '../ui/types';
import {Button} from '../components/ui/Button';
import {Select} from '../components/ui/Dropdown';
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
import {dateText,latestResult} from '../utils/dashboardUtils';
import {learnersNeedingPractice} from '../utils/practice';
import {colors as C} from '../theme/colors';
import {sharedStyles} from '../theme/sharedStyles';

export function StudentsScreen({
  data,
  query,
  setQuery,
  classFilter,
  setClassFilter,
  statusFilter,
  setStatusFilter,
  classNames,
  selected,
  setSelected,
  page,
  setPage,
  rowsPerPage,
  setRowsPerPage,
  onNavigate,
  signedIn,
  onEnrollLearner,
}: {
  data: DashboardData;
  query: string;
  setQuery: (v: string) => void;
  classFilter: string;
  setClassFilter: (v: string) => void;
  statusFilter: string;
  setStatusFilter: (v: string) => void;
  classNames: string[];
  selected?: Student;
  setSelected: (v: string) => void;
  page: number;
  setPage: (v: number) => void;
  rowsPerPage: number;
  setRowsPerPage: (v: number) => void;
  onNavigate: (v: Page) => void;
  signedIn: boolean;
  onEnrollLearner: (learnerId: string, classId: string) => Promise<string | undefined>;
}) {
  const [profileOpen, setProfileOpen] = useState(false);
  const [enrollOpen, setEnrollOpen] = useState(false);
  const [learnerId, setLearnerId] = useState('');
  const [enrollClassId, setEnrollClassId] = useState('');
  const [enrollError, setEnrollError] = useState<string>();
  const [enrollBusy, setEnrollBusy] = useState(false);
  const enroll = async () => {
    setEnrollBusy(true);
    try {
      const error = await onEnrollLearner(learnerId, enrollClassId);
      setEnrollError(error);
      if (!error) {
        setEnrollOpen(false);
        setLearnerId('');
      }
    } catch (error) {
      setEnrollError(String(error));
    } finally {
      setEnrollBusy(false);
    }
  };
  const filtered = data.students.filter(
    s =>
      (classFilter === 'All Classes' || s.className === classFilter) &&
      (statusFilter === 'All Statuses' ||
        (statusFilter === 'Has Activity'
          ? data.stageCompletions.some(event => event.studentId === s.id && event.stage !== 'reset') ||
            data.results.some(result => result.studentId === s.id)
          : !data.stageCompletions.some(event => event.studentId === s.id && event.stage !== 'reset') &&
            !data.results.some(result => result.studentId === s.id))) &&
      [s.name, s.id, s.className, s.section].some(v =>
        v.toLowerCase().includes(query.toLowerCase()),
      ),
  );
  const pageCount = Math.max(1, Math.ceil(filtered.length / rowsPerPage));
  const safePage = Math.min(page, pageCount - 1);
  const visible = filtered.slice(
    safePage * rowsPerPage,
    (safePage + 1) * rowsPerPage,
  );
  const result = selected && latestResult(selected, data.results);
  const active = data.students.filter(s =>
    data.stageCompletions.some(event => event.studentId === s.id && event.stage !== 'reset') ||
    data.results.some(attempt => attempt.studentId === s.id)).length;
  const completion = selected?.completion ?? 0;
  const latestActivity = (studentId: string) => {
    const events = data.activityRecords.filter(record => record.studentId === studentId)
      .map(record => ({stage: record.stage, at: record.occurredAt}));
    const stages = data.stageCompletions.filter(record => record.studentId === studentId && record.stage !== 'reset')
      .map(record => ({stage: record.stage, at: record.completedAt}));
    const latest = [...events, ...stages].sort((a, b) => b.at.localeCompare(a.at))[0];
    return latest ? `${latest.stage.toUpperCase()} · ${dateText(latest.at)}` : '—';
  };
  return (
    <View style={S.pageBody}>
      <View style={S.controls}>
        <Search
          value={query}
          onChange={v => {
            setQuery(v);
            setPage(0);
          }}
          placeholder="Search student (name or ID)…"
        />
        <Select
          value={classFilter}
          options={classNames}
          onChange={v => {
            setClassFilter(v);
            setPage(0);
          }}
          width={230}
        />
        <Select
          value={statusFilter}
          options={['All Statuses', 'Has Activity', 'No Activity']}
          onChange={setStatusFilter}
          width={165}
        />
        <Button label="Clear Filters" onPress={() => {
          setQuery(''); setClassFilter('All Classes'); setStatusFilter('All Statuses'); setPage(0);
        }} />
        <Button label="＋ Add Student" disabled={!signedIn || !data.classes.length}
          onPress={() => {
            setEnrollClassId(data.classes[0]?.id ?? '');
            setEnrollError(undefined);
            setEnrollOpen(true);
          }} />
      </View>
      <Metrics
        items={[
          { icon: '♟', value: data.students.length, label: 'Total Learners' },
          { icon: '✓', value: active, label: 'Learners With Activity' },
          { icon: '◆', value: learnersNeedingPractice(data, data.students.map(s => s.id)).length, label: 'Need Practice (latest quiz <70%)' },
          { icon: '⟳', value: data.students.length, label: 'Server-Confirmed Learners' },
        ]}
      />
      <View style={S.twoColumns}>
        <Panel
          title="Learner Records"
          style={S.wideColumn}
          action={<Text style={S.countBadge}>{filtered.length} Learners</Text>}
        >
          <Table
            headers={[
              ['#', 0.3],
              ['Learner Name', 1.5],
              ['Class / Section', 1.4],
              ['Progress', 1.3],
              ['Latest Quiz', 0.8],
              ['Latest Activity', 1.2],
              ['Sync Status', 0.8],
              ['Actions', 0.7],
            ]}
          >
            {visible.map((s, i) => {
              const latest = latestResult(s, data.results);
              return (
                <Row
                  key={s.id}
                  selected={selected?.id === s.id}
                  onPress={() => setSelected(s.id)}
                >
                  <Cell
                    text={String(safePage * rowsPerPage + i + 1)}
                    flex={0.3}
                  />
                  <Cell text={s.name} flex={1.5} bold />
                  <Cell text={s.className} flex={1.4} />
                  <View style={S.progressCell13}>
                    <ProgressBar value={s.completion} />
                    <Text style={S.smallText}>{s.completion}%</Text>
                  </View>
                  <Cell
                    text={latest ? `${latest.score} / ${latest.total}` : '—'}
                    flex={0.8}
                  />
                  <Cell text={latestActivity(s.id)} flex={1.2} />
                  <Cell text="Cached" flex={0.8} color={C.success} />
                  <Cell text="View ›" flex={0.7} color={C.blue} />
                </Row>
              );
            })}
          </Table>
          {!filtered.length && (
            <Empty text="No learners match the current filters." />
          )}
          <Pagination total={filtered.length} page={safePage} pageCount={pageCount}
            rowsPerPage={rowsPerPage} onPageChange={setPage}
            onRowsPerPageChange={setRowsPerPage} />
        </Panel>
        <View style={S.narrowColumn}>
          <Panel title="Learner Profile Preview">
            {selected ? (
              <>
                <View style={S.profileIdentity}>
                  <View style={S.largeAvatar}>
                    <Text style={S.largeAvatarText}>
                      {selected.name.charAt(0)}
                    </Text>
                  </View>
                  <View>
                    <Text style={S.profileName}>{selected.name}</Text>
                    <Text style={S.muted}>Learner ID: {selected.id}</Text>
                    <Text style={S.muted}>{selected.className}</Text>
                  </View>
                </View>
                <InfoLine label="Overall Progress" value={`${completion}%`} />
                <InfoLine label="Latest Activity" value={latestActivity(selected.id)} />
                <InfoLine label="Grade / Section" value={`${selected.gradeLevel} / ${selected.section}`} />
                <ProgressBar value={completion} />
                <InfoLine
                  label="Latest Quiz Score"
                  value={result ? `${result.score} / ${result.total}` : '—'}
                />
                <InfoLine
                  label="Registered"
                  value={
                    selected.registeredAt
                      ? dateText(selected.registeredAt)
                      : '—'
                  }
                />
                <View style={S.inline}>
                  <Button
                    label="View Progress"
                    onPress={() => onNavigate('Progress')}
                    primary
                  />
                  <Button label="Full Profile" onPress={() => setProfileOpen(true)} />
                </View>
              </>
            ) : (
              <Empty text="Select a learner to preview their record." />
            )}
          </Panel>
          <Panel title="Learner Distribution (by Progress)">
            <View style={S.donutRow}>
              <Donut
                value={
                  data.students.length
                    ? Math.round(
                        (data.students.filter(s => s.completion === 100)
                          .length /
                          data.students.length) *
                          100,
                      )
                    : 0
                }
                label="Complete"
              />
              <View style={S.legend}>
                <Text style={S.legendText}>
                  Completed:{' '}
                  {data.students.filter(s => s.completion === 100).length}
                </Text>
                <Text style={S.legendText}>
                  In progress:{' '}
                  {
                    data.students.filter(
                      s => s.completion > 0 && s.completion < 100,
                    ).length
                  }
                </Text>
                <Text style={S.legendText}>
                  Not started:{' '}
                  {data.students.filter(s => s.completion === 0).length}
                </Text>
              </View>
            </View>
          </Panel>
        </View>
      </View>
      <Modal visible={profileOpen && !!selected} transparent animationType="fade"
        onRequestClose={() => setProfileOpen(false)}>
        <View style={S.modalBackdrop}>
          <View style={S.modalCard}>
            <Text style={S.profileName}>{selected?.name ?? 'Learner Profile'}</Text>
            <InfoLine label="Learner ID" value={selected?.id ?? '—'} />
            <InfoLine label="Class / Section" value={selected?.className ?? '—'} />
            <InfoLine label="Grade Level" value={selected?.gradeLevel || 'Not set'} />
            <InfoLine label="Section" value={selected?.section || 'Not set'} />
            <InfoLine label="Age" value={selected?.age == null ? 'Not set' : String(selected.age)} />
            <InfoLine label="Gender" value={selected?.gender || 'Not set'} />
            <InfoLine label="Overall Progress" value={`${selected?.completion ?? 0}%`} />
            <InfoLine label="Registered" value={selected?.registeredAt ?
              dateText(selected.registeredAt) : 'Not available'} />
            <Pressable accessibilityRole="button" onPress={() => setProfileOpen(false)}
              style={S.modalClose}><Text style={S.modalCloseText}>Close</Text></Pressable>
          </View>
        </View>
      </Modal>
      <Modal visible={enrollOpen} transparent animationType="fade"
        onRequestClose={() => setEnrollOpen(false)}>
        <View style={S.modalBackdrop}>
          <View style={S.modalCard}>
            <Text style={S.profileName}>Add Learner to Class</Text>
            <Text style={S.muted}>Ask the learner for the ID shown on their Sync Data screen.</Text>
            <TextInput value={learnerId} onChangeText={setLearnerId}
              placeholder="Learner ID" autoCapitalize="none" autoCorrect={false}
              style={S.enrollInput} accessibilityLabel="Learner ID" />
            <Text style={S.muted}>Class</Text>
            {data.classes.map(item => (
              <Pressable key={item.id} accessibilityRole="radio"
                accessibilityState={{selected: enrollClassId === item.id}}
                onPress={() => setEnrollClassId(item.id)} style={S.classChoice}>
                <Text style={S.classChoiceText}>{enrollClassId === item.id ? '◉' : '○'}  {item.name}</Text>
              </Pressable>
            ))}
            {enrollError ? <Text style={S.enrollError}>{enrollError}</Text> : null}
            <View style={S.inline}>
              <Button label="Cancel" onPress={() => setEnrollOpen(false)} />
              <Button label={enrollBusy ? 'Adding…' : 'Add Learner'}
                onPress={enroll} disabled={enrollBusy || !learnerId.trim() || !enrollClassId}
                primary />
            </View>
          </View>
        </View>
      </Modal>
    </View>
  );
}

const localStyles = StyleSheet.create({
progressCell13: {
    flex: 1.3,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
  },
  modalBackdrop: {flex: 1, alignItems: 'center', justifyContent: 'center',
    backgroundColor: '#00183F99'},
  modalCard: {width: 520, maxWidth: '90%', padding: 24, borderRadius: 18,
    backgroundColor: '#FFFFFF', borderWidth: 2, borderColor: C.blue, gap: 8},
  modalClose: {alignSelf: 'flex-end', paddingHorizontal: 22, paddingVertical: 9,
    borderRadius: 9, backgroundColor: C.blue},
  modalCloseText: {color: '#FFFFFF', fontWeight: '700'},
  enrollInput: {borderWidth: 1, borderColor: C.blue, borderRadius: 8,
    paddingHorizontal: 12, paddingVertical: 8, color: C.text},
  classChoice: {paddingHorizontal: 12, paddingVertical: 8, borderWidth: 1,
    borderColor: C.border, borderRadius: 8},
  classChoiceText: {color: C.text, fontWeight: '600'},
  enrollError: {color: '#B42318'},
});
const S = {...sharedStyles, ...localStyles};

