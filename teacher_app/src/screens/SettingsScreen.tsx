import {backendConfigured} from '../config';
import {teacherDatabaseFile} from '../data/database';
import {logo} from '../constants/assets';
import {colors as C} from '../theme/colors';
import React, {useState} from 'react';
import {Image,Modal,Pressable,StyleSheet,Switch,Text,TextInput,View} from 'react-native';

import type {TeacherInterfaceProps as Props} from '../ui/types';
import {Button} from '../components/ui/Button';
import {Panel} from '../components/ui/Panel';
import {Empty} from '../components/ui/EmptyState';
import {InfoLine} from '../components/ui/InfoLine';
import {sharedStyles} from '../theme/sharedStyles';

export function SettingsScreen({
  message,
  pending,
  syncing,
  autoSync,
  onChangeAutoSync,
  lastSyncedAt,
  signedInEmail,
  teacherName,
  schemaVersion,
  onSync,
  onSignOut,
  onUpdateTeacherName,
  tab,
  setTab,
  version: appVersion,
}: Props & { tab: string; setTab: (v: string) => void; version: string }) {
  const [editing, setEditing] = useState(false);
  const [draftName, setDraftName] = useState('');
  const [editError, setEditError] = useState<string>();
  const [saving, setSaving] = useState(false);
  const saveName = async () => {
    setSaving(true);
    try {
      const error = await onUpdateTeacherName(draftName);
      setEditError(error);
      if (!error) setEditing(false);
    } finally {setSaving(false);}
  };
  return (
    <View style={S.pageBody}>
      <View style={S.settingsLayout}>
        <Panel title="Settings" style={S.settingsMenu}>
          {['Profile', 'Sync', 'Notifications', 'Database', 'App Info'].map(
            (item, i) => (
              <Pressable
                key={item}
                onPress={() => setTab(item)}
                style={[S.settingsItem, tab === item && S.settingsActive]}
              >
                <Text style={S.settingsIcon}>
                  {['♟', '⟳', '♧', '▤', 'ⓘ'][i]}
                </Text>
                <Text style={S.cardTitle}>{item}</Text>
              </Pressable>
            ),
          )}
        </Panel>
        <View style={S.settingsContent}>
          {tab === 'Profile' && (
            <Panel title="Teacher Account">
              <View style={S.profileIdentity}>
                <View style={S.largeAvatar}>
                  <Text style={S.largeAvatarText}>T</Text>
                </View>
                <View style={S.flexOne}>
                  <Text style={S.profileName}>
                    {teacherName ?? signedInEmail ?? 'Teacher Account'}
                  </Text>
                  <Text style={S.muted}>Physics of Fluids</Text>
                  <Text style={S.countBadge}>Teacher</Text>
                </View>
                <Button label="Edit Profile" onPress={signedInEmail ? () => {
                  setDraftName(teacherName ?? ''); setEditError(undefined); setEditing(true);
                } : undefined} />
                <Button
                  label="Sign Out"
                  onPress={signedInEmail ? onSignOut : undefined}
                  danger
                />
              </View>
            </Panel>
          )}
          {(tab === 'Profile' || tab === 'Sync' || tab === 'Database') && (
            <Panel
              title={tab === 'Database' ? 'Local Database' : 'Sync Settings'}
            >
              <Text style={S.sectionLead}>Offline-first enabled</Text>
              <Text style={S.muted}>
                Your data is saved locally and synchronized when signed in and
                online.
              </Text>
              <InfoLine
                label="Local Database Path"
                value={teacherDatabaseFile}
              />
              <View style={S.inline}>
                <Text style={S.muted}>Auto-Sync (every 30 seconds)</Text>
                <Switch accessibilityLabel="Automatic synchronization" value={autoSync}
                  onValueChange={onChangeAutoSync} />
              </View>
              <InfoLine label="Last Successful Sync"
                value={lastSyncedAt ? new Date(lastSyncedAt).toLocaleString() : 'Never'} />
              <InfoLine label="Pending Changes" value={String(pending)} />
              <InfoLine label="Schema Version" value={schemaVersion === undefined ? 'Unavailable' : String(schemaVersion)} />
              <InfoLine label="Connection" value={message} />
              <View style={S.inline}>
                <Button
                  label={syncing ? 'Syncing…' : '⟳ Sync Now'}
                  onPress={onSync}
                  disabled={syncing}
                  primary
                />
              </View>
            </Panel>
          )}
          {(tab === 'Profile' ||
            tab === 'Notifications' ||
            tab === 'App Info') && (
            <View style={S.twoColumns}>
              {(tab === 'Profile' || tab === 'Notifications') && (
                <Panel title="Notifications" style={S.wideColumn}>
                  <Empty text="Notification preferences are not supported by the current app." />
                </Panel>
              )}
              {(tab === 'Profile' || tab === 'App Info') && (
                <Panel title="Application Info" style={S.narrowColumn}>
                  <View style={S.appInfoBrand}>
                    <Image
                      source={logo}
                      style={S.infoLogo}
                      resizeMode="contain"
                    />
                    <View>
                      <Text style={S.brandInfoTitle}>BEACON</Text>
                      <Text style={S.muted}>Educational System</Text>
                    </View>
                  </View>
                  <InfoLine label="Application" value="BEACON Teacher" />
                  <InfoLine label="Version" value={appVersion} />
                  <InfoLine label="Database" value="Local SQLite" />
                  <InfoLine label="Platform" value="Windows" />
                  <InfoLine
                    label="Backend"
                    value={backendConfigured ? 'Configured' : 'Offline demo'}
                  />
                </Panel>
              )}
            </View>
          )}
        </View>
      </View>
      <Modal visible={editing} transparent animationType="fade" onRequestClose={() => setEditing(false)}>
        <View style={S.modalBackdrop}>
          <View style={S.modalCard}>
            <Text style={S.profileName}>Edit Teacher Profile</Text>
            <Text style={S.muted}>Display name</Text>
            <TextInput value={draftName} onChangeText={setDraftName}
              accessibilityLabel="Teacher display name" maxLength={80} style={S.editInput} />
            {editError && <Text style={S.editError}>{editError}</Text>}
            <View style={S.inline}>
              <Button label="Cancel" onPress={() => setEditing(false)} />
              <Button label={saving ? 'Saving…' : 'Save'} disabled={saving} onPress={saveName} primary />
            </View>
          </View>
        </View>
      </Modal>
    </View>
  );
}

const localStyles = StyleSheet.create({
settingsLayout: { flexDirection: 'row', gap: 14 },
settingsMenu: { width: 190, alignSelf: 'flex-start' },
settingsContent: { flex: 1, gap: 14 },
settingsItem: {
    height: 45,
    borderRadius: 9,
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 10,
    gap: 11,
  },
settingsActive: { backgroundColor: C.light },
settingsIcon: {
    fontFamily: 'Segoe UI Symbol',
    fontSize: 21,
    color: C.blue,
    width: 25,
  },
appInfoBrand: { flexDirection: 'row', alignItems: 'center', gap: 8 },
infoLogo: { width: 58, height: 58 },
brandInfoTitle: {
    fontFamily: 'Segoe UI',
    color: C.text,
    fontSize: 18,
    fontWeight: '900',
  },
  modalBackdrop: {flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: '#00183F99'},
  modalCard: {width: 480, maxWidth: '90%', padding: 24, borderRadius: 18,
    backgroundColor: '#FFFFFF', borderWidth: 2, borderColor: C.blue, gap: 12},
  editInput: {borderWidth: 1, borderColor: C.border, borderRadius: 8,
    paddingHorizontal: 12, paddingVertical: 8, color: C.text, fontSize: 16},
  editError: {color: C.error},
});
const S = {...sharedStyles, ...localStyles};

