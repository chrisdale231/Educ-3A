import React from 'react';
import {StyleSheet,Text} from 'react-native';
import type {DashboardData} from '../../types';
import {colors} from '../../theme/colors';

type SessionAccess = DashboardData['sessionAccess'][number];

export function StatusIndicator({status}: {status?: SessionAccess['syncStatus']}) {
  if (!status || status === 'synced') return null;
  return (
    <Text style={styles.note} numberOfLines={1}>
      {status === 'conflict' ? 'Sync conflict' : status === 'error' ? 'Sync failed' : 'Pending Sync'}
    </Text>
  );
}

const styles = StyleSheet.create({
  note: {fontFamily:'Segoe UI',color:colors.muted,fontSize:10,textAlign:'center'},
});
