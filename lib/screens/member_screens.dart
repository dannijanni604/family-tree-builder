import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../models.dart';
import '../widgets/tree_canvas.dart';
import 'dialogs.dart';

/// Add / edit member form. Returns via [AppState] persistence on save.
class MemberFormScreen extends StatefulWidget {
  const MemberFormScreen({super.key, required this.tree, this.existing});

  final FamilyTree tree;
  final Member? existing;

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _notes;
  late Gender _gender;
  DateTime? _birth;
  DateTime? _death;
  String? _fatherId;
  String? _motherId;
  String? _spouseId;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _gender = e?.gender ?? Gender.other;
    _birth = e?.birthDate;
    _death = e?.deathDate;
    _fatherId = e?.fatherId;
    _motherId = e?.motherId;
    _spouseId = e?.spouseId;
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  List<Member> get _candidates =>
      widget.tree.members.where((m) => m.id != widget.existing?.id).toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Future<void> _pickDate(bool birth) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (birth ? _birth : _death) ?? DateTime(now.year - 30),
      firstDate: DateTime(1000),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      setState(() => birth ? _birth = picked : _death = picked);
    }
  }

  Widget _dateField(String label, DateTime? value, bool birth) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.calendar_month_outlined),
      title: Text(label),
      subtitle: Text(
        value == null ? l10n.notSet : DateFormat.yMMMMd(locale).format(value),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            IconButton(
              tooltip: l10n.clear,
              icon: const Icon(Icons.clear),
              onPressed: () =>
                  setState(() => birth ? _birth = null : _death = null),
            ),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: () => _pickDate(birth),
    );
  }

  Widget _personDropdown({
    required String label,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    final l10n = AppLocalizations.of(context);
    // Drop stale ids so the dropdown value always exists in items.
    final valid = _candidates.any((m) => m.id == value) ? value : null;
    return DropdownButtonFormField<String?>(
      key: ValueKey('$label-$valid'),
      initialValue: valid,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        DropdownMenuItem<String?>(value: null, child: Text(l10n.none)),
        for (final m in _candidates)
          DropdownMenuItem<String?>(
            value: m.id,
            child: Text(
              m.yearsLabel.isEmpty ? m.name : '${m.name} (${m.yearsLabel})',
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = AppScope.of(context);
    final member = Member(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      gender: _gender,
      birthDate: _birth,
      deathDate: _death,
      notes: _notes.text.trim(),
      fatherId: _fatherId,
      motherId: _motherId,
      spouseId: _spouseId,
    );
    await state.upsertMember(widget.tree, member);
    if (mounted) Navigator.pop(context, member);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? l10n.addMember : l10n.editMember),
        actions: [
          IconButton(
            tooltip: l10n.save,
            icon: const Icon(Icons.check),
            onPressed: _save,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              autofocus: widget.existing == null,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.name,
                border: const OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.required : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Gender>(
              key: ValueKey(_gender),
              initialValue: _gender,
              decoration: InputDecoration(
                labelText: l10n.gender,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final g in Gender.values)
                  DropdownMenuItem(value: g, child: Text(genderLabel(l10n, g))),
              ],
              onChanged: (g) => setState(() => _gender = g ?? Gender.other),
            ),
            _dateField(l10n.birthDate, _birth, true),
            _dateField(l10n.deathDate, _death, false),
            const SizedBox(height: 8),
            _personDropdown(
              label: l10n.father,
              value: _fatherId,
              onChanged: (v) => setState(() => _fatherId = v),
            ),
            const SizedBox(height: 16),
            _personDropdown(
              label: l10n.mother,
              value: _motherId,
              onChanged: (v) => setState(() => _motherId = v),
            ),
            const SizedBox(height: 16),
            _personDropdown(
              label: l10n.spouse,
              value: _spouseId,
              onChanged: (v) => setState(() => _spouseId = v),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l10n.notes,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// Detail bottom sheet for one person, with tappable relatives.
Future<void> showMemberDetail(
  BuildContext context,
  FamilyTree tree,
  Member member,
) async {
  final state = AppScope.of(context);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final locale = Localizations.localeOf(sheetContext).toLanguageTag();
      String dateLabel(DateTime? d) =>
          d == null ? l10n.unknown : DateFormat.yMMMMd(locale).format(d);

      Widget relativeRow(String label, List<Member> people) {
        if (people.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(sheetContext).textTheme.titleSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final person in people)
                    ActionChip(
                      avatar: MemberAvatar(member: person, radius: 12),
                      label: Text(person.name),
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        showMemberDetail(context, tree, person);
                      },
                    ),
                ],
              ),
            ],
          ),
        );
      }

      final spouse = tree.byId(member.spouseId);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  MemberAvatar(member: member, radius: 30),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: Theme.of(sheetContext).textTheme.headlineSmall,
                        ),
                        Text(
                          [
                            genderLabel(l10n, member.gender),
                            if (member.age != null) l10n.ageYears(member.age!),
                          ].join(' • '),
                          style: Theme.of(sheetContext).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.edit,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () async {
                      Navigator.pop(sheetContext);
                      await Navigator.push<Member>(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              MemberFormScreen(tree: tree, existing: member),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final ok = await confirmDelete(
                        sheetContext,
                        l10n.deleteMemberTitle,
                        member.name,
                      );
                      if (!ok) return;
                      await state.deleteMember(tree, member.id);
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('${l10n.born}: ${dateLabel(member.birthDate)}'),
              if (member.deathDate != null)
                Text('${l10n.died}: ${dateLabel(member.deathDate)}'),
              if (member.notes.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(member.notes),
              ],
              relativeRow(l10n.parents, tree.parentsOf(member)),
              relativeRow(l10n.spouse, [?spouse]),
              relativeRow(l10n.children, tree.childrenOf(member.id)),
              relativeRow(l10n.siblings, tree.siblingsOf(member)),
            ],
          ),
        ),
      );
    },
  );
}
