import {colors as C} from '../../theme/colors';
import React from 'react';
import {StyleSheet,Text,View} from 'react-native';
import {sharedStyles} from '../../theme/sharedStyles';

export function InfoLine({ label, value }: { label: string; value: string }) {
  return (
    <View style={S.infoLine}>
      <Text style={S.infoLabel} numberOfLines={1}>
        {label}
      </Text>
      <Text style={S.infoValue} numberOfLines={1}>
        {value}
      </Text>
    </View>
  );
}

const localStyles = StyleSheet.create({
infoLine: {
    minHeight: 28,
    flexDirection: 'row',
    alignItems: 'center',
    borderBottomWidth: 1,
    borderBottomColor: '#E1EDF4',
    gap: 10,
  },
infoLabel: {
    fontFamily: 'Segoe UI',
    color: C.deep,
    fontSize: 12,
    fontWeight: '700',
    flex: 1,
  },
infoValue: { fontFamily: 'Segoe UI', color: C.text, fontSize: 12, flex: 1.5 }
});
const S = {...sharedStyles, ...localStyles};

