import {colors as C} from '../../theme/colors';
import React, {useState} from 'react';
import {Pressable,ScrollView,StyleSheet,Text,View} from 'react-native';
import {sharedStyles} from '../../theme/sharedStyles';

export function Select({
  value,
  options,
  onChange,
  width,
}: {
  value: string;
  options: string[];
  onChange: (value: string) => void;
  width?: number;
}) {
  const [open, setOpen] = useState(false);
  return (
    <View style={[S.selectWrap, width ? { width } : null]}>
      <Pressable
        accessibilityRole="button"
        onPress={() => setOpen(!open)}
        style={S.select}
      >
        <Text style={S.selectText} numberOfLines={1}>
          {value}
        </Text>
        <Text style={S.selectArrow}>⌄</Text>
      </Pressable>
      {open && (
        <View style={S.selectMenu}>
          <ScrollView style={S.selectScroll}>
            {options.map(option => (
              <Pressable
                key={option}
                onPress={() => {
                  onChange(option);
                  setOpen(false);
                }}
                style={S.selectOption}
              >
                <Text style={S.selectText}>{option}</Text>
              </Pressable>
            ))}
          </ScrollView>
        </View>
      )}
    </View>
  );
}

const localStyles = StyleSheet.create({
selectWrap: { position: 'relative', minWidth: 120, zIndex: 15 },
selectScroll: { maxHeight: 215 },
select: {
    height: 38,
    borderWidth: 1,
    borderColor: '#A5CBE0',
    backgroundColor: C.white,
    borderRadius: 9,
    paddingHorizontal: 11,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
selectText: {
    fontFamily: 'Segoe UI',
    color: C.text,
    fontSize: 12,
    flexShrink: 1,
  },
selectMenu: {
    position: 'absolute',
    top: 40,
    left: 0,
    right: 0,
    backgroundColor: C.white,
    borderWidth: 1,
    borderColor: C.border,
    borderRadius: 9,
    zIndex: 50,
    elevation: 7,
  },
selectOption: {
    paddingHorizontal: 11,
    paddingVertical: 9,
    borderBottomWidth: 1,
    borderBottomColor: C.border,
  }
});
const S = {...sharedStyles, ...localStyles};

