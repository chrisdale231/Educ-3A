import {colors as C} from '../../theme/colors';
import React from 'react';
import {Image,StyleSheet,Text,View} from 'react-native';
import {sharedStyles} from '../../theme/sharedStyles';
import {navIcons} from '../../constants/assets';

function metricIcon(label: string) {
  const name = label.toLowerCase();
  if (name.includes('class') || name.includes('practice')) return navIcons[2];
  if (name.includes('learner') || name.includes('student')) return navIcons[1];
  if (name.includes('lesson') || name.includes('session')) return navIcons[3];
  if (name.includes('quiz')) return navIcons[4];
  if (name.includes('submission') || name.includes('result') || name.includes('review')) return navIcons[5];
  if (name.includes('report') || name.includes('file')) return navIcons[7];
  if (name.includes('progress') || name.includes('score') || name.includes('average')) return navIcons[6];
  return navIcons[0];
}

export function Metric({
  value,
  label,
}: {
  icon: string;
  value: string | number;
  label: string;
}) {
  return (
    <View style={S.metric}>
      <View style={S.metricIconBox}>
        <Image source={metricIcon(label)} style={S.metricImage}
          resizeMode="contain" accessibilityLabel={`${label} icon`} />
      </View>
      <View style={S.metricCopy}>
        <Text style={S.metricValue} numberOfLines={1}>
          {value}
        </Text>
        <Text style={S.metricLabel} numberOfLines={2}>
          {label}
        </Text>
      </View>
      <View style={S.metricWave} />
    </View>
  );
}

export function Metrics({
  items,
}: {
  items: Array<{ icon: string; value: string | number; label: string }>;
}) {
  return (
    <View style={S.metrics}>
      {items.map(item => (
        <Metric key={item.label} {...item} />
      ))}
    </View>
  );
}

const localStyles = StyleSheet.create({
metrics: { flexDirection: 'row', gap: 14 },
metric: {
    flex: 1,
    minWidth: 0,
    minHeight: 80,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    backgroundColor: C.white,
    borderWidth: 1,
    borderColor: C.border,
    borderRadius: 16,
    padding: 10,
    overflow: 'hidden',
    elevation: 2,
  },
metricIconBox: {
    width: 56,
    height: 56,
    borderRadius: 12,
    backgroundColor: C.light,
    alignItems: 'center',
    justifyContent: 'center',
  },
metricIcon: {
    fontFamily: 'Segoe UI Symbol',
    fontSize: 32,
    color: C.bright,
    fontWeight: '800',
  },
metricImage: { width: 36, height: 36, tintColor: C.blue },
metricCopy: { flex: 1, zIndex: 1 },
metricValue: {
    fontFamily: 'Segoe UI',
    fontWeight: '900',
    fontSize: 30,
    color: C.text,
  },
metricLabel: { fontFamily: 'Segoe UI', fontSize: 13, color: C.text },
metricWave: {
    position: 'absolute',
    width: 105,
    height: 45,
    borderRadius: 65,
    backgroundColor: '#8DEAFB',
    bottom: -27,
    right: -10,
  }
});
const S = {...sharedStyles, ...localStyles};

