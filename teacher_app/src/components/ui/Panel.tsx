import {colors as C} from '../../theme/colors';
import React from 'react';
import {StyleSheet,Text,View} from 'react-native';
import {sharedStyles} from '../../theme/sharedStyles';

export function Panel({
  title,
  action,
  children,
  style,
}: React.PropsWithChildren<{
  title: string;
  action?: React.ReactNode;
  style?: object;
}>) {
  return (
    <View style={[S.panel, style]}>
      <View style={S.panelHeader}>
        <Text style={S.panelTitle}>{title}</Text>
        {action}
      </View>
      {children}
    </View>
  );
}

const localStyles = StyleSheet.create({
panel: {
    backgroundColor: C.white,
    borderRadius: 17,
    borderWidth: 1,
    borderColor: C.border,
    padding: 11,
    gap: 7,
    shadowColor: C.deep,
    shadowOpacity: 0.11,
    shadowRadius: 8,
    elevation: 2,
  },
panelHeader: {
    minHeight: 28,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 8,
  }
});
const S = {...sharedStyles, ...localStyles};

