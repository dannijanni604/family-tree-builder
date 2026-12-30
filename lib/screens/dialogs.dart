import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../models.dart';
import '../widgets/design.dart';

/// Single-field text prompt; returns the trimmed value or null.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
  required String confirmLabel,
}) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController(text: initial);
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(labelText: label),
        onSubmitted: (v) => Navigator.pop(context, v.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  controller.dispose();
  return (result == null || result.isEmpty) ? null : result;
}

Future<bool> confirmDelete(
  BuildContext context,
  String title,
  String name,
) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(l10n.deleteConfirm(name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Confirmation before leaving/unbinding from the one family. Only
/// after leaving can a different family be created or joined.
Future<bool> confirmLeaveFamily(BuildContext context, String name) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.leaveFamilyTitle),
      content: Text(l10n.leaveFamilyBody(name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.leave),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Export dialog: selectable JSON text plus copy-to-clipboard.
Future<void> showExportDialog(BuildContext context, String json) async {
  final l10n = AppLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.exportJson),
      content: SizedBox(
        width: 520,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 380),
          child: SingleChildScrollView(
            child: SelectableText(
              json,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.copy),
          label: Text(l10n.copy),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: json));
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.copied)));
              Navigator.pop(context);
            }
          },
        ),
      ],
    ),
  );
}

/// Import dialog: paste JSON (one tree, a list, or {trees:[...]}).
Future<void> showImportDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final state = AppScope.of(context);
  final controller = TextEditingController();
  String? error;
  await showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.importJson),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: controller,
            maxLines: 10,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            decoration: InputDecoration(
              hintText: l10n.pasteJsonHere,
              errorText: error,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              try {
                final trees = AppState.decodeImport(controller.text);
                if (trees.isEmpty) throw const FormatException('empty');
                await state.importTrees(trees);
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.importSuccess)));
                  Navigator.pop(context);
                }
              } catch (_) {
                setState(() => error = l10n.invalidJson);
              }
            },
            child: Text(l10n.import),
          ),
        ],
      ),
    ),
  );
  controller.dispose();
}

/// Language picker (persisted via [AppState.setLocale]).
Future<void> showLanguagePicker(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final state = AppScope.of(context);
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(
              l10n.language,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final locale in AppState.supportedLocales)
            ListTile(
              title: Text(
                AppState.languageNames[locale.languageCode] ??
                    locale.languageCode,
              ),
              trailing: state.locale.languageCode == locale.languageCode
                  ? const Icon(Icons.check_circle)
                  : null,
              onTap: () async {
                await state.setLocale(locale);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
    ),
  );
}

/// Settings: language, theme, optional backend URL + sync push/pull.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _url;
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _url = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_url.text.isEmpty) _url.text = AppScope.of(context).apiBaseUrl;
  }

  @override
  void dispose() {
    _url.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _sync(bool push) async {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    setState(() => _busy = true);
    try {
      await state.setApiBaseUrl(_url.text);
      if (push) {
        await state.syncPush(email: _email.text, password: _password.text);
      } else {
        await state.syncPull(email: _email.text, password: _password.text);
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.syncSuccess)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.syncFailed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: HeritageBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.language),
              title: Text(l10n.language),
              subtitle: Text(
                AppState.languageNames[state.locale.languageCode] ?? '',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLanguagePicker(context),
            ),
            const SizedBox(height: 8),
            Text(l10n.theme, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto),
                  label: Text(l10n.system),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode),
                  label: Text(l10n.light),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode),
                  label: Text(l10n.dark),
                ),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (s) => state.setThemeMode(s.first),
            ),
            const Divider(height: 40),
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.apiBaseUrl,
                hintText: 'https://api.example.com',
                helperText: state.syncConfigured ? null : l10n.offlineMode,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Text(l10n.apiHint, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.apiEmail,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.apiPassword,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy || _url.text.trim().isEmpty
                        ? null
                        : () => _sync(true),
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: Text(l10n.syncPush),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy || _url.text.trim().isEmpty
                        ? null
                        : () => _sync(false),
                    icon: const Icon(Icons.cloud_download_outlined),
                    label: Text(l10n.syncPull),
                  ),
                ),
              ],
            ),
            if (_busy) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }
}

/// Gender label helper shared by screens.
String genderLabel(AppLocalizations l10n, Gender gender) => switch (gender) {
  Gender.male => l10n.male,
  Gender.female => l10n.female,
  Gender.other => l10n.other,
};

/// Generic selectable-text export (GEDCOM / SVG / PDF base64) with copy.
Future<void> showTextExportDialog(
  BuildContext context,
  String title,
  String text,
) async {
  final l10n = AppLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 560,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 400),
          child: SingleChildScrollView(
            child: SelectableText(
              text,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.copy),
          label: Text(l10n.copy),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: text));
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.copied)));
              Navigator.pop(context);
            }
          },
        ),
      ],
    ),
  );
}

/// Paste GEDCOM text and import it as a new family.
Future<void> showGedcomImportDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final state = AppScope.of(context);
  final controller = TextEditingController();
  String? error;
  await showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.importGedcom),
        content: SizedBox(
          width: 560,
          child: TextField(
            controller: controller,
            maxLines: 10,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
            decoration: InputDecoration(
              hintText: l10n.pasteGedcom,
              errorText: error,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await state.importGedcom(controller.text);
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.importSuccess)));
                  Navigator.pop(context);
                }
              } catch (_) {
                setState(() => error = l10n.invalidJson);
              }
            },
            child: Text(l10n.import),
          ),
        ],
      ),
    ),
  );
  controller.dispose();
}
