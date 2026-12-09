import {colors as C} from '../../../theme/colors';
import React from 'react';
import {StyleSheet,Text,View} from 'react-native';
import {Empty} from '../../../components/ui/EmptyState';
import {sharedStyles} from '../../../theme/sharedStyles';

export function Bars({
  values,
  emptyText,
}: {
  values: Array<number | undefined>;
  emptyText: string;
}) {
  if (!values.some(value => value !== undefined))
    return <Empty text={emptyText} />;
  return (
    <View style={S.barChart}>
      {values.map((value, i) => (
        <View key={i} style={S.barSlot}>
          <Text style={S.barValue}>
            {value === undefined ? '—' : `${value}%`}
          </Text>
          <View style={S.barArea}>
            <View
              style={[
                S.bar,
                { height: `${Math.max(2, value ?? 2)}%` },
                value === undefined && S.barMissing,
              ]}
            />
          </View>
          <Text style={S.barLabel}>S{i + 1}</Text>
        </View>
      ))}
    </View>
  );
}

const localStyles = StyleSheet.create({
barChart: {
    height: 145,
    flexDirection: 'row',
    alignItems: 'flex-end',
    justifyContent: 'space-around',
    borderBottomWidth: 1,
    borderBottomColor: C.blue,
    paddingHorizontal: 8,
  },
barSlot: {
    flex: 1,
    height: '100%',
    alignItems: 'center',
    justifyContent: 'flex-end',
    marginHorizontal: 4,
  },
barArea: { height: 110, width: '100%', justifyContent: 'flex-end' },
bar: {
    width: '100%',
    backgroundColor: C.bright,
    borderTopLeftRadius: 7,
    borderTopRightRadius: 7,
  },
barMissing: { opacity: 0.15 },
barValue: {
    fontFamily: 'Segoe UI',
    fontSize: 11,
    color: C.text,
    fontWeight: '800',
  },
barLabel: {
    fontFamily: 'Segoe UI',
    fontSize: 11,
    color: C.text,
    fontWeight: '700',
  }
});
const S = {...sharedStyles, ...localStyles};

