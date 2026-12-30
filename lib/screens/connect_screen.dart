import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../matching.dart';
import '../models.dart';
import '../widgets/design.dart';
import 'dialogs.dart';

/// Connect Family: family invite code (share / join / bind profile),
/// privacy controls, possible-relative recommendations (common ancestor),
/// link requests (online), and a relationship finder.
class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  String? _personA;
  String? _personB;
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  bool _busy = false;
  List<Map<String, dynamic>> _onlineRecs = const [];
  List<Map<String, dynamic>> _requests = const [];

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _join(AppState state, AppLocalizations l10n) async {
    setState(() => _busy = true);
    try {
      // Online first when a server + token are configured.
      if (state.syncConfigured && (state.apiToken?.isNotEmpty ?? false)) {
        try {
          final result = await state.api.joinWithCode(
            _codeController.text,
            profileName: _nameController.text,
          );
          final tree = result['tree'] as Map?;
          _snack(l10n.joinedFamily(tree?['name']?.toString() ?? ''));
          return;
        } catch (e) {
          if ('$e'.contains('one_family_only')) {
            _snack(l10n.alreadyOneFamily);
            return;
          }
          // fall through to local join
        }
      }
      try {
        final tree = await state.joinWithCodeLocal(
          _codeController.text,
          _nameController.text,
        );
        if (tree == null) {
          _snack(l10n.codeNotFound);
        } else {
          _snack(l10n.joinedFamily(tree.name));
        }
      } on OneFamilyException {
        _snack(l10n.alreadyOneFamily);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _joinCard(AppState state, AppLocalizations l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.joinFamily,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(l10n.joinOnlyNoFamily),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: l10n.enterFamilyCode,
                hintText: 'FTB-XXXX-XXXX',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.yourName),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.group_add_outlined),
              label: Text(l10n.join),
              onPressed: _busy ? null : () => _join(state, l10n),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadOnline(AppState state, FamilyTree tree) async {
    if (!state.syncConfigured || (state.apiToken?.isEmpty ?? true)) return;
    try {
      final recs = await state.api.fetchRecommendations(tree.id);
      final reqs = await state.api.fetchLinkRequests();
      if (mounted) {
        setState(() {
          _onlineRecs = recs;
          _requests = reqs;
        });
      }
    } catch (_) {
      // Offline recommendations below still work.
    }
  }

  String _relationshipText(AppLocalizations l10n, Relationship r) {
    switch (r.kind) {
      case 'self':
        return l10n.relSelf;
      case 'spouse':
        return l10n.relSpouse;
      case 'sibling':
        return l10n.relSibling;
      case 'ancestor':
        return l10n.relAncestor(r.generations);
      case 'descendant':
        return l10n.relDescendant(r.generations);
      case 'cousin':
        return l10n.relCousin(r.cousinDegree, r.removed);
      default:
        return l10n.relUnrelated;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    if (!state.hasFamily) {
      // No family yet: creating one (home) or joining by code are the
      // two ways in. Once in a family, joining another is blocked.
      return Scaffold(
        appBar: AppBar(title: Text(l10n.connectFamily)),
        body: HeritageBackground(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(l10n.noFamilies),
              const SizedBox(height: 16),
              _joinCard(state, l10n),
            ],
          ),
        ),
      );
    }
    final tree = state.myFamily!;
    final recommendations = state
        .recommendationsFor(tree)
        .where((r) => state.matchDecisions[r.key] == null)
        .toList();
    final accepted = state.matchDecisions.entries
        .where((e) => e.value == 'accepted')
        .length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.connectFamily)),
      body: HeritageBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text(tree.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              l10n.oneFamilyTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 16),

            // ---- family code ----
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.yourFamilyCode,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (tree.inviteCode != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: Heritage.heroGradient(
                            Theme.of(context).brightness,
                          ),
                          border: Border.all(
                            color: Heritage.goldLight.withValues(alpha: .6),
                          ),
                        ),
                        child: SelectableText(
                          tree.inviteCode!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Heritage.goldLight,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 3,
                              ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(l10n.shareCodeHint),
                    if (tree.members.any((m) => m.claimedByMe)) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.verified_outlined, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              state.myProfile == null
                                  ? l10n.boundProfile
                                  : l10n.profileBoundTo(state.myProfile!.name),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilledButton.icon(
                          icon: const Icon(Icons.key_outlined),
                          label: Text(
                            tree.inviteCode == null
                                ? l10n.generateCode
                                : l10n.regenerateCode,
                          ),
                          onPressed: () async {
                            if (tree.inviteCode == null) {
                              await state.ensureInviteCode(tree);
                            } else {
                              await state.regenerateInviteCode(tree);
                            }
                            if (mounted) setState(() {});
                          },
                        ),
                        if (tree.inviteCode != null)
                          OutlinedButton.icon(
                            icon: const Icon(Icons.copy_outlined),
                            label: Text(l10n.copy),
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: tree.inviteCode!),
                              );
                              _snack(l10n.copied);
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---- one family: no second join, bind profile, leave ----
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.oneFamilyTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.oneFamilyBody),
                    const SizedBox(height: 8),
                    Text(l10n.joinOnlyNoFamily),
                    const SizedBox(height: 16),
                    Text(
                      l10n.myProfile,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    if (state.myProfile != null) ...[
                      Text(l10n.profileBoundTo(state.myProfile!.name)),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.link_off_outlined),
                        label: Text(l10n.unbindProfile),
                        onPressed: () async {
                          await state.unbindMyProfile();
                          if (mounted) setState(() {});
                        },
                      ),
                    ] else
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: l10n.selectPerson,
                        ),
                        items: [
                          for (final m in tree.members)
                            DropdownMenuItem(value: m.id, child: Text(m.name)),
                        ],
                        onChanged: (value) async {
                          final member = tree.byId(value);
                          if (member != null) {
                            await state.bindMyProfile(member);
                            if (mounted) setState(() {});
                          }
                        },
                      ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.exit_to_app_outlined),
                      label: Text(l10n.leaveFamily),
                      onPressed: () async {
                        final ok = await confirmLeaveFamily(context, tree.name);
                        if (!ok) return;
                        await state.leaveFamily();
                        if (mounted) setState(() {});
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---- privacy ----
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      l10n.privacy,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  SwitchListTile(
                    title: Text(l10n.discoverable),
                    subtitle: Text(l10n.discoverableHint),
                    value: tree.discoverable,
                    onChanged: (v) async {
                      await state.setPrivacy(tree, discoverable: v);
                      if (mounted) setState(() {});
                    },
                  ),
                  SwitchListTile(
                    title: Text(l10n.hideLiving),
                    subtitle: Text(l10n.hideLivingHint),
                    value: tree.hideLiving,
                    onChanged: (v) async {
                      await state.setPrivacy(tree, hideLiving: v);
                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---- recommendations ----
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.recommendations,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (state.syncConfigured)
                  IconButton(
                    tooltip: l10n.onlineRecommendations,
                    icon: const Icon(Icons.cloud_outlined),
                    onPressed: () => _loadOnline(state, tree),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (recommendations.isEmpty && _onlineRecs.isEmpty)
              Text(l10n.noRecommendations),
            for (final r in recommendations)
              Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${r.score}')),
                  title: Text(
                    r.type == RecommendationType.commonAncestor
                        ? '${l10n.commonAncestor}: ${r.myMember.name}'
                        : '${l10n.possibleSamePerson}: ${r.myMember.name}',
                  ),
                  subtitle: Text(
                    [
                      l10n.matchScore(r.score),
                      '${r.otherTree.name} • ${r.otherMember.name}',
                      if (r.myDistance != null)
                        l10n.generationsUp(r.myDistance!),
                    ].join('\n'),
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      await state.decideMatch(
                        r.key,
                        value == 'accept' ? 'accepted' : 'dismissed',
                      );
                      if (value == 'accept') _snack(l10n.linked);
                      if (mounted) setState(() {});
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'accept',
                        child: Text(l10n.acceptLink),
                      ),
                      PopupMenuItem(
                        value: 'dismiss',
                        child: Text(l10n.dismiss),
                      ),
                    ],
                  ),
                ),
              ),
            for (final r in _onlineRecs)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.cloud_outlined),
                  ),
                  title: Text(
                    '${r['type'] == 'common_ancestor' ? l10n.commonAncestor : l10n.possibleSamePerson}: '
                    '${(r['otherMember'] as Map?)?['name'] ?? ''}',
                  ),
                  subtitle: Text(
                    '${l10n.matchScore((r['score'] as num?)?.toInt() ?? 0)} • '
                    '${(r['otherMember'] as Map?)?['treeName'] ?? ''}',
                  ),
                  trailing: TextButton(
                    onPressed: () async {
                      try {
                        await state.api.createLinkRequest(
                          sourceTreeId: tree.id,
                          sourceMemberId:
                              (r['myMember'] as Map?)?['id']?.toString() ?? '',
                          targetTreeId:
                              (r['otherMember'] as Map?)?['treeId']
                                  ?.toString() ??
                              '',
                          targetMemberId:
                              (r['otherMember'] as Map?)?['id']?.toString() ??
                              '',
                          kind: r['type']?.toString() ?? 'common_ancestor',
                        );
                        _snack(l10n.requestSent);
                        await _loadOnline(state, tree);
                      } catch (_) {
                        _snack(l10n.syncFailed);
                      }
                    },
                    child: Text(l10n.acceptLink),
                  ),
                ),
              ),
            if (accepted > 0) ...[
              const SizedBox(height: 8),
              Text('${l10n.linked}: $accepted'),
            ],
            const SizedBox(height: 16),

            // ---- link requests (online) ----
            if (_requests.isNotEmpty) ...[
              Text(
                l10n.linkRequests,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final r in _requests)
                Card(
                  child: ListTile(
                    title: Text(
                      '${(r['sourceMember'] as Map?)?['name'] ?? ''} ↔ '
                      '${(r['targetMember'] as Map?)?['name'] ?? ''}',
                    ),
                    subtitle: Text('${r['status']} • ${r['direction']}'),
                    trailing:
                        r['direction'] == 'incoming' && r['status'] == 'pending'
                        ? Wrap(
                            spacing: 4,
                            children: [
                              TextButton(
                                onPressed: () async {
                                  await state.api.respondLinkRequest(
                                    r['id'].toString(),
                                    true,
                                  );
                                  await _loadOnline(state, tree);
                                },
                                child: Text(l10n.accept),
                              ),
                              TextButton(
                                onPressed: () async {
                                  await state.api.respondLinkRequest(
                                    r['id'].toString(),
                                    false,
                                  );
                                  await _loadOnline(state, tree);
                                },
                                child: Text(l10n.reject),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),
              const SizedBox(height: 16),
            ],

            // ---- relationship finder ----
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.relationshipFinder,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    for (final isA in [true, false]) ...[
                      DropdownButtonFormField<String>(
                        initialValue: isA ? _personA : _personB,
                        decoration: InputDecoration(
                          labelText: l10n.selectPerson,
                        ),
                        items: [
                          for (final m in tree.members)
                            DropdownMenuItem(value: m.id, child: Text(m.name)),
                        ],
                        onChanged: (value) => setState(() {
                          if (isA) {
                            _personA = value;
                          } else {
                            _personB = value;
                          }
                        }),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_personA != null && _personB != null)
                      Text(
                        l10n.relationshipResult(
                          _relationshipText(
                            l10n,
                            relationshipBetween(
                              tree,
                              tree.byId(_personA)!,
                              tree.byId(_personB)!,
                            ),
                          ),
                        ),
                        style: Theme.of(context).textTheme.titleSmall,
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
