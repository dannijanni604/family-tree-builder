import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../enhancements.dart';
import '../models.dart';
import '../widgets/design.dart';
import '../widgets/tree_canvas.dart';
import 'connect_screen.dart';
import 'dialogs.dart';
import 'insights_screen.dart';
import 'member_screens.dart';

/// Families list (home).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myFamilies),
        actions: [
          IconButton(
            tooltip: l10n.connectFamily,
            icon: const Icon(Icons.people_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ConnectScreen()),
            ),
          ),
          IconButton(
            tooltip: l10n.language,
            icon: const Icon(Icons.language),
            onPressed: () => showLanguagePicker(context),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              switch (value) {
                case 'export':
                  await showExportDialog(context, state.exportJson());
                case 'import':
                  await showImportDialog(context);
                case 'settings':
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'export',
                child: ListTile(
                  leading: const Icon(Icons.upload_file_outlined),
                  title: Text(l10n.exportJson),
                ),
              ),
              PopupMenuItem(
                value: 'import',
                child: ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: Text(l10n.importJson),
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: Text(l10n.settings),
                ),
              ),
            ],
          ),
        ],
      ),
      body: HeritageBackground(
        child: Column(
        children: [
          _Hero(state: state),
          if (!state.onboardingSeen)
            GlassCard(
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              padding: const EdgeInsets.all(18),
              child: Padding(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_stories_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.onboardingTitle,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.onboardingBody),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: state.markOnboardingSeen,
                          child: Text(l10n.exploreDemo),
                        ),
                        FilledButton(
                          onPressed: state.markOnboardingSeen,
                          child: Text(l10n.gotIt),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: state.trees.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const TreeMotif(size: 140),
                          const SizedBox(height: 16),
                          Text(l10n.noFamilies, textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.trees.length,
                    itemBuilder: (context, index) {
                      final tree = state.trees[index];
                      return GlassCard(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(18),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TreeScreen(treeId: tree.id),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Medallion(icon: Icons.account_tree_rounded, size: 54),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(tree.name,
                                          style: Theme.of(context).textTheme.titleLarge),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${l10n.memberCount(tree.members.length)} • '
                                        '${l10n.generationCount(tree.generationCount)}',
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              color: Theme.of(context).colorScheme.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    switch (value) {
                                      case 'rename':
                                        final name = await promptText(
                                          context,
                                          title: l10n.rename,
                                          label: l10n.familyName,
                                          initial: tree.name,
                                          confirmLabel: l10n.save,
                                        );
                                        if (name != null) {
                                          await state.renameTree(tree, name);
                                        }
                                      case 'export':
                                        await showExportDialog(
                                          context,
                                          state.exportJson(tree),
                                        );
                                      case 'delete':
                                        final ok = await confirmDelete(
                                          context,
                                          l10n.deleteFamilyTitle,
                                          tree.name,
                                        );
                                        if (ok) await state.deleteTree(tree);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
                                    PopupMenuItem(value: 'export', child: Text(l10n.exportJson)),
                                    PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                                  ],
                                ),
                              ],
                            ),
                            if (tree.members.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8, runSpacing: 8,
                                children: [
                                  Row(mainAxisSize: MainAxisSize.min, children: [
                                  for (var i = 0; i < tree.members.length && i < 6; i++)
                                    Align(
                                      widthFactor: 0.72,
                                      child: MemberAvatar(member: tree.members[i], radius: 17),
                                    ),
                                  ]),
                                  StatPill(icon: Icons.people_rounded,
                                      label: l10n.memberCount(tree.members.length)),
                                  StatPill(icon: Icons.layers_rounded,
                                      label: l10n.generationCount(tree.generationCount)),
                                  const Icon(Icons.arrow_forward_rounded,
                                      color: Heritage.gold),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(l10n.newFamily),
        onPressed: () async {
          final name = await promptText(
            context,
            title: l10n.newFamily,
            label: l10n.familyName,
            confirmLabel: l10n.create,
          );
          if (name == null || !context.mounted) return;
          final tree = await state.addTree(name);
          if (context.mounted) {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TreeScreen(treeId: tree.id)),
            );
          }
        },
      ),
    );
  }
}

/// One family: tree canvas / members (with search) / statistics tabs.
class TreeScreen extends StatefulWidget {
  const TreeScreen({super.key, required this.treeId});

  final String treeId;

  @override
  State<TreeScreen> createState() => _TreeScreenState();
}

class _TreeScreenState extends State<TreeScreen> {
  int _tab = 0;
  String _query = '';
  MemberFilter _filter = MemberFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final tree = state.treeById(widget.treeId);
    if (tree == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.myFamilies)),
        body: Center(child: Text(l10n.noFamilies)),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(tree.name),
        actions: [
          IconButton(
            tooltip: l10n.exportJson,
            icon: const Icon(Icons.upload_file_outlined),
            onPressed: () => showExportDialog(context, state.exportJson(tree)),
          ),
        ],
      ),
      body: HeritageBackground(
        child: switch (_tab) {
        0 => _treeTab(context, tree),
        1 => _membersTab(context, tree),
        2 => TimelineTab(tree: tree),
        3 => PlacesTab(tree: tree),
        _ => InsightsTab(tree: tree),
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: GlassCard(
          padding: EdgeInsets.zero,
          child: NavigationBar(
            height: 68,
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.account_tree_outlined),
            label: l10n.tree,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            label: l10n.members,
          ),
          NavigationDestination(
            icon: const Icon(Icons.timeline_outlined),
            label: l10n.timeline,
          ),
          NavigationDestination(
            icon: const Icon(Icons.place_outlined),
            label: l10n.places,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            label: l10n.insights,
          ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add_outlined),
        label: Text(l10n.addMember),
        onPressed: () => Navigator.push<Member>(
          context,
          MaterialPageRoute(builder: (_) => MemberFormScreen(tree: tree)),
        ),
      ),
    );
  }

  Widget _empty(BuildContext context, String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );

  Widget _treeTab(BuildContext context, FamilyTree tree) {
    final l10n = AppLocalizations.of(context);
    if (tree.members.isEmpty) return _empty(context, l10n.noMembers);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              const Icon(Icons.pinch_outlined, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.panZoomHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: TreeCanvas(
            tree: tree,
            onTapMember: (member) => showMemberDetail(context, tree, member),
          ),
        ),
      ],
    );
  }

  Widget _membersTab(BuildContext context, FamilyTree tree) {
    final l10n = AppLocalizations.of(context);
    final results = filterMembers(tree, _query, _filter);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SearchBar(
            hintText: l10n.searchMembers,
            leading: const Icon(Icons.search),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              for (final f in MemberFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(switch (f) {
                      MemberFilter.all => l10n.filterAll,
                      MemberFilter.living => l10n.filterLiving,
                      MemberFilter.deceased => l10n.filterDeceased,
                      MemberFilter.withPhoto => l10n.filterPhoto,
                      MemberFilter.withMemories => l10n.filterMemories,
                      MemberFilter.roots => l10n.filterRoots,
                    }),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? _empty(
                  context,
                  tree.members.isEmpty ? l10n.noMembers : l10n.noResults,
                )
              : ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final member = results[index];
                    return GlassCard(
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      padding: EdgeInsets.zero,
                      child: ListTile(
                      leading: MemberAvatar(member: member, radius: 24),
                      title: Text(member.name),
                      subtitle: Text(
                        [
                          genderLabel(l10n, member.gender),
                          if (member.yearsLabel.isNotEmpty) member.yearsLabel,
                        ].join(' • '),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: Heritage.gold),
                      onTap: () => showMemberDetail(context, tree, member),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Premium gradient hero with tree motif + family stats.
class _Hero extends StatelessWidget {
  const _Hero({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final members = state.trees.fold<int>(0, (a, t) => a + t.members.length);
    final generations = state.trees.fold<int>(
        0, (a, t) => a > t.generationCount ? a : t.generationCount);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.fromLTRB(22, 22, 12, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: Heritage.heroGradient(theme.brightness),
        border: Border.all(color: Heritage.goldLight.withValues(alpha: .5)),
        boxShadow: [
          BoxShadow(color: Heritage.emeraldDeep.withValues(alpha: .35),
              blurRadius: 28, offset: const Offset(0, 14)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.appTitle.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: Heritage.goldLight, letterSpacing: 2.2)),
                const SizedBox(height: 8),
                Text(l10n.onboardingTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white, height: 1.15)),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  StatPill(icon: Icons.people_rounded, onDark: true,
                      label: l10n.memberCount(members)),
                  StatPill(icon: Icons.layers_rounded, onDark: true,
                      label: l10n.generationCount(generations)),
                ]),
              ],
            ),
          ),
          const TreeMotif(size: 128),
        ],
      ),
    );
  }
}
