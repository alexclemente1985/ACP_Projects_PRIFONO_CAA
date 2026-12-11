import 'package:flutter/material.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/tutorial/presentation/tutorial_steps.dart';

/// Tutorial em carrossel (ADR-069): um `PageView` do próprio Flutter, sem
/// dependência nova.
///
/// - [firstRun]: aparece sozinho no primeiro uso. O botão de cima é "Pular" em
///   todas as telas, e o de baixo da última é "Concluir".
/// - Sem [firstRun] (aberto pelo "?" ou pelos Ajustes): o de cima é "Fechar" e
///   o de baixo da última também.
///
/// [onDone] é chamado ao pular, concluir ou fechar; quem abre decide o que
/// vem depois (ir para a lista de pranchas, ou voltar para onde estava).
///
/// Acessibilidade: nada avança sozinho; com "reduzir movimento" a troca de
/// tela é imediata; com texto grande o conteúdo de cada tela rola; o passo
/// atual é anunciado ("Passo 2 de 6").
class TutorialPage extends StatefulWidget {
  const TutorialPage({required this.firstRun, required this.onDone, super.key});

  final bool firstRun;
  final VoidCallback onDone;

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = tutorialSteps(l10n);
    final last = _index == steps.length - 1;

    // "Voltar" do sistema: volta um passo; no primeiro, sai (no primeiro uso,
    // vale como "Pular").
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_index > 0) {
          _go(_index - 1);
        } else {
          widget.onDone();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      // Região viva: o leitor de tela anuncia a mudança de passo.
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          l10n.tutorialStepOf(_index + 1, steps.length),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onDone,
                      child: Text(
                        widget.firstRun ? l10n.tutorialSkip : l10n.commonClose,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: steps.length,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (context, index) =>
                      _StepView(step: steps[index]),
                ),
              ),
              _Dots(count: steps.length, current: _index),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _index == 0 ? null : () => _go(_index - 1),
                        child: Text(
                          l10n.tutorialPrevious,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed:
                            last ? widget.onDone : () => _go(_index + 1),
                        child: Text(
                          last
                              ? (widget.firstRun
                                  ? l10n.tutorialDone
                                  : l10n.commonClose)
                              : l10n.tutorialNext,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Uma tela do carrossel: desenho, título e texto. Rola se não couber (texto
/// grande ou tela baixa).
class _StepView extends StatelessWidget {
  const _StepView({required this.step});

  final TutorialStep step;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // O desenho só enfeita: o texto diz tudo.
          ExcludeSemantics(child: _Art(icons: step.art)),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              step.title,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            step.body,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _Art extends StatelessWidget {
  const _Art({required this.icons});

  final List<IconData?> icons;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final icon in icons)
          if (icon == null)
            Icon(Icons.arrow_forward, color: scheme.onSurfaceVariant)
          else
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, size: 36, color: scheme.onSecondaryContainer),
            ),
      ],
    );
  }
}

/// Os pontinhos do carrossel. Decorativos: o passo é lido no texto de cima.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            Container(
              width: i == current ? 24 : 10,
              height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: i == current ? scheme.onSurface : scheme.outline,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
        ],
      ),
    );
  }
}
