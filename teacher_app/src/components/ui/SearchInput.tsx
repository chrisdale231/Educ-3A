import React from 'react';
import {StyleSheet,Text,TextInput,View} from 'react-native';
import {colors as C} from '../../theme/colors';
import {sharedStyles} from '../../theme/sharedStyles';

export function Search({
  value,
  onChange,
  placeholder,
}: {
  value: string;
  onChange: (text: string) => void;
  placeholder: string;
}) {
  return (
    <View style={S.search}>
      <Text style={S.searchGlyph}>⌕</Text>
      <TextInput
        accessibilityLabel={placeholder}
        placeholder={placeholder}
        placeholderTextColor={C.muted}
        value={value}
        onChangeText={onChange}
        style={S.searchInput}
      />
    </View>
  );
}

const localStyles = StyleSheet.create({
search: {
    flex: 1,
    minWidth: 130,
    height: 39,
    flexDirection: 'row',
    alignItems: 'center',
    borderRadius: 9,
    borderWidth: 1,
    borderColor: '#A5CBE0',
    backgroundColor: C.white,
    paddingHorizontal: 10,
  },
searchGlyph: {
    fontFamily: 'Segoe UI Symbol',
    fontSize: 23,
    color: C.blue,
    marginRight: 6,
  },
searchInput: {
    flex: 1,
    color: C.text,
    fontFamily: 'Segoe UI',
    paddingVertical: 4,
    fontSize: 13,
  }
});
const S = {...sharedStyles, ...localStyles};

