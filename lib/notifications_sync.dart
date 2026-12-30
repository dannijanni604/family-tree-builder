import 'enhancements.dart';
import 'models.dart';

/// Kinds shown in the notification centre.
abstract final class NotificationKind {
  static const birthday = 'birthday';
  static const anniversary = 'anniversary';
  static const remembrance = 'remembrance';
  static const newMember = 'new_member';
  static const linkRequest = 'link_request';
  static const albumPhoto = 'album_photo';
  static const familyEvent = 'family_event';
  static const eventMedia = 'event_media';
  static const eventRsvp = 'event_rsvp';
  static const sync = 'sync';
}

/// One in-app notification. [title]/[body] are stored as plain text for
/// server/event notifications; reminder notifications keep [memberName]
/// + [kind] + [daysAway] so the UI can localize them.
class AppNotification {
  AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    this.body = '',
    this.memberId,
    this.memberName = '',
    this.daysAway,
    this.years,
    DateTime? createdAt,
    this.read = false,
  }) : createdAt = createdAt ?? DateTime.now();
  final String id;
  final String kind;
  String title;
  String body;
  String? memberId;
  String memberName;
  int? daysAway;
  int? years;
  final DateTime createdAt;
  bool read;
  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind,
    'title': title,
    'body': body,
    'memberId': memberId,
    'memberName': memberName,
    'daysAway': daysAway,
    'years': years,
    'createdAt': createdAt.toIso8601String(),
    'read': read,
  };
  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: j['id']?.toString() ?? newId(),
    kind: j['kind']?.toString() ?? NotificationKind.sync,
    title: j['title']?.toString() ?? '',
    body: j['body']?.toString() ?? '',
    memberId: j['memberId']?.toString(),
    memberName: j['memberName']?.toString() ?? '',
    daysAway: (j['daysAway'] as num?)?.toInt(),
    years: (j['years'] as num?)?.toInt(),
    createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? ''),
    read: j['read'] == true,
  );
}

/// Which reminder kinds the user wants (all on by default).
class NotificationPrefs {
  NotificationPrefs({
    this.birthdays = true,
    this.anniversaries = true,
    this.remembrances = true,
    this.familyActivity = true,
    this.events = true,
    this.remindDaysBefore = 7,
  });
  bool birthdays, anniversaries, remembrances, familyActivity, events;
  int remindDaysBefore;
  bool allows(String kind) => switch (kind) {
    NotificationKind.birthday => birthdays,
    NotificationKind.anniversary => anniversaries,
    NotificationKind.remembrance => remembrances,
    NotificationKind.familyEvent => events,
    _ => familyActivity,
  };
  Map<String, dynamic> toJson() => {
    'birthdays': birthdays,
    'anniversaries': anniversaries,
    'remembrances': remembrances,
    'familyActivity': familyActivity,
    'events': events,
    'remindDaysBefore': remindDaysBefore,
  };
  factory NotificationPrefs.fromJson(Map<String, dynamic> j) =>
      NotificationPrefs(
        birthdays: j['birthdays'] != false,
        anniversaries: j['anniversaries'] != false,
        remembrances: j['remembrances'] != false,
        familyActivity: j['familyActivity'] != false,
        events: j['events'] != false,
        remindDaysBefore: (j['remindDaysBefore'] as num?)?.toInt() ?? 7,
      );
}

/// Reminder notifications for upcoming family events inside lead window.
List<AppNotification> eventReminderNotifications(
  FamilyTree tree,
  NotificationPrefs prefs, {
  DateTime? now,
}) {
  if (!prefs.events) return const [];
  final today = DateTime(
    (now ?? DateTime.now()).year,
    (now ?? DateTime.now()).month,
    (now ?? DateTime.now()).day,
  );
  final out = <AppNotification>[];
  for (final e in tree.events) {
    if (e.date == null) continue;
    final d = DateTime(e.date!.year, e.date!.month, e.date!.day);
    final days = d.difference(today).inDays;
    if (days < 0 || days > prefs.remindDaysBefore) continue;
    out.add(
      AppNotification(
        id: 'family_event:${e.id}:${d.toIso8601String().substring(0, 10)}',
        kind: NotificationKind.familyEvent,
        title: e.title,
        memberId: e.id,
        memberName: e.title,
        daysAway: days,
        createdAt: now,
      ),
    );
  }
  return out;
}

/// Build reminder notifications for birthdays / anniversaries /
/// remembrance days inside the user's lead window. Deterministic ids
/// (`kind:memberId:date`) make regeneration idempotent — no duplicates.
List<AppNotification> reminderNotifications(
  FamilyTree tree,
  NotificationPrefs prefs, {
  DateTime? now,
}) {
  final out = <AppNotification>[];
  for (final r in upcomingReminders(
    tree,
    now: now,
    withinDays: prefs.remindDaysBefore,
  )) {
    if (!prefs.allows(r.kind)) continue;
    final name = r.spouse == null
        ? r.member.name
        : '${r.member.name} & ${r.spouse!.name}';
    out.add(
      AppNotification(
        id: '${r.kind}:${r.member.id}:${r.date.toIso8601String().substring(0, 10)}',
        kind: r.kind,
        title: name,
        memberId: r.member.id,
        memberName: name,
        daysAway: r.daysAway,
        years: r.years,
        createdAt: now,
      ),
    );
  }
  return out;
}

// ---------- offline sync ----------

enum SyncStatus { localOnly, pending, syncing, synced, error }

/// One queued offline change. The payload is the current tree snapshot
/// at sync time (coalesced), so ops stay small and ordered.
class SyncOp {
  SyncOp({
    required this.id,
    required this.type,
    required this.treeId,
    this.entityId = '',
    DateTime? createdAt,
    this.attempts = 0,
  }) : createdAt = createdAt ?? DateTime.now();
  final String id;

  /// upsert_tree | delete_member | upsert_album | delete_album |
  /// upload_album_photo | delete_album_photo
  final String type;
  final String treeId;
  final String entityId;
  final DateTime createdAt;
  int attempts;
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'treeId': treeId,
    'entityId': entityId,
    'createdAt': createdAt.toIso8601String(),
    'attempts': attempts,
  };
  factory SyncOp.fromJson(Map<String, dynamic> j) => SyncOp(
    id: j['id']?.toString() ?? newId(),
    type: j['type']?.toString() ?? 'upsert_tree',
    treeId: j['treeId']?.toString() ?? '',
    entityId: j['entityId']?.toString() ?? '',
    createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? ''),
    attempts: (j['attempts'] as num?)?.toInt() ?? 0,
  );
}

DateTime _t(DateTime? d) => d ?? DateTime.fromMillisecondsSinceEpoch(0);

/// Last-write-wins merge of two copies of the same family (offline
/// device vs server / another device). Per member and per album the
/// copy with the newer `updatedAt` wins; tombstones delete entities
/// unless the entity was edited after the deletion. Returns the merged
/// tree plus how many conflicts were resolved.
({FamilyTree tree, int conflicts}) mergeTreesLww(
  FamilyTree local,
  FamilyTree remote,
) {
  var conflicts = 0;
  final tomb = <String, String>{...remote.tombstones};
  for (final e in local.tombstones.entries) {
    final existing = tomb[e.key];
    if (existing == null || e.value.compareTo(existing) > 0) {
      tomb[e.key] = e.value;
    }
  }
  bool deletedAfter(String id, DateTime? updated) {
    final at = tomb[id];
    if (at == null) return false;
    final when = DateTime.tryParse(at);
    return when != null && when.isAfter(_t(updated));
  }

  final members = <String, Member>{};
  for (final m in remote.members) {
    members[m.id] = m.copy();
  }
  for (final m in local.members) {
    final other = members[m.id];
    if (other == null) {
      members[m.id] = m.copy();
    } else if (_t(m.updatedAt).isAfter(_t(other.updatedAt))) {
      members[m.id] = m.copy();
      conflicts++;
    } else if (_t(other.updatedAt).isAfter(_t(m.updatedAt))) {
      conflicts++;
    }
  }
  members.removeWhere((id, m) => deletedAfter(id, m.updatedAt));

  final albums = <String, PhotoAlbum>{};
  for (final a in remote.albums) {
    albums[a.id] = a.copy();
  }
  for (final a in local.albums) {
    final other = albums[a.id];
    if (other == null) {
      albums[a.id] = a.copy();
    } else {
      // Union photos by id (uploads from both sides survive), newest
      // album metadata wins.
      final photos = <String, AlbumPhoto>{
        for (final p in other.photos) p.id: p.copy(),
      };
      for (final p in a.photos) {
        final existing = photos[p.id];
        if (existing == null ||
            _t(p.updatedAt).isAfter(_t(existing.updatedAt))) {
          photos[p.id] = p.copy();
        }
      }
      photos.removeWhere((id, p) => deletedAfter(id, p.updatedAt));
      final winner = _t(a.updatedAt).isAfter(_t(other.updatedAt)) ? a : other;
      if (_t(a.updatedAt) != _t(other.updatedAt)) conflicts++;
      albums[a.id] = winner.copy()
        ..photos.clear()
        ..photos.addAll(
          photos.values.toList()
            ..sort((x, y) => _t(x.createdAt).compareTo(_t(y.createdAt))),
        );
    }
  }
  albums.removeWhere((id, a) => deletedAfter(id, a.updatedAt));

  final events = <String, FamilyEvent>{};
  for (final e in remote.events) {
    events[e.id] = e.copy();
  }
  for (final e in local.events) {
    final other = events[e.id];
    if (other == null) {
      events[e.id] = e.copy();
      continue;
    }
    final media = <String, AlbumPhoto>{
      for (final m in other.media) m.id: m.copy(),
    };
    for (final m in e.media) {
      final ex = media[m.id];
      if (ex == null || _t(m.updatedAt).isAfter(_t(ex.updatedAt))) {
        media[m.id] = m.copy();
      }
    }
    media.removeWhere((id, m) => deletedAfter(id, m.updatedAt));
    final winner = _t(e.updatedAt).isAfter(_t(other.updatedAt)) ? e : other;
    if (_t(e.updatedAt) != _t(other.updatedAt)) conflicts++;
    // RSVPs union, newest event copy wins per member.
    final rsvps = {...other.rsvps, ...winner.rsvps};
    events[e.id] = winner.copy()
      ..rsvps.clear()
      ..rsvps.addAll(rsvps)
      ..media.clear()
      ..media.addAll(
        media.values.toList()
          ..sort((x, y) => _t(x.createdAt).compareTo(_t(y.createdAt))),
      );
  }
  events.removeWhere((id, e) => deletedAfter(id, e.updatedAt));

  final nameWinner = _t(local.updatedAt).isAfter(_t(remote.updatedAt))
      ? local
      : remote;
  final merged = FamilyTree(
    id: local.id,
    name: nameWinner.name,
    inviteCode: local.inviteCode ?? remote.inviteCode,
    discoverable: local.discoverable || remote.discoverable,
    hideLiving: local.hideLiving && remote.hideLiving,
    members: members.values.toList(),
    events: events.values.toList()
      ..sort((a, b) => _t(a.date).compareTo(_t(b.date))),
    albums: albums.values.toList()
      ..sort((a, b) => _t(a.createdAt).compareTo(_t(b.createdAt))),
    updatedAt: _t(local.updatedAt).isAfter(_t(remote.updatedAt))
        ? local.updatedAt
        : remote.updatedAt,
    tombstones: tomb,
  );
  return (tree: merged, conflicts: conflicts);
}
