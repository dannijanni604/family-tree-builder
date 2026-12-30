import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import 'enhancements.dart';
import 'matching.dart';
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

  Future<void> _save() async {
    await _persistTrees();
    notifyListeners();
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
    tree.upsertMember(member);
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

  /// Push every local tree to the configured backend.
  Future<void> syncPush({String email = '', String password = ''}) async {
    await _maybeLogin(email, password);
    await _api.pushAll(trees);
  }

  /// Pull trees from the backend and merge them by id.
  Future<void> syncPull({String email = '', String password = ''}) async {
    await _maybeLogin(email, password);
    final remote = await _api.fetchTrees();
    await importTrees(remote);
  }
}

/// Inherited access to [AppState]; rebuilds dependents on notify.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
