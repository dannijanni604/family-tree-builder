import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../models.dart';
import '../widgets/tree_canvas.dart';
import 'connect_screen.dart';
import 'dialogs.dart';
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
      body: state.trees.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_tree_outlined,
                      size: 72,
                      color: Theme.of(context).colorScheme.primary,
                    ),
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
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primaryContainer,
                      child: const Icon(Icons.account_tree_outlined),
                    ),
                    title: Text(
                      tree.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      '${l10n.memberCount(tree.members.length)} • '
                      '${l10n.generationCount(tree.generationCount)}',
                    ),
                    trailing: PopupMenuButton<String>(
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
                        PopupMenuItem(
                          value: 'rename',
                          child: Text(l10n.rename),
                        ),
                        PopupMenuItem(
                          value: 'export',
                          child: Text(l10n.exportJson),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(l10n.delete),
                        ),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TreeScreen(treeId: tree.id),
                      ),
                    ),
                  ),
                );
              },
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
      body: switch (_tab) {
        0 => _treeTab(context, tree),
        1 => _membersTab(context, tree),
        _ => _statsTab(context, tree),
      },
      bottomNavigationBar: NavigationBar(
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
            icon: const Icon(Icons.bar_chart_outlined),
            label: l10n.statistics,
          ),
        ],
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
    final results = tree.search(_query);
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
                    return ListTile(
                      leading: MemberAvatar(member: member),
                      title: Text(member.name),
                      subtitle: Text(
                        [
                          genderLabel(l10n, member.gender),
                          if (member.yearsLabel.isNotEmpty) member.yearsLabel,
                        ].join(' • '),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => showMemberDetail(context, tree, member),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _statsTab(BuildContext context, FamilyTree tree) {
    final l10n = AppLocalizations.of(context);
    final stats = tree.stats;
    Widget tile(IconData icon, String label, String value) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
    return GridView.count(
      padding: const EdgeInsets.all(16),
      crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
      childAspectRatio: 1.25,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: [
        tile(Icons.people_outline, l10n.totalMembers, '${stats.total}'),
        tile(
          Icons.layers_outlined,
          l10n.totalGenerations,
          '${stats.generations}',
        ),
        tile(Icons.male_outlined, l10n.male, '${stats.male}'),
        tile(Icons.female_outlined, l10n.female, '${stats.female}'),
        tile(Icons.person_outline, l10n.other, '${stats.other}'),
        tile(Icons.favorite_outline, l10n.living, '${stats.living}'),
        tile(Icons.local_florist_outlined, l10n.deceased, '${stats.deceased}'),
        if (stats.oldest != null)
          tile(Icons.elderly_outlined, l10n.oldestMember, stats.oldest!.name),
        if (stats.youngest != null)
          tile(
            Icons.child_care_outlined,
            l10n.youngestMember,
            stats.youngest!.name,
          ),
      ],
    );
  }
}
