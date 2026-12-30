import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../enhancements.dart';
import '../locations.dart';
import '../models.dart';
import '../widgets/design.dart';
import '../widgets/tree_canvas.dart';
import 'connect_screen.dart';
import 'dialogs.dart';
import 'insights_screen.dart';
import 'map_screen.dart';
import 'albums_screen.dart';
import 'events_screen.dart';
import 'member_screens.dart';
import 'notifications_screen.dart';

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
            tooltip: l10n.notifications,
            icon: Badge(
              isLabelVisible: state.unreadNotifications > 0,
              label: Text('${state.unreadNotifications}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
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
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            _Hero(state: state),
            if (state.hasFamily) _Dashboard(state: state),
            if (state.hasFamily)
              GlassCard(
                margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.family_restroom_outlined,
                      color: Heritage.gold,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.oneFamilyTitle,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(l10n.oneFamilyBody),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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
            state.trees.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const TreeMotif(size: 140),
                          const SizedBox(height: 16),
                          Text(l10n.noFamilies, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            icon: const Icon(Icons.add),
                            label: Text(l10n.newFamily),
                            onPressed: () => _createFamily(context, state),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.group_add_outlined),
                            label: Text(l10n.joinFamily),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ConnectScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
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
                                const Medallion(
                                  icon: Icons.account_tree_rounded,
                                  size: 54,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tree.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${l10n.memberCount(tree.members.length)} • '
                                        '${l10n.generationCount(tree.generationCount)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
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
                                        final ok = await confirmLeaveFamily(
                                          context,
                                          tree.name,
                                        );
                                        if (ok) await state.leaveFamily();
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
                                      child: Text(l10n.leaveFamily),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (tree.members.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (
                                        var i = 0;
                                        i < tree.members.length && i < 6;
                                        i++
                                      )
                                        Align(
                                          widthFactor: 0.72,
                                          child: MemberAvatar(
                                            member: tree.members[i],
                                            radius: 17,
                                          ),
                                        ),
                                    ],
                                  ),
                                  StatPill(
                                    icon: Icons.people_rounded,
                                    label: l10n.memberCount(
                                      tree.members.length,
                                    ),
                                  ),
                                  StatPill(
                                    icon: Icons.layers_rounded,
                                    label: l10n.generationCount(
                                      tree.generationCount,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Heritage.gold,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
      floatingActionButton: state.hasFamily
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.person_add_outlined),
              label: Text(l10n.addMember),
              onPressed: () => Navigator.push<Member>(
                context,
                MaterialPageRoute(
                  builder: (_) => MemberFormScreen(tree: state.myFamily!),
                ),
              ),
            )
          : FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(l10n.newFamily),
              onPressed: () => _createFamily(context, state),
            ),
    );
  }
}

Future<void> _createFamily(BuildContext context, AppState state) async {
  final l10n = AppLocalizations.of(context);
  if (state.hasFamily) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.alreadyOneFamily)));
    return;
  }
  final name = await promptText(
    context,
    title: l10n.newFamily,
    label: l10n.familyName,
    confirmLabel: l10n.create,
  );
  if (name == null || !context.mounted) return;
  try {
    final tree = await state.addTree(name);
    if (context.mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TreeScreen(treeId: tree.id)),
      );
    }
  } on OneFamilyException {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.alreadyOneFamily)));
    }
  }
}

/// One family: tree canvas / members (with search) / statistics tabs.
class TreeScreen extends StatefulWidget {
  const TreeScreen({super.key, required this.treeId, this.initialTab = 0});

  final String treeId;
  final int initialTab;

  @override
  State<TreeScreen> createState() => _TreeScreenState();
}

class _TreeScreenState extends State<TreeScreen> {
  late int _tab = widget.initialTab;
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
          4 => FamilyMapView(tree: tree),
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
                icon: const Icon(Icons.map_outlined),
                label: l10n.familyMap,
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
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: Heritage.gold,
                        ),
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
      0,
      (a, t) => a > t.generationCount ? a : t.generationCount,
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.fromLTRB(22, 22, 12, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: Heritage.heroGradient(theme.brightness),
        border: Border.all(color: Heritage.goldLight.withValues(alpha: .5)),
        boxShadow: [
          BoxShadow(
            color: Heritage.emeraldDeep.withValues(alpha: .35),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.appTitle.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Heritage.goldLight,
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.onboardingTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatPill(
                      icon: Icons.people_rounded,
                      onDark: true,
                      label: l10n.memberCount(members),
                    ),
                    StatPill(
                      icon: Icons.layers_rounded,
                      onDark: true,
                      label: l10n.generationCount(generations),
                    ),
                    if (state.hasFamily)
                      StatPill(
                        icon: Icons.location_city_rounded,
                        onDark: true,
                        label: l10n.citiesCount(
                          familyLocations(state.myFamily!).length,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const TreeMotif(size: 128),
        ],
      ),
    );
  }
}

/// Premium dashboard under the hero: quick actions, living-map preview,
/// upcoming reminders, profile completeness and family members.
class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tree = state.myFamily!;
    final groups = familyLocations(tree);
    final reminders = upcomingReminders(tree).take(3).toList();
    final filled = tree.members.fold<int>(
      0,
      (a, m) =>
          a +
          (m.allPhotos.isNotEmpty ? 1 : 0) +
          (m.birthDate != null ? 1 : 0) +
          (m.livingCity.trim().isNotEmpty ? 1 : 0) +
          (m.fatherId != null || m.motherId != null ? 1 : 0),
    );
    final completeness = tree.members.isEmpty
        ? 0.0
        : filled / (tree.members.length * 4);
    void openTab(int tab) => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TreeScreen(treeId: tree.id, initialTab: tab),
      ),
    );
    final actions = <(IconData, String, VoidCallback)>[
      (
        Icons.person_add_alt_1_rounded,
        l10n.addMember,
        () => Navigator.push<Member>(
          context,
          MaterialPageRoute(builder: (_) => MemberFormScreen(tree: tree)),
        ),
      ),
      (Icons.account_tree_rounded, l10n.openTree, () => openTab(0)),
      (
        Icons.map_rounded,
        l10n.familyMap,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FamilyMapScreen(tree: tree)),
        ),
      ),
      (
        Icons.group_add_rounded,
        l10n.connectFamily,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ConnectScreen()),
        ),
      ),
      (
        Icons.photo_album_rounded,
        l10n.photoAlbums,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AlbumsScreen(tree: tree)),
        ),
      ),
      (
        Icons.event_rounded,
        l10n.familyEvents,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventsScreen(tree: tree)),
        ),
      ),
      (
        Icons.notifications_rounded,
        l10n.notifications,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
        ),
      ),
      (Icons.timeline_rounded, l10n.timeline, () => openTab(2)),
      (Icons.insights_rounded, l10n.insights, () => openTab(5)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(icon: Icons.bolt_rounded, title: l10n.quickActions),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.02,
            children: [
              for (final (icon, label, onTap) in actions)
                GlassCard(
                  padding: const EdgeInsets.all(10),
                  onTap: onTap,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Medallion(icon: icon, size: 44),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const SyncStatusCard(),
          const SizedBox(height: 20),
          SectionHeader(
            icon: Icons.public_rounded,
            title: l10n.whereRelativesLive,
            trailing: TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FamilyMapScreen(tree: tree)),
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
              label: Text(l10n.viewMap),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => FamilyMapScreen(tree: tree)),
            ),
            child: FamilyMapView(tree: tree, preview: true),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in groups.take(5))
                StatPill(
                  icon: Icons.place_rounded,
                  label: '${g.label} · ${g.members.length}',
                ),
            ],
          ),
          const SizedBox(height: 20),
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(icon: Icons.cake_rounded, title: l10n.reminders),
                if (reminders.isEmpty)
                  Text(l10n.noRemindersSoon)
                else
                  for (final r in reminders)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          MemberAvatar(member: r.member, radius: 19),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              r.spouse == null
                                  ? r.member.name
                                  : '${r.member.name} & ${r.spouse!.name}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          StatPill(
                            icon: Icons.schedule_rounded,
                            label: r.daysAway == 0
                                ? l10n.today
                                : l10n.daysAway(r.daysAway),
                          ),
                        ],
                      ),
                    ),
                const Divider(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.profileCompleteness,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      '${(completeness * 100).round()}%',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: Heritage.gold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: completeness,
                    minHeight: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(icon: Icons.people_rounded, title: l10n.recentMembers),
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: tree.members.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final m = tree.members[tree.members.length - 1 - i];
                return GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  onTap: () => showMemberDetail(context, tree, m),
                  child: SizedBox(
                    width: 92,
                    child: Column(
                      children: [
                        MemberAvatar(member: m, radius: 26),
                        const SizedBox(height: 7),
                        Text(
                          m.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (m.showOnMap && m.livingCity.trim().isNotEmpty)
                          Text(
                            m.livingCity,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
