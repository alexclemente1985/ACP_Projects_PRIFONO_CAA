import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/app/theme/app_theme.dart';
import 'package:prifono_caa/app/theme/brand_tokens.dart';
import 'package:prifono_caa/features/boards/domain/board.dart';
import 'package:prifono_caa/features/boards/domain/board_capacity.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/card_size_rules.dart';
import 'package:prifono_caa/features/boards/domain/word_class.dart';
import 'package:prifono_caa/features/boards/presentation/card_colors.dart';
import 'package:prifono_caa/features/boards/presentation/card_draft_controller.dart';
import 'package:prifono_caa/features/boards/presentation/card_label_rule.dart';
import 'package:prifono_caa/features/boards/presentation/word_class_text.dart';
import 'package:prifono_caa/features/editing/presentation/edit_mode_controller.dart';
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';
import 'package:prifono_caa/features/photos/presentation/photo_error_text.dart';
import 'package:prifono_caa/features/photos/presentation/photo_notices.dart';
import 'package:prifono_caa/features/photos/presentation/photo_source_dialog.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_pick.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';
import 'package:prifono_caa/features/symbols/presentation/symbol_error_text.dart';
import 'package:prifono_caa/features/symbols/presentation/symbol_search_page.dart';

/// Editor de card em tela cheia (ADR-030). Com [initial], edita; sem, cria.
///
/// [onSave] e [onDelete] gravam de verdade (quem chama decide como). A tela
/// só fecha quando eles terminam sem erro; se falharem, ela continua aberta,
/// com tudo o que foi digitado, e avisa.
///
/// Tamanho (ADR-042, E6b-4): o editor guarda um RASCUNHO de largura e altura
/// (em posições da grade) e só o entrega ao salvar, junto com o conteúdo; o
/// "Cancelar" (voltar) descarta tudo. [gridSpace] devolve, a cada chamada, o
/// retrato ATUAL da grade, porque o "Mover…" age na hora e o card pode ter
/// mudado de lugar com o editor aberto.
class CardEditorPage extends StatefulWidget {
  const CardEditorPage({
    required this.onSave,
    required this.gridSpace,
    this.initial,
    this.onDelete,
    this.onMove,
    this.currentBoardId,
    super.key,
  });

  final CardContent? initial;

  /// Prancha onde o card está (ela não aparece como destino do link).
  final int? currentBoardId;

  /// Grava o conteúdo e o tamanho escolhido. Pode lançar [BoardFullException]
  /// ou [ArgumentError] (tamanho que não cabe mais); o editor avisa e fica
  /// aberto.
  final Future<void> Function(CardContent content, CardSize size) onSave;
  final Future<void> Function()? onDelete;

  /// Retrato atual da grade para o card (ver [CardGridSpace]).
  final CardGridSpace Function() gridSpace;

  /// "Mover…" (ADR-042, E6b-3): abre a escolha de posição da prancha e
  /// aplica NA HORA, como o excluir; o editor continua aberto com o que foi
  /// digitado. `null` em card novo (a posição foi a do "+" tocado).
  final Future<void> Function()? onMove;

  @override
  State<CardEditorPage> createState() => _CardEditorPageState();
}

class _CardEditorPageState extends State<CardEditorPage> {
  /// Largura (dp) a partir da qual o editor usa dois painéis (ADR-031).
  static const double _wideBreakpoint = 720;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final CardDraftController _draft = CardDraftController(
    images: AppScope.of(context).symbolImages,
    photos: AppScope.of(context).photos,
    processor: AppScope.of(context).photoProcessor,
    initial: widget.initial,
  );
  late final TextEditingController _label =
      TextEditingController(text: widget.initial?.label ?? '');
  late final TextEditingController _speech =
      TextEditingController(text: widget.initial?.speechText ?? '');
  bool _saving = false;

  /// Rascunho do tamanho (E6b-4): começa no tamanho salvo do card (1×1 em card
  /// novo) e só vale depois de salvar.
  late int _colSpan = widget.gridSpace().origin.colSpan;
  late int _rowSpan = widget.gridSpace().origin.rowSpan;

  /// Último rótulo preenchido por um pictograma (ver [labelAfterPick]).
  String? _autoLabel;

  late final EditModeController _editMode = AppScope.of(context).editMode;

  @override
  void initState() {
    super.initState();
    _editMode.addListener(_closeWhenLocked);
    // Digitar no teclado do sistema não gera toques: cada alteração do texto
    // conta como atividade para o bloqueio por inatividade (E6-5).
    _label.addListener(_editMode.registerActivity);
    _speech.addListener(_editMode.registerActivity);
  }

  /// O modo de edição travou (cadeado, inatividade ou segundo plano) com este
  /// editor aberto: ele fecha SEM salvar, junto com o que estiver aberto por
  /// cima dele (busca de pictogramas, diálogos), para nada ser gravado ou
  /// excluído com a edição travada (ADR-041, decisão 5).
  void _closeWhenLocked() {
    if (_editMode.isEditing || !mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    final navigator = Navigator.of(context);
    navigator.popUntil((candidate) => identical(candidate, route));
    navigator.pop();
  }

  @override
  void dispose() {
    _editMode.removeListener(_closeWhenLocked);
    _label.removeListener(_editMode.registerActivity);
    _speech.removeListener(_editMode.registerActivity);
    _draft.dispose();
    _label.dispose();
    _speech.dispose();
    super.dispose();
  }

  Future<void> _pickSymbol() async {
    // Capturados ANTES do await.
    final navigator = Navigator.of(context);
    final provider = AppScope.of(context).symbols;
    final pick = await navigator.push<SymbolPick>(
      MaterialPageRoute<SymbolPick>(
        builder: (_) => SymbolSearchPage(provider: provider),
      ),
    );
    if (pick == null || !mounted) return;
    final label = labelAfterPick(
      current: _label.text,
      autoFilled: _autoLabel,
      pickLabel: pick.label,
    );
    if (label != _label.text) {
      _label.text = label;
      _autoLabel = label;
    }
    await _draft.selectSymbol(
      SymbolRef(source: SymbolRef.arasaac, id: pick.symbol.id),
    );
  }

  /// "Foto": pergunta se é câmera ou galeria, abre o app do sistema e põe a
  /// imagem no card (ADR-064).
  ///
  /// Com a câmera ou o seletor na frente o app sai de cena: o modo de edição
  /// fica suspenso nesse intervalo (`runExternal`). Se a pessoa demorar mais
  /// de 2 minutos, a edição trava na volta e este editor fecha sem salvar;
  /// nesse caso a foto é descartada aqui, sem sequer ser preparada.
  Future<void> _addPhoto() async {
    if (_saving || _draft.isProcessingPhoto) return;
    // Capturados ANTES dos awaits.
    final scope = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);

    final source = await showPhotoSourceDialog(context);
    if (source == null || !mounted) return;

    final PhotoError? error;
    try {
      final bytes =
          await _editMode.runExternal(() => scope.photoPicker.pick(source));
      // Desistiu, ou a edição travou enquanto o app estava fora.
      if (bytes == null || !mounted || !_editMode.isEditing) return;
      error = await _draft.addPhoto(bytes);
    } on PhotoException catch (failure) {
      _showPhotoError(messenger, photoErrorText(l10n, failure.kind));
      return;
    }
    if (!mounted) return;
    if (error != null) {
      _showPhotoError(messenger, photoErrorText(l10n, error));
      return;
    }
    await _noticeAfterPhoto(scope);
  }

  void _showPhotoError(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Depois de uma foto nova: o aviso de "muitas fotos" (Android, passou de
  /// 20 MB) ou, na primeira vez, o de "guarde o arquivo fora do aparelho".
  /// Nunca os dois juntos.
  Future<void> _noticeAfterPhoto(AppScope scope) async {
    int total;
    try {
      total = await scope.photos.totalBytes();
    } on FileSystemException {
      total = 0;
    }
    if (!mounted) return;
    if (await showPhotoSizeNotice(context, total)) return;
    if (!mounted || scope.settings.photoNoticeSeen) return;
    // Anotado ANTES de mostrar: se o aviso fechar junto com o bloqueio da
    // edição, não volta a aparecer.
    await scope.settings.markPhotoNoticeSeen();
    if (!mounted) return;
    await showFirstPhotoNotice(context);
  }

  /// Aumenta [axis] em uma posição, se houver espaço em branco (E6b-4).
  void _grow(CardAxis axis) {
    final canGrow = CardSizeRules.canGrow(
      widget.gridSpace(),
      axis,
      colSpan: _colSpan,
      rowSpan: _rowSpan,
    );
    if (!canGrow) return;
    setState(() {
      if (axis == CardAxis.width) {
        _colSpan++;
      } else {
        _rowSpan++;
      }
    });
  }

  /// Diminui [axis] em uma posição (mínimo 1; sempre permitido, E6b-4).
  void _shrink(CardAxis axis) {
    final canShrink = CardSizeRules.canShrink(
      axis,
      colSpan: _colSpan,
      rowSpan: _rowSpan,
    );
    if (!canShrink) return;
    setState(() {
      if (axis == CardAxis.width) {
        _colSpan--;
      } else {
        _rowSpan--;
      }
    });
  }

  /// "Mover…": o card muda de lugar NA HORA; quando termina, o espaço em
  /// volta é outro. Se o rascunho do tamanho já não cabe na posição nova, ele
  /// volta ao tamanho salvo (que sempre cabe: o card foi movido com ele).
  Future<void> _move() async {
    final onMove = widget.onMove;
    if (onMove == null) return;
    await onMove();
    if (!mounted) return;
    setState(() {
      final space = widget.gridSpace();
      if (!CardSizeRules.fits(space, colSpan: _colSpan, rowSpan: _rowSpan)) {
        _colSpan = space.origin.colSpan;
        _rowSpan = space.origin.rowSpan;
      }
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_draft.canSave) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context);
    final content = _draft.buildContent(
      label: _label.text,
      speechText: _speech.text,
    );
    final size = (colSpan: _colSpan, rowSpan: _rowSpan);
    setState(() => _saving = true);
    try {
      await widget.onSave(content, size);
      // A foto agora é do card: o rascunho não a apaga ao fechar.
      _draft.markSaved();
      if (!mounted) return;
      navigator.pop();
    } on BoardFullException catch (error) {
      _failed(messenger, l10n.boardFull(error.capacity));
    } on ArgumentError {
      // O tamanho escolhido já não cabe (o repositório conferiu de novo).
      _failed(messenger, l10n.cardSizeNotFit);
    } on Exception {
      _failed(messenger, l10n.boardActionFailed);
    }
  }

  Future<void> _delete() async {
    final onDelete = widget.onDelete;
    if (onDelete == null || _saving) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _ConfirmDeleteCardDialog(label: widget.initial?.label ?? ''),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await onDelete();
      if (!mounted) return;
      navigator.pop();
    } on Exception {
      _failed(messenger, l10n.boardActionFailed);
    }
  }

  void _failed(ScaffoldMessengerState messenger, String message) {
    if (!mounted) return;
    setState(() => _saving = false);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildFields(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _label,
          autofocus: widget.initial == null,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            labelText: l10n.cardLabelLabel,
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return l10n.cardLabelRequired;
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _speech,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.cardSpeechLabel,
            helperText: l10n.cardSpeechHelper,
            helperMaxLines: 2,
            border: const OutlineInputBorder(),
          ),
          onFieldSubmitted: (_) => unawaited(_save()),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.initial != null;
    final hasMove = widget.onMove != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? l10n.cardEditorEditTitle : l10n.cardEditorNewTitle,
        ),
        actions: [
          if (widget.onDelete != null)
            IconButton(
              tooltip: l10n.cardDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : _delete,
            ),
          ListenableBuilder(
            listenable: _draft,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton(
                onPressed: _draft.canSave && !_saving ? _save : null,
                child: Text(_saving ? l10n.cardSaving : l10n.commonSave),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= _wideBreakpoint;
            final preview = Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: _CardPreview(draft: _draft, label: _label),
                ),
              ),
            );
            final symbol = _ImageSection(
              draft: _draft,
              onChooseSymbol: _pickSymbol,
              onChoosePhoto: () => unawaited(_addPhoto()),
            );
            // "Mover…" fica no corpo (não na AppBar): com três ações o título
            // era espremido no telefone (achado do E6b-3, auditoria).
            final moveButton = !hasMove
                ? null
                : OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: _saving ? null : () => unawaited(_move()),
                    icon: const Icon(Icons.open_with),
                    label: Text(l10n.cardMove),
                  );
            final fields = _buildFields(l10n);
            final wordClass = _WordClassSection(draft: _draft);
            final link = _LinkSection(
              draft: _draft,
              currentBoardId: widget.currentBoardId,
            );
            // Tamanho do card (E6b-4): também no corpo, nunca na AppBar.
            final size = _CardSizeSection(
              space: widget.gridSpace(),
              colSpan: _colSpan,
              rowSpan: _rowSpan,
              enabled: !_saving,
              onGrow: _grow,
              onShrink: _shrink,
            );

            return SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Form(
                    key: _formKey,
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    preview,
                                    if (moveButton != null) ...[
                                      const SizedBox(height: 16),
                                      moveButton,
                                    ],
                                    const SizedBox(height: 16),
                                    symbol,
                                    const SizedBox(height: 24),
                                    size,
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    fields,
                                    const SizedBox(height: 24),
                                    wordClass,
                                    const SizedBox(height: 24),
                                    link,
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              preview,
                              if (moveButton != null) ...[
                                const SizedBox(height: 16),
                                moveButton,
                              ],
                              const SizedBox(height: 16),
                              symbol,
                              const SizedBox(height: 24),
                              fields,
                              const SizedBox(height: 24),
                              wordClass,
                              const SizedBox(height: 24),
                              link,
                              const SizedBox(height: 24),
                              size,
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Largura e altura do card, em posições da grade (ADR-042, E6b-4). Cada lado
/// tem um "−" e um "+" de 56 dp; o "+" só liga quando há posição em branco
/// para onde crescer (para a direita ou para baixo) e, quando está desligado,
/// o motivo aparece por escrito. A região viva (resumo + motivos) diz o
/// resultado a cada passo, para quem usa leitor de tela.
class _CardSizeSection extends StatelessWidget {
  const _CardSizeSection({
    required this.space,
    required this.colSpan,
    required this.rowSpan,
    required this.enabled,
    required this.onGrow,
    required this.onShrink,
  });

  final CardGridSpace space;
  final int colSpan;
  final int rowSpan;

  /// Falso enquanto salva: nada muda no meio da gravação.
  final bool enabled;
  final ValueChanged<CardAxis> onGrow;
  final ValueChanged<CardAxis> onShrink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    final canGrowWidth = CardSizeRules.canGrow(
      space,
      CardAxis.width,
      colSpan: colSpan,
      rowSpan: rowSpan,
    );
    final canGrowHeight = CardSizeRules.canGrow(
      space,
      CardAxis.height,
      colSpan: colSpan,
      rowSpan: rowSpan,
    );
    final canShrinkWidth = CardSizeRules.canShrink(
      CardAxis.width,
      colSpan: colSpan,
      rowSpan: rowSpan,
    );
    final canShrinkHeight = CardSizeRules.canShrink(
      CardAxis.height,
      colSpan: colSpan,
      rowSpan: rowSpan,
    );

    // Uma frase só (resumo + motivos): a região viva a lê inteira a cada mudança.
    final status = [
      l10n.cardSizeSummary(colSpan, rowSpan),
      if (!canGrowWidth) l10n.cardSizeNoRoomRight,
      if (!canGrowHeight) l10n.cardSizeNoRoomBelow,
    ].join(' ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.cardSizeTitle, style: textTheme.titleMedium),
        ),
        const SizedBox(height: 4),
        Text(l10n.cardSizeHelp, style: textTheme.bodyMedium),
        const SizedBox(height: 12),
        _SizeStepper(
          label: l10n.cardSizeWidthOf(
            colSpan,
            CardSizeRules.maxFor(space, CardAxis.width),
          ),
          decreaseTooltip: l10n.cardSizeWidthDecrease,
          increaseTooltip: l10n.cardSizeWidthIncrease,
          onDecrease: enabled && canShrinkWidth
              ? () => onShrink(CardAxis.width)
              : null,
          onIncrease:
              enabled && canGrowWidth ? () => onGrow(CardAxis.width) : null,
        ),
        const SizedBox(height: 8),
        _SizeStepper(
          label: l10n.cardSizeHeightOf(
            rowSpan,
            CardSizeRules.maxFor(space, CardAxis.height),
          ),
          decreaseTooltip: l10n.cardSizeHeightDecrease,
          increaseTooltip: l10n.cardSizeHeightIncrease,
          onDecrease: enabled && canShrinkHeight
              ? () => onShrink(CardAxis.height)
              : null,
          onIncrease:
              enabled && canGrowHeight ? () => onGrow(CardAxis.height) : null,
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(status, style: textTheme.bodyMedium),
        ),
      ],
    );
  }
}

/// Uma linha "− texto +" (como os passos do "Mover…"): botões de 56 dp; um
/// botão desligado (`null`) continua na tela, sem esconder o motivo.
class _SizeStepper extends StatelessWidget {
  const _SizeStepper({
    required this.label,
    required this.decreaseTooltip,
    required this.increaseTooltip,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final String decreaseTooltip;
  final String increaseTooltip;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    final style = IconButton.styleFrom(minimumSize: const Size.square(56));

    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: decreaseTooltip,
          style: style,
          onPressed: onDecrease,
          icon: const Icon(Icons.remove),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        IconButton.filledTonal(
          tooltip: increaseTooltip,
          style: style,
          onPressed: onIncrease,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// Escolha da prancha que o card abre ao ser tocado em modo de uso (E5-4).
/// Lista as OUTRAS pranchas; "Nenhuma" deixa o card só falar.
class _LinkSection extends StatefulWidget {
  const _LinkSection({required this.draft, required this.currentBoardId});

  final CardDraftController draft;
  final int? currentBoardId;

  @override
  State<_LinkSection> createState() => _LinkSectionState();
}

class _LinkSectionState extends State<_LinkSection> {
  late final Future<List<Board>> _boards =
      AppScope.of(context).boards.listBoards();

  Future<void> _choose(List<Board> boards) async {
    final l10n = AppLocalizations.of(context);
    final selected = widget.draft.linkBoardId;
    final choice = await showDialog<({int? id})>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.cardLinkTitle),
        children: [
          _LinkOption(
            label: l10n.cardLinkNone,
            selected: selected == null,
            onTap: () => Navigator.of(dialogContext).pop((id: null)),
          ),
          for (final board in boards)
            _LinkOption(
              label: board.name,
              selected: selected == board.id,
              onTap: () => Navigator.of(dialogContext).pop((id: board.id)),
            ),
        ],
      ),
    );
    if (choice == null) return; // fechou sem escolher
    widget.draft.setLinkBoardId(choice.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<List<Board>>(
      future: _boards,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) return const SizedBox.shrink();
        final boards =
            data.where((b) => b.id != widget.currentBoardId).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.cardLinkTitle, style: textTheme.titleMedium),
            ),
            const SizedBox(height: 8),
            if (boards.isEmpty)
              Text(l10n.cardLinkEmpty, style: textTheme.bodyMedium)
            else
              ListenableBuilder(
                listenable: widget.draft,
                builder: (context, _) {
                  final selectedId = widget.draft.linkBoardId;
                  final match = boards.where((b) => b.id == selectedId);
                  final name =
                      match.isEmpty ? l10n.cardLinkNone : match.first.name;
                  // Um nó só: "Abrir outra prancha ao tocar" (rótulo) + a
                  // escolha atual (valor). Sem isso o leitor de tela diria só
                  // "Nenhuma", sem dizer do quê.
                  return Semantics(
                    button: true,
                    enabled: true,
                    label: l10n.cardLinkTitle,
                    value: name,
                    onTap: () => unawaited(_choose(boards)),
                    excludeSemantics: true,
                    child: OutlinedButton(
                      onPressed: () => unawaited(_choose(boards)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        alignment: Alignment.centerLeft,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.folder_outlined),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _LinkOption extends StatelessWidget {
  const _LinkOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // O "check" é só visual: o leitor de tela recebe "selecionado" e o fato de
    // as opções formarem um grupo de escolha única (ADR-041).
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: SimpleDialogOption(
        onPressed: onTap,
        child: Row(
          children: [
            Expanded(child: Text(label)),
            if (selected) const ExcludeSemantics(child: Icon(Icons.check)),
          ],
        ),
      ),
    );
  }
}

/// Prévia do card como vai aparecer na prancha (decorativa: os campos ao lado
/// já dizem tudo ao leitor de tela).
class _CardPreview extends StatelessWidget {
  const _CardPreview({required this.draft, required this.label});

  final CardDraftController draft;
  final TextEditingController label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ExcludeSemantics(
      child: ListenableBuilder(
        listenable: Listenable.merge([draft, label]),
        builder: (context, _) {
          final palette = CardColors.resolve(
            wordClass: draft.wordClass,
            legacyArgb: draft.backgroundColor,
            themeBackground: scheme.surface,
            themeForeground: scheme.onSurface,
          );
          final background = palette.background;
          final foreground = palette.foreground;
          final hasImage = draft.hasImage || draft.isProcessingPhoto;
          final style = Theme.of(context).textTheme.titleMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              );

          return DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.outline, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                children: [
                  if (hasImage)
                    Expanded(flex: 3, child: _PreviewImage(draft: draft)),
                  Expanded(
                    flex: hasImage ? 2 : 1,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label.text.trim(),
                          textAlign: TextAlign.center,
                          style: style,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PreviewImage extends StatelessWidget {
  const _PreviewImage({required this.draft});

  final CardDraftController draft;

  @override
  Widget build(BuildContext context) {
    final file = draft.imageFile;
    if (draft.isProcessingPhoto) {
      return _previewPlate(
        const Center(
          child: SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
      );
    }
    final Widget child;
    switch (draft.symbolStatus) {
      case SymbolDownloadStatus.downloading:
        child = const Center(
          child: SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        );
      case SymbolDownloadStatus.failed:
        child = const Center(
          child: Icon(Icons.cloud_off_outlined, color: BrandColors.tinta),
        );
      case SymbolDownloadStatus.none:
      case SymbolDownloadStatus.ready:
        child = file == null
            ? const SizedBox.shrink()
            : Image.file(
                file,
                fit: BoxFit.contain,
                errorBuilder: (context, _, _) => const Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: BrandColors.tinta,
                  ),
                ),
              );
    }

    return _previewPlate(child);
  }

  /// Placa branca (ADR-029): a foto vai inteira, sem recorte (ADR-061).
  Widget _previewPlate(Widget child) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: BrandColors.branco,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(padding: const EdgeInsets.all(4), child: child),
    );
  }
}

/// Imagem do card: pictograma do ARASAAC OU foto do aparelho, uma só
/// (ADR-061, decisão 4). Escolher uma tira a outra.
class _ImageSection extends StatelessWidget {
  const _ImageSection({
    required this.draft,
    required this.onChooseSymbol,
    required this.onChoosePhoto,
  });

  final CardDraftController draft;
  final VoidCallback onChooseSymbol;
  final VoidCallback onChoosePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final hasSymbol = draft.symbol != null;
        final hasPhoto = draft.hasPhoto;
        final processing = draft.isProcessingPhoto;
        final status = draft.symbolStatus;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.cardImageSectionTitle,
                style: textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: processing ? null : onChooseSymbol,
                  icon: const Icon(Icons.search),
                  label: Text(
                    hasSymbol ? l10n.cardSymbolChange : l10n.cardSymbolChoose,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: processing ? null : onChoosePhoto,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(
                    hasPhoto ? l10n.cardPhotoChange : l10n.cardPhotoChoose,
                  ),
                ),
                if (hasSymbol)
                  TextButton.icon(
                    onPressed: draft.removeSymbol,
                    icon: const Icon(Icons.close),
                    label: Text(l10n.cardSymbolRemove),
                  ),
                if (hasPhoto)
                  TextButton.icon(
                    onPressed: processing ? null : draft.removePhoto,
                    icon: const Icon(Icons.close),
                    label: Text(l10n.cardPhotoRemove),
                  ),
              ],
            ),
            if (processing || hasPhoto) ...[
              const SizedBox(height: 12),
              // liveRegion: o leitor de tela avisa quando o texto aparece.
              Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    if (processing)
                      // Decorativo: o texto ao lado já diz "preparando".
                      const ExcludeSemantics(
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else
                      const ExcludeSemantics(
                        child: Icon(Icons.check_circle_outline, size: 20),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        processing
                            ? l10n.cardPhotoProcessing
                            : l10n.cardPhotoReady,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (status == SymbolDownloadStatus.downloading) ...[
              const SizedBox(height: 12),
              // liveRegion: o leitor de tela avisa quando o texto aparece.
              Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    // Decorativo: o texto ao lado já diz "baixando".
                    const ExcludeSemantics(
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.cardSymbolDownloading,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (status == SymbolDownloadStatus.failed) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      symbolErrorText(l10n, draft.downloadError),
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.cardSymbolFailedHint,
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.tonal(
                  onPressed: draft.retryDownload,
                  child: Text(l10n.searchRetry),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Escolha da classe gramatical, que define a cor do card (ADR-038). Cada
/// ficha mostra a cor E o nome por extenso: a cor nunca é a única informação.
class _WordClassSection extends StatelessWidget {
  const _WordClassSection({required this.draft});

  final CardDraftController draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    // null = "Nenhuma": cor do tema.
    final options = <WordClass?>[null, ...WordClass.values];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.cardClassSectionTitle,
            style: textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 4),
        Text(l10n.cardClassHelper, style: textTheme.bodyMedium),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: draft,
          builder: (context, _) {
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final option in options)
                  _WordClassChip(
                    name: option == null
                        ? l10n.wordClassNone
                        : wordClassName(l10n, option),
                    background: option == null
                        ? scheme.surface
                        : CardColors.forWordClass(option),
                    foreground: option == null
                        ? scheme.onSurface
                        : CardColors.foregroundFor(
                            CardColors.forWordClass(option),
                          ),
                    selected: draft.wordClass == option &&
                        // Card antigo com cor livre ainda não "tem" Nenhuma.
                        (option != null || draft.backgroundColor == null),
                    onTap: () => draft.setWordClass(option),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _WordClassChip extends StatelessWidget {
  const _WordClassChip({
    required this.name,
    required this.background,
    required this.foreground,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Color background;
  final Color foreground;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        );

    // As fichas de classe são uma escolha única: `inMutuallyExclusiveGroup`
    // faz o leitor de tela anunciá-las como opções de um grupo (ADR-041).
    // Visualmente, a ficha marcada é a de BORDA MAIS GROSSA, sem ícone de visto
    // (ADR-041, E6-4.2); as espessuras vêm do tema, como nos chips de Ajustes.
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: name,
      child: Material(
        color: background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: scheme.onSurface,
            width: selected ? kChipSelectedBorderWidth : kChipBorderWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56, minWidth: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text(name, style: textStyle),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfirmDeleteCardDialog extends StatelessWidget {
  const _ConfirmDeleteCardDialog({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.cardDeleteTitle),
      content: Text(l10n.cardDeleteMessage(label)),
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
