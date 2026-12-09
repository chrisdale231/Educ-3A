import React from 'react';
import {Pressable,StyleSheet,Text,View} from 'react-native';
import {colors as C} from '../../theme/colors';
import {sharedStyles} from '../../theme/sharedStyles';

export function Cell({
  text,
  flex = 1,
  bold,
  color,
}: {
  text: string;
  flex?: number;
  bold?: boolean;
  color?: string;
}) {
  return (
    <Text
      numberOfLines={1}
      style={[S.cell, { flex, color: color ?? C.text }, bold && S.cellBold]}
    >
      {text}
    </Text>
  );
}

export function Table({
  headers,
  children,
}: React.PropsWithChildren<{ headers: Array<[string, number]> }>) {
  return (
    <View style={S.table}>
      <View style={S.tableHeader}>
        {headers.map(([label, flex], i) => (
          <Cell key={i} text={label} flex={flex} bold />
        ))}
      </View>
      {children}
    </View>
  );
}

export function Row({
  children,
  selected,
  onPress,
}: React.PropsWithChildren<{ selected?: boolean; onPress?: () => void }>) {
  return (
    <Pressable
      onPress={onPress}
      disabled={!onPress}
      style={[S.tableRow, selected && S.rowSelected]}
    >
      {children}
    </Pressable>
  );
}

const localStyles = StyleSheet.create({
table: {
    borderWidth: 1,
    borderColor: C.border,
    borderRadius: 9,
    overflow: 'hidden',
  },
tableHeader: {
    height: 34,
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: C.light,
    paddingHorizontal: 8,
  },
tableRow: {
    height: 32,
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 8,
    borderTopWidth: 1,
    borderTopColor: '#E1EDF4',
  },
rowSelected: { backgroundColor: '#D5F2FD' },
cell: { fontFamily: 'Segoe UI', fontSize: 11, paddingHorizontal: 4 },
cellBold: { fontWeight: '800' }
});
const S = {...sharedStyles, ...localStyles};

