import {colors as C} from '../../theme/colors';
import React from 'react';
import {SafeAreaView,ScrollView,StyleSheet,View} from 'react-native';
import type {Page} from '../../ui/types';
import {TeacherSidebar} from './TeacherSidebar';
import {TeacherHeader} from './TeacherHeader';
import type {TeacherHeaderProps} from './TeacherHeader';
import {sharedStyles} from '../../theme/sharedStyles';

export function TeacherLayout({small,page,onNavigate,headerProps,children}:{small:boolean;page:Page;onNavigate:(page:Page)=>void;headerProps:TeacherHeaderProps;children:React.ReactNode}) {
  return (
    <SafeAreaView style={S.root}>
      <View style={S.shell}>
        <TeacherSidebar small={small} page={page} onNavigate={onNavigate} />
        <View style={S.main}>
          <TeacherHeader {...headerProps} />
          <ScrollView style={S.scroll} contentContainerStyle={S.content}>{children}</ScrollView>
          <View style={S.bottomWaveA} />
          <View style={S.bottomWaveB} />
        </View>
      </View>
    </SafeAreaView>
  );
}

const localStyles = StyleSheet.create({
root: { flex: 1, backgroundColor: C.background },
shell: { flex: 1, flexDirection: 'row' },
main: { flex: 1, backgroundColor: C.background, overflow: 'hidden' },
scroll: { flex: 1, zIndex: 1 },
content: { paddingHorizontal: 22, paddingTop: 11, paddingBottom: 28 },
bottomWaveA: {
    position: 'absolute',
    bottom: -70,
    left: 0,
    right: 0,
    height: 115,
    backgroundColor: '#A5EDFB',
    borderTopLeftRadius: 500,
    borderTopRightRadius: 350,
    opacity: 0.7,
    zIndex: 0,
  },
bottomWaveB: {
    position: 'absolute',
    bottom: -95,
    left: 0,
    right: 0,
    height: 110,
    backgroundColor: C.bright,
    borderTopLeftRadius: 400,
    borderTopRightRadius: 500,
    opacity: 0.65,
    zIndex: 0,
  }
});
const S = {...sharedStyles, ...localStyles};

