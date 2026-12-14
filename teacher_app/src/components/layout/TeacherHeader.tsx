import React from 'react';
import {Image,Pressable,StyleSheet,Text,TextInput,View} from 'react-native';
import type {Page,TeacherInterfaceProps} from '../../ui/types';
import {descriptions} from '../../constants/navigation';
import {logo} from '../../constants/assets';
import {Button} from '../../components/ui/Button';
import {colors as C} from '../../theme/colors';
import {sharedStyles} from '../../theme/sharedStyles';

export type TeacherHeaderProps = Parameters<typeof TeacherHeader>[0];
export function TeacherHeader({page,small,props,accountOpen,setAccountOpen,email,setEmail,password,setPassword,name,setName,confirmPassword,setConfirmPassword,invitation,setInvitation,registering,setRegistering,authError,authNotice,authBusy,signIn,register}:{page:Page;small:boolean;props:TeacherInterfaceProps;accountOpen:boolean;setAccountOpen:(value:boolean)=>void;email:string;setEmail:(value:string)=>void;password:string;setPassword:(value:string)=>void;name:string;setName:(value:string)=>void;confirmPassword:string;setConfirmPassword:(value:string)=>void;invitation:string;setInvitation:(value:string)=>void;registering:boolean;setRegistering:(value:boolean)=>void;authError?:string;authNotice?:string;authBusy:boolean;signIn:()=>Promise<void>;register:()=>Promise<void>}) {
  const syncFailed = /offline|failed|error|download failed/i.test(props.message);
  return (
<View style={S.header}>
            <View style={S.headerTitleWrap}>
              <Text style={S.pageTitle}>
                {page === 'Overview' ? 'Teacher Dashboard' : page}
              </Text>
              <Text style={S.pageDescription} numberOfLines={1}>
                {descriptions[page]}
              </Text>
            </View>
            {page === 'Lessons / Sessions' && !small && (
              <View pointerEvents="none" style={S.headerBrand}>
                <Image source={logo} style={S.headerBrandIcon} resizeMode="contain" />
                <Text style={S.headerBrandText}>BEACON</Text>
              </View>
            )}
            <View style={S.headerRight}>
              <View style={S.syncStatus}>
                <Text
                  style={[
                    S.syncTitle,
                    { color: props.syncing ? C.blue : props.pending || syncFailed || !props.lastSyncedAt ? C.warning : C.success },
                  ]}
                >
                  {props.syncing ? 'Syncing' : props.pending
                    ? `${props.pending} Pending Sync`
                    : !props.signedInEmail ? 'Sign In Required'
                    : syncFailed
                    ? 'Sync Failed'
                    : props.lastSyncedAt ? 'Synced' : 'Offline Cache Ready'}
                </Text>
                <Text style={S.syncDetail} numberOfLines={1}>
                  {syncFailed ? props.message : props.lastSyncedAt
                    ? `Last successful pull: ${new Date(props.lastSyncedAt).toLocaleString()}` : props.message}
                </Text>
              </View>
              <Button
                label={!props.signedInEmail ? 'Sign In / Register' : props.syncing ? 'Syncing…' : '⟳  Sync Now'}
                onPress={!props.signedInEmail ? () => setAccountOpen(true) : props.onSync}
                disabled={props.syncing}
                primary
              />
              <View style={S.accountWrap}>
                <Pressable
                  accessibilityRole="button"
                  onPress={() => setAccountOpen(!accountOpen)}
                  style={S.accountTrigger}
                >
                  <View style={S.avatar}>
                    {page === 'Lessons / Sessions' ? (
                      <View style={S.avatarPerson} accessibilityLabel="Teacher profile icon">
                        <View style={S.avatarHead} />
                        <View style={S.avatarShoulders} />
                      </View>
                    ) : (
                      <Text style={S.avatarGlyph}>●</Text>
                    )}
                  </View>
                  <View>
                    <Text style={S.accountName} numberOfLines={1}>
                      {props.teacherName ?? props.signedInEmail ?? 'Teacher Account'}
                    </Text>
                    <Text style={S.accountSub}>Physics of Fluids</Text>
                  </View>
                  <Text style={S.chevron}>⌄</Text>
                </Pressable>
                {accountOpen && (
                  <View style={S.accountPopover}>
                    {props.signedInEmail ? (
                      <>
                        <Text style={S.accountName}>{props.signedInEmail}</Text>
                        <Button label="Sign Out" onPress={props.onSignOut} />
                      </>
                    ) : (
                      <>
                        <Text style={S.panelTitle}>{registering ? 'Create teacher account' : 'Teacher sign in'}</Text>
                        {registering && (
                          <TextInput
                            accessibilityLabel="Teacher invitation code"
                            placeholder="Teacher invitation code"
                            autoCapitalize="none"
                            autoCorrect={false}
                            value={invitation}
                            onChangeText={setInvitation}
                            style={S.input}
                          />
                        )}
                        {registering && (
                          <TextInput
                            accessibilityLabel="Full name"
                            placeholder="Full name"
                            value={name}
                            onChangeText={setName}
                            style={S.input}
                          />
                        )}
                        <TextInput
                          accessibilityLabel="BEACON teacher email"
                          placeholder="BEACON teacher email"
                          keyboardType="email-address"
                          autoCapitalize="none"
                          autoCorrect={false}
                          value={email}
                          onChangeText={setEmail}
                          style={S.input}
                        />
                        <TextInput
                          accessibilityLabel="Password"
                          placeholder={registering ? 'Create password (8+ characters)' : 'Password'}
                          secureTextEntry
                          value={password}
                          onChangeText={setPassword}
                          style={S.input}
                        />
                        {registering && (
                          <TextInput
                            accessibilityLabel="Confirm password"
                            placeholder="Confirm password"
                            secureTextEntry
                            value={confirmPassword}
                            onChangeText={setConfirmPassword}
                            style={S.input}
                          />
                        )}
                        {authError && (
                          <Text style={S.errorText}>{authError}</Text>
                        )}
                        {authNotice && <Text style={S.noticeText}>{authNotice}</Text>}
                        <Button
                          label={authBusy ? 'Please wait…' : registering ? 'Create Account' : 'Sign In'}
                          onPress={registering ? register : signIn}
                          disabled={authBusy}
                          primary
                        />
                        <Pressable accessibilityRole="button" onPress={() => setRegistering(!registering)}>
                          <Text style={S.switchMode}>{registering ? 'Already have an account? Sign in' : 'New to BEACON? Create an account'}</Text>
                        </Pressable>
                        <Text style={S.muted}>Offline access uses your previously verified local teacher cache.</Text>
                      </>
                    )}
                  </View>
                )}
              </View>
            </View>
          </View>
  );
}

const localStyles = StyleSheet.create({
header: {
    height: 100,
    paddingHorizontal: 24,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    zIndex: 20,
    backgroundColor: '#F8FCFF',
    borderBottomWidth: 1,
    borderBottomColor: C.border,
  },
headerTitleWrap: {
    flex: 1,
    borderLeftWidth: 5,
    borderLeftColor: C.bright,
    paddingLeft: 18,
    marginRight: 18,
  },
headerBrand: {
    position: 'absolute',
    left: '50%',
    marginLeft: -78,
    top: 25,
    width: 156,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
  },
headerBrandIcon: { width: 38, height: 38 },
headerBrandText: {
    fontFamily: 'Segoe UI',
    fontSize: 20,
    fontWeight: '900',
    color: C.deep,
  },
pageTitle: {
    fontFamily: 'Segoe UI',
    color: C.text,
    fontSize: 29,
    fontWeight: '900',
  },
pageDescription: { fontFamily: 'Segoe UI', color: C.deep, fontSize: 14 },
headerRight: { flexDirection: 'row', alignItems: 'center', gap: 15 },
syncStatus: { maxWidth: 245 },
syncTitle: { fontFamily: 'Segoe UI', fontWeight: '800', fontSize: 14 },
syncDetail: {
    fontFamily: 'Segoe UI',
    color: C.deep,
    fontSize: 11,
    maxWidth: 225,
  },
accountWrap: { position: 'relative' },
accountTrigger: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 9,
    paddingLeft: 12,
    borderLeftWidth: 1,
    borderLeftColor: C.border,
  },
avatar: {
    width: 44,
    height: 44,
    borderRadius: 22,
    backgroundColor: C.bright,
    alignItems: 'center',
    justifyContent: 'center',
  },
avatarGlyph: { color: C.white, fontSize: 28, lineHeight: 36 },
avatarPerson: { alignItems: 'center', justifyContent: 'center', gap: 2 },
avatarHead: { width: 14, height: 14, borderRadius: 7, backgroundColor: C.white },
avatarShoulders: { width: 28, height: 14, borderTopLeftRadius: 14, borderTopRightRadius: 14, borderBottomLeftRadius: 3, borderBottomRightRadius: 3, backgroundColor: C.white },
accountName: {
    fontFamily: 'Segoe UI',
    fontWeight: '800',
    color: C.text,
    fontSize: 13,
    maxWidth: 170,
  },
accountSub: { fontFamily: 'Segoe UI', color: C.deep, fontSize: 11 },
chevron: { fontSize: 22, color: C.navy },
accountPopover: {
    position: 'absolute',
    top: 55,
    right: 0,
    width: 320,
    padding: 14,
    backgroundColor: C.white,
    borderWidth: 1,
    borderColor: C.border,
    borderRadius: 15,
    gap: 9,
    zIndex: 50,
    elevation: 8,
  },
input: {
    height: 38,
    borderWidth: 1,
    borderColor: C.border,
    borderRadius: 8,
    backgroundColor: C.white,
    paddingHorizontal: 10,
    color: C.text,
  },
errorText: { color: C.error, fontSize: 12 },
noticeText: { color: C.success, fontSize: 12 },
switchMode: { color: C.blue, fontSize: 12, textAlign: 'center', fontWeight: '700' },
});
const S = {...sharedStyles, ...localStyles};


