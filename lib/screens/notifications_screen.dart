import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../notifications_sync.dart';
import '../services/local_notifications.dart';
import '../widgets/design.dart';

/// Localized title/body for a notification (shared with the local
/// reminder scheduler).
({String title, String body}) notificationText(
  AppLocalizations l10n,
  AppNotification n,
) {
  final days = n.daysAway ?? 0;
  return switch (n.kind) {
    NotificationKind.birthday => (
      title: n.memberName,
      body: days == 0 ? l10n.birthdayToday : l10n.birthdayIn(days),
    ),
    NotificationKind.anniversary => (
      title: n.memberName,
      body: days == 0 ? l10n.anniversaryToday : l10n.anniversaryIn(days),
    ),
    NotificationKind.remembrance => (
      title: n.memberName,
      body: days == 0 ? l10n.remembranceToday : l10n.remembranceIn(days),
    ),
    NotificationKind.newMember => (
      title: l10n.newMemberJoined(n.memberName),
      body: '',
    ),
    NotificationKind.linkRequest => (
      title: l10n.linkRequestReceived(n.memberName),
      body: '',
    ),
    NotificationKind.albumPhoto => (
      title: l10n.albumPhotoAdded(n.memberName),
      body: '',
    ),
    NotificationKind.familyEvent => (
      title: n.daysAway == null
          ? l10n.eventCreatedNote(n.memberName)
          : l10n.eventReminder(n.memberName),
      body: n.daysAway == null
          ? ''
          : (n.daysAway == 0 ? l10n.today : l10n.daysAway(n.daysAway!)),
    ),
    NotificationKind.eventMedia => (
      title: l10n.eventMediaAdded(n.memberName),
      body: '',
    ),
    _ => (title: n.title, body: n.body),
  };
}

IconData _iconFor(String kind) => switch (kind) {
  NotificationKind.birthday => Icons.cake_rounded,
  NotificationKind.anniversary => Icons.favorite_rounded,
  NotificationKind.remembrance => Icons.local_florist_rounded,
  NotificationKind.newMember => Icons.person_add_alt_1_rounded,
  NotificationKind.linkRequest => Icons.link_rounded,
  NotificationKind.albumPhoto => Icons.photo_library_rounded,
  NotificationKind.familyEvent => Icons.event_rounded,
  NotificationKind.eventMedia => Icons.perm_media_rounded,
  _ => Icons.notifications_rounded,
};

/// Notification centre: birthdays, anniversaries, remembrance days,
/// new members, link requests and album activity, with settings.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        actions: [
          IconButton(
            tooltip: l10n.notificationSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationSettingsScreen(),
              ),
            ),
          ),
          if (state.unreadNotifications > 0)
            TextButton(
              onPressed: state.markAllNotificationsRead,
              child: Text(l10n.markAllRead),
            ),
        ],
      ),
      body: HeritageBackground(
        child: state.notifications.isEmpty
            ? Center(child: Text(l10n.noNotifications))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  for (final n in state.notifications)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () => state.markNotificationRead(n.id),
                        child: Row(
                          children: [
                            Medallion(icon: _iconFor(n.kind), size: 44),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    notificationText(l10n, n).title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: n.read
                                              ? FontWeight.w500
                                              : FontWeight.w800,
                                        ),
                                  ),
                                  if (notificationText(l10n, n).body.isNotEmpty)
                                    Text(notificationText(l10n, n).body),
                                  if (n.years != null && n.years! > 0)
                                    Text(
                                      n.kind == NotificationKind.anniversary
                                          ? l10n.yearsTogether(n.years!)
                                          : l10n.turningYears(n.years!),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                ],
                              ),
                            ),
                            if (!n.read)
                              const Icon(
                                Icons.circle,
                                size: 10,
                                color: Heritage.gold,
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final prefs = state.notificationPrefs;
    Future<void> save() async {
      await state.setNotificationPrefs(prefs);
      // Re-schedule on-device reminders with the new settings.
      await LocalReminderService.instance.scheduleReminders(
        state.notifications.where((n) => n.daysAway != null).toList(),
        titleFor: (n) => notificationText(l10n, n).title,
        bodyFor: (n) => notificationText(l10n, n).body,
        leadDays: prefs.remindDaysBefore,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationSettings)),
      body: HeritageBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.cake_rounded),
                    title: Text(l10n.notifyBirthdays),
                    value: prefs.birthdays,
                    onChanged: (v) async {
                      prefs.birthdays = v;
                      await save();
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.favorite_rounded),
                    title: Text(l10n.notifyAnniversaries),
                    value: prefs.anniversaries,
                    onChanged: (v) async {
                      prefs.anniversaries = v;
                      await save();
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.local_florist_rounded),
                    title: Text(l10n.notifyRemembrances),
                    value: prefs.remembrances,
                    onChanged: (v) async {
                      prefs.remembrances = v;
                      await save();
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.event_rounded),
                    title: Text(l10n.notifyEvents),
                    value: prefs.events,
                    onChanged: (v) async {
                      prefs.events = v;
                      await save();
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.people_rounded),
                    title: Text(l10n.notifyFamilyActivity),
                    value: prefs.familyActivity,
                    onChanged: (v) async {
                      prefs.familyActivity = v;
                      await save();
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.schedule_rounded),
                    title: Text(l10n.remindDaysBefore(prefs.remindDaysBefore)),
                    subtitle: Slider(
                      value: prefs.remindDaysBefore.toDouble(),
                      min: 0,
                      max: 30,
                      divisions: 30,
                      label: '${prefs.remindDaysBefore}',
                      onChanged: (v) async {
                        prefs.remindDaysBefore = v.round();
                        await save();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sync status card for the dashboard/settings: offline queue count,
/// last synced time, conflicts resolved, Sync now button.
class SyncStatusCard extends StatelessWidget {
  const SyncStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final label = switch (state.syncStatus) {
      SyncStatus.localOnly => l10n.syncLocalOnly,
      SyncStatus.pending => l10n.syncPending(state.pendingSyncCount),
      SyncStatus.syncing => l10n.syncSyncing,
      SyncStatus.synced => l10n.syncSynced,
      SyncStatus.error => l10n.syncError,
    };
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Medallion(
            icon: switch (state.syncStatus) {
              SyncStatus.synced => Icons.cloud_done_rounded,
              SyncStatus.syncing => Icons.sync_rounded,
              SyncStatus.error => Icons.cloud_off_rounded,
              SyncStatus.pending => Icons.cloud_upload_rounded,
              SyncStatus.localOnly => Icons.phone_android_rounded,
            },
            size: 44,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.syncStatus,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(label),
                if (state.lastSyncAt != null)
                  Text(
                    l10n.lastSynced(
                      state.lastSyncAt!.toLocal().toString().substring(0, 16),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (state.lastConflictsResolved > 0)
                  Text(
                    l10n.conflictsResolved(state.lastConflictsResolved),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          if (state.syncConfigured)
            FilledButton(
              onPressed: state.syncStatus == SyncStatus.syncing
                  ? null
                  : () => state.syncNow(),
              child: Text(l10n.syncNow),
            ),
        ],
      ),
    );
  }
}
