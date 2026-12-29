import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models.dart';

/// REST client for the optional Family Tree Builder backend.
///
/// Offline local mode is the default: when [baseUrl] is empty the app never
/// touches the network. When the user sets a base URL in Settings, sync
/// pushes/pulls the same JSON shape used for local persistence:
///
///   POST /auth            {email, password}        -> {token}
///   GET  /trees                                    -> [tree, ...] | {trees:[...]}
///   POST /trees           tree JSON                -> tree JSON
///   PUT  /trees/:id       tree JSON                -> tree JSON
///   GET  /trees/:id/members                        -> [member, ...]
///   PUT  /trees/:id/members  [member, ...]         -> [member, ...]
class ApiClient {
  ApiClient({required this.baseUrl, this.token, http.Client? client})
    : _client = client ?? http.Client();

  /// e.g. `https://api.example.com` (no trailing slash needed).
  final String baseUrl;
  String? token;
  final http.Client _client;

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  Uri _uri(String path) =>
      Uri.parse('${baseUrl.trim().replaceAll(RegExp(r'/+$'), '')}$path');

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  /// POST /auth — returns and stores the bearer token.
  Future<String> login(String email, String password) async {
    final res = await _client
        .post(
          _uri('/auth'),
          headers: _headers,
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 20));
    _ensureOk(res);
    final body = jsonDecode(res.body);
    final value = body is Map ? body['token']?.toString() : null;
    if (value == null || value.isEmpty) {
      throw const ApiException('Auth response did not contain a token');
    }
    return token = value;
  }

  /// GET /trees — accepts a bare list or `{trees: [...]}`.
  Future<List<FamilyTree>> fetchTrees() async {
    final res = await _client
        .get(_uri('/trees'), headers: _headers)
        .timeout(const Duration(seconds: 20));
    _ensureOk(res);
    final body = jsonDecode(res.body);
    final list = body is List
        ? body
        : (body is Map ? body['trees'] as List? ?? const [] : const []);
    return [
      for (final t in list)
        if (t is Map) FamilyTree.fromJson(Map<String, dynamic>.from(t)),
    ];
  }

  /// Create (POST /trees) or update (PUT /trees/:id) one tree, then push its
  /// members to PUT /trees/:id/members. A 404 on update falls back to create.
  Future<void> pushTree(FamilyTree tree) async {
    var res = await _client
        .put(
          _uri('/trees/${tree.id}'),
          headers: _headers,
          body: jsonEncode(tree.toJson()),
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode == 404) {
      res = await _client
          .post(
            _uri('/trees'),
            headers: _headers,
            body: jsonEncode(tree.toJson()),
          )
          .timeout(const Duration(seconds: 20));
    }
    _ensureOk(res);
    final membersRes = await _client
        .put(
          _uri('/trees/${tree.id}/members'),
          headers: _headers,
          body: jsonEncode(tree.members.map((m) => m.toJson()).toList()),
        )
        .timeout(const Duration(seconds: 20));
    _ensureOk(membersRes);
  }

  Future<void> pushAll(List<FamilyTree> trees) async {
    for (final tree in trees) {
      await pushTree(tree);
    }
  }

  /// GET /trees/:id/members
  Future<List<Member>> fetchMembers(String treeId) async {
    final res = await _client
        .get(_uri('/trees/$treeId/members'), headers: _headers)
        .timeout(const Duration(seconds: 20));
    _ensureOk(res);
    final body = jsonDecode(res.body);
    final list = body is List
        ? body
        : (body is Map ? body['members'] as List? ?? const [] : const []);
    return [
      for (final m in list)
        if (m is Map) Member.fromJson(Map<String, dynamic>.from(m)),
    ];
  }

  void _ensureOk(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => 'ApiException: $message';
}
