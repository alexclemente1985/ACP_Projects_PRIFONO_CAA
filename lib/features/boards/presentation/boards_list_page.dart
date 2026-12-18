import 'dart:async';

import 'package:flutter/material.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_file/presentation/board_file_export.dart';
import 'package:prifono_caa/features/board_file/presentation/board_file_import.dart';
import 'package:prifono_caa/features/board_file/presentation/full_backup_export.dart';
import 'package:prifono_caa/features/board_pdf/presentation/board_pdf_export.dart';
import 'package:prifono_caa/features/boards/domain/board.dart';
import 'package:prifono_caa/features/boards/domain/board_capacity.dart';
import 'package:prifono_caa/features/boards/presentation/board_form_dialog.dart';
import 'package:prifono_caa/features/boards/presentation/board_page.dart';
import 'package:prifono_caa/features/boards/presentation/boards_controller.dart';
import 'package:prifono_caa/features/editing/presentation/edit_lock_button.dart';
import 'package:prifono_caa/features/editing/presentation/edit_lock_on_background.dart';
import 'package:prifono_caa/features/editing/presentation/edit_mode_controller.dart';
import 'package:prifono_caa/features/profiles/presentation/profile_text.dart';
import 'package:prifono_caa/features/profiles/presentation/profiles_dialog.dart';
import 'package:prifono_caa/features/settings/presentation/settings_page.dart';
import 'package:prifono_caa/features/tutorial/presentation/help_button.dart';
import 'package:prifono_caa/features/update/presentation/update_banner.dart';
import 'package:prifono_caa/features/update/presentation/update_controller.dart';
import 'package:prifono_caa/features/update/presentation/update_indicator.dart';

enum _BoardAction { edit, printPdf, sharePdf, exportFile, delete }

/// O menu "Arquivo de pranchas" do cabeçalho (ADR-054, E8-4).
enum _FilesAction { importBoards, exportAll, fullBackup }

/// Tela inicial: lista de pranchas.
class BoardsListPage extends StatefulWidget {
  const BoardsListPage({super.key});

  @override
  State<BoardsListPage> createState() => _BoardsListPageState();
}

class _BoardsListPageState extends State<BoardsListPage> {
  // getInheritedWidgetOfExactType (usado pelo AppScope.of) pode ser chamado
  // no initState; dependOn... não poderia.
  late final BoardsController _controller =
      BoardsController(AppScope.of(context).boards);

  late final EditModeController _editMode = AppScope.of(context).editMode;
  late final UpdateController _updates = AppScope.of(context).updates;
  bool _wasEditing = false;
  late final AppLifecycleListener _lifecycle;

  /// Há um PDF ou um arquivo sendo preparado: outro pedido é ignorado.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller.load();
    // O `main.dart` já entrega os perfis carregados; sem isso (testes), lê aqui.
    final profiles = AppScope.of(context).profiles;
    if (profiles.profiles.isEmpty) unawaited(profiles.load());
    _wasEditing = _editMode.isEditing;
    _editMode.addListener(_onEditModeChanged);
    // A loja é consultada ao abrir e ao voltar ao app, para o ícone aparecer
    // no modo de uso (ADR-075). Num aparelho de CAA o app pode ficar dias
    // aberto sem reiniciar.
    _lifecycle = AppLifecycleListener(onResume: _checkForUpdate);
    _checkForUpdate();
  }

  void _checkForUpdate() => unawaited(_updates.refresh());

  /// Entrar na edição consulta de novo. A faixa com os botões só existe lá:
  /// quem está se comunicando vê no máximo o ícone (ADR-073 e 075).
  void _onEditModeChanged() {
    final editing = _editMode.isEditing;
    if (editing && !_wasEditing) _checkForUpdate();
    _wasEditing = editing;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _editMode.removeListener(_onEditModeChanged);
    _controller.dispose();
    super.dispose();
  }

  /// Executa uma operação de escrita e avisa o usuário se falhar.
  Future<void> _run(Future<void> Function() action) async {
    // Capturados ANTES do await (o context pode não valer depois dele).
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await action();
    } on BoardGridTooSmallException catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.boardGridTooSmall(error.cardsToRemove))),
      );
    } on Exception {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.boardActionFailed)));
    }
  }

  Future<void> _create() async {
    final result = await showBoardFormDialog(context);
    if (result == null) return;
    await _run(
      () => _controller.create(
        name: result.name,
        columns: result.columns,
        rows: result.rows,
      ),
    );
  }

  Future<void> _edit(Board board) async {
    await _run(() async {
      final placements = await _controller.cardPlacements(board.id);
      if (!mounted) return;
      final result = await showBoardFormDialog(
        context,
        board: board,
        placements: placements,
      );
      if (result == null) return;
      await _controller.update(
        board.copyWith(
          name: result.name,
          gridColumns: result.columns,
          gridRows: result.rows,
        ),
      );
    });
  }

  Future<void> _delete(Board board) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _ConfirmDeleteDialog(boardName: board.name),
    );
    if (confirmed != true) return;
    await _run(() => _controller.delete(board.id));
  }

  /// Um pedido por vez: dois toques seguidos não abrem duas janelas do
  /// sistema. Quem chama `release` solta a trava quando o preparo termina, sem
  /// depender de a janela do sistema avisar que fechou.
  Future<void> _once(
    Future<void> Function(VoidCallback release) action,
  ) async {
    if (_busy) return;
    _busy = true;
    var released = false;
    try {
      await action(() {
        released = true;
        _busy = false;
      });
    } finally {
      // Se já foi solta, a trava pode ser de um pedido novo.
      if (!released) _busy = false;
    }
  }

  Future<void> _exportPdf(Board board, BoardPdfTarget target, Rect? origin) {
    return _once(
      (release) => exportBoardPdf(
        context,
        board,
        target: target,
        origin: origin,
        onPrepared: release,
      ),
    );
  }

  /// Sem [board], todas as pranchas.
  Future<void> _exportFile(Board? board) {
    return _once(
      (release) => exportBoardFile(context, board: board, onPrepared: release),
    );
  }

  /// Todos os perfis num arquivo só (ADR-074).
  Future<void> _exportBackup() {
    return _once(
      (release) => exportFullBackup(context, onPrepared: release),
    );
  }

  Future<void> _import() {
    return _once((_) async {
      final imported = await importBoardFile(context);
      if (imported && mounted) await _controller.load();
    });
  }

  void _open(Board board) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BoardPage(board: board)),
    );
  }

  /// A janela de perfis. Não abre com um arquivo ou PDF sendo preparado.
  Future<void> _openProfiles() async {
    if (_busy) return;
    await showProfilesDialog(
      context,
      onChanged: () {
        if (mounted) unawaited(_controller.load());
      },
    );
  }

  /// O título: com 2 ou mais perfis leva o nome do que está em uso. No modo de
  /// edição é o botão que abre os perfis (ADR-069).
  Widget _buildTitle(AppLocalizations l10n, {required bool editing}) {
    final profiles = AppScope.of(context).profiles;
    final current = profiles.current;
    final text = profiles.hasMany && current != null
        ? l10n.boardsTitleWithProfile(profileLabel(l10n, current))
        : l10n.boardsTitle;
    if (!editing) return Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        hint: l10n.profilesButtonHint,
        child: TextButton(
          style: TextButton.styleFrom(
            textStyle: Theme.of(context).textTheme.titleLarge,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          onPressed: () => unawaited(_openProfiles()),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
    );
  }

  void _onFilesAction(_FilesAction action) {
    switch (action) {
      case _FilesAction.importBoards:
        _import();
      case _FilesAction.exportAll:
        _exportFile(null);
      case _FilesAction.fullBackup:
        _exportBackup();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scope = AppScope.of(context);
    final editMode = scope.editMode;

    // O EditLockOnBackground fica aqui, na tela inicial (sempre na pilha),
    // para travar a edição quando o app vai para segundo plano.
    return EditLockOnBackground(
      child: ListenableBuilder(
        listenable: Listenable.merge([editMode, scope.profiles, _updates]),
        builder: (context, _) =>
            _buildScaffold(context, l10n, editing: editMode.isEditing),
      ),
    );
  }

  /// Com 2 ou mais perfis, o arquivo leva só as pranchas do perfil em uso: o
  /// texto diz qual, para ninguém achar que é uma cópia de tudo.
  String _exportAllLabel(AppLocalizations l10n) {
    final profiles = AppScope.of(context).profiles;
    final current = profiles.current;
    if (!profiles.hasMany || current == null) return l10n.boardFilesExportAll;
    return l10n.boardFilesExportAllProfile(profileLabel(l10n, current));
  }

  Widget _buildScaffold(
    BuildContext context,
    AppLocalizations l10n, {
    required bool editing,
  }) {
    return Scaffold(
      appBar: AppBar(
        title: _buildTitle(l10n, editing: editing),
        actions: [
          // Antes do cadeado: ele e os Ajustes continuam no mesmo canto.
          if (editing)
            PopupMenuButton<_FilesAction>(
              tooltip: l10n.boardFilesSectionTitle,
              icon: const Icon(Icons.import_export),
              onSelected: _onFilesAction,
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: _FilesAction.importBoards,
                  child: Text(l10n.boardFilesImport),
                ),
                PopupMenuItem(
                  value: _FilesAction.exportAll,
                  child: Text(_exportAllLabel(l10n)),
                ),
                PopupMenuItem(
                  value: _FilesAction.fullBackup,
                  child: Text(l10n.backupMenu),
                ),
              ],
            ),
          const UpdateIndicator(),
          const HelpButton(),
          const EditLockButton(),
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettings,
          ),
        ],
      ),
      floatingActionButton: editing
          ? FloatingActionButton.extended(
              // Sem Hero (ADR-082): com a lista coberta, travar e destravar
              // a edição deixa dois FABs na árvore e a tag padrão se repete,
              // o que quebra a volta de tela.
              heroTag: null,
              onPressed: _create,
              icon: const Icon(Icons.add),
              label: Text(l10n.boardNew),
            )
          : null,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showUpdate =
                editing && _updates.notice != UpdateNotice.none;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // No máximo metade da altura: com texto grande e tela baixa
                // a faixa rola, em vez de esconder as pranchas.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight / 2,
                  ),
                  child: showUpdate
                      ? SingleChildScrollView(
                          child: UpdateBanner(controller: _updates),
                        )
                      : const SizedBox.shrink(),
                ),
                Expanded(child: _buildBoards(l10n, editing: editing)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBoards(AppLocalizations l10n, {required bool editing}) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        switch (_controller.status) {
          case BoardsStatus.loading:
            return Center(
              child: CircularProgressIndicator(
                semanticsLabel: l10n.commonLoading,
              ),
            );
          case BoardsStatus.error:
            return _CenteredMessage(
              title: l10n.boardsLoadError,
              action: FilledButton(
                onPressed: _controller.load,
                child: Text(l10n.commonRetry),
              ),
            );
          case BoardsStatus.ready:
            if (_controller.boards.isEmpty) {
              return _CenteredMessage(
                title: l10n.boardsEmptyTitle,
                message: l10n.boardsEmptyMessage,
                action: FilledButton(
                  onPressed: _create,
                  child: Text(l10n.boardsEmptyAction),
                ),
              );
            }
            return ListView.separated(
              // Espaço no fim para o botão flutuante não cobrir o último item.
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: _controller.boards.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final board = _controller.boards[index];
                return _BoardTile(
                  board: board,
                  editing: editing,
                  onOpen: () => _open(board),
                  onEdit: () => _edit(board),
                  onPdf: (target, origin) =>
                      _exportPdf(board, target, origin),
                  onExport: () => _exportFile(board),
                  onDelete: () => _delete(board),
                );
              },
            );
        }
      },
    );
  }
}

class _BoardTile extends StatelessWidget {
  const _BoardTile({
    required this.board,
    required this.editing,
    required this.onOpen,
    required this.onEdit,
    required this.onPdf,
    required this.onExport,
    required this.onDelete,
  });

  final Board board;

  /// Só no modo de edição aparece o menu da prancha.
  final bool editing;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final void Function(BoardPdfTarget target, Rect? origin) onPdf;
  final VoidCallback onExport;
  final VoidCallback onDelete;

  /// Área do item na tela: o iPad abre o compartilhamento a partir dela.
  static Rect? _areaOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        title: Text(board.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          l10n.boardGridSummary(board.gridColumns, board.gridRows),
        ),
        onTap: onOpen,
        trailing: editing
            ? PopupMenuButton<_BoardAction>(
                // Com o nome: o leitor de tela distingue o menu de cada prancha.
                tooltip: l10n.boardMoreOptionsFor(board.name),
                onSelected: (action) {
                  switch (action) {
                    case _BoardAction.edit:
                      onEdit();
                    case _BoardAction.printPdf:
                      onPdf(BoardPdfTarget.printer, _areaOf(context));
                    case _BoardAction.sharePdf:
                      onPdf(BoardPdfTarget.share, _areaOf(context));
                    case _BoardAction.exportFile:
                      onExport();
                    case _BoardAction.delete:
                      onDelete();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _BoardAction.edit,
                    child: Text(l10n.boardEdit),
                  ),
                  PopupMenuItem(
                    value: _BoardAction.printPdf,
                    child: Text(l10n.boardPrint),
                  ),
                  PopupMenuItem(
                    value: _BoardAction.sharePdf,
                    child: Text(l10n.boardSharePdf),
                  ),
                  PopupMenuItem(
                    value: _BoardAction.exportFile,
                    child: Text(l10n.boardExportFile),
                  ),
                  PopupMenuItem(
                    value: _BoardAction.delete,
                    child: Text(l10n.boardDelete),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

class _ConfirmDeleteDialog extends StatelessWidget {
  const _ConfirmDeleteDialog({required this.boardName});

  final String boardName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.boardDeleteTitle),
      content: Text(l10n.boardDeleteMessage(boardName)),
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

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.title, this.message, this.action});

  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, textAlign: TextAlign.center, style: textTheme.titleLarge),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
