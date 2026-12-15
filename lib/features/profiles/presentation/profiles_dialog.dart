import 'dart:async';

import 'package:flutter/material.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/profiles/domain/profile.dart';
import 'package:prifono_caa/features/profiles/presentation/profile_text.dart';

/// A janela "Perfis" (ADR-069): trocar, criar, renomear e excluir. Só se abre
/// no modo de edição, pela tela de pranchas.
///
/// [onChanged] é chamado quando o perfil em uso mudou (trocou, criou ou
/// excluiu o que estava em uso): a lista de pranchas se recarrega.
Future<void> showProfilesDialog(
  BuildContext context, {
  required VoidCallback onChanged,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _ProfilesDialog(onChanged: onChanged),
  );
}

class _ProfilesDialog extends StatelessWidget {
  const _ProfilesDialog({required this.onChanged});

  final VoidCallback onChanged;

  /// Roda uma operação de escrita e avisa se falhar. Só vale com a edição
  /// ligada: se travou no meio, o diálogo já foi fechado e nada é feito.
  Future<bool> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final scope = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    if (!scope.editMode.isEditing) return false;
    try {
      await action();
      return true;
    } on Exception catch (error) {
      debugPrint('Falha na operação de perfil: $error');
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.boardActionFailed)));
      return false;
    }
  }

  /// Avisa por escrito qual perfil está em uso (o leitor de tela anuncia).
  void _announceCurrent(
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
    Profile? current,
  ) {
    if (current == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.profileInUseAnnounce(profileLabel(l10n, current))),
        ),
      );
  }

  Future<void> _select(BuildContext context, Profile profile) async {
    final scope = AppScope.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    if (profile.id == scope.profiles.currentId) {
      navigator.pop();
      return;
    }
    final done = await _run(context, () => scope.profiles.select(profile.id));
    if (!done) return;
    // A frase tem cards (e fotos) do perfil anterior.
    scope.sentence.clear();
    onChanged();
    if (!context.mounted) return;
    navigator.pop();
    _announceCurrent(messenger, l10n, scope.profiles.current);
  }

  Future<void> _create(BuildContext context) async {
    final scope = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final name = await showProfileNameDialog(context, isNew: true);
    if (name == null || !context.mounted) return;
    final done = await _run(context, () => scope.profiles.create(name));
    if (!done) return;
    scope.sentence.clear();
    onChanged();
    _announceCurrent(messenger, l10n, scope.profiles.current);
  }

  Future<void> _rename(BuildContext context) async {
    final scope = AppScope.of(context);
    final current = scope.profiles.current;
    if (current == null) return;
    final name = await showProfileNameDialog(
      context,
      isNew: false,
      initial: current.name,
    );
    if (name == null || !context.mounted) return;
    await _run(context, () => scope.profiles.rename(current.id, name));
  }

  Future<void> _delete(BuildContext context) async {
    final scope = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final current = scope.profiles.current;
    if (current == null || !scope.profiles.hasMany) return;
    final count = await scope.profiles.boardCount(current.id);
    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDeleteProfileDialog(
        name: profileLabel(l10n, current),
        boardCount: count,
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final done = await _run(context, () => scope.profiles.delete(current.id));
    if (!done) return;
    scope.sentence.clear();
    onChanged();
    _announceCurrent(messenger, l10n, scope.profiles.current);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profiles = AppScope.of(context).profiles;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: profiles,
      builder: (context, _) {
        return AlertDialog(
          scrollable: true,
          title: Text(l10n.profilesTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final profile in profiles.profiles)
                _ProfileTile(
                  key: ValueKey('profile-${profile.id}'),
                  label: profileLabel(l10n, profile),
                  inUse: profile.id == profiles.currentId,
                  onTap: () => unawaited(_select(context, profile)),
                ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => unawaited(_create(context)),
                child: _IconLabel(icon: Icons.add, label: l10n.profileNew),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => unawaited(_rename(context)),
                child: _IconLabel(
                  icon: Icons.edit_outlined,
                  label: l10n.profileRename,
                ),
              ),
              TextButton(
                onPressed:
                    profiles.hasMany ? () => unawaited(_delete(context)) : null,
                child: _IconLabel(
                  icon: Icons.delete_outline,
                  label: l10n.profileDelete,
                ),
              ),
              if (!profiles.hasMany)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l10n.profileDeleteLast,
                    style: textTheme.bodyMedium,
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.commonClose),
            ),
          ],
        );
      },
    );
  }
}

/// Um perfil da lista. O que está em uso leva um "visto" e negrito (não só
/// cor) e é lido como selecionado.
class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.label,
    required this.inUse,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool inUse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      selected: inUse,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        minTileHeight: 56,
        title: Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: inUse ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        trailing:
            inUse ? Icon(Icons.check, semanticLabel: l10n.profileInUse) : null,
        onTap: onTap,
      ),
    );
  }
}

/// Ícone e texto lado a lado dentro de um botão, com quebra de linha se o
/// texto for ampliado.
class _IconLabel extends StatelessWidget {
  const _IconLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
  }
}

/// Pede o nome (ou código) do perfil. Devolve o nome sem espaços nas pontas,
/// ou null se a pessoa cancelar. Avisa para não usar dados pessoais.
Future<String?> showProfileNameDialog(
  BuildContext context, {
  required bool isNew,
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _ProfileNameDialog(isNew: isNew, initial: initial),
  );
}

class _ProfileNameDialog extends StatefulWidget {
  const _ProfileNameDialog({required this.isNew, required this.initial});

  final bool isNew;
  final String initial;

  @override
  State<_ProfileNameDialog> createState() => _ProfileNameDialogState();
}

class _ProfileNameDialogState extends State<_ProfileNameDialog> {
  /// Um nome curto basta (é um nome ou um código).
  static const int maxLength = Profile.maxNameLength;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      scrollable: true,
      title: Text(widget.isNew ? l10n.profileNew : l10n.profileRename),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: maxLength,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.profileNameLabel,
            helperText: l10n.profileNameHelp,
            helperMaxLines: 5,
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return l10n.profileNameRequired;
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.commonSave)),
      ],
    );
  }
}

class _ConfirmDeleteProfileDialog extends StatelessWidget {
  const _ConfirmDeleteProfileDialog({
    required this.name,
    required this.boardCount,
  });

  final String name;
  final int boardCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      scrollable: true,
      title: Text(l10n.profileDeleteTitle),
      content: Text(l10n.profileDeleteMessage(name, boardCount)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.boardDelete),
        ),
      ],
    );
  }
}
