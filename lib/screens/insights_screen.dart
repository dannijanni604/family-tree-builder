import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../enhancements.dart';
import '../l10n/app_localizations.dart';
import '../models.dart';
import '../widgets/tree_canvas.dart';
import 'dialogs.dart';
import 'member_screens.dart';

IconData _kindIcon(String kind) => switch (kind) {
  'birth' => Icons.child_care_outlined,
  'death' => Icons.local_florist_outlined,
  'marriage' => Icons.favorite_outline,
  'memory' => Icons.auto_stories_outlined,
  _ => Icons.event_outlined,
};

/// Chronological family timeline (births, marriages, events, memories).
class TimelineTab extends StatelessWidget {
  const TimelineTab({super.key, required this.tree});
  final FamilyTree tree;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final entries = familyTimeline(tree);
    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(l10n.noTimeline, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final e = entries[i];
        return Semantics(
          label: '${e.title}, ${DateFormat.yMMMMd(locale).format(e.date)}',
          child: ListTile(
            leading: CircleAvatar(child: Icon(_kindIcon(e.kind), size: 20)),
            title: Text(e.title),
            subtitle: Text(
              [
                DateFormat.yMMMMd(locale).format(e.date),
                if (e.place.isNotEmpty) e.place,
                e.member.name,
              ].join(' • '),
            ),
            onTap: () => showMemberDetail(context, tree, e.member),
          ),
        );
      },
    );
  }
}

/// Places with member counts and a map link per place.
class PlacesTab extends StatelessWidget {
  const PlacesTab({super.key, required this.tree});
  final FamilyTree tree;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final places = familyPlaces(tree);
    if (places.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(l10n.noPlaces, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: places.length,
      itemBuilder: (context, i) {
        final p = places[i];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.place_outlined)),
            title: Text(p.place),
            subtitle: Text(p.members.map((m) => m.name).join(', ')),
            trailing: IconButton(
              tooltip: l10n.openMap,
              icon: const Icon(Icons.map_outlined),
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: placeMapUrl(p.place)),
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l10n.copied)));
                }
              },
            ),
          ),
        );
      },
    );
  }
}

/// Stats insights + reminders + duplicates + exports.
class InsightsTab extends StatelessWidget {
  const InsightsTab({super.key, required this.tree});
  final FamilyTree tree;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final insights = treeInsights(tree);
    final reminders = upcomingReminders(tree);
    final duplicates = findDuplicates(tree);
    final stats = tree.stats;

    Widget section(String title, IconData icon) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );

    String reminderLabel(Reminder r) => switch (r.kind) {
      'birthday' => '${l10n.birthday} • ${l10n.turningYears(r.years)}',
      'anniversary' => '${l10n.anniversary} • ${l10n.yearsSince(r.years)}',
      _ => '${l10n.remembrance} • ${l10n.yearsSince(r.years)}',
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _stat(
              context,
              Icons.people_outline,
              l10n.totalMembers,
              '${stats.total}',
            ),
            _stat(
              context,
              Icons.layers_outlined,
              l10n.totalGenerations,
              '${stats.generations}',
            ),
            _stat(
              context,
              Icons.favorite_outline,
              l10n.living,
              '${stats.living}',
            ),
            _stat(
              context,
              Icons.photo_outlined,
              l10n.photos,
              '${insights.withPhotos}',
            ),
            _stat(
              context,
              Icons.auto_stories_outlined,
              l10n.memories,
              '${insights.memories}',
            ),
            _stat(
              context,
              Icons.place_outlined,
              l10n.places,
              '${insights.places}',
            ),
            if (insights.averageLifespan != null)
              _stat(
                context,
                Icons.hourglass_bottom_outlined,
                l10n.averageLifespan,
                insights.averageLifespan!.toStringAsFixed(0),
              ),
            if (insights.longestLived != null)
              _stat(
                context,
                Icons.elderly_outlined,
                l10n.longestLived,
                '${insights.longestLived!.name} (${insights.longestLived!.age})',
              ),
            if (insights.mostChildren != null)
              _stat(
                context,
                Icons.family_restroom_outlined,
                l10n.mostChildren,
                '${insights.mostChildren!.name} (${insights.mostChildrenCount})',
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text('${l10n.completeness}: ${(insights.completeness * 100).round()}%'),
        const SizedBox(height: 6),
        Semantics(
          label:
              '${l10n.completeness} ${(insights.completeness * 100).round()}%',
          child: LinearProgressIndicator(
            value: insights.completeness,
            minHeight: 8,
          ),
        ),
        section(l10n.reminders, Icons.notifications_outlined),
        if (reminders.isEmpty) Text(l10n.noReminders),
        for (final r in reminders)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: MemberAvatar(member: r.member),
            title: Text(
              r.spouse == null
                  ? r.member.name
                  : '${r.member.name} & ${r.spouse!.name}',
            ),
            subtitle: Text(
              '${reminderLabel(r)} • ${DateFormat.yMMMMd(locale).format(r.date)}',
            ),
            trailing: Chip(label: Text(l10n.daysAway(r.daysAway))),
            onTap: () => showMemberDetail(context, tree, r.member),
          ),
        section(l10n.duplicates, Icons.content_copy_outlined),
        if (duplicates.isEmpty) Text(l10n.noDuplicates),
        for (final d in duplicates)
          Card(
            child: ListTile(
              title: Text('${d.a.name} ↔ ${d.b.name}'),
              subtitle: Text(
                '${d.score}% • ${d.a.yearsLabel} / ${d.b.yearsLabel}',
              ),
              trailing: FilledButton.tonal(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      content: Text(l10n.mergeConfirm(d.b.name, d.a.name)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: Text(l10n.cancel),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: Text(l10n.merge),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await state.mergeMembers(tree, d.a.id, d.b.id);
                  }
                },
                child: Text(l10n.merge),
              ),
            ),
          ),
        section(l10n.exportJson, Icons.ios_share_outlined),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.account_tree_outlined),
              label: Text(l10n.exportGedcom),
              onPressed: () => showTextExportDialog(
                context,
                l10n.exportGedcom,
                exportGedcom(tree),
              ),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.image_outlined),
              label: Text(l10n.printablePoster),
              onPressed: () => showTextExportDialog(
                context,
                l10n.printablePoster,
                exportTreeSvg(tree),
              ),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(l10n.printablePdf),
              onPressed: () => showTextExportDialog(
                context,
                l10n.printablePdf,
                base64Encode(exportTreePdf(tree)),
              ),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.download_outlined),
              label: Text(l10n.importGedcom),
              onPressed: () => showGedcomImportDialog(context),
            ),
          ],
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _stat(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
