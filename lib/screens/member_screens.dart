import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../models.dart';
import '../services/photo_service.dart';
import '../widgets/design.dart';
import '../widgets/photo_picker.dart';
import '../widgets/tree_canvas.dart';
import 'dialogs.dart';

/// Add / edit member form. Returns via [AppState] persistence on save.
class MemberFormScreen extends StatefulWidget {
  const MemberFormScreen({
    super.key,
    required this.tree,
    this.existing,
    this.child,
    this.childFather,
  });

  final FamilyTree tree;
  final Member? existing;

  /// When adding an ancestor: the person this new member is the
  /// father ([childFather] true) or mother of. Adding a father's
  /// father is how great-grandfather enters the same family.
  final Member? child;
  final bool? childFather;

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _notes;
  late final TextEditingController _photoUrl;
  late final TextEditingController _birthPlace;
  late final TextEditingController _occupation;
  late final TextEditingController _livingCity;
  late final TextEditingController _livingCountry;
  bool _showOnMap = false;
  DateTime? _marriage;
  late Gender _gender;
  DateTime? _birth;
  DateTime? _death;
  String? _fatherId;
  String? _motherId;
  String? _spouseId;
  PickedProfilePhoto? _pickedPhoto;
  String? _photoValue;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _photoUrl = TextEditingController(text: e?.photoUrl ?? '');
    _birthPlace = TextEditingController(text: e?.birthPlace ?? '');
    _occupation = TextEditingController(text: e?.occupation ?? '');
    _livingCity = TextEditingController(text: e?.livingCity ?? '');
    _livingCountry = TextEditingController(text: e?.livingCountry ?? '');
    _showOnMap = e?.showOnMap ?? false;
    _marriage = e?.marriageDate;
    _gender =
        e?.gender ??
        (widget.childFather == null
            ? Gender.other
            : widget.childFather!
            ? Gender.male
            : Gender.female);
    _birth = e?.birthDate;
    _death = e?.deathDate;
    _fatherId = e?.fatherId;
    _motherId = e?.motherId;
    _spouseId = e?.spouseId;
    _photoValue = e?.photoUrl;
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    _photoUrl.dispose();
    _birthPlace.dispose();
    _occupation.dispose();
    _livingCity.dispose();
    _livingCountry.dispose();
    super.dispose();
  }

  List<Member> get _candidates =>
      widget.tree.members
          .where((m) => m.id != widget.existing?.id && m.id != widget.child?.id)
          .toList()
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
      claimedByMe: widget.existing?.claimedByMe ?? false,
      photoUrl:
          _pickedPhoto?.dataUri ??
          (_photoUrl.text.trim().isNotEmpty
              ? _photoUrl.text.trim()
              : _photoValue),
      photoUrls: List.of(widget.existing?.photoUrls ?? const []),
      birthPlace: _birthPlace.text.trim(),
      deathPlace: widget.existing?.deathPlace ?? '',
      occupation: _occupation.text.trim(),
      livingCity: _livingCity.text.trim(),
      livingCountry: _livingCountry.text.trim(),
      showOnMap: _showOnMap,
      marriageDate: _marriage,
      events: List.of(widget.existing?.events ?? const []),
      memories: List.of(widget.existing?.memories ?? const []),
    );
    await state.upsertMember(widget.tree, member);
    if (_pickedPhoto != null) {
      // Upload to backend when configured; local data URI otherwise.
      await state.setProfilePhoto(widget.tree, member, _pickedPhoto!);
    }
    if (widget.child != null && widget.childFather != null) {
      await state.linkAncestor(
        widget.tree,
        widget.child!,
        member,
        father: widget.childFather!,
      );
    }
    if (mounted) Navigator.pop(context, member);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.child != null
              ? (widget.childFather!
                    ? l10n.addFatherOf(widget.child!.name)
                    : l10n.addMotherOf(widget.child!.name))
              : widget.existing == null
              ? l10n.addMember
              : l10n.editMember,
        ),
        actions: [
          IconButton(
            tooltip: l10n.save,
            icon: const Icon(Icons.check),
            onPressed: _save,
          ),
        ],
      ),
      body: HeritageBackground(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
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
                    DropdownMenuItem(
                      value: g,
                      child: Text(genderLabel(l10n, g)),
                    ),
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
                controller: _photoUrl,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: l10n.photoUrl,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.photo_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _birthPlace,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.birthPlace,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.place_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _occupation,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.occupation,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.work_outline),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _livingCity,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: l10n.livingCity,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.location_city_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _livingCountry,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: l10n.livingCountry,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.public_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.map_outlined),
                title: Text(l10n.showOnMap),
                subtitle: Text(l10n.showOnMapHint),
                value: _showOnMap,
                onChanged: (v) => setState(() => _showOnMap = v),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.favorite_outline),
                title: Text(l10n.marriageDate),
                subtitle: Text(
                  _marriage == null
                      ? l10n.notSet
                      : DateFormat.yMMMMd(
                          Localizations.localeOf(context).toLanguageTag(),
                        ).format(_marriage!),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _marriage ?? DateTime.now(),
                    firstDate: DateTime(1000),
                    lastDate: DateTime(DateTime.now().year + 1),
                  );
                  if (picked != null) setState(() => _marriage = picked);
                },
              ),
              const SizedBox(height: 8),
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
              if (member.birthPlace.isNotEmpty)
                Text(l10n.bornIn(member.birthPlace)),
              if (member.occupation.isNotEmpty) Text(member.occupation),
              if (member.showOnMap && member.livingLabel.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.place_rounded,
                        size: 17,
                        color: Heritage.gold,
                      ),
                      const SizedBox(width: 6),
                      Text(l10n.livingIn(member.livingLabel)),
                    ],
                  ),
                ),
              if (member.allPhotos.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  l10n.photos,
                  style: Theme.of(sheetContext).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 96,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final url in member.allPhotos)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Semantics(
                            label: l10n.memberPhoto(member.name),
                            image: true,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image(
                                image:
                                    memberPhotoProvider(url) ??
                                    const AssetImage('assets/demo/ggp1.jpg'),
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 96,
                                  height: 96,
                                  color: Theme.of(sheetContext)
                                      .colorScheme
                                      .surfaceContainerHighest,
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (member.fatherId == null)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.man_outlined),
                      label: Text(l10n.addFather),
                      onPressed: () async {
                        Navigator.pop(sheetContext);
                        await Navigator.push<Member>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MemberFormScreen(
                              tree: tree,
                              child: member,
                              childFather: true,
                            ),
                          ),
                        );
                      },
                    ),
                  if (member.motherId == null)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.woman_outlined),
                      label: Text(l10n.addMother),
                      onPressed: () async {
                        Navigator.pop(sheetContext);
                        await Navigator.push<Member>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MemberFormScreen(
                              tree: tree,
                              child: member,
                              childFather: false,
                            ),
                          ),
                        );
                      },
                    ),
                  if (member.claimedByMe)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.link_off_outlined),
                      label: Text(l10n.unbindProfile),
                      onPressed: () async {
                        await state.unbindMyProfile();
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                    )
                  else if (state.myProfile == null)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.verified_outlined),
                      label: Text(l10n.thisIsMe),
                      onPressed: () async {
                        await state.bindMyProfile(member);
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                    ),
                ],
              ),
              _detailSection(sheetContext, context, tree, member, state),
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

/// Events + memories + add-photo/event/memory actions in member detail.
Widget _detailSection(
  BuildContext sheetContext,
  BuildContext context,
  FamilyTree tree,
  Member member,
  AppState state,
) {
  final l10n = AppLocalizations.of(sheetContext);
  final locale = Localizations.localeOf(sheetContext).toLanguageTag();
  Future<void> refresh() async {
    Navigator.pop(sheetContext);
    await showMemberDetail(context, tree, member);
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (member.events.isNotEmpty) ...[
        const SizedBox(height: 14),
        Text(
          l10n.lifeEvents,
          style: Theme.of(sheetContext).textTheme.titleSmall,
        ),
        for (final e in member.events)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(e.title),
            subtitle: Text(
              [
                if (e.date != null) DateFormat.yMMMMd(locale).format(e.date!),
                if (e.place.isNotEmpty) e.place,
                if (e.description.isNotEmpty) e.description,
              ].join(' • '),
            ),
          ),
      ],
      if (member.memories.isNotEmpty) ...[
        const SizedBox(height: 14),
        Text(l10n.memories, style: Theme.of(sheetContext).textTheme.titleSmall),
        for (final m in member.memories)
          Card(
            child: ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: Text(m.title),
              subtitle: Text(m.body),
            ),
          ),
      ],
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(l10n.uploadPhoto),
            onPressed: () async {
              final choice = await showPhotoChoiceSheet(
                context,
                hasPhoto: member.allPhotos.isNotEmpty,
              );
              if (choice == null || !context.mounted) return;
              if (choice == PhotoChoice.remove) {
                await state.removeProfilePhoto(tree, member);
                await refresh();
              } else if (choice == PhotoChoice.url) {
                final url = await promptText(
                  context,
                  title: l10n.usePhotoUrl,
                  label: l10n.photoUrl,
                  confirmLabel: l10n.save,
                );
                if (url != null) {
                  member.photoUrl = url;
                  await state.addPhoto(tree, member, url);
                  await refresh();
                }
              } else {
                if (!context.mounted) return;
                final messenger = ScaffoldMessenger.of(context);
                final picked = await pickAndCropPhoto(
                  context,
                  camera: choice == PhotoChoice.camera,
                );
                if (picked != null) {
                  final uploaded = await state.setProfilePhoto(
                    tree,
                    member,
                    picked,
                  );
                  if (!uploaded && state.syncConfigured) {
                    messenger.showSnackBar(
                      SnackBar(content: Text(l10n.photoUploadFailed)),
                    );
                  }
                  await refresh();
                }
              }
            },
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.event_outlined),
            label: Text(l10n.addEvent),
            onPressed: () async {
              final title = await promptText(
                context,
                title: l10n.addEvent,
                label: l10n.eventTitle,
                confirmLabel: l10n.save,
              );
              if (title != null) {
                await state.addEvent(
                  tree,
                  member,
                  LifeEvent(id: newId(), title: title, date: DateTime.now()),
                );
                await refresh();
              }
            },
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.auto_stories_outlined),
            label: Text(l10n.addMemory),
            onPressed: () async {
              final title = await promptText(
                context,
                title: l10n.addMemory,
                label: l10n.memoryTitle,
                confirmLabel: l10n.save,
              );
              if (title == null || !context.mounted) return;
              final body = await promptText(
                context,
                title: l10n.story,
                label: l10n.story,
                confirmLabel: l10n.save,
              );
              await state.addMemory(
                tree,
                member,
                MemoryStory(
                  id: newId(),
                  title: title,
                  body: body ?? '',
                  date: DateTime.now(),
                ),
              );
              await refresh();
            },
          ),
        ],
      ),
    ],
  );
}
