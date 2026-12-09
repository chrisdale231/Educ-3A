import {colors as C} from '../../../theme/colors';
import React from 'react';
import {StyleSheet,Text,View} from 'react-native';
import {sharedStyles} from '../../../theme/sharedStyles';

export function Donut({ value, label }: { value: number; label: string }) {
  const activeSegments = Math.round(Math.max(0, Math.min(100, value)) * 0.4);
  return (
    <View style={S.donut}>
      {Array.from({ length: 40 }, (_, i) => {
        const angle = -90 + i * 9;
        const radians = (angle * Math.PI) / 180;
        const position = {
          left: 60 + 52 * Math.cos(radians),
          top: 56 + 52 * Math.sin(radians),
          transform: [{ rotate: `${angle + 90}deg` as `${number}deg` }],
        };
        return (
          <View
            key={i}
            style={[
              S.donutSegment,
              position,
              i < activeSegments
                ? S.donutSegmentActive
                : S.donutSegmentInactive,
            ]}
          />
        );
      })}
      <View style={S.donutInner}>
        <Text style={S.donutValue}>{value}%</Text>
        <Text style={S.donutLabel}>{label}</Text>
      </View>
    </View>
  );
}

const localStyles = StyleSheet.create({
donut: {
    width: 126,
    height: 126,
    borderRadius: 63,
    position: 'relative',
    alignItems: 'center',
    justifyContent: 'center',
  },
donutSegment: { position: 'absolute', width: 6, height: 15, borderRadius: 3 },
donutSegmentActive: { backgroundColor: C.bright },
donutSegmentInactive: { backgroundColor: C.light },
donutInner: { alignItems: 'center', justifyContent: 'center' },
donutValue: {
    fontFamily: 'Segoe UI',
    fontSize: 26,
    fontWeight: '900',
    color: C.text,
  },
donutLabel: { fontFamily: 'Segoe UI', fontSize: 11, color: C.text }
});
const S = {...sharedStyles, ...localStyles};

