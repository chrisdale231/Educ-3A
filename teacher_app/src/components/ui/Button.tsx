import {colors as C} from '../../theme/colors';
import React from 'react';
import {Pressable,StyleSheet,Text} from 'react-native';
import {sharedStyles} from '../../theme/sharedStyles';

export function Button({
  label,
  onPress,
  disabled,
  primary,
  danger,
}: {
  label: string;
  onPress?: () => void | Promise<void>;
  disabled?: boolean;
  primary?: boolean;
  danger?: boolean;
}) {
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityState={{ disabled: disabled || !onPress }}
      onPress={onPress}
      disabled={disabled || !onPress}
      style={({ pressed }) => [
        S.button,
        primary && S.buttonPrimary,
        danger && S.buttonDanger,
        (disabled || !onPress) && S.buttonDisabled,
        pressed && S.pressed,
      ]}
    >
      <Text
        style={[
          S.buttonText,
          primary && S.buttonPrimaryText,
          danger && S.buttonDangerText,
        ]}
      >
        {label}
      </Text>
    </Pressable>
  );
}

const localStyles = StyleSheet.create({
button: {
    minHeight: 38,
    paddingHorizontal: 14,
    paddingVertical: 7,
    borderRadius: 10,
    borderWidth: 1,
    borderColor: C.blue,
    backgroundColor: C.white,
    alignItems: 'center',
    justifyContent: 'center',
  },
buttonPrimary: { backgroundColor: C.blue, borderColor: C.bright },
buttonDanger: { borderColor: C.error },
buttonDisabled: { opacity: 0.42 },
buttonText: {
    fontFamily: 'Segoe UI',
    color: C.blue,
    fontSize: 13,
    fontWeight: '700',
  },
buttonPrimaryText: { color: C.white },
buttonDangerText: { color: C.error }
});
const S = {...sharedStyles, ...localStyles};

