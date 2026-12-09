import {colors as C} from '../../theme/colors';
import React from 'react';
import {StyleSheet,Text} from 'react-native';
import {sharedStyles} from '../../theme/sharedStyles';

export function Empty({ text }: { text: string }) {
  return <Text style={S.empty}>{text}</Text>;
}

const localStyles = StyleSheet.create({
empty: {
    fontFamily: 'Segoe UI',
    color: C.muted,
    fontSize: 13,
    textAlign: 'center',
    paddingVertical: 24,
  }
});
const S = {...sharedStyles, ...localStyles};

