import React from 'react';
import {Image,Pressable,StyleSheet,Text,View} from 'react-native';
import type {Page} from '../../ui/types';
import {NAV} from '../../constants/navigation';
import {logo} from '../../constants/assets';
import {colors as C} from '../../theme/colors';
import {sharedStyles} from '../../theme/sharedStyles';

export function TeacherSidebar({small,page,onNavigate}:{small:boolean;page:Page;onNavigate:(page:Page)=>void}) {
  return (
<View style={[S.sidebar, small ? S.sidebarSmall : S.sidebarLarge]}>
          <View style={S.brandWrap}>
            <Image
              source={logo}
              style={S.brandLogo}
              resizeMode="contain"
              accessibilityLabel="BEACON logo"
            />
            <Text style={S.brandTitle}>BEACON</Text>
            <Text style={S.brandSub}>Educational System</Text>
          </View>
          <View style={S.navList}>
            {NAV.map(([name, icon]) => (
              <Pressable
                key={name}
                accessibilityRole="button"
                accessibilityState={{ selected: page === name }}
                onPress={() => onNavigate(name)}
                style={({ pressed }) => [
                  S.navItem,
                  page === name && S.navActive,
                  pressed && S.pressed,
                ]}
              >
                <Image source={icon} style={[
                  S.navIcon,
                  { tintColor: page === name ? C.navy : C.white },
                ]} resizeMode="contain" />
                <Text
                  style={[
                    S.navLabel,
                    name === 'Lessons / Sessions' && S.navLabelLong,
                    page === name && S.navActiveText,
                  ]}
                  numberOfLines={1}
                >
                  {name}
                </Text>
              </Pressable>
            ))}
          </View>
          <View style={S.dotGrid}>
            {Array.from({ length: 15 }, (_, i) => (
              <View key={i} style={[S.dot, i % 4 === 0 && S.dotLight]} />
            ))}
          </View>
          <View style={S.sidebarWaveA} />
          <View style={S.sidebarWaveB} />
        </View>
  );
}

const localStyles = StyleSheet.create({
sidebar: {
    backgroundColor: C.navy,
    paddingHorizontal: 17,
    paddingTop: 16,
    overflow: 'hidden',
  },
sidebarSmall: { width: 218 },
sidebarLarge: { width: 254 },
brandWrap: { alignItems: 'center', marginBottom: 22 },
brandLogo: { width: 88, height: 88 },
brandTitle: {
    fontFamily: 'Segoe UI',
    color: C.white,
    fontSize: 24,
    fontWeight: '900',
    marginTop: 2,
  },
brandSub: { fontFamily: 'Segoe UI', color: C.white, fontSize: 14 },
navList: { gap: 3, zIndex: 2 },
navItem: {
    height: 43,
    borderRadius: 10,
    paddingHorizontal: 12,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 13,
  },
navActive: {
    backgroundColor: C.cyan,
    borderWidth: 1,
    borderColor: '#A5F4FF',
  },
navIcon: {
    width: 25,
    height: 25,
  },
navLabel: {
    fontFamily: 'Segoe UI',
    color: C.white,
    fontSize: 15,
    fontWeight: '600',
    flexShrink: 1,
  },
navLabelLong: { fontSize: 13, letterSpacing: -0.2 },
navActiveText: { color: C.navy, fontWeight: '800' },
dotGrid: {
    position: 'absolute',
    bottom: 80,
    left: 42,
    width: 88,
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 11,
  },
dot: { width: 5, height: 5, borderRadius: 3, backgroundColor: '#009FE8' },
dotLight: { backgroundColor: '#BDF7FF' },
sidebarWaveA: {
    position: 'absolute',
    bottom: -70,
    left: -55,
    width: 380,
    height: 145,
    borderRadius: 180,
    backgroundColor: '#008AD5',
    transform: [{ rotate: '9deg' }],
  },
sidebarWaveB: {
    position: 'absolute',
    bottom: -92,
    left: -50,
    width: 400,
    height: 130,
    borderRadius: 180,
    backgroundColor: '#3FD1F1',
    transform: [{ rotate: '-7deg' }],
  }
});
const S = {...sharedStyles, ...localStyles};

