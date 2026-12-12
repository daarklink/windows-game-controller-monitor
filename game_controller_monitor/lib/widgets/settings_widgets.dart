import 'package:flutter/material.dart';

/// Titled group of settings.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}

/// Checkbox saving its preference as soon as it is ticked, with a message
/// if the preferences file cannot be written.
class PreferenceCheckbox extends StatelessWidget {
  const PreferenceCheckbox({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool value;
  final Future<void> Function(bool value) onChanged;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      title: Text(title),
      subtitle: Text(description),
      value: value,
      onChanged: (checked) => _save(context, checked ?? false),
    );
  }

  Future<void> _save(BuildContext context, bool checked) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await onChanged(checked);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text("Impossible d'enregistrer le réglage.")),
      );
    }
  }
}

/// Opens the file manager on the preferences file when tapped.
class PreferencesFileLocation extends StatelessWidget {
  const PreferencesFileLocation({
    super.key,
    required this.path,
    required this.onOpen,
  });

  final String path;
  final Future<void> Function() onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: "Afficher dans l'Explorateur de fichiers",
      child: ListTile(
        leading: const Icon(Icons.description_outlined),
        title: const Text('Fichier de préférences'),
        subtitle: Text(
          path,
          style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'Consolas'),
        ),
        trailing: const Icon(Icons.open_in_new),
        onTap: () => _open(context),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await onOpen();
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Impossible d'ouvrir l'Explorateur de fichiers."),
        ),
      );
    }
  }
}
