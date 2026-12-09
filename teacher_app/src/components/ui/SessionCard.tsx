import React from 'react';
import {Image,Pressable,StyleSheet,Text,View} from 'react-native';
import type {DashboardData} from '../../types';
import {lessonIcons,lockIcon,unlockIcon} from '../../constants/assets';
import {colors as C} from '../../theme/colors';
import {StatusIndicator} from './StatusIndicator';

type SessionAccess = DashboardData['sessionAccess'][number];

export function SessionCard({number,width,selected,access,canManage,className,onSelect,onChangeAccess}:{
  number:number;width:number;selected:boolean;access?:SessionAccess;canManage:boolean;
  className?:string;onSelect:()=>void;onChangeAccess:(locked:boolean)=>void;
}) {
  const locked = access?.locked ?? false;
  return (
    <Pressable accessibilityRole="button" accessibilityLabel={`Show Session ${number}`}
      onPress={onSelect} style={[S.lessonStripCard,{width},selected && S.lessonStripCardSelected]}>
      <View style={S.lessonStripHeading}>
        <Image source={lessonIcons[number-1]} style={[S.lessonStripIcon,{tintColor:C.bright}]} resizeMode="contain" />
        <Text style={S.lessonStripTitle} numberOfLines={1}>Session {number}</Text>
      </View>
      {canManage ? (
        <Pressable accessibilityRole="switch"
          accessibilityLabel={`${locked ? 'Unlock' : 'Lock'} Session ${number} for ${className ?? 'class'}`}
          accessibilityState={{checked:!locked}}
          onPress={event=>{event.stopPropagation();onChangeAccess(!locked);}}
          style={[S.lessonAccessPill,locked?S.lessonAccessLocked:S.lessonAccessUnlocked]}>
          <Text style={S.lessonAccessText}>{locked?'Locked':'Unlocked'}</Text>
          <Image source={locked?lockIcon:unlockIcon} style={S.lessonAccessIcon} resizeMode="contain" />
        </Pressable>
      ) : (
        <View style={S.lessonAccessUnavailable}>
          <Text style={S.lessonAccessUnavailableText}>Sync class</Text>
        </View>
      )}
      <StatusIndicator status={access?.syncStatus} />
    </Pressable>
  );
}

const S = StyleSheet.create({
  lessonStripCard:{height:78,paddingHorizontal:7,paddingVertical:7,borderRadius:13,borderWidth:1,borderColor:C.border,backgroundColor:C.white,alignItems:'center',justifyContent:'center',gap:5,elevation:2},
  lessonStripCardSelected:{borderColor:C.bright,backgroundColor:'#DDF7FF',elevation:5},
  lessonStripHeading:{flexDirection:'row',alignItems:'center',justifyContent:'center',gap:6},
  lessonStripIcon:{width:23,height:23},
  lessonStripTitle:{fontFamily:'Segoe UI',fontSize:13,fontWeight:'900',color:C.text},
  lessonAccessPill:{minWidth:86,height:24,borderRadius:14,paddingHorizontal:8,flexDirection:'row',alignItems:'center',justifyContent:'center',gap:4},
  lessonAccessLocked:{backgroundColor:C.error},
  lessonAccessUnlocked:{backgroundColor:'#08B825'},
  lessonAccessText:{fontFamily:'Segoe UI',color:C.white,fontSize:11,fontWeight:'800'},
  lessonAccessIcon:{width:15,height:15},
  lessonAccessUnavailable:{height:24,borderRadius:14,paddingHorizontal:8,alignItems:'center',justifyContent:'center',backgroundColor:'#E7F3FA'},
  lessonAccessUnavailableText:{fontFamily:'Segoe UI',color:C.muted,fontSize:11,fontWeight:'800'},
});
