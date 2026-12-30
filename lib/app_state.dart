import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import 'enhancements.dart';
import 'matching.dart';
import 'notifications_sync.dart';
import 'models.dart';
import 'services/api_client.dart';
import 'services/photo_service.dart';

/// Thrown when someone who already belongs to a family tries to create
/// or join another one. One person has exactly one family; switching
/// means leaving/unbinding first (see [AppState.leaveFamily]).
class OneFamilyException implements Exception {
  const OneFamilyException();
  @override
  String toString() =>
      'OneFamilyException: one person can belong to only one family';
}

/// App-wide state: the user's one family, locale, theme and API settings,
/// all persisted locally as JSON in shared_preferences (offline-first).
///
/// One-family rule: [trees] holds at most one tree — the family this
/// person belongs to. Creating/joining a second family is blocked;
/// imports merge their people into the one family instead. Ancestors
/// (great-grandfather, great-grandmother, ...) are simply more people
/// added inside that family.
class AppState extends ChangeNotifier {
  AppState._();

  static const _kTrees = 'ftb.trees.v1';
  static const _kSeeded = 'ftb.seeded.v1';
  static const _kLocale = 'ftb.locale';
  static const _kTheme = 'ftb.themeMode';
  static const _kApiUrl = 'ftb.apiBaseUrl';
  static const _kApiToken = 'ftb.apiToken';
  static const _kMatchDecisions = 'ftb.matchDecisions.v1';
  static const _kOnboarding = 'ftb.onboardingSeen.v1';
  static const _kNotifications = 'ftb.notifications.v1';
  static const _kNotifPrefs = 'ftb.notificationPrefs.v1';
  static const _kSyncQueue = 'ftb.syncQueue.v1';
  static const _kLastSync = 'ftb.lastSyncAt.v1';

  static const supportedLocales = [
    Locale('en'),
    Locale('ur'),
    Locale('ar'),
    Locale('hi'),
    Locale('es'),
  ];

  /// Native display names for the language picker.
  static const languageNames = {
    'en': 'English',
    'ur': 'اردو',
    'ar': 'العربية',
    'hi': 'हिन्दी',
    'es': 'Español',
  };

  List<FamilyTree> trees = [];
  Locale locale = const Locale('en');
  ThemeMode themeMode = ThemeMode.system;
  String apiBaseUrl = '';
  String? apiToken;
  bool ready = false;

  /// Recommendation key -> 'accepted' | 'dismissed' (persisted).
  Map<String, String> matchDecisions = {};
  bool onboardingSeen = false;
  List<AppNotification> notifications = [];
  NotificationPrefs notificationPrefs = NotificationPrefs();
  List<SyncOp> syncQueue = [];
  SyncStatus syncStatus = SyncStatus.localOnly;
  DateTime? lastSyncAt;
  int lastConflictsResolved = 0;
  int get unreadNotifications => notifications.where((n) => !n.read).length;
  int get pendingSyncCount => syncQueue.length;

  late SharedPreferences _prefs;

  /// [demoName] is the localized demo-family name used only when seeding.
  static Future<AppState> load({required String demoName}) async {
    final state = AppState._();
    state._prefs = await SharedPreferences.getInstance();
    final p = state._prefs;
    final localeCode =
        p.getString(_kLocale) ??
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    if (supportedLocales.any((l) => l.languageCode == localeCode)) {
      state.locale = Locale(localeCode);
    }
    state.themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == p.getString(_kTheme),
      orElse: () => ThemeMode.system,
    );
    state.apiBaseUrl = p.getString(_kApiUrl) ?? '';
    state.onboardingSeen = p.getBool(_kOnboarding) ?? false;
    state.apiToken = p.getString(_kApiToken);
    try {
      final rawDecisions = p.getString(_kMatchDecisions);
      if (rawDecisions != null) {
        state.matchDecisions = Map<String, String>.from(
          (jsonDecode(rawDecisions) as Map).map((k, v) => MapEntry('$k', '$v')),
        );
      }
    } catch (_) {
      state.matchDecisions = {};
    }

    final raw = p.getString(_kTrees);
    if (raw != null && raw.isNotEmpty) {
      try {
        state.trees = decodeTrees(raw);
      } catch (_) {
        state.trees = [];
      }
    }
    if (!(p.getBool(_kSeeded) ?? false)) {
      if (state.trees.isEmpty) state.trees = [demoTree(demoName)];
      await p.setBool(_kSeeded, true);
      await state._persistTrees();
    }
    // Migration: older versions allowed multiple families. Keep the
    // family the profile is bound to (else the first) and merge every
    // other family's people into it, so nobody is lost.
    if (state.trees.length > 1) {
      state.trees = [state._mergeIntoOne(state.trees)];
      await state._persistTrees();
    }
    state._enforceSingleClaim();
    try {
      final rawN = p.getString(_kNotifications);
      if (rawN != null) {
        state.notifications = [
          for (final n in jsonDecode(rawN) as List)
            if (n is Map)
              AppNotification.fromJson(Map<String, dynamic>.from(n)),
        ];
      }
      final rawP = p.getString(_kNotifPrefs);
      if (rawP != null) {
        state.notificationPrefs = NotificationPrefs.fromJson(
          Map<String, dynamic>.from(jsonDecode(rawP) as Map),
        );
      }
      final rawQ = p.getString(_kSyncQueue);
      if (rawQ != null) {
        state.syncQueue = [
          for (final o in jsonDecode(rawQ) as List)
            if (o is Map) SyncOp.fromJson(Map<String, dynamic>.from(o)),
        ];
      }
      state.lastSyncAt = DateTime.tryParse(p.getString(_kLastSync) ?? '');
    } catch (_) {}
    state.syncStatus = !state.syncConfigured
        ? SyncStatus.localOnly
        : (state.syncQueue.isEmpty ? SyncStatus.synced : SyncStatus.pending);
    state.refreshReminderNotifications();
    state.ready = true;
    return state;
  }

  static List<FamilyTree> decodeTrees(String raw) {
    final decoded = jsonDecode(raw);
    final list = decoded is List
        ? decoded
        : (decoded is Map ? decoded['trees'] as List? : null);
    if (list == null) throw const FormatException('Expected a list of trees');
    return [
      for (final t in list)
        if (t is Map) FamilyTree.fromJson(Map<String, dynamic>.from(t)),
    ];
  }

  /// Import accepts one tree object, a list of trees, or `{trees: [...]}`.
  static List<FamilyTree> decodeImport(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is Map && decoded.containsKey('members')) {
      return [FamilyTree.fromJson(Map<String, dynamic>.from(decoded))];
    }
    return decodeTrees(raw);
  }

  String exportJson([FamilyTree? only]) => const JsonEncoder.withIndent('  ')
      .convert((only == null ? trees : [only]).map((t) => t.toJson()).toList());

  Future<void> _persistTrees() => _prefs.setString(
    _kTrees,
    jsonEncode(trees.map((t) => t.toJson()).toList()),
  );

  Future<void> _save({bool queueSync = true}) async {
    final tree = myFamily;
    if (tree != null) tree.updatedAt = DateTime.now();
    await _persistTrees();
    if (queueSync && tree != null) await _enqueue('upsert_tree', tree.id);
    notifyListeners();
  }

  Future<void> _persistSyncQueue() => _prefs.setString(
    _kSyncQueue,
    jsonEncode(syncQueue.map((o) => o.toJson()).toList()),
  );
  Future<void> _persistNotifications() => _prefs.setString(
    _kNotifications,
    jsonEncode(notifications.map((n) => n.toJson()).toList()),
  );

  /// Queue an offline change (coalesced per type+entity). Works with
  /// no server configured too — ops wait until sync is set up/online.
  Future<void> _enqueue(
    String type,
    String treeId, [
    String entityId = '',
  ]) async {
    syncQueue.removeWhere(
      (o) => o.type == type && o.entityId == entityId && o.treeId == treeId,
    );
    syncQueue.add(
      SyncOp(id: newId(), type: type, treeId: treeId, entityId: entityId),
    );
    if (syncConfigured && syncStatus != SyncStatus.syncing) {
      syncStatus = SyncStatus.pending;
    }
    await _persistSyncQueue();
  }

  FamilyTree? treeById(String id) {
    for (final t in trees) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// The one family this person belongs to, or null before they create
  /// or join one.
  FamilyTree? get myFamily => trees.isEmpty ? null : trees.first;
  bool get hasFamily => trees.isNotEmpty;

  /// The person in [myFamily] bound to this user ("this is me"), if any.
  Member? get myProfile {
    for (final m in myFamily?.members ?? const <Member>[]) {
      if (m.claimedByMe) return m;
    }
    return null;
  }

  void _enforceSingleClaim() {
    var seen = false;
    for (final tree in trees) {
      for (final m in tree.members) {
        if (m.claimedByMe && seen) m.claimedByMe = false;
        if (m.claimedByMe) seen = true;
      }
    }
  }

  /// Merge [all] into a single family, remapping member ids that would
  /// collide and keeping parent/spouse links intact.
  FamilyTree _mergeIntoOne(List<FamilyTree> all) {
    final claimed = all.where((t) => t.members.any((m) => m.claimedByMe));
    final base = claimed.length == 1 ? claimed.first : all.first;
    for (final other in all) {
      if (other.id == base.id) continue;
      _mergePeopleInto(base, other);
    }
    return base;
  }

  void _mergePeopleInto(FamilyTree base, FamilyTree other) {
    final idMap = <String, String>{};
    for (final m in other.members) {
      idMap[m.id] = base.byId(m.id) == null ? m.id : newId();
    }
    String? remap(String? id) => id == null ? null : idMap[id];
    for (final m in other.members) {
      final copy = m.copy();
      // Member.id is final; rebuild through JSON with remapped links.
      final json = copy.toJson()
        ..['id'] = idMap[m.id]
        ..['fatherId'] = remap(m.fatherId)
        ..['motherId'] = remap(m.motherId)
        ..['spouseId'] = remap(m.spouseId)
        ..['claimedByMe'] =
            m.claimedByMe && !base.members.any((x) => x.claimedByMe);
      base.members.add(Member.fromJson(json));
    }
  }

  /// Create the user's one family. Blocked when they already belong to
  /// one — they must leave it first (see [leaveFamily]).
  Future<FamilyTree> addTree(String name) async {
    if (hasFamily) throw const OneFamilyException();
    final tree = FamilyTree(id: newId(), name: name.trim());
    trees.add(tree);
    await _save();
    return tree;
  }

  /// Leave/unbind from the current family so a different one can be
  /// created or joined. The local copy is removed; callers must confirm
  /// with the user first.
  Future<void> leaveFamily() async {
    trees = [];
    notifications = [];
    syncQueue = [];
    matchDecisions = {};
    await _prefs.setString(_kMatchDecisions, '{}');
    await _save();
  }

  /// Bind [member] as this user's profile. Only one profile can be
  /// bound, in the one family.
  Future<void> bindMyProfile(Member member) async {
    final tree = myFamily;
    if (tree == null || tree.byId(member.id) == null) return;
    for (final m in tree.members) {
      m.claimedByMe = m.id == member.id;
    }
    await _save();
  }

  Future<void> unbindMyProfile() async {
    for (final m in myFamily?.members ?? const <Member>[]) {
      m.claimedByMe = false;
    }
    await _save();
  }

  Future<void> renameTree(FamilyTree tree, String name) async {
    tree.name = name.trim();
    await _save();
  }

  Future<void> deleteTree(FamilyTree tree) async {
    trees.removeWhere((t) => t.id == tree.id);
    await _save();
  }

  Future<void> upsertMember(FamilyTree tree, Member member) async {
    if (member.claimedByMe) {
      for (final m in tree.members) {
        if (m.id != member.id) m.claimedByMe = false;
      }
    }
    final isNew = tree.byId(member.id) == null;
    member.updatedAt = DateTime.now();
    tree.upsertMember(member);
    if (isNew && !member.claimedByMe) {
      _addNotification(
        AppNotification(
          id: 'new_member:${member.id}',
          kind: NotificationKind.newMember,
          title: member.name,
          memberId: member.id,
          memberName: member.name,
        ),
      );
    }
    refreshReminderNotifications();
    await _save();
  }

  /// Add a father/mother for [child] inside the same family — this is
  /// how grandparents, great-grandfather and great-grandmother (and
  /// every generation above) are added. Returns the new ancestor.
  Future<Member> addAncestor(
    FamilyTree tree,
    Member child, {
    required bool father,
    required String name,
  }) async {
    final ancestor = Member(
      id: newId(),
      name: name.trim(),
      gender: father ? Gender.male : Gender.female,
    );
    tree.members.add(ancestor);
    await linkAncestor(tree, child, ancestor, father: father);
    return ancestor;
  }

  /// Link [ancestor] as [child]'s father/mother in the same family.
  Future<void> linkAncestor(
    FamilyTree tree,
    Member child,
    Member ancestor, {
    required bool father,
  }) async {
    final c = tree.byId(child.id) ?? child;
    final a = tree.byId(ancestor.id) ?? ancestor;
    if (father) {
      c.fatherId = a.id;
    } else {
      c.motherId = a.id;
    }
    // Keep the parents married to each other when both are known.
    final otherParent = tree.byId(father ? c.motherId : c.fatherId);
    if (otherParent != null && otherParent.spouseId == null) {
      otherParent.spouseId = a.id;
      a.spouseId = otherParent.id;
    }
    await _save();
  }

  Future<void> deleteMember(FamilyTree tree, String memberId) async {
    tree.removeMember(memberId);
    tree.tombstones[memberId] = DateTime.now().toIso8601String();
    await _enqueue('delete_member', tree.id, memberId);
    await _save();
  }

  /// Import people into the user's one family. Importing never creates
  /// a second family: with no family yet the first import becomes it
  /// (further imports merge in); with a family, imported people merge
  /// into it. A same-id import (sync pull) replaces the family copy.
  /// Returns how many people were imported.
  Future<int> importTrees(List<FamilyTree> imported) async {
    var people = 0;
    for (final tree in imported) {
      people += tree.members.length;
      final mine = myFamily;
      if (mine == null) {
        trees = [tree];
      } else if (tree.id == mine.id) {
        trees = [tree];
      } else {
        _mergePeopleInto(mine, tree);
      }
    }
    _enforceSingleClaim();
    await _save();
    return people;
  }

  Future<void> setLocale(Locale value) async {
    locale = value;
    await _prefs.setString(_kLocale, value.languageCode);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    themeMode = value;
    await _prefs.setString(_kTheme, value.name);
    notifyListeners();
  }

  Future<void> setApiBaseUrl(String value) async {
    apiBaseUrl = value.trim();
    await _prefs.setString(_kApiUrl, apiBaseUrl);
    notifyListeners();
  }

  // ---- family codes, privacy, matching ----
  Future<String> ensureInviteCode(FamilyTree tree) async {
    tree.inviteCode ??= generateFamilyCode();
    await _save();
    return tree.inviteCode!;
  }

  Future<String> regenerateInviteCode(FamilyTree tree) async {
    tree.inviteCode = generateFamilyCode();
    await _save();
    return tree.inviteCode!;
  }

  Future<void> setPrivacy(
    FamilyTree tree, {
    bool? discoverable,
    bool? hideLiving,
  }) async {
    if (discoverable != null) tree.discoverable = discoverable;
    if (hideLiving != null) tree.hideLiving = hideLiving;
    await _save();
  }

  /// Join a family by its code and bind your profile: claims a same-name
  /// member, else creates one. Only someone with no family yet can join
  /// — when this device already belongs to a family, a code for a
  /// different family throws [OneFamilyException] (leave first), while
  /// the family's own code simply binds the profile.
  /// Returns the joined tree, or null when the code is unknown locally
  /// (online join is handled by the caller when a server is configured).
  Future<FamilyTree?> joinWithCodeLocal(
    String code,
    String profileName, {
    FamilyTree? joinedTree,
  }) async {
    if (!isValidFamilyCode(code)) return null;
    final normalized = normalizeFamilyCode(code);
    final mine = myFamily;
    final target =
        joinedTree ??
        (mine != null &&
                mine.inviteCode != null &&
                normalizeFamilyCode(mine.inviteCode!) == normalized
            ? mine
            : null);
    if (target == null) {
      if (mine != null) throw const OneFamilyException();
      return null;
    }
    if (mine != null && mine.id != target.id) {
      throw const OneFamilyException();
    }
    if (mine == null) trees = [target];
    final tree = trees.first;
    final name = profileName.trim();
    if (name.isNotEmpty && !tree.members.any((m) => m.claimedByMe)) {
      final existing = tree.members.where(
        (m) => normalizeName(m.name) == normalizeName(name),
      );
      if (existing.isNotEmpty) {
        existing.first.claimedByMe = true;
      } else {
        tree.members.add(Member(id: newId(), name: name, claimedByMe: true));
      }
    }
    await _save();
    return tree;
  }

  Future<void> decideMatch(String key, String decision) async {
    matchDecisions[key] = decision;
    await _prefs.setString(_kMatchDecisions, jsonEncode(matchDecisions));
    notifyListeners();
  }

  /// Offline recommendations of [tree] against other local families.
  /// With the one-family rule there is no second local family, so this
  /// is normally empty; online recommendations cover distant relatives.
  List<RelativeRecommendation> recommendationsFor(FamilyTree tree) {
    final all = <RelativeRecommendation>[];
    for (final other in trees) {
      if (other.id == tree.id) continue;
      all.addAll(recommendationsBetween(tree, other));
    }
    all.sort((a, b) => b.score.compareTo(a.score));
    return all;
  }

  Future<void> markOnboardingSeen() async {
    onboardingSeen = true;
    await _prefs.setBool(_kOnboarding, true);
    notifyListeners();
  }

  Future<bool> mergeMembers(
    FamilyTree tree,
    String keepId,
    String dropId,
  ) async {
    final ok = tree.mergeMembers(keepId, dropId);
    if (ok) await _save();
    return ok;
  }

  Future<void> addPhoto(FamilyTree tree, Member member, String url) async {
    final u = url.trim();
    if (u.isEmpty) return;
    member.photoUrl ??= u;
    if (!member.photoUrls.contains(u) && member.photoUrl != u) {
      member.photoUrls.add(u);
    }
    await _save();
  }

  /// Set [member]'s profile photo from an uploaded/cropped image.
  /// When a backend + token are configured the JPEG is uploaded and
  /// the returned URL stored; otherwise (or on upload failure) the
  /// compressed image is stored locally as a data URI so the photo
  /// still shows everywhere offline. Returns true when uploaded.
  Future<bool> setProfilePhoto(
    FamilyTree tree,
    Member member,
    PickedProfilePhoto photo,
  ) async {
    var stored = photo.dataUri;
    var uploaded = false;
    if (syncConfigured && (apiToken?.isNotEmpty ?? false)) {
      try {
        stored = await api.uploadMemberPhoto(tree.id, member.id, photo.bytes);
        uploaded = true;
      } catch (_) {
        uploaded = false; // fall back to local data URI below
      }
    }
    member.photoUrl = stored;
    if (!member.photoUrls.contains(stored)) {
      member.photoUrls.insert(0, stored);
    }
    await _save();
    return uploaded;
  }

  Future<void> removeProfilePhoto(FamilyTree tree, Member member) async {
    final old = member.photoUrl;
    member.photoUrl = null;
    if (old != null) member.photoUrls.remove(old);
    await _save();
  }

  Future<void> addEvent(FamilyTree tree, Member member, LifeEvent event) async {
    member.events.add(event);
    await _save();
  }

  Future<void> addMemory(
    FamilyTree tree,
    Member member,
    MemoryStory memory,
  ) async {
    member.memories.add(memory);
    await _save();
  }

  /// Import GEDCOM people into the one family (never a second family).
  Future<FamilyTree> importGedcom(
    String text, {
    String name = 'Imported family',
  }) async {
    final tree = importGedcomTree(text, name: name);
    await importTrees([tree]);
    return myFamily!;
  }

  ApiClient get api => ApiClient(baseUrl: apiBaseUrl, token: apiToken);
  ApiClient get _api => api;

  bool get syncConfigured => apiBaseUrl.trim().isNotEmpty;

  Future<void> _maybeLogin(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) return;
    final client = _api;
    apiToken = await client.login(email.trim(), password);
    await _prefs.setString(_kApiToken, apiToken!);
  }

  // ---- albums ----
  Future<PhotoAlbum> createAlbum(
    FamilyTree tree, {
    required String title,
    String description = '',
    String visibility = 'family',
  }) async {
    final album = PhotoAlbum(
      id: newId(),
      title: title.trim(),
      description: description.trim(),
      visibility: visibility,
      createdBy: myProfile?.name ?? '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    tree.albums.add(album);
    await _enqueue('upsert_album', tree.id, album.id);
    await _save();
    return album;
  }

  Future<void> updateAlbum(
    FamilyTree tree,
    PhotoAlbum album, {
    String? title,
    String? description,
    String? visibility,
  }) async {
    if (title != null) album.title = title.trim();
    if (description != null) album.description = description.trim();
    if (visibility != null) album.visibility = visibility;
    album.updatedAt = DateTime.now();
    await _enqueue('upsert_album', tree.id, album.id);
    await _save();
  }

  Future<void> deleteAlbum(FamilyTree tree, String albumId) async {
    tree.albums.removeWhere((a) => a.id == albumId);
    tree.tombstones[albumId] = DateTime.now().toIso8601String();
    await _enqueue('delete_album', tree.id, albumId);
    await _save();
  }

  /// Add uploaded photos (data URIs offline, server URLs when the
  /// upload succeeded). Everyone in the family can view/download.
  Future<void> addAlbumPhotos(
    FamilyTree tree,
    PhotoAlbum album,
    List<({String url, String caption})> photos,
  ) async {
    for (final p in photos) {
      album.photos.add(
        AlbumPhoto(
          id: newId(),
          url: p.url,
          caption: p.caption,
          uploadedBy: myProfile?.name ?? '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    }
    album.updatedAt = DateTime.now();
    if (photos.isNotEmpty) {
      _addNotification(
        AppNotification(
          id: 'album_photo:${album.id}:${DateTime.now().millisecondsSinceEpoch}',
          kind: NotificationKind.albumPhoto,
          title: album.title,
          memberName: album.title,
        ),
      );
    }
    await _enqueue('upload_album_photo', tree.id, album.id);
    await _save();
  }

  Future<void> deleteAlbumPhoto(
    FamilyTree tree,
    PhotoAlbum album,
    String photoId,
  ) async {
    album.photos.removeWhere((p) => p.id == photoId);
    album.updatedAt = DateTime.now();
    tree.tombstones[photoId] = DateTime.now().toIso8601String();
    await _enqueue('delete_album_photo', tree.id, photoId);
    await _save();
  }

  // ---- family events (event-wise albums) ----
  Future<FamilyEvent> createEvent(
    FamilyTree tree, {
    required String title,
    String type = 'gathering',
    DateTime? date,
    String place = '',
    String description = '',
    String? hostMemberId,
    bool inviteAll = true,
    List<String> invitedMemberIds = const [],
  }) async {
    final event = FamilyEvent(
      id: newId(),
      title: title.trim(),
      type: type,
      date: date,
      place: place.trim(),
      description: description.trim(),
      hostMemberId: hostMemberId,
      createdBy: myProfile?.name ?? '',
      inviteAll: inviteAll,
      invitedMemberIds: List.of(invitedMemberIds),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    tree.events.add(event);
    _addNotification(
      AppNotification(
        id: 'family_event:new:${event.id}',
        kind: NotificationKind.familyEvent,
        title: event.title,
        memberId: event.id,
        memberName: event.title,
      ),
    );
    await _enqueue('upsert_event', tree.id, event.id);
    refreshReminderNotifications();
    await _save();
    return event;
  }

  Future<void> updateEvent(
    FamilyTree tree,
    FamilyEvent event, {
    String? title,
    String? type,
    DateTime? date,
    String? place,
    String? description,
    String? hostMemberId,
    bool? inviteAll,
    List<String>? invitedMemberIds,
  }) async {
    if (title != null) event.title = title.trim();
    if (type != null) event.type = type;
    if (date != null) event.date = date;
    if (place != null) event.place = place.trim();
    if (description != null) event.description = description.trim();
    if (hostMemberId != null) event.hostMemberId = hostMemberId;
    if (inviteAll != null) event.inviteAll = inviteAll;
    if (invitedMemberIds != null) {
      event.invitedMemberIds
        ..clear()
        ..addAll(invitedMemberIds);
    }
    event.updatedAt = DateTime.now();
    await _enqueue('upsert_event', tree.id, event.id);
    refreshReminderNotifications();
    await _save();
  }

  Future<void> deleteEvent(FamilyTree tree, String eventId) async {
    tree.events.removeWhere((e) => e.id == eventId);
    tree.tombstones[eventId] = DateTime.now().toIso8601String();
    await _enqueue('delete_event', tree.id, eventId);
    refreshReminderNotifications();
    await _save();
  }

  Future<void> rsvpEvent(
    FamilyTree tree,
    FamilyEvent event,
    String value,
  ) async {
    final key = myProfile?.id ?? 'me';
    if (value.isEmpty) {
      event.rsvps.remove(key);
    } else {
      event.rsvps[key] = value;
    }
    event.updatedAt = DateTime.now();
    await _enqueue('rsvp_event', tree.id, event.id);
    await _save();
  }

  Future<void> addEventMedia(
    FamilyTree tree,
    FamilyEvent event,
    List<({String url, String caption, String kind, String mimeType})> items,
  ) async {
    for (final it in items) {
      event.media.add(
        AlbumPhoto(
          id: newId(),
          url: it.url,
          caption: it.caption,
          uploadedBy: myProfile?.name ?? '',
          kind: it.kind,
          mimeType: it.mimeType,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    }
    event.updatedAt = DateTime.now();
    if (items.isNotEmpty) {
      _addNotification(
        AppNotification(
          id: 'event_media:${event.id}:${DateTime.now().millisecondsSinceEpoch}',
          kind: NotificationKind.eventMedia,
          title: event.title,
          memberId: event.id,
          memberName: event.title,
        ),
      );
    }
    await _enqueue('upload_event_media', tree.id, event.id);
    await _save();
  }

  Future<void> deleteEventMedia(
    FamilyTree tree,
    FamilyEvent event,
    String mediaId,
  ) async {
    event.media.removeWhere((m) => m.id == mediaId);
    event.updatedAt = DateTime.now();
    tree.tombstones[mediaId] = DateTime.now().toIso8601String();
    await _enqueue('delete_event_media', tree.id, mediaId);
    await _save();
  }

  // ---- notifications ----
  void _addNotification(AppNotification n) {
    if (!notificationPrefs.allows(n.kind)) return;
    if (notifications.any((x) => x.id == n.id)) return;
    notifications.insert(0, n);
    if (notifications.length > 200) notifications.length = 200;
    _persistNotifications();
  }

  /// Regenerate birthday/anniversary/remembrance notifications inside
  /// the lead window; stale reminder entries are replaced, event
  /// notifications (new member, link request, album) are kept.
  void refreshReminderNotifications({DateTime? now}) {
    final tree = myFamily;
    const reminderKinds = {
      NotificationKind.birthday,
      NotificationKind.anniversary,
      NotificationKind.remembrance,
      NotificationKind.familyEvent,
    };
    final readIds = notifications.where((n) => n.read).map((n) => n.id).toSet();
    notifications.removeWhere(
      (n) => reminderKinds.contains(n.kind) && n.daysAway != null,
    );
    if (tree != null) {
      for (final n in [
        ...reminderNotifications(tree, notificationPrefs, now: now),
        ...eventReminderNotifications(tree, notificationPrefs, now: now),
      ]) {
        n.read = readIds.contains(n.id);
        notifications.add(n);
      }
    }
    notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _persistNotifications();
  }

  void addLinkRequestNotification(String fromName) {
    _addNotification(
      AppNotification(
        id: 'link_request:$fromName:${DateTime.now().millisecondsSinceEpoch}',
        kind: NotificationKind.linkRequest,
        title: fromName,
        memberName: fromName,
      ),
    );
    notifyListeners();
  }

  Future<void> markNotificationRead(String id) async {
    for (final n in notifications) {
      if (n.id == id) n.read = true;
    }
    await _persistNotifications();
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    for (final n in notifications) {
      n.read = true;
    }
    await _persistNotifications();
    notifyListeners();
  }

  Future<void> setNotificationPrefs(NotificationPrefs prefs) async {
    notificationPrefs = prefs;
    await _prefs.setString(_kNotifPrefs, jsonEncode(prefs.toJson()));
    refreshReminderNotifications();
    notifyListeners();
  }

  /// Pull server notifications (new member / link request / album)
  /// when a backend + token are configured; failures are silent.
  Future<void> refreshServerNotifications() async {
    if (!syncConfigured || (apiToken?.isEmpty ?? true)) return;
    try {
      for (final raw in await api.fetchNotifications()) {
        _addNotification(AppNotification.fromJson(raw));
      }
      notifyListeners();
    } catch (_) {}
  }

  // ---- offline sync ----
  /// Sync now: fetch the server copy, merge last-write-wins (offline
  /// edits + tombstones included), push the merged family + queued
  /// album photos, then clear the queue. On failure the queue is kept
  /// for retry and [syncStatus] shows the error.
  Future<bool> syncNow({String email = '', String password = ''}) async {
    final tree = myFamily;
    if (!syncConfigured || tree == null) {
      syncStatus = SyncStatus.localOnly;
      notifyListeners();
      return false;
    }
    syncStatus = SyncStatus.syncing;
    notifyListeners();
    try {
      await _maybeLogin(email, password);
      var merged = tree;
      try {
        final remote = await _api.fetchTree(tree.id);
        if (remote != null) {
          final result = mergeTreesLww(tree, remote);
          merged = result.tree;
          lastConflictsResolved = result.conflicts;
        }
      } catch (_) {
        // Tree may not exist on the server yet; push creates it.
      }
      trees = [merged];
      _enforceSingleClaim();
      await _api.pushSync(merged, syncQueue);
      // Upload any offline album photos still stored as data URIs.
      for (final album in merged.albums) {
        for (final photo in album.photos) {
          if (photo.url.startsWith('data:image/')) {
            try {
              photo.url = await _api.uploadAlbumPhoto(
                merged.id,
                album.id,
                photo,
              );
              photo.updatedAt = DateTime.now();
            } catch (_) {
              // Keep the data URI; next sync retries.
            }
          }
        }
      }
      for (final event in merged.events) {
        for (final media in event.media) {
          if (media.url.startsWith('data:')) {
            try {
              media.url = await _api.uploadEventMedia(
                merged.id,
                event.id,
                media,
              );
              media.updatedAt = DateTime.now();
            } catch (_) {}
          }
        }
      }
      syncQueue = [];
      await _persistSyncQueue();
      lastSyncAt = DateTime.now();
      await _prefs.setString(_kLastSync, lastSyncAt!.toIso8601String());
      syncStatus = SyncStatus.synced;
      refreshReminderNotifications();
      await _persistTrees();
      await refreshServerNotifications();
      notifyListeners();
      return true;
    } catch (_) {
      for (final op in syncQueue) {
        op.attempts++;
      }
      await _persistSyncQueue();
      syncStatus = SyncStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> syncPush({String email = '', String password = ''}) async {
    if (!await syncNow(email: email, password: password)) {
      throw const ApiException('Sync failed; changes stay queued offline');
    }
  }

  Future<void> syncPull({String email = '', String password = ''}) async {
    await _maybeLogin(email, password);
    final remote = await _api.fetchTrees();
    await importTrees(remote);
    lastSyncAt = DateTime.now();
    await _prefs.setString(_kLastSync, lastSyncAt!.toIso8601String());
    syncStatus = syncQueue.isEmpty ? SyncStatus.synced : SyncStatus.pending;
    notifyListeners();
  }
}

/// Inherited access to [AppState]; rebuilds dependents on notify.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
