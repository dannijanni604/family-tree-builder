import 'dart:convert';
import 'dart:typed_data';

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
          _uri('/auth/login'),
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

  Future<Map<String, dynamic>> _json(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final uri = _uri(path);
    final res =
        await (method == 'GET'
                ? _client.get(uri, headers: _headers)
                : method == 'DELETE'
                ? _client.delete(uri, headers: _headers)
                : _client.post(
                    uri,
                    headers: _headers,
                    body: jsonEncode(body ?? {}),
                  ))
            .timeout(const Duration(seconds: 20));
    _ensureOk(res);
    final decoded = jsonDecode(res.body);
    return decoded is Map
        ? Map<String, dynamic>.from(decoded)
        : <String, dynamic>{'value': decoded};
  }

  /// POST /trees/:id/invite-codes — returns the plain family code (once).
  Future<String> createInviteCode(
    String treeId, {
    String role = 'editor',
  }) async {
    final body = await _json('POST', '/trees/$treeId/invite-codes', {
      'role': role,
    });
    return body['code']?.toString() ?? '';
  }

  /// POST /invite-codes/join — join + bind/create your profile.
  Future<Map<String, dynamic>> joinWithCode(
    String code, {
    String? memberId,
    String? profileName,
  }) => _json('POST', '/invite-codes/join', {
    'code': code,
    'memberId': ?memberId,
    if (profileName != null && profileName.trim().isNotEmpty)
      'profileName': profileName.trim(),
  });

  /// GET /matching/recommendations?treeId=...
  Future<List<Map<String, dynamic>>> fetchRecommendations(String treeId) async {
    final body = await _json('GET', '/matching/recommendations?treeId=$treeId');
    return [
      for (final r in (body['recommendations'] as List? ?? const []))
        if (r is Map) Map<String, dynamic>.from(r),
    ];
  }

  Future<Map<String, dynamic>> createLinkRequest({
    required String sourceTreeId,
    required String sourceMemberId,
    required String targetTreeId,
    required String targetMemberId,
    String kind = 'common_ancestor',
    String message = '',
  }) => _json('POST', '/matching/link-requests', {
    'sourceTreeId': sourceTreeId,
    'sourceMemberId': sourceMemberId,
    'targetTreeId': targetTreeId,
    'targetMemberId': targetMemberId,
    'kind': kind,
    'message': message,
  });

  Future<List<Map<String, dynamic>>> fetchLinkRequests() async {
    final body = await _json('GET', '/matching/link-requests');
    return [
      for (final r in (body['requests'] as List? ?? const []))
        if (r is Map) Map<String, dynamic>.from(r),
    ];
  }

  Future<void> respondLinkRequest(String requestId, bool accept) async {
    await _json(
      'POST',
      '/matching/link-requests/$requestId/${accept ? 'accept' : 'reject'}',
    );
  }

  /// POST /trees/:treeId/members/:memberId/photo — uploads a cropped
  /// JPEG and returns its servable URL (absolute when possible).
  Future<String> uploadMemberPhoto(
    String treeId,
    String memberId,
    Uint8List jpegBytes,
  ) async {
    final body = await _json('POST', '/trees/$treeId/members/$memberId/photo', {
      'mimeType': 'image/jpeg',
      'dataBase64': base64Encode(jpegBytes),
    });
    final url = body['url']?.toString() ?? body['photoUrl']?.toString() ?? '';
    if (url.isEmpty) throw const ApiException('Upload returned no URL');
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    return '${baseUrl.trim().replaceAll(RegExp(r'/+$'), '')}$url';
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
