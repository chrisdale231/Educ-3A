import React, {useState,useMemo,useEffect} from 'react';
import {AppState,Linking,useWindowDimensions} from 'react-native';

import {TeacherLayout} from '../components/layout/TeacherLayout';
import type {TeacherInterfaceProps as Props,Page} from './types';
import {average,scorePercent} from '../utils/dashboardUtils';
import {overallProgress, sessionCompletionRate} from '../utils/stageProgress';
const version = require('../../package.json').version as string;
import {DashboardScreen} from '../screens/DashboardScreen';
import {StudentsScreen} from '../screens/StudentsScreen';
import {ClassesScreen} from '../screens/ClassesScreen';
import {LessonsScreen} from '../screens/LessonsScreen';
import {QuizzesScreen} from '../screens/QuizzesScreen';
import {ResultsScreen} from '../screens/ResultsScreen';
import {ProgressScreen} from '../screens/ProgressScreen';
import {ReportsScreen} from '../screens/ReportsScreen';
import {SettingsScreen} from '../screens/SettingsScreen';

export function TeacherInterface(props: Props): React.JSX.Element {
  useEffect(() => {
    let last = 0;
    const check = () => {
      if (Date.now() - last < 2 * 60 * 60 * 1000) return;
      last = Date.now();
      Linking.openURL('beacon-update://auto').catch(() => {});
    };
    check();
    const timer = setInterval(check, 2 * 60 * 60 * 1000);
    const subscription = AppState.addEventListener('change', state => { if (state === 'active') check(); });
    return () => { clearInterval(timer); subscription.remove(); };
  }, []);
  const { width } = useWindowDimensions();
  const small = width < 1200;
  const [page, setPage] = useState<Page>('Overview');
  const [accountOpen, setAccountOpen] = useState(false);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [name, setName] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [invitation, setInvitation] = useState('');
  const [registering, setRegistering] = useState(false);
  const [authError, setAuthError] = useState<string>();
  const [authNotice, setAuthNotice] = useState<string>();
  const [authBusy, setAuthBusy] = useState(false);
  const [selectedStudent, setSelectedStudent] = useState<string>();
  const [selectedClass, setSelectedClass] = useState<string>();
  const [selectedQuiz, setSelectedQuiz] = useState<string>();
  const [selectedResult, setSelectedResult] = useState<string>();
  const [selectedSession, setSelectedSession] = useState(1);
  const [lessonTab, setLessonTab] = useState<'Sessions' | 'Materials'>(
    'Sessions',
  );
  const [settingsTab, setSettingsTab] = useState('Profile');
  const [query, setQuery] = useState('');
  const [studentPage, setStudentPage] = useState(0);
  const [rowsPerPage, setRowsPerPage] = useState(10);
  const [classFilter, setClassFilter] = useState('All Classes');
  const [statusFilter, setStatusFilter] = useState('All Statuses');
  const [sessionFilter, setSessionFilter] = useState('All Sessions');
  const [reportType, setReportType] = useState('Class Performance Report');
  const learners = props.data.students;
  const results = props.data.results;
  const progressAverage = average(learners.map(s => overallProgress(props.data, s.id)));
  const accuracyAverage = average(results.filter(r => r.total > 0 && r.activity === 'OWN' &&
    r.status === 'graded').map(scorePercent));
  const selectedStudentRecord =
    learners.find(s => s.id === selectedStudent) ?? learners[0];
  const selectedClassRecord =
    props.data.classes.find(c => c.id === selectedClass) ??
    props.data.classes[0];
  const selectedQuizRecord =
    props.data.quizzes.find(q => q.id === selectedQuiz) ??
    props.data.quizzes[0];
  const selectedResultRecord =
    results.find(r => r.id === selectedResult) ?? results[0];
  const classNames = ['All Classes', ...props.data.classes.map(c => c.name)];
  const sessionNames = [
    'All Sessions',
    ...Array.from({ length: 8 }, (_, i) => `Session ${i + 1}`),
  ];
  const sessionScores = useMemo(
    () =>
      Array.from({ length: 8 }, (_, i) => {
        return average(
          results
            .filter(r => r.sessionNumber === i + 1 && r.total > 0 &&
              r.activity === 'OWN' && r.status === 'graded')
            .map(scorePercent),
        );
      }),
    [results],
  );
  const sessionCompletionRates = useMemo(() => Array.from({length: 8}, (_, i) =>
    sessionCompletionRate(props.data, learners.map(s => s.id), i + 1)),
    [props.data, learners]);

  const signIn = async () => {
    setAuthBusy(true);
    setAuthNotice(undefined);
    try {
      const error = await props.onSignIn(email, password);
      setAuthError(error);
      if (!error) {
        setAccountOpen(false);
        setPassword('');
      }
    } catch (error) {
      setAuthError(`Sign-in could not complete: ${String(error)}`);
    } finally {
      setAuthBusy(false);
    }
  };
  const register = async () => {
    if (password !== confirmPassword) {
      setAuthError('The passwords do not match.');
      return;
    }
    setAuthBusy(true);
    setAuthError(undefined);
    try {
      const result = await props.onRegister(name, email, password, invitation);
      setAuthError(result.error);
      setAuthNotice(result.message);
      if (!result.error) {
        setRegistering(false);
        setPassword('');
        setConfirmPassword('');
        setInvitation('');
      }
    } catch (error) {
      setAuthError(`Account registration could not complete: ${String(error)}`);
    } finally {
      setAuthBusy(false);
    }
  };
  useEffect(() => {
    if (props.signedInEmail) {
      setAccountOpen(false);
      setPassword('');
      setAuthError(undefined);
      setAuthNotice(undefined);
    }
  }, [props.signedInEmail]);
  const setNavigation = (next: Page) => {
    setPage(next);
    setQuery('');
    setClassFilter('All Classes');
    setStatusFilter('All Statuses');
    setSessionFilter('All Sessions');
    setStudentPage(0);
    setAccountOpen(false);
  };
  const content = () => {
    switch (page) {
      case 'Overview':
        return (
          <DashboardScreen
            {...props}
            progressAverage={progressAverage}
            accuracyAverage={accuracyAverage}
            sessionScores={sessionScores}
            onNavigate={setNavigation}
          />
        );
      case 'Students':
        return (
          <StudentsScreen
            data={props.data}
            signedIn={!!props.signedInEmail}
            onEnrollLearner={props.onEnrollLearner}
            query={query}
            setQuery={setQuery}
            classFilter={classFilter}
            setClassFilter={setClassFilter}
            statusFilter={statusFilter}
            setStatusFilter={setStatusFilter}
            classNames={classNames}
            selected={selectedStudentRecord}
            setSelected={setSelectedStudent}
            page={studentPage}
            setPage={setStudentPage}
            rowsPerPage={rowsPerPage}
            setRowsPerPage={setRowsPerPage}
            onNavigate={setNavigation}
          />
        );
      case 'Classes':
        return (
          <ClassesScreen
            data={props.data}
            signedIn={!!props.signedInEmail}
            onCreateClass={props.onCreateClass}
            onUpdateClass={props.onUpdateClass}
            query={query}
            setQuery={setQuery}
            selected={selectedClassRecord}
            setSelected={setSelectedClass}
            progressAverage={progressAverage}
            accuracyAverage={accuracyAverage}
            onNavigate={next => {
              setNavigation(next);
              if (next === 'Students' || next === 'Results' || next === 'Progress') {
                setClassFilter(selectedClassRecord?.name ?? 'All Classes');
              }
            }}
          />
        );
      case 'Lessons / Sessions':
        return (
          <LessonsScreen
            data={props.data}
            tab={lessonTab}
            setTab={setLessonTab}
            selectedSession={selectedSession}
            setSelectedSession={setSelectedSession}
            onToggle={props.onTogglePublished}
            classId={selectedClassRecord?.id ?? ''}
            onClassChange={setSelectedClass}
            onChangeSessionAccess={props.onChangeSessionAccess}
          />
        );
      case 'Quizzes':
        return (
          <QuizzesScreen
            data={props.data}
            query={query}
            setQuery={setQuery}
            selected={selectedQuizRecord}
            setSelected={setSelectedQuiz}
            sessionFilter={sessionFilter}
            setSessionFilter={setSessionFilter}
            statusFilter={statusFilter}
            setStatusFilter={setStatusFilter}
            sessionNames={sessionNames}
            accuracyAverage={accuracyAverage}
            onToggle={props.onTogglePublished}
            onNavigate={setNavigation}
          />
        );
      case 'Results':
        return (
          <ResultsScreen
            data={props.data}
            selected={selectedResultRecord}
            setSelected={setSelectedResult}
            accuracyAverage={accuracyAverage}
            classFilter={classFilter}
            setClassFilter={setClassFilter}
            classNames={classNames}
            sessionFilter={sessionFilter}
            setSessionFilter={setSessionFilter}
            sessionNames={sessionNames}
          />
        );
      case 'Progress':
        return (
          <ProgressScreen
            data={props.data}
            selected={selectedStudentRecord}
            setSelected={setSelectedStudent}
            progressAverage={progressAverage}
            classFilter={classFilter}
            setClassFilter={setClassFilter}
            classNames={classNames}
            sessionFilter={sessionFilter}
            setSessionFilter={setSessionFilter}
            sessionNames={sessionNames}
            sessionScores={sessionScores}
            sessionCompletionRates={sessionCompletionRates}
          />
        );
      case 'Reports':
        return (
          <ReportsScreen
            data={props.data}
            type={reportType}
            setType={setReportType}
            classFilter={classFilter}
            setClassFilter={setClassFilter}
            classNames={classNames}
            sessionFilter={sessionFilter}
            setSessionFilter={setSessionFilter}
            sessionNames={sessionNames}
            accuracyAverage={accuracyAverage}
            progressAverage={progressAverage}
            sessionScores={sessionScores}
          />
        );
      case 'Settings':
        return (
          <SettingsScreen
            {...props}
            tab={settingsTab}
            setTab={setSettingsTab}
            version={`${version}.0`}
          />
        );
    }
  };

  return <TeacherLayout small={small} page={page} onNavigate={setNavigation} headerProps={{page,small,props,accountOpen,setAccountOpen,email,setEmail:(value: string) => {setEmail(value); setAuthError(undefined);},password,setPassword:(value: string) => {setPassword(value); setAuthError(undefined);},name,setName,confirmPassword,setConfirmPassword,invitation,setInvitation,registering,setRegistering:(value: boolean) => {setRegistering(value); setAuthError(undefined); setAuthNotice(undefined);},authError,authNotice,authBusy,signIn,register}}>{content()}</TeacherLayout>;
}
