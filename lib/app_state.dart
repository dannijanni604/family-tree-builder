import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import 'enhancements.dart';
import 'matching.dart';
import 'models.dart';
import 'services/api_client.dart';

/// App-wide state: trees, locale, theme and API settings, all persisted
/// locally as JSON in shared_preferences (offline-first).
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

  Future<FamilyTree> addTree(String name) async {
    final tree = FamilyTree(id: newId(), name: name.trim());
    trees.add(tree);
    await _save();
    return tree;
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
    tree.upsertMember(member);
    await _save();
  }

  Future<void> deleteMember(FamilyTree tree, String memberId) async {
    tree.removeMember(memberId);
    await _save();
  }

  /// Merge imported trees by id (same id replaces, new ids are added).
  Future<int> importTrees(List<FamilyTree> imported) async {
    for (final tree in imported) {
      final i = trees.indexWhere((t) => t.id == tree.id);
      if (i >= 0) {
        trees[i] = tree;
      } else {
        trees.add(tree);
      }
    }
    await _save();
    return imported.length;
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

  /// Join a family already on this device (shared/imported) by its code and
  /// bind your profile: claims a same-name member, else creates one.
  /// Returns the joined tree, or null when no local family has that code.
  Future<FamilyTree?> joinWithCodeLocal(String code, String profileName) async {
    if (!isValidFamilyCode(code)) return null;
    final normalized = normalizeFamilyCode(code);
    for (final tree in trees) {
      if (tree.inviteCode == null ||
          normalizeFamilyCode(tree.inviteCode!) != normalized) {
        continue;
      }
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
    return null;
  }

  Future<void> decideMatch(String key, String decision) async {
    matchDecisions[key] = decision;
    await _prefs.setString(_kMatchDecisions, jsonEncode(matchDecisions));
    notifyListeners();
  }

  /// Offline recommendations of [tree] against every other local family.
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

  Future<FamilyTree> importGedcom(
    String text, {
    String name = 'Imported family',
  }) async {
    final tree = importGedcomTree(text, name: name);
    trees.add(tree);
    await _save();
    return tree;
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
