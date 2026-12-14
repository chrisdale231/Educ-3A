import React from 'react';
import {Alert,Image,ScrollView,StyleSheet,Text,useWindowDimensions,View} from 'react-native';
import type {DashboardData} from '../types';
import type {TeacherInterfaceProps as Props} from '../ui/types';
import {lessonIcons,navIcons} from '../constants/assets';
import {Button} from '../components/ui/Button';
import {Select} from '../components/ui/Dropdown';
import {Panel} from '../components/ui/Panel';
import {Donut} from '../components/ui/charts/DoughnutChart';
import {InfoLine} from '../components/ui/InfoLine';
import {SessionCard} from '../components/ui/SessionCard';
import {average} from '../utils/dashboardUtils';
import {requiredStages, stageCompleted, sessionCompletionRate} from '../utils/stageProgress';
import {colors as C} from '../theme/colors';
import {sharedStyles} from '../theme/sharedStyles';

const LESSON_STAGES = [
  { name: 'Begin', description: 'Introduce the topic and activate prior knowledge.', icon: lessonIcons[0] },
  { name: 'Evoke', description: 'Explore learners’ initial ideas and questions.', icon: lessonIcons[1] },
  { name: 'Actualize', description: 'Build concepts through guided activities.', icon: lessonIcons[2] },
  { name: 'Conquer', description: 'Apply understanding through practice.', icon: lessonIcons[3] },
  { name: 'Own', description: 'Show learning through a performance task.', icon: lessonIcons[4] },
]

export function LessonsScreen({
  data,
  tab,
  setTab,
  selectedSession,
  setSelectedSession,
  onToggle,
  classId,
  onClassChange,
  onChangeSessionAccess,
}: {
  data: DashboardData;
  tab: 'Sessions' | 'Materials';
  setTab: (v: 'Sessions' | 'Materials') => void;
  selectedSession: number;
  setSelectedSession: (v: number) => void;
  onToggle: Props['onTogglePublished'];
  classId: string;
  onClassChange: (id: string) => void;
  onChangeSessionAccess: Props['onChangeSessionAccess'];
}) {
  const { width } = useWindowDimensions();
  const lessons = Array.from({ length: 8 }, (_, i) =>
    data.lessons.find(l => l.sessionNumber === i + 1),
  );
  const selected = lessons[selectedSession - 1];
  const classRecord = data.classes.find(c => c.id === classId);
  const canManage = Boolean(classId && classId !== 'sample-class');
  const selectedAccess = data.sessionAccess.find(
    a => a.classId === classId && a.sessionNumber === selectedSession,
  );
  const classStudents = data.students.filter(
    student => student.classId === classRecord?.id,
  );
  const classProgress = average(classStudents.map(student => student.completion));
  const stripWidth = Math.max(112, Math.floor(
    (width - (width < 1200 ? 218 : 254) - 44 - 7 * 9) / 8,
  ));
  const confirmAll = (locked: boolean) => Alert.alert(
    locked ? 'Lock all sessions?' : 'Unlock all sessions?',
    `${locked ? 'Lock' : 'Unlock'} Sessions 1–8 for ${classRecord?.name ?? 'this class'}? Learner progress and quiz results will be kept.`,
    [
      { text: 'Cancel', style: 'cancel' },
      { text: locked ? 'Lock All' : 'Unlock All',
        onPress: () => onChangeSessionAccess(classId, [1,2,3,4,5,6,7,8], locked) },
    ],
  );
  return (
    <View style={S.pageBody}>
      <ScrollView horizontal showsHorizontalScrollIndicator={false}
        contentContainerStyle={S.lessonStrip}>
        {lessons.map((_, index) => {
          const number = index + 1;
          const access = data.sessionAccess.find(
            row => row.classId === classId && row.sessionNumber === number,
          );
          return (
            <SessionCard key={number} number={number} width={stripWidth}
              selected={selectedSession === number} access={access}
              canManage={canManage} className={classRecord?.name}
              onSelect={() => {setSelectedSession(number);setTab('Sessions');}}
              onChangeAccess={locked => onChangeSessionAccess(classId,[number],locked)} />
          );
        })}
      </ScrollView>
      {tab === 'Sessions' ? (
        <View style={[S.lessonDetailRow,
          width < 1280 && S.lessonDetailRowStacked]}>
          <View style={[S.lessonMainPanel,
            width < 1280 && S.lessonPanelStacked]}>
            <View style={S.lessonHeroRow}>
              <View style={S.lessonHeroTitleRow}>
                <Image source={lessonIcons[selectedSession - 1]}
                  style={[S.lessonHeroIcon, { tintColor: C.blue }]}
                  resizeMode="contain" />
                <View style={S.lessonHeroCopy}>
                  <Text style={S.lessonHeroTitle}>
                    Session {selectedSession} — {selected?.title ?? 'Lesson not available'}
                  </Text>
                  <Text style={S.lessonHeroDescription}>
                    {selected
                      ? 'Review the five learning activities and manage this lesson’s publication.'
                      : 'Sync lesson content to see this session’s details.'}
                  </Text>
                </View>
              </View>
              <View style={S.lessonHeroActions}>
                <Button label="Lesson Materials" onPress={() => setTab('Materials')} />
                {selected && <Button
                  label={selected.published ? 'Unpublish Lesson' : 'Publish Lesson'}
                  primary={!selected.published}
                  onPress={() => onToggle('lessons', selected.id, !selected.published)} />}
              </View>
            </View>
            <View style={S.lessonStageHeading}>
              <Image source={navIcons[3]}
                style={[S.lessonStageHeadingIcon, { tintColor: C.blue }]}
                resizeMode="contain" />
              <Text style={S.lessonStageTitle}>Learning Activities (5)</Text>
              <Text style={S.lessonStageHint}>Completion from synced learner records</Text>
            </View>
            {LESSON_STAGES.map((stage, index) => (
              <View key={stage.name} style={S.lessonStageItem}>
                <View style={S.lessonStageIconBox}>
                  <Image source={stage.icon}
                    style={[S.lessonStageIcon, { tintColor: C.blue }]}
                    resizeMode="contain" />
                </View>
                <View style={S.lessonStageCopy}>
                  <Text style={S.lessonStageName}>{stage.name}</Text>
                  <Text style={S.lessonStageDescription} numberOfLines={1}>
                    {stage.description}
                  </Text>
                </View>
                <View style={S.lessonStageNeutral}>
                  <Text style={S.lessonStageNeutralText}>{classStudents.filter(student =>
                    stageCompleted(data, student.id, selectedSession, requiredStages[index])).length}
                    /{classStudents.length} completed</Text>
                </View>
              </View>
            ))}
            <Text style={S.lessonStageHint}>NAVIGATE is the completion view, not an activity.</Text>
          </View>
          <View style={[S.lessonSidePanel,
            width < 1280 && S.lessonPanelStacked]}>
            <Text style={S.lessonSideTitle}>▤  Session Summary</Text>
            <InfoLine label="Session" value={`Session ${selectedSession}`} />
            <InfoLine label="Lesson" value={selected?.title ?? 'Not available'} />
            <InfoLine label="Publication" value={selected
              ? selected.published ? 'Published' : 'Draft' : 'Not available'} />
            <InfoLine label="Access" value={canManage
              ? selectedAccess?.locked ? 'Locked' : 'Unlocked'
              : 'Class not synced'} />
            <InfoLine label="Session Completion" value={classStudents.length
              ? `${classStudents.filter(student => sessionCompletionRate(data, [student.id], selectedSession) === 100).length}/${classStudents.length} learners`
              : 'No learners'} />
            <View style={S.lessonSideSection}>
              <Text style={S.lessonSideTitle}>Assigned Class</Text>
              <Select
                value={classRecord?.name ?? 'Select class'}
                options={data.classes.map(c => c.name)}
                onChange={name => {
                  const found = data.classes.find(c => c.name === name);
                  if (found) onClassChange(found.id);
                }}
                width={width < 1280 ? 280 : 250}
              />
              <View style={S.lessonBulkActions}>
                <Button label="Lock All" onPress={() => confirmAll(true)} disabled={!canManage} />
                <Button label="Unlock All" onPress={() => confirmAll(false)} disabled={!canManage} />
              </View>
            </View>
            <View style={S.lessonSideSection}>
              <Text style={S.lessonSideTitle}>Class Progress</Text>
              {classProgress === undefined ? (
                <Text style={S.muted}>No learner progress is available for this class.</Text>
              ) : (
                <View style={S.lessonClassProgress}>
                  <Donut value={classProgress} label="Average" />
                  <View>
                    <Text style={S.lessonProgressValue}>{classProgress}%</Text>
                    <Text style={S.muted}>{classStudents.length} learners</Text>
                  </View>
                </View>
              )}
            </View>
            <Text style={S.lessonSideFootnote}>
              Session access is class-specific. Lesson publication is managed separately.
            </Text>
          </View>
        </View>
      ) : (
        <Panel
          title={`Session ${selectedSession} — Lesson Materials`}
          action={
            <Button label="Back to Session" onPress={() => setTab('Sessions')} />
          }
        >
          <Text style={S.sectionLead}>
            {selected?.title ??
              'No lesson material is available for this session.'}
          </Text>
          <Text style={S.muted}>
            The current teacher cache provides a lesson title and publishing
            state. Full stage materials are not present in this data feed.
          </Text>
          <View style={S.stageRow}>
            {['BEGIN', 'EVOKE', 'ACTUALIZE', 'CONQUER', 'OWN'].map(
              stage => (
                <View key={stage} style={S.stageChip}>
                  <Text style={S.stageText}>{stage}</Text>
                </View>
              ),
            )}
          </View>
          {selected && (
            <>
              <InfoLine
                label="Publishing"
                value={selected.published ? 'Published' : 'Draft'}
              />
              <Button
                label={selected.published ? 'Unpublish Lesson' : 'Publish Lesson'}
                onPress={() => onToggle('lessons', selected.id, !selected.published)}
              />
            </>
          )}
        </Panel>
      )}
    </View>
  );
}

const localStyles = StyleSheet.create({
lessonStrip: { flexDirection: 'row', gap: 9, paddingBottom: 7 },
lessonDetailRow: { flexDirection: 'row', gap: 14, alignItems: 'flex-start' },
lessonDetailRowStacked: { flexDirection: 'column', alignItems: 'stretch' },
lessonPanelStacked: { flex: 0, width: '100%' },
lessonMainPanel: {
    flex: 2.35, backgroundColor: C.white,
    borderWidth: 1, borderColor: C.border, borderRadius: 16,
    padding: 16, gap: 7, elevation: 3,
  },
lessonSidePanel: {
    flex: 1, backgroundColor: C.white,
    borderWidth: 1, borderColor: C.border, borderRadius: 16,
    padding: 14, gap: 4, elevation: 3,
  },
lessonHeroRow: {
    flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between',
    flexWrap: 'wrap', gap: 10, paddingBottom: 13,
    borderBottomWidth: 1, borderBottomColor: '#D9EAF3',
  },
lessonHeroTitleRow: {
    flexDirection: 'row', alignItems: 'center', gap: 10, flex: 1,
    minWidth: 280,
  },
lessonHeroIcon: { width: 42, height: 42 },
lessonHeroCopy: { flex: 1 },
lessonHeroTitle: {
    fontFamily: 'Segoe UI', color: C.text, fontWeight: '900', fontSize: 21,
  },
lessonHeroDescription: {
    fontFamily: 'Segoe UI', color: C.deep, fontSize: 12, lineHeight: 17,
  },
lessonHeroActions: { flexDirection: 'row', flexWrap: 'wrap', gap: 7 },
lessonStageHeading: {
    flexDirection: 'row', alignItems: 'center', gap: 8, paddingVertical: 5,
  },
lessonStageHeadingIcon: { width: 23, height: 23 },
lessonStageTitle: {
    fontFamily: 'Segoe UI', color: C.text, fontWeight: '900', fontSize: 17,
  },
lessonStageHint: {
    fontFamily: 'Segoe UI', color: C.muted, fontSize: 11,
    flex: 1, textAlign: 'right',
  },
lessonStageItem: {
    minHeight: 61, flexDirection: 'row', alignItems: 'center', gap: 10,
    padding: 7, borderWidth: 1, borderColor: '#D5EAF5',
    borderRadius: 12, backgroundColor: '#FBFEFF',
  },
lessonStageIconBox: {
    width: 49, height: 45, borderRadius: 10,
    backgroundColor: C.light, alignItems: 'center', justifyContent: 'center',
  },
lessonStageIcon: { width: 28, height: 28 },
lessonStageCopy: { flex: 1 },
lessonStageName: {
    fontFamily: 'Segoe UI', color: C.text, fontWeight: '900', fontSize: 14,
  },
lessonStageDescription: {
    fontFamily: 'Segoe UI', color: C.text, fontSize: 11,
  },
lessonStageNeutral: {
    backgroundColor: '#E7F3FA', borderRadius: 15,
    paddingHorizontal: 10, paddingVertical: 5,
  },
lessonStageNeutralText: {
    fontFamily: 'Segoe UI', color: C.deep, fontSize: 10, fontWeight: '700',
  },
lessonSideTitle: {
    fontFamily: 'Segoe UI', color: C.text, fontWeight: '900', fontSize: 16,
  },
lessonSideSection: {
    gap: 9, marginTop: 8, paddingTop: 9,
    borderTopWidth: 1, borderTopColor: '#DCECF5',
  },
lessonBulkActions: { flexDirection: 'row', flexWrap: 'wrap', gap: 7 },
lessonClassProgress: {
    flexDirection: 'row', alignItems: 'center', justifyContent: 'space-around',
  },
lessonProgressValue: {
    fontFamily: 'Segoe UI', fontSize: 23, fontWeight: '900', color: C.text,
  },
lessonSideFootnote: {
    fontFamily: 'Segoe UI', fontSize: 11, color: C.muted,
    lineHeight: 15, marginTop: 9,
  },
stageRow: { flexDirection: 'row', flexWrap: 'wrap', gap: 7, marginTop: 10 },
stageChip: {
    backgroundColor: C.light,
    borderRadius: 15,
    paddingHorizontal: 13,
    paddingVertical: 8,
  },
stageText: {
    fontFamily: 'Segoe UI',
    color: C.deep,
    fontWeight: '800',
    fontSize: 12,
  }
});
const S = {...sharedStyles, ...localStyles};

