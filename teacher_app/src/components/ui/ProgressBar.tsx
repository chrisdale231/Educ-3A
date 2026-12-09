import {colors as C} from '../../theme/colors';
import React from 'react';
import {StyleSheet,View} from 'react-native';
import {sharedStyles} from '../../theme/sharedStyles';

export function ProgressBar({ value }: { value: number }) {
  return (
    <View style={S.progressTrack}>
      <View
        style={[
          S.progressFill,
          { width: `${Math.max(0, Math.min(100, value))}%` },
        ]}
      />
    </View>
  );
}

const localStyles = StyleSheet.create({
progressTrack: {
    height: 11,
    backgroundColor: '#D6E6EF',
    borderRadius: 10,
    overflow: 'hidden',
    flex: 1,
  },
progressFill: { height: '100%', backgroundColor: C.bright, borderRadius: 10 }
});
const S = {...sharedStyles, ...localStyles};

