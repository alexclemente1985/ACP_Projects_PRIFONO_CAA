import 'package:flutter/material.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/about/privox_mark.dart';
import 'package:prifono_caa/features/tutorial/presentation/tutorial_steps.dart';

/// Largura máxima do conteúdo: em tablet o texto não se espalha.
const double _maxContentWidth = 520;

/// Cores do tutorial, todas tiradas do tema (ADR-076): nenhuma cor nova.
class _TutorialColors {
  _TutorialColors(ThemeData theme)
      : scheme = theme.colorScheme,
        background = theme.scaffoldBackgroundColor,
        light = theme.colorScheme.brightness == Brightness.light;

  final ColorScheme scheme;
  final Color background;
  final bool light;

  /// Azul forte no claro, bege no escuro (mesma regra dos botões de texto).
  Color get action => light ? scheme.tertiary : scheme.primary;
  Color get onAction => light ? scheme.onTertiary : scheme.onPrimary;

  Color get hero => Color.alphaBlend(
        scheme.secondary.withValues(alpha: light ? 0.42 : 0.18),
        background,
      );
  Color get heroShade => scheme.secondary.withValues(alpha: light ? 0.55 : 0.3);
  Color get border => scheme.outline.withValues(alpha: 0.25);
  Color get iconCircle => scheme.primaryContainer.withValues(alpha: 0.18);
}

/// Tutorial em carrossel (ADR-069, desenho do ADR-076): um `PageView` do
/// próprio Flutter, sem dependência nova. A primeira tela é a de boas-vindas
/// (ADR-077), que não conta como passo; depois vêm os passos numerados.
///
/// - [firstRun]: aparece sozinho no primeiro uso. O botão de cima é "Pular".
/// - Sem [firstRun] (aberto pelo "?" ou pelos Ajustes): o de cima é "Fechar".
///
/// Na última tela o botão de baixo é "Começar a usar" nos dois casos.
/// [onDone] é chamado ao pular, concluir ou fechar; quem abre decide o que
/// vem depois (ir para a lista de pranchas, ou voltar para onde estava).
///
/// Acessibilidade: nada avança sozinho; com "reduzir movimento" a troca de
/// tela é imediata; com texto grande o conteúdo de cada tela rola e os botões
/// de baixo ficam um sobre o outro; o passo atual é anunciado ("Passo 2 de
/// 6").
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
    final theme = Theme.of(context);
    // O cartão "Atualizações" só vale no Android (ADR-073 e 079).
    final steps = tutorialSteps(
      l10n,
      withUpdates: theme.platform == TargetPlatform.android,
    );
    final colors = _TutorialColors(theme);
    // A página 0 são as boas-vindas; o passo N é a página N.
    final welcome = _index == 0;
    final last = _index == steps.length;

    // "Voltar" do sistema: volta uma tela; nas boas-vindas, sai (no primeiro
    // uso, vale como "Pular").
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
              _Centered(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Header(
                      title: welcome
                          ? l10n.appName
                          : l10n.tutorialStepOf(_index, steps.length),
                      spaced: welcome,
                      closeLabel: widget.firstRun
                          ? l10n.tutorialSkip
                          : l10n.commonClose,
                      onClose: widget.onDone,
                    ),
                    // Nas boas-vindas some, mas guarda o lugar: a tela não
                    // pula ao arrastar para o passo 1.
                    Visibility(
                      visible: !welcome,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: _Progress(
                        count: steps.length,
                        current: _index - 1,
                        colors: colors,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: steps.length + 1,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (context, index) => index == 0
                      ? _WelcomeView(colors: colors)
                      : _StepView(step: steps[index - 1], colors: colors),
                ),
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
              _Centered(
                child: _BottomBar(
                  colors: colors,
                  previousLabel: l10n.tutorialPrevious,
                  nextLabel: welcome
                      ? l10n.tutorialWelcomeButton
                      : (last ? l10n.tutorialStart : l10n.tutorialNext),
                  last: last,
                  showPrevious: !welcome,
                  onPrevious: welcome ? null : () => _go(_index - 1),
                  onNext: last ? widget.onDone : () => _go(_index + 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: child,
      ),
    );
  }
}

/// "PRIVOX" ou "PASSO 1 DE 6", e o botão de pular ou fechar.
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.spaced,
    required this.closeLabel,
    required this.onClose,
  });

  final String title;

  /// Letras afastadas: o nome do app nas boas-vindas.
  final bool spaced;
  final String closeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            // Região viva: o leitor de tela anuncia a mudança de passo, sem
            // soletrar as maiúsculas.
            child: Semantics(
              liveRegion: true,
              child: Text(
                title.toUpperCase(),
                semanticsLabel: title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: spaced ? 2 : null,
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: onClose,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.close, size: 20),
                const SizedBox(width: 6),
                Text(
                  closeLabel,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A barra em segmentos. Decorativa: o passo é lido no texto de cima.
class _Progress extends StatelessWidget {
  const _Progress({
    required this.count,
    required this.current,
    required this.colors,
  });

  final int count;
  final int current;
  final _TutorialColors colors;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
        child: Row(
          children: [
            for (var i = 0; i < count; i++)
              Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: i <= current ? colors.action : colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Uma tela do carrossel. Centrada quando sobra espaço; rola quando não cabe
/// (texto grande ou tela baixa).
class _ScrollPage extends StatelessWidget {
  const _ScrollPage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: _Centered(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// As boas-vindas: a marca, o que é o app e o convite (ADR-077).
class _WelcomeView extends StatelessWidget {
  const _WelcomeView({required this.colors});

  final _TutorialColors colors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final secondary = colors.scheme.onSurfaceVariant;
    return _ScrollPage(
      children: [
        Center(
          child: Container(
            width: 164,
            height: 164,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: PrivoxMark.defaultBeige,
              borderRadius: BorderRadius.circular(28),
            ),
            child: const PrivoxMark(size: 132),
          ),
        ),
        const SizedBox(height: 28),
        Semantics(
          header: true,
          child: Text(
            l10n.tutorialWelcomeTitle,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.tutorialWelcomeSubtitle,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: secondary,
            fontSize: 17,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        MergeSemantics(
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: colors.iconCircle,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  l10n.tutorialWelcomeCardTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.tutorialWelcomeCardBody,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: secondary,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Um passo: desenho, título, frase de apoio e cartões.
class _StepView extends StatelessWidget {
  const _StepView({required this.step, required this.colors});

  final TutorialStep step;
  final _TutorialColors colors;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = colors.scheme.onSurfaceVariant;
    return _ScrollPage(
      children: [
        // O desenho só enfeita: o texto diz tudo.
        ExcludeSemantics(child: _Art(icons: step.art, colors: colors)),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            step.title,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          step.subtitle,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(color: secondary),
        ),
        const SizedBox(height: 12),
        for (final item in step.items)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _ItemCard(item: item, colors: colors),
          ),
      ],
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.colors});

  final TutorialItem item;
  final _TutorialColors colors;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // O leitor de tela lê o título e o texto de um cartão de uma vez.
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.scheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colors.iconCircle,
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, size: 22, color: colors.action),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.body,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O quadro rosa com os ícones do passo.
class _Art extends StatelessWidget {
  const _Art({required this.icons, required this.colors});

  final List<IconData> icons;
  final _TutorialColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 132,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.hero,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < icons.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            _Tile(icon: icons[i], main: i == 0, colors: colors),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.main, required this.colors});

  final IconData icon;
  final bool main;
  final _TutorialColors colors;

  @override
  Widget build(BuildContext context) {
    final size = main ? 76.0 : 64.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: main ? colors.action : colors.scheme.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: colors.heroShade, offset: const Offset(0, 5)),
        ],
      ),
      child: Icon(
        icon,
        size: main ? 38 : 30,
        color: main ? colors.onAction : colors.scheme.onSurface,
      ),
    );
  }
}

/// "Voltar" e "Próximo" (ou "Começar a usar"); nas boas-vindas, um botão só.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.colors,
    required this.previousLabel,
    required this.nextLabel,
    required this.last,
    required this.showPrevious,
    required this.onPrevious,
    required this.onNext,
  });

  final _TutorialColors colors;
  final String previousLabel;
  final String nextLabel;
  final bool last;
  final bool showPrevious;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    // Com texto grande numa tela estreita os dois botões não cabem lado a
    // lado sem partir palavras.
    final stacked = MediaQuery.textScalerOf(context).scale(14) > 18 &&
        MediaQuery.sizeOf(context).width < 600;

    final previous = OutlinedButton(
      onPressed: onPrevious,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(104, 56),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        side: BorderSide(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.arrow_back, size: 20),
          const SizedBox(width: 8),
          Flexible(child: Text(previousLabel, textAlign: TextAlign.center)),
        ],
      ),
    );

    final label = Flexible(
      child: Text(nextLabel, textAlign: TextAlign.center),
    );
    final next = FilledButton(
      onPressed: onNext,
      style: FilledButton.styleFrom(
        backgroundColor: colors.action,
        foregroundColor: colors.onAction,
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: last
            ? [
                const Icon(Icons.check, size: 22),
                const SizedBox(width: 8),
                label,
              ]
            : [
                label,
                SizedBox(width: showPrevious ? 24 : 12),
                const Icon(Icons.arrow_forward, size: 22),
              ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: !showPrevious
          ? SizedBox(width: double.infinity, child: next)
          : stacked
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [next, const SizedBox(height: 8), previous],
            )
          : Row(
              children: [
                previous,
                const SizedBox(width: 12),
                Expanded(child: next),
              ],
            ),
    );
  }
}
